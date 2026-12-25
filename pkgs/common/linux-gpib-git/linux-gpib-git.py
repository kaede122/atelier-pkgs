#!/usr/bin/env python3
"""Atelier compatibility transforms for the pinned linux-gpib-git PKGBUILD.

The upstream docs split package may reference a removed root ChangeLog.
The legacy Guile split package is built only when the host has the old
<guile/gh.h> compatibility API required by linux-gpib's Guile binding. The
4.3.7 DKMS recipe is corrected for the relocated gpib_common module, and an
opt-in DKMS-only packaging mode avoids rebuilding the userspace bindings.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

DOC_FUNCTION_MARKER = "package_linux-gpib-docs-git() {"
DOC_PATCH_MARKER = "# Atelier: the current upstream Git tree has no root ChangeLog; git.log carries the history."
GUILE_PATCH_MARKER = "# Atelier: build the legacy Guile split only when guile/gh.h is available."

LIBGPIB_LINK_PATCH_MARKER = (
    "# Atelier: link language binding splits against the staged linux-gpib-user-git library."
)

DKMS_LOCATION_PATCH_MARKER = (
    "# Atelier: correct gpib_common DKMS location after the Linux GPIB 4.3.7 move."
)
DKMS_ONLY_BUILD_MARKER = (
    "# Atelier: permit a DKMS-only split build without compiling userspace bindings."
)
DKMS_ONLY_SELECTION_MARKER = (
    "# Atelier: select only the DKMS split when ATELIER_SPLIT_PACKAGE_ONLY requests it."
)
OLD_GPIB_COMMON_LOCATION = 'BUILT_MODULE_LOCATION[0]="drivers/gpib/sys/"'
NEW_GPIB_COMMON_LOCATION = 'BUILT_MODULE_LOCATION[0]="drivers/gpib/common/"'
DKMS_TEMPLATE_GENERATE_RE = re.compile(
    r'(?m)^(?P<indent>[ \t]*)sed[ \t]+-e[ \t]+"s/@PACKAGE_VERSION@/\$\{pkgver\}/"'
    r'[ \t]+dkms\.conf\.in[ \t]*>[ \t]*dkms\.conf[ \t]*$'
)
BINDING_INSTALL_FUNCTIONS = (
    "package_guile-linux-gpib-git",
    "package_php-linux-gpib-git",
    "package_tcl-linux-gpib-git",
)
STAGED_LIBGPIB_HELPER = r"""

