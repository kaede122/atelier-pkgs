#!/usr/bin/env python3
"""Pin nextpnr to the IceStorm-compatible 0.11.1 source revision for Atelier."""
from __future__ import annotations

import re
import sys
from pathlib import Path

OLD_ARCHIVE_URL = '"https://github.com/YosysHQ/nextpnr/archive/refs/tags/nextpnr-${pkgver}.tar.gz"'
UPSTREAM_COMMIT = "b4faf934"
UPSTREAM_PKGVER = "20261128_nextpnr_0.11.1_132_gb4faf934"
NEW_GIT_URL = '"nextpnr::git+https://github.com/YosysHQ/nextpnr.git#commit=b4faf934"'
OLD_SOURCE_DIR = "${srcdir}/nextpnr-nextpnr-${pkgver}"
NEW_SOURCE_DIR = "${srcdir}/nextpnr"
OLD_SUBMODULE_COMMAND = "git submodule update --init"
NEW_SUBMODULE_COMMAND = "git submodule update --init --recursive"
FILTERIN_GUARD = "grep -Fqx 'X(FILTERIN)' \"${srcdir}/nextpnr/ice40/constids.inc\""
ATELIER_BUILD_DEPENDENCIES = ("cmake", "boost", "eigen", "ninja", "pkgconf", "gawk", "qt6-tools")
ATELIER_RUNTIME_DEPENDENCIES = (
    "boost-libs",
    "qt6-base",
    "prjtrellis",
    "prjtrellis-db",
    "icestorm-nightly",
    "prjoxide-nightly",
)
PREFIX_ARGUMENTS = (
    '-DICESTORM_INSTALL_PREFIX="${ATELIER_AUR_DEPENDENCY_PREFIX:-/usr}"',
    '-DTRELLIS_INSTALL_PREFIX="${ATELIER_AUR_DEPENDENCY_PREFIX:-/usr}"',
    '-DOXIDE_INSTALL_PREFIX="${ATELIER_AUR_DEPENDENCY_PREFIX:-/usr}"',
)


def replace_exact(text: str, old: str, new: str, expected: int, label: str) -> str:
    count = text.count(old)
    if count != expected:
        raise ValueError(f"expected {expected} occurrence(s) of {label}, found {count}")
    return text.replace(old, new)


def has_package_in_array(text: str, array_name: str, package: str) -> bool:
    arrays = re.finditer(
        rf"(?ms)^\s*{re.escape(array_name)}(?:_[A-Za-z0-9_]+)?\s*\+?=\s*\((.*?)\)",
        text,
    )
    token = re.compile(rf"(?<![A-Za-z0-9@._+-]){re.escape(package)}(?![A-Za-z0-9@._+-])")
    return any(token.search(match.group(1)) for match in arrays)


def replace_dependency_token(text: str, old: str, new: str) -> str:
    token = re.compile(rf"(['\"]){re.escape(old)}\1")
    updated, count = token.subn(lambda match: f"{match.group(1)}{new}{match.group(1)}", text)
    if count == 0:
        raise ValueError(
            f"upstream nextpnr PKGBUILD no longer declares expected dependency '{old}'; "
            "review its source requirements before transforming"
        )
    return updated


def append_dependencies(text: str, array_name: str, packages: tuple[str, ...], comment: str) -> str:
    missing = [name for name in packages if not has_package_in_array(text, array_name, name)]
    if missing:
        text = text.rstrip() + f"\n\n# Added by Atelier: {comment}.\n"
        text += f"{array_name}+=(" + " ".join(missing) + ")\n"
    return text


