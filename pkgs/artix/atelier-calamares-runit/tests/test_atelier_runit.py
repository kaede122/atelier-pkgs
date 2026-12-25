#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Atelier contributors
# SPDX-License-Identifier: GPL-3.0-or-later

import importlib.util
import os
import sys
import tempfile
import types
import unittest
from pathlib import Path


class FakeGlobalStorage:
    def __init__(self):
        self.values = {}

    def value(self, key):
        return self.values.get(key)


class FakeUtils:
    def __init__(self):
        self.messages = []

    def debug(self, message):
        self.messages.append(("debug", message))

    def warning(self, message):
        self.messages.append(("warning", message))

    def error(self, message):
        self.messages.append(("error", message))


fake = types.SimpleNamespace(
    globalstorage=FakeGlobalStorage(),
    job=types.SimpleNamespace(configuration={}),
    utils=FakeUtils(),
)
sys.modules["libcalamares"] = fake

MODULE_PATH = Path(__file__).resolve().parents[1] / "src/atelier-runit/main.py"
spec = importlib.util.spec_from_file_location("atelier_runit_main", MODULE_PATH)
module = importlib.util.module_from_spec(spec)
sys.modules[spec.name] = module
spec.loader.exec_module(module)


class AtelierRunitTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)
        self.service_dir = self.root / "etc/runit/sv"
        self.runlevel_dir = self.root / "etc/runit/runsvdir/default"
        self.service_dir.mkdir(parents=True)
        self.runlevel_dir.mkdir(parents=True)
        fake.globalstorage.values = {"rootMountPoint": str(self.root)}
        fake.job.configuration = {
            "service_dir": "/etc/runit/sv",
            "runlevel_dir": "/etc/runit/runsvdir/default",
            "services": [],
        }
        fake.utils.messages.clear()

    def tearDown(self):
        self.temp.cleanup()

    def add_service(self, name):
        (self.service_dir / name).mkdir(parents=True)

    def test_enable_creates_relative_symlink(self):
        self.add_service("dbus")
        fake.job.configuration["services"] = [{"name": "dbus", "action": "enable"}]
        self.assertIsNone(module.run())
        link = self.runlevel_dir / "dbus"
        self.assertTrue(link.is_symlink())
        self.assertEqual(os.readlink(link), "../../sv/dbus")

    def test_enable_is_idempotent_with_artix_absolute_link(self):
        self.add_service("dbus")
        link = self.runlevel_dir / "dbus"
        link.symlink_to("/etc/runit/sv/dbus")
        fake.job.configuration["services"] = ["dbus"]
        self.assertIsNone(module.run())
        self.assertEqual(os.readlink(link), "/etc/runit/sv/dbus")

    def test_enable_repairs_stale_symlink(self):
        self.add_service("sddm")
        link = self.runlevel_dir / "sddm"
        link.symlink_to("/etc/runit/sv/old-sddm")
        fake.job.configuration["services"] = ["sddm"]
        self.assertIsNone(module.run())
        self.assertEqual(os.readlink(link), "../../sv/sddm")

    def test_disable_removes_only_matching_symlink(self):
        self.add_service("NetworkManager")
        link = self.runlevel_dir / "NetworkManager"
        link.symlink_to("../../sv/NetworkManager")
        fake.job.configuration["services"] = [{"name": "NetworkManager", "action": "disable"}]
        self.assertIsNone(module.run())
        self.assertFalse(os.path.lexists(link))

    def test_missing_optional_service_is_skipped(self):
        fake.job.configuration["services"] = [{"name": "missing-service", "mandatory": False}]
        self.assertIsNone(module.run())
        self.assertFalse(os.path.lexists(self.runlevel_dir / "missing-service"))
        self.assertTrue(any(level == "warning" for level, _ in fake.utils.messages))

    def test_missing_mandatory_service_fails(self):
        fake.job.configuration["services"] = [{"name": "missing-service", "mandatory": True}]
        result = module.run()
        self.assertIsNotNone(result)
        self.assertEqual(result[0], "Cannot configure Runit service")

    def test_regular_file_collision_is_not_overwritten(self):
        self.add_service("dbus")
        slot = self.runlevel_dir / "dbus"
        slot.write_text("protect this file\n", encoding="utf-8")
        fake.job.configuration["services"] = ["dbus"]
        result = module.run()
        self.assertIsNotNone(result)
        self.assertEqual(slot.read_text(encoding="utf-8"), "protect this file\n")

    def test_path_traversal_is_rejected(self):
        fake.job.configuration["service_dir"] = "/etc/runit/../init.d"
        result = module.run()
        self.assertIsNotNone(result)
        self.assertEqual(result[0], "Invalid Runit path configuration")

    def test_invalid_service_name_is_rejected(self):
        fake.job.configuration["services"] = [{"name": "../outside"}]
        result = module.run()
        self.assertIsNotNone(result)
        self.assertEqual(result[0], "Invalid Runit service name")

    def test_runlevel_parent_symlink_cannot_escape_target_root(self):
        self.add_service("dbus")
        outside = self.root.parent / (self.root.name + "-outside")
        outside.mkdir(exist_ok=True)
        try:
            import shutil
            shutil.rmtree(self.runlevel_dir)
            runsvdir_parent = self.root / "etc/runit/runsvdir"
            shutil.rmtree(runsvdir_parent)
            runsvdir_parent.symlink_to(outside, target_is_directory=True)
            fake.job.configuration["services"] = ["dbus"]
            result = module.run()
            self.assertIsNotNone(result)
            self.assertFalse((outside / "default/dbus").exists())
        finally:
            import shutil
            if runsvdir_parent.is_symlink():
                runsvdir_parent.unlink()
            if outside.exists():
                shutil.rmtree(outside)

    def test_missing_runlevel_directory_is_created(self):
        self.add_service("sddm")
        import shutil
        shutil.rmtree(self.runlevel_dir)
        fake.job.configuration["services"] = ["sddm"]
        self.assertIsNone(module.run())
        self.assertTrue((self.runlevel_dir / "sddm").is_symlink())


if __name__ == "__main__":
    unittest.main(verbosity=2)