# The split user package is built before the language binding split packages.
# During makepkg's split-package install phase, libtool relinks PHP/Tcl/Guile
# modules and needs libgpib.so from the sibling package staging tree. Do not
# depend on a system-wide libgpib installation on the build host.
# Atelier: link language binding splits against the staged linux-gpib-user-git library.
_atelier_linux_gpib_staged_user_libdir() {
    local _atelier_pkg_root="${pkgdir%/*}"
    local _atelier_user_libdir="${_atelier_pkg_root}/linux-gpib-user-git/usr/lib"
    if [[ ! -e "${_atelier_user_libdir}/libgpib.so" ]]; then
        error "Linux GPIB binding split requires staged library: ${_atelier_user_libdir}/libgpib.so"
        return 1
    fi
    printf '%s\n' "$_atelier_user_libdir"
}
"""

OLD_DOC_INSTALL_RE = re.compile(
    r'(?m)^(?P<indent>[ \t]*)install[ \t]+-Dvm644[ \t]+-t[ \t]+"\$\{pkgdir\}/usr/share/doc/\$\{_pkgbase\}"'
    r'[ \t]+git\.log[ \t]+ChangeLog[ \t]+README\.md[ \t]+README\.rel[ \t]*$'
)
NEW_DOC_BLOCK = (
    '{indent}' + DOC_PATCH_MARKER + '\n'
    '{indent}local -a _root_docs=(git.log README.md README.rel)\n'
    '{indent}[[ ! -f ChangeLog ]] || _root_docs+=(ChangeLog)\n'
    '{indent}install -Dvm644 -t "${{pkgdir}}/usr/share/doc/${{_pkgbase}}" "${{_root_docs[@]}}"'
)
GUILE_CAPABILITY_BLOCK = '''

# The upstream Guile binding uses the legacy <guile/gh.h> API. Advertise
# its split package only when the build host actually provides that header;
# otherwise configure it out instead of invoking an unbuildable split target.
# Atelier: build the legacy Guile split only when guile/gh.h is available.
_atelier_guile_header="${ATELIER_GUILE_HEADER:-/usr/include/guile/gh.h}"
if [[ -r "$_atelier_guile_header" ]]; then
    pkgname+=( "guile-linux-gpib-git" )
    makedepends+=( 'guile' )
    _atelier_guile_binding_flag='--enable-guile-binding'
else
    _atelier_guile_binding_flag='--disable-guile-binding'
fi
'''


def _array_block(text: str, name: str) -> tuple[re.Match[str], str]:
    match = re.search(rf"(?ms)^{re.escape(name)}=\(\n.*?^\)", text)
    if not match:
        raise ValueError(f"could not locate the {name}=() array")
    return match, match.group(0)


def _patch_optional_guile(text: str) -> tuple[str, bool]:
    if GUILE_PATCH_MARKER in text:
        _, pkgname_block = _array_block(text, "pkgname")
        _, makedepends_block = _array_block(text, "makedepends")
        if (
            '"guile-linux-gpib-git"' not in pkgname_block
            and "'guile'" not in makedepends_block
            and 'pkgname+=( "guile-linux-gpib-git" )' in text
            and "makedepends+=( 'guile' )" in text
            and "_atelier_guile_binding_flag='--disable-guile-binding'" in text
            and '"${_atelier_guile_binding_flag}"' in text
        ):
            return text, False
        raise ValueError("Atelier Guile capability marker exists but its invariants are incomplete")

    # Remove only the original static entries. The guarded block below adds
    # them back only when the host exposes the legacy compatibility header.
    pkgname_match, pkgname_block = _array_block(text, "pkgname")
    guile_pkg_re = re.compile(r'(?m)^[ \t]*"guile-linux-gpib-git"[ \t]*\n')
    if len(guile_pkg_re.findall(pkgname_block)) != 1:
        raise ValueError("expected exactly one guile-linux-gpib-git entry in pkgname array")
    pkgname_block = guile_pkg_re.sub("", pkgname_block, count=1)
    text = text[:pkgname_match.start()] + pkgname_block + text[pkgname_match.end():]

    makedepends_match, makedepends_block = _array_block(text, "makedepends")
    guile_dep_re = re.compile(r"(?m)^[ \t]*'guile'[ \t]*\n")
    if len(guile_dep_re.findall(makedepends_block)) != 1:
        raise ValueError("expected exactly one 'guile' entry in makedepends array")
    makedepends_block = guile_dep_re.sub("", makedepends_block, count=1)
    insert_at = makedepends_match.end()
    text = text[:makedepends_match.start()] + makedepends_block + GUILE_CAPABILITY_BLOCK + text[insert_at:]

    guile_flag_re = re.compile(r"(?m)^(?P<indent>[ \t]*)--enable-guile-binding[ \t]*\\[ \t]*$")
    if len(guile_flag_re.findall(text)) != 1:
        raise ValueError("expected exactly one --enable-guile-binding configure argument")
    text = guile_flag_re.sub(
        lambda m: f'{m.group("indent")}"${{_atelier_guile_binding_flag}}" ' + "\\",
        text,
        count=1,
    )
    if text.count(GUILE_PATCH_MARKER) != 1:
        raise ValueError("post-patch invariant failed: expected one Guile capability marker")
    return text, True


def _patch_optional_root_changelog(text: str) -> tuple[str, bool]:
    if text.count(DOC_FUNCTION_MARKER) != 1:
        raise ValueError("expected exactly one package_linux-gpib-docs-git() function")

    function_start = text.index(DOC_FUNCTION_MARKER)
    function_end = text.find("\n}", function_start)
    if function_end < 0:
        raise ValueError("could not find the end of package_linux-gpib-docs-git()")
    function_text = text[function_start:function_end]

    if DOC_PATCH_MARKER in function_text:
        if (
            "local -a _root_docs=(git.log README.md README.rel)" in function_text
            and "[[ ! -f ChangeLog ]] || _root_docs+=(ChangeLog)" in function_text
            and '"${_root_docs[@]}"' in function_text
            and "git.log ChangeLog README.md README.rel" not in function_text
        ):
            return text, False
        raise ValueError("Atelier docs patch marker exists but its invariant is incomplete")

    matches = list(OLD_DOC_INSTALL_RE.finditer(function_text))
    if len(matches) != 1:
        raise ValueError(
            "expected one root docs install command containing git.log ChangeLog README.md README.rel "
            f"inside package_linux-gpib-docs-git(), found {len(matches)}"
        )
    match = matches[0]
    replacement = NEW_DOC_BLOCK.format(indent=match.group("indent"))
    patched_function = function_text[:match.start()] + replacement + function_text[match.end():]
    result = text[:function_start] + patched_function + text[function_end:]
    if result.count(DOC_PATCH_MARKER) != 1:
        raise ValueError("post-patch invariant failed: expected one docs compatibility marker")
    return result, True



def _function_region(text: str, function_name: str) -> tuple[int, int]:
    start_re = re.compile(
        rf"(?m)^[ \t]*{re.escape(function_name)}[ \t]*\(\)[ \t]*\{{[ \t]*$"
    )
    match = start_re.search(text)
    if not match:
        raise ValueError(f"could not locate {function_name}()")
    next_re = re.compile(r"(?m)^[ \t]*package_[A-Za-z0-9_+-]+[ \t]*\(\)[ \t]*\{")
    next_match = next_re.search(text, match.end())
    end = next_match.start() if next_match else len(text)
    return match.start(), end


def _patch_binding_library_search_path(text: str) -> tuple[str, bool]:
    if LIBGPIB_LINK_PATCH_MARKER in text:
        if "_atelier_linux_gpib_staged_user_libdir()" not in text:
            raise ValueError("staged libgpib marker exists but helper function is missing")
        for function_name in BINDING_INSTALL_FUNCTIONS:
            start, end = _function_region(text, function_name)
            block = text[start:end]
            if (
                block.count("_atelier_linux_gpib_staged_user_libdir") != 1
                or 'LIBRARY_PATH="${_atelier_user_libdir}${LIBRARY_PATH:+:${LIBRARY_PATH}}"' not in block
            ):
                raise ValueError(
                    f"{function_name}() has an incomplete staged libgpib link-path patch"
                )
            block_lines = block.splitlines()
            for index, line in enumerate(block_lines):
                if re.match(
                    r'^[ \t]*make INSTALL_MOD_PATH="\$\{pkgdir\}" DESTDIR="\$\{pkgdir\}" -j1 install[ \t]*$',
                    line,
                ):
                    previous = block_lines[index - 1] if index else ""
                    if "LIBRARY_PATH=" not in previous:
                        raise ValueError(
                            f"{function_name}() still has an unwrapped make install invocation"
                        )
        return text, False

    # Insert the helper immediately before the first language-binding split.
    first_name = BINDING_INSTALL_FUNCTIONS[0]
    first_start, _ = _function_region(text, first_name)
    text = text[:first_start] + STAGED_LIBGPIB_HELPER.lstrip("\n") + "\n\n" + text[first_start:]

    install_re = re.compile(
        r'(?m)^(?P<indent>[ \t]*)make INSTALL_MOD_PATH="\$\{pkgdir\}" '
        r'DESTDIR="\$\{pkgdir\}" -j1 install[ \t]*$'
    )
    for function_name in BINDING_INSTALL_FUNCTIONS:
        start, end = _function_region(text, function_name)
        block = text[start:end]
        matches = list(install_re.finditer(block))
        if len(matches) != 1:
            raise ValueError(
                f"expected one staged libgpib-dependent make install in {function_name}(), "
                f"found {len(matches)}"
            )
        match = matches[0]
        indent = match.group("indent")
        replacement = (
            f'{indent}local _atelier_user_libdir\n'
            f'{indent}_atelier_user_libdir="$(_atelier_linux_gpib_staged_user_libdir)" || return 1\n'
            f'{indent}LIBRARY_PATH="${{_atelier_user_libdir}}${{LIBRARY_PATH:+:${{LIBRARY_PATH}}}}" ' + chr(92) + '\n' +
            f'{indent}    make INSTALL_MOD_PATH="${{pkgdir}}" DESTDIR="${{pkgdir}}" -j1 install'
        )
        patched = block[:match.start()] + replacement + block[match.end():]
        text = text[:start] + patched + text[end:]

    if text.count(LIBGPIB_LINK_PATCH_MARKER) != 1:
        raise ValueError("post-patch invariant failed: expected one staged libgpib marker")
    for function_name in BINDING_INSTALL_FUNCTIONS:
        start, end = _function_region(text, function_name)
        block = text[start:end]
        if (
            block.count("_atelier_linux_gpib_staged_user_libdir") != 1
            or 'LIBRARY_PATH="${_atelier_user_libdir}${LIBRARY_PATH:+:${LIBRARY_PATH}}"' not in block
        ):
            raise ValueError(f"post-patch invariant failed for {function_name}()")
    return text, True


def _shell_function_region(text: str, function_name: str) -> tuple[int, int]:
    """Return a top-level shell function region, excluding the next function."""
    start_re = re.compile(
        rf"(?m)^[ \t]*{re.escape(function_name)}[ \t]*\(\)[ \t]*\{{[ \t]*$"
    )
    match = start_re.search(text)
    if not match:
        raise ValueError(f"could not locate {function_name}()")
    next_re = re.compile(r"(?m)^[A-Za-z_][A-Za-z0-9_+-]*[ \t]*\(\)[ \t]*\{")
    next_match = next_re.search(text, match.end())
    end = next_match.start() if next_match else len(text)
    return match.start(), end


def _patch_dkms_common_location(text: str) -> tuple[str, bool]:
    """Correct the generated DKMS config to Linux GPIB 4.3.7's common/ path."""
    prepare_start, prepare_end = _shell_function_region(text, "prepare")
    prepare_block = text[prepare_start:prepare_end]

    if DKMS_LOCATION_PATCH_MARKER in prepare_block:
        required = (
            OLD_GPIB_COMMON_LOCATION,
            NEW_GPIB_COMMON_LOCATION,
            "_atelier_dkms_old_count",
            "_atelier_dkms_new_count",
            "refusing to continue",
        )
        if all(part in prepare_block for part in required) and prepare_block.count(DKMS_LOCATION_PATCH_MARKER) == 1:
            return text, False
        raise ValueError("DKMS location patch marker exists but its guard is incomplete")

    matches = list(DKMS_TEMPLATE_GENERATE_RE.finditer(prepare_block))
    if len(matches) != 1:
        raise ValueError(
            "expected exactly one prepare() command generating dkms.conf from dkms.conf.in; "
            f"found {len(matches)}"
        )

    match = matches[0]
    indent = match.group("indent")
    guard_lines = [
        f"{indent}{DKMS_LOCATION_PATCH_MARKER}",
        f"{indent}local _atelier_dkms_old_count _atelier_dkms_new_count",
        f"{indent}_atelier_dkms_old_count=\"$(grep -Fxc '{OLD_GPIB_COMMON_LOCATION}' dkms.conf || true)\"",
        f"{indent}_atelier_dkms_new_count=\"$(grep -Fxc '{NEW_GPIB_COMMON_LOCATION}' dkms.conf || true)\"",
        f"{indent}if (( _atelier_dkms_old_count == 1 && _atelier_dkms_new_count == 0 )); then",
        f"{indent}    sed -i -e 's|^BUILT_MODULE_LOCATION\\[0\\]=\"drivers/gpib/sys/\"$|BUILT_MODULE_LOCATION[0]=\"drivers/gpib/common/\"|' dkms.conf",
        f"{indent}elif (( _atelier_dkms_old_count == 0 && _atelier_dkms_new_count == 1 )); then",
        f"{indent}    : # Already corrected by a future upstream template.",
        f"{indent}else",
        f"{indent}    error \"Unexpected gpib_common DKMS module location in dkms.conf; refusing to continue.\"",
        f"{indent}    return 1",
        f"{indent}fi",
    ]
    insertion = "\n" + "\n".join(guard_lines) + "\n"
    patched_block = prepare_block[:match.end()] + insertion + prepare_block[match.end():]
    result = text[:prepare_start] + patched_block + text[prepare_end:]
    if result.count(DKMS_LOCATION_PATCH_MARKER) != 1:
        raise ValueError("post-patch invariant failed: expected one DKMS location marker")
    return result, True


