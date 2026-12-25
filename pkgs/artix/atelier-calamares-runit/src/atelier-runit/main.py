#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Atelier contributors
# SPDX-License-Identifier: GPL-3.0-or-later
"""Configure the target Artix installation's Runit default runlevel."""

from __future__ import annotations

import os
import posixpath
import re
from typing import Any

import libcalamares


_SERVICE_NAME = re.compile(r"^[A-Za-z0-9][A-Za-z0-9_.@+-]*$")
_DEFAULT_SERVICE_DIR = "/etc/runit/sv"
_DEFAULT_RUNLEVEL_DIR = "/etc/runit/runsvdir/default"


def pretty_name() -> str:
    return "Configure Runit services"


def _log(level: str, message: str) -> None:
    logger = getattr(libcalamares.utils, level, None)
    if callable(logger):
        logger(message)


def _target_path(root: str, guest_path: str) -> str:
    """Map an absolute target path safely below rootMountPoint."""
    if not isinstance(guest_path, str) or not guest_path.startswith("/"):
        raise ValueError("service_dir and runlevel_dir must be absolute target paths")

    parts = guest_path.split("/")
    if any(part == ".." for part in parts):
        raise ValueError("path traversal is not allowed in service_dir or runlevel_dir")

    clean = posixpath.normpath(guest_path)
    if clean == "/":
        raise ValueError("service_dir and runlevel_dir cannot be the target root")

    return os.path.join(root, clean.lstrip("/"))


def _guest_normalized_link(parent_guest_path: str, link_value: str) -> str:
    """Resolve a symlink lexically in the target namespace, not the host."""
    if posixpath.isabs(link_value):
        return posixpath.normpath(link_value)
    return posixpath.normpath(posixpath.join(parent_guest_path, link_value))


def _is_beneath_root(root: str, path: str) -> bool:
    """Reject target paths whose existing parent symlinks escape rootMountPoint."""
    root_real = os.path.realpath(root)
    path_real = os.path.realpath(path)
    try:
        return os.path.commonpath((root_real, path_real)) == root_real
    except ValueError:
        return False


def _service_error(name: str, message: str, mandatory: bool) -> tuple[str, str] | None:
    detail = f"Runit service <code>{name}</code>: {message}"
    _log("warning", detail)
    if mandatory:
        return ("Cannot configure Runit service", detail)
    return None


def _apply_service(
    root: str,
    service_dir_guest: str,
    runlevel_dir_guest: str,
    item: Any,
) -> tuple[str, str] | None:
    if isinstance(item, str):
        name = item
        action = "enable"
        mandatory = False
    elif isinstance(item, dict):
        name = item.get("name")
        action = item.get("action", "enable")
        mandatory = item.get("mandatory", False)
    else:
        return ("Invalid Runit service configuration", "Each service entry must be a name or a mapping.")

    if not isinstance(name, str) or not _SERVICE_NAME.fullmatch(name) or name in {".", ".."}:
        return ("Invalid Runit service name", f"Unsafe or invalid service name: <code>{name!s}</code>")
    if not isinstance(action, str) or action not in {"enable", "disable"}:
        return ("Invalid Runit service action", f"Unsupported action for <code>{name}</code>: <code>{action!s}</code>")
    if not isinstance(mandatory, bool):
        return ("Invalid Runit service configuration", f"The mandatory flag for <code>{name}</code> must be true or false.")

    source_guest = posixpath.join(service_dir_guest, name)
    destination_guest = posixpath.join(runlevel_dir_guest, name)
    source_path = _target_path(root, source_guest)
    destination_path = _target_path(root, destination_guest)
    destination_parent = os.path.dirname(destination_path)

    # Do not follow a pre-existing symlink out of the mounted target when
    # creating or removing a runlevel entry.
    if not _is_beneath_root(root, destination_parent):
        return _service_error(name, "the default runlevel path resolves outside the target root; refusing to modify it", True)

    if action == "enable":
        if not _is_beneath_root(root, source_path):
            return _service_error(name, "the service definition resolves outside the target root; refusing to link it", True)
        if not os.path.isdir(source_path):
            return _service_error(name, f"service definition was not found at <code>{source_guest}</code>; skipped", mandatory)

        try:
            os.makedirs(os.path.dirname(destination_path), mode=0o755, exist_ok=True)
        except OSError as exc:
            return _service_error(name, f"could not create the default runlevel directory ({exc})", True)

        if os.path.lexists(destination_path):
            if not os.path.islink(destination_path):
                return _service_error(name, f"<code>{destination_guest}</code> exists and is not a symlink; refusing to overwrite it", True)

            try:
                current = os.readlink(destination_path)
            except OSError as exc:
                return _service_error(name, f"could not inspect the existing symlink ({exc})", True)

            current_guest = _guest_normalized_link(runlevel_dir_guest, current)
            if current_guest == source_guest:
                _log("debug", f"Runit service already enabled: {name}")
                return None

            # A stale or incorrect symlink with the same service name is
            # repaired, matching Atelier's existing artools Runit policy.
            try:
                os.unlink(destination_path)
            except OSError as exc:
                return _service_error(name, f"could not replace stale symlink ({exc})", True)

        relative_target = posixpath.relpath(source_guest, runlevel_dir_guest)
        try:
            os.symlink(relative_target, destination_path)
        except OSError as exc:
            return _service_error(name, f"could not create the enable symlink ({exc})", True)

        _log("debug", f"Enabled Runit service {name} in {runlevel_dir_guest}")
        return None

    # disable
    if not os.path.lexists(destination_path):
        _log("debug", f"Runit service already disabled: {name}")
        return None
    if not os.path.islink(destination_path):
        return _service_error(name, f"{destination_guest} exists and is not a symlink; refusing to remove it", True)

    try:
        current = os.readlink(destination_path)
    except OSError as exc:
        return _service_error(name, f"could not inspect the existing symlink ({exc})", True)

    current_guest = _guest_normalized_link(runlevel_dir_guest, current)
    if current_guest != source_guest:
        return _service_error(name, f"existing symlink does not point to <code>{source_guest}</code>; refusing to remove it", True)

    try:
        os.unlink(destination_path)
    except OSError as exc:
        return _service_error(name, f"could not remove the runlevel symlink ({exc})", True)

    _log("debug", f"Disabled Runit service {name} in {runlevel_dir_guest}")
    return None


def run() -> tuple[str, str] | None:
    """Apply configured Runit service links inside the mounted target root."""
    configuration = libcalamares.job.configuration or {}
    root = libcalamares.globalstorage.value("rootMountPoint")

    if not isinstance(root, str) or not root or not os.path.isdir(root):
        return ("Invalid target root", "Calamares did not provide a mounted target root directory.")

    service_dir_guest = configuration.get("service_dir", _DEFAULT_SERVICE_DIR)
    runlevel_dir_guest = configuration.get("runlevel_dir", _DEFAULT_RUNLEVEL_DIR)
    services = configuration.get("services", [])

    if not isinstance(services, list):
        return ("Invalid Runit service configuration", "The services setting must be a list.")

    try:
        # Validate both paths before processing any service entries.
        _target_path(root, service_dir_guest)
        _target_path(root, runlevel_dir_guest)
    except (TypeError, ValueError) as exc:
        return ("Invalid Runit path configuration", str(exc))

    for item in services:
        result = _apply_service(root, service_dir_guest, runlevel_dir_guest, item)
        if result is not None:
            return result

    return None