def set_assignment(text: str, key: str, value: str, *, required: bool = True) -> str:
    pattern = re.compile(rf"(?m)^{re.escape(key)}=.*$")
    matches = list(pattern.finditer(text))
    if len(matches) > 1:
        raise ValueError(f"expected at most one {key}= assignment, found {len(matches)}")
    replacement = f"{key}={value}"
    if matches:
        return text[:matches[0].start()] + replacement + text[matches[0].end():]
    if required:
        raise ValueError(f"upstream PKGBUILD has no {key}= assignment")
    # Insert the optional epoch immediately after pkgrel to keep the header tidy.
    pkgrel = re.search(r"(?m)^pkgrel=.*$", text)
    if key == "epoch" and pkgrel:
        end = pkgrel.end()
        return text[:end] + "\n" + replacement + text[end:]
    return replacement + "\n" + text


def transform(text: str) -> tuple[str, bool]:
    if not re.search(r"(?m)^pkgname=nextpnr$", text):
        raise ValueError("PKGBUILD does not declare pkgname=nextpnr")

    already_patched = (
        text.count(NEW_GIT_URL) == 1
        and text.count(NEW_SOURCE_DIR) == 6
        and text.count(NEW_SUBMODULE_COMMAND) == 1
        and text.count(FILTERIN_GUARD) == 1
        and f"pkgver={UPSTREAM_PKGVER}" in text
        and re.search(r"(?m)^epoch=1$", text) is not None
        and "sha256sums=('SKIP')" in text
        and all(has_package_in_array(text, "makedepends", item) for item in ATELIER_BUILD_DEPENDENCIES)
        and all(has_package_in_array(text, "depends", item) for item in ATELIER_RUNTIME_DEPENDENCIES)
        and all(text.count(item) == 1 for item in PREFIX_ARGUMENTS)
        and not has_package_in_array(text, "depends", "qt5-base")
        and not has_package_in_array(text, "depends", "prjtrellis-db-git")
    )
    if already_patched:
        return text, False

    result = replace_exact(text, OLD_ARCHIVE_URL, NEW_GIT_URL, 1, "release tarball source URL")
    result = replace_exact(result, OLD_SOURCE_DIR, NEW_SOURCE_DIR, 5, "extracted release-source directory")
    result = replace_exact(result, OLD_SUBMODULE_COMMAND, NEW_SUBMODULE_COMMAND, 1, "submodule initializer")
    result = set_assignment(result, "pkgver", UPSTREAM_PKGVER)
    result = set_assignment(result, "epoch", "1", required=False)

    # The stable 0.10 source is incompatible with the current IceStorm nightly
    # chip database: that database contains SB_FILTER_50NS ports FILTERIN and
    # FILTEROUT, which 0.10's ice40/constids.inc does not define. Pin to the
    # same reviewed 0.11.1 nightly commit used by the current all-backend AUR
    # package. Fail in prepare() if the source tree ever stops carrying FILTERIN.
    result = replace_exact(
        result,
        NEW_SUBMODULE_COMMAND,
        NEW_SUBMODULE_COMMAND + "\n"
        + "    " + FILTERIN_GUARD + " || {\n"
        + "        echo 'Pinned nextpnr source is incompatible with the staged IceStorm database: FILTERIN is missing.' >&2\n"
        + "        return 1\n"
        + "    }",
        1,
        "recursive submodule initializer",
    )

    # Use the matched Atelier library + database pair. The IceStorm, Trellis and
    # Oxide inputs remain package dependencies so they are available to the
    # offline system, while CMake reads their build-time files from one private
    # prefix.
    if has_package_in_array(result, "depends", "prjtrellis-db-git"):
        result = replace_dependency_token(result, "prjtrellis-db-git", "prjtrellis-db")
    if has_package_in_array(result, "depends", "qt5-base"):
        result = replace_dependency_token(result, "qt5-base", "qt6-base")

    result = append_dependencies(
        result, "depends", ATELIER_RUNTIME_DEPENDENCIES,
        "runtime FPGA toolchain components staged in the offline image",
    )
    result = append_dependencies(
        result, "makedepends", ATELIER_BUILD_DEPENDENCIES,
        "nextpnr 0.11.1 build dependencies",
    )

    arch_line_pattern = re.compile(
        r"(?m)^(?P<indent>[\t ]*)-DARCH='generic;ice40;ecp5;nexus'[\t ]*\\[\t ]*$"
    )
    matches = list(arch_line_pattern.finditer(result))
    if len(matches) != 1:
        raise ValueError(
            "expected one multi-architecture CMake -DARCH='generic;ice40;ecp5;nexus' line, "
            f"found {len(matches)}; review the upstream build configuration"
        )
    if any(argument in result for argument in PREFIX_ARGUMENTS):
        raise ValueError("upstream nextpnr PKGBUILD already has an Atelier prefix argument; review before patching")

    match = matches[0]
    indent = match.group("indent")
    prefix_lines = "\n".join(f"{indent}{argument} \\" for argument in PREFIX_ARGUMENTS)
    result = result[:match.end()] + "\n" + prefix_lines + result[match.end():]

    checksum_pattern = re.compile(r"(?m)^sha256sums=\('[0-9a-fA-F]{64}'\)$")
    result, checksum_count = checksum_pattern.subn("sha256sums=('SKIP')", result)
    if checksum_count != 1:
        raise ValueError(f"expected one SHA-256 checksum for the release tarball, found {checksum_count}")

    if OLD_ARCHIVE_URL in result or OLD_SOURCE_DIR in result:
        raise ValueError("old tarball source layout remains after transformation")
    if re.search(r"(?m)^\s*git submodule update --init\s*$", result):
        raise ValueError("non-recursive submodule initialization remains after transformation")
    if result.count(NEW_GIT_URL) != 1 or result.count(NEW_SOURCE_DIR) != 6:
        raise ValueError("post-patch Git source-layout invariant check failed")
    if result.count(FILTERIN_GUARD) != 1:
        raise ValueError("post-patch source compatibility guard for FILTERIN is missing")
    if f"pkgver={UPSTREAM_PKGVER}" not in result or not re.search(r"(?m)^epoch=1$", result):
        raise ValueError("post-patch version pin does not identify the reviewed 0.11.1 source revision")
    if has_package_in_array(result, "depends", "qt5-base"):
        raise ValueError("stale Qt5 dependency remains; nextpnr 0.11.1 package uses Qt6")
    if has_package_in_array(result, "depends", "prjtrellis-db-git"):
        raise ValueError("stale independently-versioned prjtrellis-db runtime dependency remains")
    for item in ATELIER_BUILD_DEPENDENCIES:
        if not has_package_in_array(result, "makedepends", item):
            raise ValueError(f"post-patch invariant failed: build dependency '{item}' is missing")
    for item in ATELIER_RUNTIME_DEPENDENCIES:
        if not has_package_in_array(result, "depends", item):
            raise ValueError(f"post-patch invariant failed: runtime dependency '{item}' is missing")
    for argument in PREFIX_ARGUMENTS:
        if result.count(argument) != 1:
            raise ValueError(f"post-patch invariant failed: {argument} must appear exactly once")
    return result, True


def main() -> int:
    if len(sys.argv) != 2:
        print(f"Usage: {Path(sys.argv[0]).name} /path/to/PKGBUILD", file=sys.stderr)
        return 2

    path = Path(sys.argv[1])
    if not path.is_file():
        print(f"ERROR: PKGBUILD not found: {path}", file=sys.stderr)
        return 1

    original = path.read_text(encoding="utf-8")
    try:
        updated, changed = transform(original)
    except ValueError as exc:
        print(f"ERROR: refusing to patch {path}: {exc}", file=sys.stderr)
        return 1

    if changed:
        path.write_text(updated, encoding="utf-8")
        print(
            f"Patched nextpnr PKGBUILD to 0.11.1 commit {UPSTREAM_COMMIT} for IceStorm FILTERIN compatibility: {path}",
            file=sys.stderr,
        )
    else:
        print(f"nextpnr PKGBUILD is already patched: {path}", file=sys.stderr)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