def _patch_dkms_only_build_mode(text: str) -> tuple[str, bool]:
    """Allow the pinned DKMS split to be packaged without compiling userland."""
    build_start, build_end = _shell_function_region(text, "build")
    build_block = text[build_start:build_end]
    if DKMS_ONLY_BUILD_MARKER in build_block:
        if '[[ "${ATELIER_SPLIT_PACKAGE_ONLY:-}" == "linux-gpib-dkms-git" ]]' in build_block and "return 0" in build_block:
            build_changed = False
        else:
            raise ValueError("DKMS-only build marker exists but the build guard is incomplete")
    else:
        header_match = re.search(r"(?m)^[ \t]*build[ \t]*\(\)[ \t]*\{[ \t]*$", build_block)
        if not header_match:
            raise ValueError("could not identify the build() function header")
        indent_match = re.match(r"[ \t]*", header_match.group(0))
        indent = indent_match.group(0) if indent_match else ""
        guard = (
            f"{indent}{DKMS_ONLY_BUILD_MARKER}\n"
            f'{indent}if [[ "${{ATELIER_SPLIT_PACKAGE_ONLY:-}}" == "linux-gpib-dkms-git" ]]; then\n'
            f"{indent}    return 0\n"
            f"{indent}fi\n"
        )
        patched_block = build_block[:header_match.end()] + "\n" + guard + build_block[header_match.end():]
        text = text[:build_start] + patched_block + text[build_end:]
        build_changed = True

    # This is a split PKGBUILD. A generic package() function conflicts with
    # package_<pkgname>() split functions in makepkg, so fail closed if an
    # upstream revision changes that convention.
    generic_package = re.search(r"(?m)^[ \t]*package[ \t]*\(\)[ \t]*\{", text)
    if generic_package:
        raise ValueError("upstream PKGBUILD defines package() alongside split package functions; refusing conflicting DKMS-only dispatch")

    if DKMS_ONLY_SELECTION_MARKER in text:
        selection = (
            'case "${ATELIER_SPLIT_PACKAGE_ONLY:-}" in',
            '"linux-gpib-dkms-git")',
            'pkgname=("linux-gpib-dkms-git")',
            'esac',
        )
        if (
            all(part in text for part in selection)
            and text.count(DKMS_ONLY_SELECTION_MARKER) == 1
            and 'package() {' not in text[text.index(DKMS_ONLY_SELECTION_MARKER):]
        ):
            selection_changed = False
        else:
            raise ValueError("DKMS-only split selection marker exists but its dispatch is incomplete or defines a conflicting package() function")
    else:
        # Keep the upstream split-package API intact. makepkg selects
        # package_linux-gpib-dkms-git() from pkgname; adding a generic
        # package() wrapper conflicts with split-package functions.
        block = (
            f"\n\n{DKMS_ONLY_SELECTION_MARKER}\n"
            'case "${ATELIER_SPLIT_PACKAGE_ONLY:-}" in\n'
            '    "")\n'
            '        ;;\n'
            '    "linux-gpib-dkms-git")\n'
            '        pkgname=("linux-gpib-dkms-git")\n'
            '        ;;\n'
            '    *)\n'
            '        error "Unsupported ATELIER_SPLIT_PACKAGE_ONLY value: ${ATELIER_SPLIT_PACKAGE_ONLY}"\n'
            '        exit 1\n'
            '        ;;\n'
            'esac\n'
        )
        text = text.rstrip() + block
        selection_changed = True

    return text, build_changed or selection_changed

def transform(text: str) -> tuple[str, bool]:
    result, docs_changed = _patch_optional_root_changelog(text)
    result, guile_changed = _patch_optional_guile(result)
    result, libgpib_changed = _patch_binding_library_search_path(result)
    result, dkms_location_changed = _patch_dkms_common_location(result)
    result, dkms_only_changed = _patch_dkms_only_build_mode(result)
    return result, any((
        docs_changed,
        guile_changed,
        libgpib_changed,
        dkms_location_changed,
        dkms_only_changed,
    ))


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
            "Patched linux-gpib-git: optional root ChangeLog, legacy Guile capability gating, staged libgpib linking, "
            "4.3.7 DKMS module location, and DKMS-only packaging mode: "
            f"{path}",
            file=sys.stderr,
        )
    else:
        print(f"linux-gpib-git Atelier compatibility patches are already applied: {path}", file=sys.stderr)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
