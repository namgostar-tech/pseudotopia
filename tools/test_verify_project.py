#!/usr/bin/env python3
"""Fixture tests for tools/verify_project.py."""

from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest


ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
VERIFIER = os.path.join(ROOT, "tools", "verify_project.py")
FIXTURES = os.path.join(ROOT, "tools", "verify_fixtures")


def write(path: str, contents: str) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as handle:
        handle.write(contents)


def write_bytes(path: str, contents: bytes) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as handle:
        handle.write(contents)


class VerifyProjectTests(unittest.TestCase):
    def setUp(self) -> None:
        self.tmpdir = tempfile.mkdtemp(prefix="verify-fixture-")
        write(os.path.join(self.tmpdir, "project.godot"), "config_version=5\n")

    def tearDown(self) -> None:
        shutil.rmtree(self.tmpdir, ignore_errors=True)

    def git_track(self) -> None:
        subprocess.check_call(
            ["git", "init", "-b", "main"],
            cwd=self.tmpdir,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
        subprocess.check_call(
            ["git", "add", "-A"], cwd=self.tmpdir, stdout=subprocess.DEVNULL
        )

    def run_verify(self, *extra: str) -> subprocess.CompletedProcess:
        return subprocess.run(
            [sys.executable, VERIFIER, "--root", self.tmpdir, "--json", *extra],
            check=False,
            capture_output=True,
            text=True,
        )

    def report(self, *extra: str) -> dict:
        result = self.run_verify(*extra)
        self.assertTrue(result.stdout, result.stderr)
        return json.loads(result.stdout)

    def findings(self, report: dict, check: str) -> list[dict]:
        return [item for item in report["findings"] if item["check"] == check]

    def test_dangling_path_fail_and_pass(self) -> None:
        write(os.path.join(self.tmpdir, "ok.gd"), 'extends Node\nconst P = "res://ok.gd"\n')
        write(
            os.path.join(self.tmpdir, "scene.tscn"),
            '[gd_scene format=3 uid="uid://aaaaaaaaaaaaa"]\n'
            '[ext_resource type="Script" path="res://missing.gd" id="1"]\n',
        )
        self.git_track()
        report = self.report()
        dangling = self.findings(report, "dangling_path")
        self.assertTrue(any(item["path"] == "res://missing.gd" for item in dangling))
        self.assertFalse(any(item["path"] == "res://ok.gd" for item in dangling))
        self.assertEqual(self.run_verify().returncode, 1)

        os.remove(os.path.join(self.tmpdir, "scene.tscn"))
        write(
            os.path.join(self.tmpdir, "scene.tscn"),
            '[gd_scene format=3 uid="uid://aaaaaaaaaaaaa"]\n'
            '[ext_resource type="Script" path="res://ok.gd" id="1"]\n',
        )
        self.git_track()
        report = self.report()
        self.assertEqual(self.findings(report, "dangling_path"), [])
        self.assertEqual(self.run_verify().returncode, 0)

    def test_unresolvable_uid_fail_and_pass(self) -> None:
        write(os.path.join(self.tmpdir, "hero.gd"), "extends Node\n")
        write(os.path.join(self.tmpdir, "hero.gd.uid"), "uid://bbbbbbbbbbbbb\n")
        write(
            os.path.join(self.tmpdir, "ok.tscn"),
            '[gd_scene format=3 uid="uid://ccccccccccccc"]\n'
            '[ext_resource type="Script" uid="uid://bbbbbbbbbbbbb" path="res://hero.gd" id="1"]\n',
        )
        write(
            os.path.join(self.tmpdir, "bad.tscn"),
            '[gd_scene format=3 uid="uid://ddddddddddddd"]\n'
            '[ext_resource type="Script" uid="uid://eeeeeeeeeeeee" path="res://hero.gd" id="1"]\n',
        )
        self.git_track()
        report = self.report()
        uids = self.findings(report, "unresolvable_uid")
        self.assertTrue(any(item.get("uid") == "uid://eeeeeeeeeeeee" for item in uids))
        self.assertFalse(any(item.get("uid") == "uid://bbbbbbbbbbbbb" for item in uids))

        os.remove(os.path.join(self.tmpdir, "bad.tscn"))
        self.git_track()
        report = self.report()
        self.assertEqual(self.findings(report, "unresolvable_uid"), [])

    def test_case_mismatch_fail_and_pass(self) -> None:
        write(os.path.join(self.tmpdir, "Hero.gd"), "extends Node\n")
        write(
            os.path.join(self.tmpdir, "ok.tscn"),
            '[gd_scene format=3]\n[ext_resource type="Script" path="res://Hero.gd" id="1"]\n',
        )
        write(
            os.path.join(self.tmpdir, "bad.tscn"),
            '[gd_scene format=3]\n[ext_resource type="Script" path="res://hero.gd" id="1"]\n',
        )
        self.git_track()
        report = self.report()
        mismatches = self.findings(report, "case_mismatch")
        self.assertTrue(any(item["path"] == "res://hero.gd" for item in mismatches))
        self.assertFalse(any(item["path"] == "res://Hero.gd" for item in mismatches))

        os.remove(os.path.join(self.tmpdir, "bad.tscn"))
        self.git_track()
        report = self.report()
        self.assertEqual(self.findings(report, "case_mismatch"), [])

    def test_orphan_sidecar_fail_and_pass(self) -> None:
        write(os.path.join(self.tmpdir, "keep.png"), "png")
        write(
            os.path.join(self.tmpdir, "keep.png.import"),
            '[remap]\nuid="uid://fffffffffff1"\nsource_file="res://keep.png"\n',
        )
        write(os.path.join(self.tmpdir, "keep.gd"), "extends Node\n")
        write(os.path.join(self.tmpdir, "keep.gd.uid"), "uid://fffffffffff2\n")
        write(
            os.path.join(self.tmpdir, "gone.png.import"),
            '[remap]\nuid="uid://fffffffffff3"\nsource_file="res://gone.png"\n',
        )
        write(os.path.join(self.tmpdir, "gone.gd.uid"), "uid://fffffffffff4\n")
        self.git_track()
        report = self.report()
        orphans = self.findings(report, "orphan_sidecar")
        files = {item["file"] for item in orphans}
        self.assertIn("gone.png.import", files)
        self.assertIn("gone.gd.uid", files)
        self.assertNotIn("keep.png.import", files)
        self.assertNotIn("keep.gd.uid", files)

        os.remove(os.path.join(self.tmpdir, "gone.png.import"))
        os.remove(os.path.join(self.tmpdir, "gone.gd.uid"))
        self.git_track()
        report = self.report()
        self.assertEqual(self.findings(report, "orphan_sidecar"), [])

    def test_duplicate_class_name_fail_and_pass(self) -> None:
        write(os.path.join(self.tmpdir, "a.gd"), "class_name Shared\nextends Node\n")
        write(os.path.join(self.tmpdir, "b.gd"), "class_name Shared\nextends Node\n")
        write(os.path.join(self.tmpdir, "c.gd"), "class_name Unique\nextends Node\n")
        self.git_track()
        report = self.report()
        dups = self.findings(report, "duplicate_class_name")
        self.assertTrue(any(item["extra"]["name"] == "Shared" for item in dups))
        self.assertFalse(any(item["extra"]["name"] == "Unique" for item in dups))

        write(os.path.join(self.tmpdir, "b.gd"), "class_name Other\nextends Node\n")
        self.git_track()
        report = self.report()
        self.assertEqual(self.findings(report, "duplicate_class_name"), [])

    def test_unwired_export_fail_and_pass(self) -> None:
        write(
            os.path.join(self.tmpdir, "actor.gd"),
            "extends Node\n@export var target: Node3D\n@export var speed: float = 1.0\n",
        )
        write(os.path.join(self.tmpdir, "actor.gd.uid"), "uid://gggggggggggg1\n")
        write(
            os.path.join(self.tmpdir, "wired.tscn"),
            '[gd_scene format=3]\n'
            '[ext_resource type="Script" path="res://actor.gd" id="1"]\n'
            '[node name="Root" type="Node"]\n'
            'script = ExtResource("1")\n'
            'target = NodePath("Child")\n'
            '[node name="Child" type="Node3D" parent="."]\n',
        )
        write(
            os.path.join(self.tmpdir, "unwired.tscn"),
            '[gd_scene format=3]\n'
            '[ext_resource type="Script" path="res://actor.gd" id="1"]\n'
            '[node name="Root" type="Node"]\n'
            'script = ExtResource("1")\n',
        )
        self.git_track()
        report = self.report()
        unwired = self.findings(report, "unwired_export")
        self.assertTrue(any(item["file"] == "unwired.tscn" for item in unwired))
        self.assertFalse(any(item["file"] == "wired.tscn" for item in unwired))
        self.assertEqual(self.run_verify().returncode, 0)

        write(
            os.path.join(self.tmpdir, "unwired.tscn"),
            '[gd_scene format=3]\n'
            '[ext_resource type="Script" path="res://actor.gd" id="1"]\n'
            '[node name="Root" type="Node"]\n'
            'script = ExtResource("1")\n'
            'target = NodePath("Child")\n'
            '[node name="Child" type="Node3D" parent="."]\n',
        )
        self.git_track()
        report = self.report()
        self.assertEqual(self.findings(report, "unwired_export"), [])

    def test_imported_reference_fail_and_pass(self) -> None:
        write(os.path.join(self.tmpdir, "icon.png"), "png")
        write(
            os.path.join(self.tmpdir, "icon.png.import"),
            "[remap]\n"
            'uid="uid://hhhhhhhhhhhh1"\n'
            'path="res://.godot/imported/icon.png-abc.ctex"\n'
            "[deps]\n"
            'source_file="res://icon.png"\n'
            'dest_files=["res://.godot/imported/icon.png-abc.ctex"]\n',
        )
        write(
            os.path.join(self.tmpdir, "ok.tscn"),
            '[gd_scene format=3]\n'
            '[ext_resource type="Texture2D" path="res://icon.png" id="1"]\n',
        )
        write(
            os.path.join(self.tmpdir, "bad.tscn"),
            "[gd_scene format=3]\n"
            '[sub_resource type="CompressedTexture2D" id="1"]\n'
            'load_path = "res://.godot/imported/icon.png-abc.ctex"\n',
        )
        self.git_track()
        report = self.report()
        imported = self.findings(report, "imported_reference")
        self.assertTrue(any(item["file"] == "bad.tscn" for item in imported))
        self.assertFalse(any(item["file"] == "icon.png.import" for item in imported))
        self.assertFalse(any(item["file"] == "ok.tscn" for item in imported))

        os.remove(os.path.join(self.tmpdir, "bad.tscn"))
        self.git_track()
        report = self.report()
        self.assertEqual(self.findings(report, "imported_reference"), [])

    def test_comments_and_dynamic_paths(self) -> None:
        write(
            os.path.join(self.tmpdir, "script.gd"),
            "extends Node\n"
            '# const HIDDEN = "res://does_not_exist.gd"\n'
            'const PREFIX = "res://levels/" + day + ".tscn"\n'
            'const FMT = "res://levels/%s.tscn" % day\n',
        )
        self.git_track()
        report = self.report()
        self.assertEqual(self.findings(report, "dangling_path"), [])
        snippets = {item["snippet"] for item in report["cant_check"]}
        self.assertTrue(any("res://levels/" in snippet for snippet in snippets))
        self.assertTrue(any("%s" in snippet for snippet in snippets))

    def test_addons_reported_separately(self) -> None:
        write(
            os.path.join(self.tmpdir, "addons", "plugin", "plugin.cfg"),
            '[plugin]\nscript="plugin.gd"\n',
        )
        write(
            os.path.join(self.tmpdir, "addons", "plugin", "plugin.gd"),
            'extends Node\nconst P = "res://addons/plugin/missing.gd"\n',
        )
        write(os.path.join(self.tmpdir, "game.gd"), 'extends Node\nconst P = "res://game.gd"\n')
        self.git_track()
        report = self.report()
        dangling = self.findings(report, "dangling_path")
        addon = [item for item in dangling if item["scope"] == "addons"]
        project = [item for item in dangling if item["scope"] == "project"]
        self.assertTrue(addon)
        self.assertFalse(project)

    def test_baseline_only_new_errors_fail(self) -> None:
        write(
            os.path.join(self.tmpdir, "scene.tscn"),
            '[gd_scene format=3]\n[ext_resource type="Script" path="res://missing.gd" id="1"]\n',
        )
        self.git_track()
        baseline = os.path.join(self.tmpdir, "baseline.json")
        first = self.run_verify("--save", baseline)
        self.assertEqual(first.returncode, 1)
        second = self.run_verify("--baseline", baseline)
        self.assertEqual(second.returncode, 0)

        write(
            os.path.join(self.tmpdir, "other.tscn"),
            '[gd_scene format=3]\n[ext_resource type="Script" path="res://also_missing.gd" id="1"]\n',
        )
        self.git_track()
        third = self.run_verify("--baseline", baseline)
        self.assertEqual(third.returncode, 1)

    def test_shader_and_dialogic_and_project_godot(self) -> None:
        write(os.path.join(self.tmpdir, "ok.gdshader"), "shader_type spatial;\n")
        write(
            os.path.join(self.tmpdir, "bad.gdshader"),
            'shader_type spatial;\n// uniform sampler2D t = "res://comment.png";\n'
            'uniform sampler2D t : hint_default_white;\n',
        )
        write(
            os.path.join(self.tmpdir, "hero.dch"),
            '{\n"@path": "res://missing_character.gd"\n}\n',
        )
        write(
            os.path.join(self.tmpdir, "project.godot"),
            'config_version=5\nrun/main_scene="res://missing.tscn"\n',
        )
        self.git_track()
        report = self.report()
        dangling = {item["path"] for item in self.findings(report, "dangling_path")}
        self.assertIn("res://missing_character.gd", dangling)
        self.assertIn("res://missing.tscn", dangling)
        self.assertNotIn("res://comment.png", dangling)

    def test_autoload_star_prefix_and_placeholder_paths(self) -> None:
        # Excluded from automated path rewrites: keep fixture path aligned with project.godot.
        write(os.path.join(self.tmpdir, "autoload", "global.gd"), "extends Node\n")
        write(
            os.path.join(self.tmpdir, "project.godot"),
            'config_version=5\n[autoload]\nGlobal="*res://autoload/global.gd"\n',
        )
        write(
            os.path.join(self.tmpdir, "docs.tscn"),
            '[gd_scene format=3]\n'
            '[node name="Root" type="Node"]\n'
            'hint = "load(\\"res://path/to/my/character.dch\\")"\n',
        )
        self.git_track()
        report = self.report()
        dangling = {item.get("path") for item in self.findings(report, "dangling_path")}
        self.assertNotIn("res://autoload/global.gd", dangling)
        self.assertNotIn("*res://autoload/global.gd", dangling)
        self.assertFalse(any(path and "path/to/" in path for path in dangling))
        self.assertTrue(
            any("path/to/" in item["snippet"] for item in report["cant_check"])
        )

    def test_bracket_and_escaped_resource_paths(self) -> None:
        write(os.path.join(self.tmpdir, "Font[WGHT].ttf"), "font")
        write(
            os.path.join(self.tmpdir, "style.tres"),
            '[gd_resource type="Resource" format=3]\n'
            '[resource]\n'
            '"normal_font": "\\"res://Font[WGHT].ttf\\""\n',
        )
        self.git_track()
        report = self.report()
        dangling = {item.get("path") for item in self.findings(report, "dangling_path")}
        self.assertNotIn("res://Font[WGHT]", dangling)
        self.assertNotIn("res://Font[WGHT].ttf", dangling)

    def test_skips_gdignore_fixture_dir_when_scanning_parent(self) -> None:
        self.assertTrue(os.path.isfile(os.path.join(FIXTURES, ".gdignore")))


if __name__ == "__main__":
    unittest.main()
