#!/usr/bin/env python3
"""Static checker for a Godot 4 project. Standard library only; Godot is not required.

Walks the project tree without assuming a folder layout. Reports dangling
res:// paths, unresolvable uid:// references, path case mismatches against
git, orphan .import/.uid sidecars, duplicate class_name declarations,
unwired exported node/resource variables, and references into .godot/imported/.
"""

from __future__ import annotations

import argparse
import ctypes
import ctypes.util
import json
import math
import os
import re
import struct
import subprocess
import sys
from collections import defaultdict
from dataclasses import dataclass, field
from typing import Iterable


CHECKS = (
    "dangling_path",
    "unresolvable_uid",
    "case_mismatch",
    "orphan_sidecar",
    "duplicate_class_name",
    "unwired_export",
    "imported_reference",
)

ERROR_CHECKS = {
    "dangling_path",
    "unresolvable_uid",
    "case_mismatch",
    "orphan_sidecar",
    "duplicate_class_name",
    "imported_reference",
}

WARNING_CHECKS = {"unwired_export"}

TEXT_SCAN_SUFFIXES = (
    ".tscn",
    ".tres",
    ".gd",
    ".gdshader",
    ".gdshaderinc",
    ".import",
    ".dtl",
    ".dch",
    ".cfg",
    ".gdextension",
    ".godot",
)

SKIP_DIR_NAMES = {".git", ".godot", "__pycache__", ".svn", ".hg"}

UID_CHARS = "abcdefghijklmnopqrstuvwxy012345678"
UID_RE = re.compile(r"uid://[a-z0-8]{1,13}")
RES_RE = re.compile(r"res://[^\s\"'`<>]+")
CLASS_NAME_RE = re.compile(r"^class_name\s+([A-Za-z_][A-Za-z0-9_]*)", re.M)
EXTENDS_RE = re.compile(
    r"^extends\s+(?:\"([^\"]+)\"|'([^']+)'|([A-Za-z_][A-Za-z0-9_\.]*))",
    re.M,
)
EXPORT_RE = re.compile(
    r"^@export(?:_[A-Za-z0-9_]+)?(?:\([^)]*\))?\s+var\s+"
    r"([A-Za-z_][A-Za-z0-9_]*)\s*"
    r"(?::\s*([^=:\n]+?))?\s*"
    r"(=\s*[^:\n]+?)?\s*"
    r"(:)?\s*$"
)
EXT_RESOURCE_RE = re.compile(
    r"^\[ext_resource\b([^\]]*)\]",
    re.M,
)
ATTR_RE = re.compile(r'(\w+)="([^"]*)"')
NODE_HEADER_RE = re.compile(r"^\[node\b([^\]]*)\]")
SECTION_RE = re.compile(r"^\[([^\]]+)\]")
PRELOAD_LOAD_RE = re.compile(
    r"""(?:preload|load)\s*\(\s*(['"])(.*?)\1\s*\)"""
)

NODE_TYPES = {
    "Node",
    "CanvasItem",
    "Node2D",
    "Node3D",
    "Control",
    "Viewport",
    "Window",
    "SubViewport",
    "AcceptDialog",
    "AnimatableBody2D",
    "AnimatableBody3D",
    "AnimatedSprite2D",
    "AnimatedSprite3D",
    "AnimationPlayer",
    "AnimationTree",
    "Area2D",
    "Area3D",
    "AspectRatioContainer",
    "AudioListener2D",
    "AudioListener3D",
    "AudioStreamPlayer",
    "AudioStreamPlayer2D",
    "AudioStreamPlayer3D",
    "BackBufferCopy",
    "BaseButton",
    "Bone2D",
    "BoneAttachment3D",
    "BoxContainer",
    "Button",
    "Camera2D",
    "Camera3D",
    "CanvasLayer",
    "CanvasModulate",
    "CenterContainer",
    "CharacterBody2D",
    "CharacterBody3D",
    "CheckBox",
    "CheckButton",
    "CodeEdit",
    "CollisionObject2D",
    "CollisionObject3D",
    "CollisionPolygon2D",
    "CollisionPolygon3D",
    "CollisionShape2D",
    "CollisionShape3D",
    "ColorPicker",
    "ColorPickerButton",
    "ColorRect",
    "ConeTwistJoint3D",
    "ConfirmationDialog",
    "Container",
    "Control",
    "CPUParticles2D",
    "CPUParticles3D",
    "CSGBox3D",
    "CSGCombiner3D",
    "CSGCylinder3D",
    "CSGMesh3D",
    "CSGPolygon3D",
    "CSGPrimitive3D",
    "CSGShape3D",
    "CSGSphere3D",
    "CSGTorus3D",
    "DampedSpringJoint2D",
    "Decal",
    "DirectionalLight2D",
    "DirectionalLight3D",
    "EditorCommandPalette",
    "EditorFileDialog",
    "EditorPlugin",
    "EditorProperty",
    "EditorResourcePicker",
    "EditorSpinSlider",
    "FileDialog",
    "FlowContainer",
    "FogVolume",
    "Generic6DOFJoint3D",
    "GeometryInstance3D",
    "GPUParticles2D",
    "GPUParticles3D",
    "GPUParticlesAttractor3D",
    "GPUParticlesCollision3D",
    "GraphEdit",
    "GraphElement",
    "GraphNode",
    "GridContainer",
    "GridMap",
    "GrooveJoint2D",
    "HBoxContainer",
    "HFlowContainer",
    "HingeJoint3D",
    "HScrollBar",
    "HSeparator",
    "HSlider",
    "HSplitContainer",
    "HTTPRequest",
    "ImporterMeshInstance3D",
    "InstancePlaceholder",
    "ItemList",
    "Joint2D",
    "Joint3D",
    "Label",
    "Label3D",
    "Light2D",
    "Light3D",
    "LightmapGI",
    "LightmapProbe",
    "LightOccluder2D",
    "Line2D",
    "LineEdit",
    "LinkButton",
    "MarginContainer",
    "Marker2D",
    "Marker3D",
    "MenuBar",
    "MenuButton",
    "MeshInstance2D",
    "MeshInstance3D",
    "MissingNode",
    "MultiMeshInstance2D",
    "MultiMeshInstance3D",
    "MultiplayerSpawner",
    "MultiplayerSynchronizer",
    "NavigationAgent2D",
    "NavigationAgent3D",
    "NavigationLink2D",
    "NavigationLink3D",
    "NavigationObstacle2D",
    "NavigationObstacle3D",
    "NavigationRegion2D",
    "NavigationRegion3D",
    "NinePatchRect",
    "OccluderInstance3D",
    "OmniLight3D",
    "OpenXRHand",
    "OptionButton",
    "Panel",
    "PanelContainer",
    "Parallax2D",
    "ParallaxBackground",
    "ParallaxLayer",
    "Path2D",
    "Path3D",
    "PathFollow2D",
    "PathFollow3D",
    "PhysicalBone2D",
    "PhysicalBone3D",
    "PhysicsBody2D",
    "PhysicsBody3D",
    "PinJoint2D",
    "PinJoint3D",
    "PointLight2D",
    "Polygon2D",
    "Popup",
    "PopupMenu",
    "PopupPanel",
    "ProgressBar",
    "Range",
    "RayCast2D",
    "RayCast3D",
    "ReferenceRect",
    "ReflectionProbe",
    "RemoteTransform2D",
    "RemoteTransform3D",
    "ResourcePreloader",
    "RichTextLabel",
    "RigidBody2D",
    "RigidBody3D",
    "RootMotionView",
    "ScrollBar",
    "ScrollContainer",
    "Separator",
    "ShaderGlobalsOverride",
    "ShapeCast2D",
    "ShapeCast3D",
    "Skeleton2D",
    "Skeleton3D",
    "SkeletonIK3D",
    "Slider",
    "SliderJoint3D",
    "SoftBody3D",
    "SpinBox",
    "SplitContainer",
    "SpotLight3D",
    "SpringArm3D",
    "Sprite2D",
    "Sprite3D",
    "SpriteBase3D",
    "StaticBody2D",
    "StaticBody3D",
    "SubViewportContainer",
    "TabBar",
    "TabContainer",
    "TextEdit",
    "TextureButton",
    "TextureProgressBar",
    "TextureRect",
    "TileMap",
    "TileMapLayer",
    "Timer",
    "TouchScreenButton",
    "Tree",
    "VBoxContainer",
    "VehicleBody3D",
    "VehicleWheel3D",
    "VFlowContainer",
    "VideoStreamPlayer",
    "VisibleOnScreenEnabler2D",
    "VisibleOnScreenEnabler3D",
    "VisibleOnScreenNotifier2D",
    "VisibleOnScreenNotifier3D",
    "VisualInstance3D",
    "VoxelGI",
    "VScrollBar",
    "VSeparator",
    "VSlider",
    "VSplitContainer",
    "XRAnchor3D",
    "XRCamera3D",
    "XRController3D",
    "XRNode3D",
    "XROrigin3D",
}

RESOURCE_TYPES = {
    "Resource",
    "Animation",
    "AnimationLibrary",
    "AnimationNode",
    "AnimationNodeStateMachine",
    "AnimationRootNode",
    "ArrayMesh",
    "ArrayOccluder3D",
    "AtlasTexture",
    "AudioBusLayout",
    "AudioStream",
    "AudioStreamMP3",
    "AudioStreamOggVorbis",
    "AudioStreamWAV",
    "BitMap",
    "BoxMesh",
    "BoxOccluder3D",
    "BoxShape3D",
    "ButtonGroup",
    "CameraAttributes",
    "CameraAttributesPhysical",
    "CameraAttributesPractical",
    "CameraTexture",
    "CanvasItemMaterial",
    "CanvasTexture",
    "CapsuleMesh",
    "CapsuleShape2D",
    "CapsuleShape3D",
    "CircleShape2D",
    "CodeHighlighter",
    "CompressedCubemap",
    "CompressedTexture2D",
    "CompressedTexture3D",
    "CompressedTextureLayered",
    "ConcavePolygonShape2D",
    "ConcavePolygonShape3D",
    "ConvexPolygonShape2D",
    "ConvexPolygonShape3D",
    "CryptoKey",
    "Cubemap",
    "Curve",
    "Curve2D",
    "Curve3D",
    "CurveTexture",
    "CurveXYZTexture",
    "CylinderMesh",
    "CylinderShape3D",
    "Environment",
    "FastNoiseLite",
    "Font",
    "FontFile",
    "FontVariation",
    "GDScript",
    "GLTFState",
    "Gradient",
    "GradientTexture1D",
    "GradientTexture2D",
    "HeightMapShape3D",
    "Image",
    "ImageTexture",
    "ImageTexture3D",
    "ImageTextureLayered",
    "ImmediateMesh",
    "ImporterMesh",
    "InputEvent",
    "JSON",
    "LabelSettings",
    "LightmapGIData",
    "Material",
    "Mesh",
    "MeshLibrary",
    "MeshTexture",
    "MultiMesh",
    "NavigationMesh",
    "NavigationPolygon",
    "Noise",
    "NoiseTexture2D",
    "Occluder3D",
    "OccluderPolygon2D",
    "ORMMaterial3D",
    "PackedDataContainer",
    "PackedScene",
    "PanoramaSkyMaterial",
    "ParticleProcessMaterial",
    "PhysicalSkyMaterial",
    "PhysicsMaterial",
    "PlaceholderTexture2D",
    "PlaneMesh",
    "PointMesh",
    "PolygonOccluder3D",
    "PolygonPathFinder",
    "PrimitiveMesh",
    "PrismMesh",
    "ProceduralSkyMaterial",
    "QuadMesh",
    "QuadOccluder3D",
    "RDShaderFile",
    "RectangleShape2D",
    "RibbonTrailMesh",
    "RichTextEffect",
    "SceneReplicationConfig",
    "Script",
    "SegmentShape2D",
    "SeparationRayShape2D",
    "SeparationRayShape3D",
    "Shader",
    "ShaderInclude",
    "ShaderMaterial",
    "Shape2D",
    "Shape3D",
    "Shortcut",
    "SkeletonModification2D",
    "SkeletonProfile",
    "Skin",
    "Sky",
    "SphereMesh",
    "SphereOccluder3D",
    "SphereShape3D",
    "SpriteFrames",
    "StandardMaterial3D",
    "StyleBox",
    "StyleBoxEmpty",
    "StyleBoxFlat",
    "StyleBoxLine",
    "StyleBoxTexture",
    "SyntaxHighlighter",
    "SystemFont",
    "TextMesh",
    "Texture",
    "Texture2D",
    "Texture2DArray",
    "Texture3D",
    "TextureLayered",
    "Theme",
    "TileMapPattern",
    "TileSet",
    "TileSetAtlasSource",
    "TileSetScenesCollectionSource",
    "TileSetSource",
    "TorusMesh",
    "Translation",
    "TubeTrailMesh",
    "VideoStream",
    "VideoStreamTheora",
    "ViewportTexture",
    "VisualShader",
    "VoxelGIData",
    "World2D",
    "World3D",
    "WorldBoundaryShape2D",
    "WorldBoundaryShape3D",
}

SKIP_EXPORT_ANNOTATIONS = {
    "export_file",
    "export_dir",
    "export_global_file",
    "export_global_dir",
    "export_multiline",
    "export_range",
    "export_enum",
    "export_flags",
    "export_flags_2d_render",
    "export_flags_2d_physics",
    "export_flags_2d_navigation",
    "export_flags_3d_render",
    "export_flags_3d_physics",
    "export_flags_3d_navigation",
    "export_node_path",
    "export_placeholder",
    "export_storage",
    "export_tool_button",
    "export_group",
    "export_subgroup",
    "export_category",
    "export_exp_easing",
    "export_color_no_alpha",
}


@dataclass
class Finding:
    check: str
    severity: str
    scope: str
    file: str
    message: str
    line: int | None = None
    path: str | None = None
    uid: str | None = None
    extra: dict = field(default_factory=dict)

    def fingerprint(self) -> str:
        parts = [
            self.scope,
            self.check,
            self.file,
            self.path or "",
            self.uid or "",
            self.extra.get("name", ""),
            self.extra.get("node", ""),
            self.extra.get("property", ""),
            self.message,
        ]
        return "|".join(parts)

    def to_dict(self) -> dict:
        data = {
            "id": self.fingerprint(),
            "check": self.check,
            "severity": self.severity,
            "scope": self.scope,
            "file": self.file,
            "message": self.message,
        }
        if self.line is not None:
            data["line"] = self.line
        if self.path is not None:
            data["path"] = self.path
        if self.uid is not None:
            data["uid"] = self.uid
        if self.extra:
            data["extra"] = self.extra
        return data


@dataclass
class CantCheck:
    file: str
    line: int
    snippet: str
    reason: str
    scope: str

    def to_dict(self) -> dict:
        return {
            "file": self.file,
            "line": self.line,
            "snippet": self.snippet,
            "reason": self.reason,
            "scope": self.scope,
        }


class ProjectIndex:
    def __init__(self, root: str):
        self.root = os.path.abspath(root)
        self.files: dict[str, str] = {}  # rel -> abs
        self.dirs: set[str] = set()
        self.git_files: dict[str, str] = {}  # lower -> canonical rel
        self.git_dirs: dict[str, str] = {}
        self.lower_files: dict[str, list[str]] = defaultdict(list)
        self.lower_dirs: dict[str, list[str]] = defaultdict(list)
        self.uid_to_paths: dict[str, list[str]] = defaultdict(list)
        self.path_to_uid: dict[str, str] = {}
        self.unreadable_uid_paths: set[str] = set()
        self.scripts: dict[str, dict] = {}
        self.class_to_script: dict[str, str] = {}
        self._zstd = _load_zstd()

    def rel(self, abs_path: str) -> str:
        return os.path.relpath(abs_path, self.root).replace(os.sep, "/")

    def abs(self, rel_path: str) -> str:
        return os.path.join(self.root, rel_path.replace("/", os.sep))


def _load_zstd():
    name = ctypes.util.find_library("zstd")
    candidates = [name] if name else []
    candidates.extend(["libzstd.so.1", "libzstd.so", "libzstd.dylib", "zstd"])
    for candidate in candidates:
        if not candidate:
            continue
        try:
            lib = ctypes.CDLL(candidate)
        except OSError:
            continue
        lib.ZSTD_decompress.argtypes = [
            ctypes.c_void_p,
            ctypes.c_size_t,
            ctypes.c_void_p,
            ctypes.c_size_t,
        ]
        lib.ZSTD_decompress.restype = ctypes.c_size_t
        lib.ZSTD_isError.argtypes = [ctypes.c_size_t]
        lib.ZSTD_isError.restype = ctypes.c_uint
        return lib
    return None


def uid_id_to_text(uid: int) -> str:
    if uid < 0 or uid == 0xFFFFFFFFFFFFFFFF:
        return ""
    chars = []
    n = uid
    while True:
        chars.append(UID_CHARS[n % 34])
        n //= 34
        if n == 0:
            break
    return "uid://" + "".join(reversed(chars))


def scope_for(rel_path: str) -> str:
    return "addons" if rel_path == "addons" or rel_path.startswith("addons/") else "project"


def is_skipped_dir(root: str, dirpath: str, name: str) -> bool:
    if name in SKIP_DIR_NAMES:
        return True
    full = os.path.join(dirpath, name)
    if os.path.abspath(full) == os.path.abspath(root):
        return False
    return os.path.isfile(os.path.join(full, ".gdignore"))


def walk_project(index: ProjectIndex) -> None:
    for dirpath, dirnames, filenames in os.walk(index.root):
        dirnames[:] = [
            name
            for name in dirnames
            if not is_skipped_dir(index.root, dirpath, name)
        ]
        rel_dir = index.rel(dirpath) if dirpath != index.root else ""
        if rel_dir:
            index.dirs.add(rel_dir)
            index.lower_dirs[rel_dir.lower()].append(rel_dir)
        for filename in filenames:
            abs_path = os.path.join(dirpath, filename)
            rel_path = index.rel(abs_path)
            index.files[rel_path] = abs_path
            index.lower_files[rel_path.lower()].append(rel_path)
            parent = os.path.dirname(rel_path).replace("\\", "/")
            while parent:
                if parent not in index.dirs:
                    index.dirs.add(parent)
                    index.lower_dirs[parent.lower()].append(parent)
                parent = os.path.dirname(parent).replace("\\", "/")


def load_git_case(index: ProjectIndex) -> None:
    try:
        output = subprocess.check_output(
            ["git", "-C", index.root, "ls-files", "-z"],
            stderr=subprocess.DEVNULL,
        )
    except (subprocess.CalledProcessError, FileNotFoundError):
        return
    for raw in output.split(b"\0"):
        if not raw:
            continue
        rel = raw.decode("utf-8", "surrogateescape").replace("\\", "/")
        index.git_files[rel.lower()] = rel
        parent = os.path.dirname(rel).replace("\\", "/")
        while parent:
            index.git_dirs[parent.lower()] = parent
            parent = os.path.dirname(parent).replace("\\", "/")


def canonical_case(index: ProjectIndex, rel: str) -> str | None:
    lower = rel.lower()
    if lower in index.git_files:
        return index.git_files[lower]
    if lower in index.git_dirs:
        return index.git_dirs[lower]
    matches = index.lower_files.get(lower) or index.lower_dirs.get(lower)
    if matches:
        return matches[0]
    return None


def path_exists_exact(index: ProjectIndex, rel: str) -> bool:
    if rel in index.files or rel in index.dirs:
        return True
    return os.path.exists(index.abs(rel))


def strip_res(path: str) -> str:
    if path.startswith("res://"):
        path = path[6:]
    return path.lstrip("/")


def read_text(path: str) -> str | None:
    try:
        with open(path, "r", encoding="utf-8") as handle:
            return handle.read()
    except (OSError, UnicodeDecodeError):
        try:
            with open(path, "r", encoding="utf-8", errors="replace") as handle:
                return handle.read()
        except OSError:
            return None


def add_uid(index: ProjectIndex, uid: str, rel: str) -> None:
    if not uid or not uid.startswith("uid://"):
        return
    if rel not in index.uid_to_paths[uid]:
        index.uid_to_paths[uid].append(rel)
    index.path_to_uid.setdefault(rel, uid)


def normalize_resource_bytes(data: bytes) -> bytes:
    """Godot compressed resources may omit the leading RSRC magic."""
    if data.startswith(b"RSRC"):
        body = data
    elif len(data) >= 16 and data[8:12] in {b"\x04\x00\x00\x00", b"\x03\x00\x00\x00"}:
        body = b"RSRC" + data
    else:
        return data
    if body.endswith(b"RSRC") or body.endswith(b"RSCC"):
        body = body[:-4]
    return body


def parse_rsrc_uid(data: bytes) -> str | None:
    data = normalize_resource_bytes(data)
    if len(data) < 24 or data[:4] != b"RSRC":
        return None
    big_endian = struct.unpack_from(">I" if data[4:8] != b"\0\0\0\0" else "<I", data, 4)[0]
    endian = ">" if big_endian else "<"
    strlen = struct.unpack_from(endian + "I", data, 24)[0]
    offset = 28 + strlen
    if offset + 20 > len(data):
        return None
    uid = struct.unpack_from(endian + "Q", data, offset + 12)[0]
    text = uid_id_to_text(uid)
    return text or None


def decompress_rscc(index: ProjectIndex, data: bytes) -> bytes | None:
    if index._zstd is None or len(data) < 16 or data[:4] != b"RSCC":
        return None
    mode, block_size, total = struct.unpack_from("<III", data, 4)
    if mode != 2 or block_size <= 0 or total <= 0:
        return None
    nblocks = (total // block_size) + 1
    offset = 16
    sizes = []
    for _ in range(nblocks):
        if offset + 4 > len(data):
            return None
        sizes.append(struct.unpack_from("<I", data, offset)[0])
        offset += 4
    out = bytearray()
    last_block_size = total % block_size
    for index_n, size in enumerate(sizes):
        chunk = data[offset : offset + size]
        offset += size
        if size == 0:
            continue
        if nblocks == 1:
            dest_len = total
        elif index_n == nblocks - 1:
            dest_len = last_block_size
        else:
            dest_len = block_size
        if dest_len <= 0:
            continue
        dest = ctypes.create_string_buffer(dest_len)
        written = index._zstd.ZSTD_decompress(dest, dest_len, chunk, len(chunk))
        if index._zstd.ZSTD_isError(written):
            return None
        out.extend(dest.raw[:written])
    return bytes(out)


def read_binary_uid(index: ProjectIndex, rel: str) -> str | None:
    abs_path = index.files.get(rel)
    if not abs_path:
        return None
    try:
        with open(abs_path, "rb") as handle:
            magic = handle.read(4)
            handle.seek(0)
            data = handle.read()
    except OSError:
        return None
    if magic == b"RSRC":
        return parse_rsrc_uid(data)
    if magic == b"RSCC":
        raw = decompress_rscc(index, data)
        if raw is None:
            index.unreadable_uid_paths.add(rel)
            return None
        return parse_rsrc_uid(raw)
    return None


def load_uid_cache(index: ProjectIndex) -> None:
    cache = os.path.join(index.root, ".godot", "uid_cache.bin")
    if not os.path.isfile(cache):
        return
    try:
        with open(cache, "rb") as handle:
            data = handle.read()
    except OSError:
        return
    if len(data) < 4:
        return
    count = struct.unpack_from("<I", data, 0)[0]
    offset = 4
    for _ in range(count):
        if offset + 12 > len(data):
            break
        uid = struct.unpack_from("<Q", data, offset)[0]
        length = struct.unpack_from("<I", data, offset + 8)[0]
        offset += 12
        path_bytes = data[offset : offset + length]
        offset += length
        try:
            path = path_bytes.decode("utf-8")
        except UnicodeDecodeError:
            continue
        rel = strip_res(path)
        add_uid(index, uid_id_to_text(uid), rel)


def index_uids(index: ProjectIndex) -> None:
    load_uid_cache(index)
    for rel, abs_path in index.files.items():
        if rel.endswith(".uid"):
            text = read_text(abs_path)
            if text:
                uid = text.strip().splitlines()[0].strip()
                owner = rel[: -len(".uid")]
                add_uid(index, uid, owner)
            continue
        if rel.endswith(".import"):
            text = read_text(abs_path)
            if not text:
                continue
            match = re.search(r'^uid="(uid://[^"]+)"', text, re.M)
            owner = rel[: -len(".import")]
            if match:
                add_uid(index, match.group(1), owner)
            continue
        if rel.endswith((".tscn", ".tres")):
            text = read_text(abs_path)
            if not text:
                continue
            first = text.splitlines()[0] if text else ""
            match = re.search(r'uid="(uid://[^"]+)"', first)
            if match:
                add_uid(index, match.group(1), rel)
            continue
        if rel.endswith((".res", ".mesh", ".occ")) or _looks_binary_resource(abs_path):
            uid = read_binary_uid(index, rel)
            if uid:
                add_uid(index, uid, rel)


def _looks_binary_resource(abs_path: str) -> bool:
    try:
        with open(abs_path, "rb") as handle:
            magic = handle.read(4)
    except OSError:
        return False
    return magic in {b"RSRC", b"RSCC"}


def comment_style(rel: str) -> str:
    if rel.endswith(".gd") or rel.endswith(".dtl"):
        return "gd"
    if rel.endswith((".gdshader", ".gdshaderinc")):
        return "shader"
    if rel.endswith((".godot", ".cfg", ".gdextension")) or rel == "project.godot":
        return "ini"
    if rel.endswith((".tscn", ".tres")):
        return "scene"
    return "none"


def iter_uncommented_lines(text: str, style: str) -> Iterable[tuple[int, str, str]]:
    """Yield (line_no, original_line, code_without_comments)."""
    in_block = False
    for line_no, line in enumerate(text.splitlines(), 1):
        if style == "shader":
            code, in_block = _strip_shader_comments(line, in_block)
        elif style == "gd":
            code = _strip_gd_comment(line)
        elif style in {"ini", "scene"}:
            code = _strip_ini_comment(line)
        else:
            code = line
        yield line_no, line, code


def _strip_gd_comment(line: str) -> str:
    out = []
    i = 0
    quote = None
    while i < len(line):
        ch = line[i]
        if quote:
            out.append(ch)
            if ch == "\\" and i + 1 < len(line):
                out.append(line[i + 1])
                i += 2
                continue
            if ch == quote:
                quote = None
            i += 1
            continue
        if ch in {'"', "'"}:
            quote = ch
            out.append(ch)
            i += 1
            continue
        if ch == "#":
            break
        out.append(ch)
        i += 1
    return "".join(out)


def _strip_shader_comments(line: str, in_block: bool) -> tuple[str, bool]:
    out = []
    i = 0
    quote = None
    while i < len(line):
        if in_block:
            end = line.find("*/", i)
            if end < 0:
                return "".join(out), True
            i = end + 2
            in_block = False
            continue
        ch = line[i]
        if quote:
            out.append(ch)
            if ch == "\\" and i + 1 < len(line):
                out.append(line[i + 1])
                i += 2
                continue
            if ch == quote:
                quote = None
            i += 1
            continue
        if ch in {'"', "'"}:
            quote = ch
            out.append(ch)
            i += 1
            continue
        if ch == "/" and i + 1 < len(line) and line[i + 1] == "/":
            break
        if ch == "/" and i + 1 < len(line) and line[i + 1] == "*":
            in_block = True
            i += 2
            continue
        out.append(ch)
        i += 1
    return "".join(out), in_block


def _strip_ini_comment(line: str) -> str:
    stripped = line.lstrip()
    if stripped.startswith(";"):
        return ""
    out = []
    i = 0
    quote = None
    while i < len(line):
        ch = line[i]
        if quote:
            out.append(ch)
            if ch == "\\" and i + 1 < len(line):
                out.append(line[i + 1])
                i += 2
                continue
            if ch == quote:
                quote = None
            i += 1
            continue
        if ch in {'"', "'"}:
            quote = ch
            out.append(ch)
            i += 1
            continue
        if ch == ";":
            break
        out.append(ch)
        i += 1
    return "".join(out)


def extract_strings(code: str) -> list[tuple[str, int, int]]:
    """Return (value, start, end) for quoted strings on a line."""
    found = []
    i = 0
    while i < len(code):
        ch = code[i]
        # Scene docs often escape quotes as \". Treat those as string bounds too.
        if ch == "\\" and i + 1 < len(code) and code[i + 1] in {'"', "'"}:
            quote = code[i + 1]
            start = i
            i += 2
            buf = []
            while i < len(code):
                if code[i] == "\\" and i + 1 < len(code) and code[i + 1] == quote:
                    i += 2
                    break
                if code[i] == "\\" and i + 1 < len(code):
                    buf.append(code[i + 1])
                    i += 2
                    continue
                buf.append(code[i])
                i += 1
            found.append(("".join(buf), start, i))
            continue
        if ch not in {'"', "'"}:
            i += 1
            continue
        quote = ch
        i += 1
        start = i - 1
        buf = []
        while i < len(code):
            cur = code[i]
            if cur == "\\" and i + 1 < len(code):
                buf.append(code[i + 1])
                i += 2
                continue
            if cur == quote:
                i += 1
                break
            buf.append(cur)
            i += 1
        found.append(("".join(buf), start, i))
    return found


def normalize_ref(value: str) -> str:
    value = value.strip()
    if value.startswith("*"):
        value = value[1:]
    return value


def is_dynamic_path(value: str, code: str, start: int, end: int) -> str | None:
    if "res://" not in value and "uid://" not in value:
        if not value.startswith("res://"):
            return None
    if any(token in value for token in ("%s", "%d", "%f", "%v", "{", "}")):
        return "format placeholder"
    before = code[:start].rstrip()
    after = code[end:].lstrip()
    if before.endswith("+") or after.startswith("+"):
        return "string concatenation"
    if after.startswith("%") or ".format" in after[:20]:
        return "string formatting"
    if "path_join" in before[-20:] or after.startswith(".path_join"):
        return "path_join"
    if value in {"res://", "uid://"}:
        return "path prefix"
    if value.startswith("res://") and value.endswith("/"):
        return "directory prefix"
    return None


def looks_like_complete_res_path(value: str) -> bool:
    if not value.startswith("res://"):
        return False
    rest = value[6:]
    if not rest or rest.endswith("/"):
        return False
    return True


def resolve_relative(from_rel: str, value: str) -> str:
    base = os.path.dirname(from_rel).replace("\\", "/")
    joined = os.path.normpath(os.path.join(base, value)).replace("\\", "/")
    if joined.startswith("../"):
        return joined
    return joined


def check_res_path(
    index: ProjectIndex,
    findings: list[Finding],
    cant_check: list[CantCheck],
    rel_file: str,
    line: int,
    raw_path: str,
    *,
    allow_missing_imported: bool = False,
) -> None:
    raw_path = normalize_ref(raw_path)
    if not raw_path.startswith("res://"):
        return
    if "/path/to/" in raw_path or raw_path.startswith("res://path/to/"):
        cant_check.append(
            CantCheck(
                file=rel_file,
                line=line,
                snippet=raw_path,
                reason="placeholder path",
                scope=scope_for(rel_file),
            )
        )
        return
    rel = strip_res(raw_path)
    rel = rel.split("::", 1)[0]
    if not rel:
        return
    scope = scope_for(rel_file)
    if rel.startswith(".godot/imported/") or "/.godot/imported/" in rel:
        if allow_missing_imported:
            return
        findings.append(
            Finding(
                check="imported_reference",
                severity="error",
                scope=scope,
                file=rel_file,
                line=line,
                path=raw_path,
                message=f"references import cache path {raw_path}",
            )
        )
        return
    if rel.startswith(".godot/"):
        return
    if path_exists_exact(index, rel):
        canon = canonical_case(index, rel)
        if canon and canon != rel:
            findings.append(
                Finding(
                    check="case_mismatch",
                    severity="error",
                    scope=scope,
                    file=rel_file,
                    line=line,
                    path=raw_path,
                    message=f"{raw_path} does not match tracked case res://{canon}",
                    extra={"canonical": "res://" + canon},
                )
            )
        return
    canon = canonical_case(index, rel)
    if canon:
        findings.append(
            Finding(
                check="case_mismatch",
                severity="error",
                scope=scope,
                file=rel_file,
                line=line,
                path=raw_path,
                message=f"{raw_path} does not match tracked case res://{canon}",
                extra={"canonical": "res://" + canon},
            )
        )
        return
    findings.append(
        Finding(
            check="dangling_path",
            severity="error",
            scope=scope,
            file=rel_file,
            line=line,
            path=raw_path,
            message=f"missing path {raw_path}",
        )
    )


def check_uid(
    index: ProjectIndex,
    findings: list[Finding],
    cant_check: list[CantCheck],
    rel_file: str,
    line: int,
    uid: str,
    paired_path: str | None,
) -> None:
    scope = scope_for(rel_file)
    targets = index.uid_to_paths.get(uid, [])
    live = [path for path in targets if path_exists_exact(index, path) or path in index.files]
    if live:
        if paired_path and paired_path.startswith("res://"):
            paired_rel = strip_res(paired_path)
            if path_exists_exact(index, paired_rel) and paired_rel not in live:
                expected = index.path_to_uid.get(paired_rel)
                if expected and expected != uid:
                    findings.append(
                        Finding(
                            check="unresolvable_uid",
                            severity="error",
                            scope=scope,
                            file=rel_file,
                            line=line,
                            uid=uid,
                            path=paired_path,
                            message=(
                                f"{uid} does not match {paired_path} "
                                f"(file uid is {expected})"
                            ),
                        )
                    )
        return
    if paired_path and paired_path.startswith("res://"):
        paired_rel = strip_res(paired_path)
        if path_exists_exact(index, paired_rel) or canonical_case(index, paired_rel):
            file_uid = index.path_to_uid.get(paired_rel)
            if file_uid and file_uid != uid:
                findings.append(
                    Finding(
                        check="unresolvable_uid",
                        severity="error",
                        scope=scope,
                        file=rel_file,
                        line=line,
                        uid=uid,
                        path=paired_path,
                        message=(
                            f"{uid} cannot be resolved; {paired_path} has {file_uid}"
                        ),
                    )
                )
                return
            if paired_rel in index.unreadable_uid_paths or (
                paired_rel in index.files
                and paired_rel not in index.path_to_uid
                and _maybe_binary(index, paired_rel)
            ):
                cant_check.append(
                    CantCheck(
                        file=rel_file,
                        line=line,
                        snippet=uid,
                        reason="uid belongs to a binary resource whose id could not be read",
                        scope=scope,
                    )
                )
                return
            if file_uid is None and paired_rel in index.files:
                # Path exists; UID is simply not stored in a readable sidecar.
                cant_check.append(
                    CantCheck(
                        file=rel_file,
                        line=line,
                        snippet=uid,
                        reason="uid is not recorded in text metadata for the paired path",
                        scope=scope,
                    )
                )
                return
    findings.append(
        Finding(
            check="unresolvable_uid",
            severity="error",
            scope=scope,
            file=rel_file,
            line=line,
            uid=uid,
            path=paired_path,
            message=f"unresolvable uid {uid}",
        )
    )


def _maybe_binary(index: ProjectIndex, rel: str) -> bool:
    abs_path = index.files.get(rel)
    if not abs_path:
        return False
    return _looks_binary_resource(abs_path)


def scan_text_file(
    index: ProjectIndex,
    findings: list[Finding],
    cant_check: list[CantCheck],
    rel: str,
) -> None:
    text = read_text(index.files[rel])
    if text is None:
        return
    style = comment_style(rel)
    is_import = rel.endswith(".import")
    for line_no, _original, code in iter_uncommented_lines(text, style):
        if not code.strip():
            continue
        strings = extract_strings(code)
        seen_uids_on_line = set()
        paired_path = None
        for value, _start, _end in strings:
            normalized = normalize_ref(value)
            if normalized.startswith("res://"):
                paired_path = normalized
                break
        if paired_path is None:
            res_match = RES_RE.search(code)
            if res_match:
                paired_path = res_match.group(0).rstrip(".,;]")

        for value, start, end in strings:
            value = normalize_ref(value)
            dynamic = is_dynamic_path(value, code, start, end)
            if "res://" in value or value.startswith("res://"):
                if dynamic:
                    cant_check.append(
                        CantCheck(
                            file=rel,
                            line=line_no,
                            snippet=value,
                            reason=dynamic,
                            scope=scope_for(rel),
                        )
                    )
                    continue
                candidates = []
                if value.startswith("res://"):
                    candidates.append(value)
                else:
                    inner = value.strip().strip("\"'")
                    if inner.startswith("res://"):
                        candidates.append(inner)
                    else:
                        candidates.extend(
                            match.group(0).rstrip(".,;")
                            for match in RES_RE.finditer(value)
                        )
                allow_imported = is_import and (
                    "dest_files" in code
                    or code.strip().startswith("path")
                    or "path." in code
                )
                for candidate in candidates:
                    # .import remap path/dest_files point at the cache on purpose.
                    if is_import and ".godot/imported/" in candidate:
                        continue
                    if looks_like_complete_res_path(candidate) or candidate.startswith("res://"):
                        check_res_path(
                            index,
                            findings,
                            cant_check,
                            rel,
                            line_no,
                            candidate,
                            allow_missing_imported=allow_imported,
                        )
            for uid_match in UID_RE.finditer(value):
                uid = uid_match.group(0)
                if uid in seen_uids_on_line:
                    continue
                seen_uids_on_line.add(uid)
                # Declaring a uid is not a reference.
                if _is_uid_declaration(rel, code, uid):
                    continue
                check_uid(index, findings, cant_check, rel, line_no, uid, paired_path)

        # Unquoted uid:// in project.godot autoloads: Beehave="*uid://..."
        if not strings:
            for uid_match in UID_RE.finditer(code):
                uid = uid_match.group(0)
                if uid in seen_uids_on_line:
                    continue
                if _is_uid_declaration(rel, code, uid):
                    continue
                check_uid(index, findings, cant_check, rel, line_no, uid, paired_path)
            for res_match in RES_RE.finditer(code):
                raw = normalize_ref(res_match.group(0).rstrip(".,;]"))
                if is_import and ".godot/imported/" in raw:
                    continue
                check_res_path(index, findings, cant_check, rel, line_no, raw)

        if rel.endswith(".gd"):
            _scan_relative_loads(index, findings, cant_check, rel, line_no, code)


def _is_uid_declaration(rel: str, code: str, uid: str) -> bool:
    stripped = code.strip()
    if rel.endswith(".uid") and stripped == uid:
        return True
    if stripped.startswith("uid=") and uid in stripped:
        return True
    if re.search(r'\buid="' + re.escape(uid) + r'"', code) and (
        stripped.startswith("[gd_scene")
        or stripped.startswith("[gd_resource")
        or stripped.startswith("uid=")
    ):
        return True
    return False


def _scan_relative_loads(
    index: ProjectIndex,
    findings: list[Finding],
    cant_check: list[CantCheck],
    rel: str,
    line_no: int,
    code: str,
) -> None:
    for match in PRELOAD_LOAD_RE.finditer(code):
        value = match.group(2)
        if not value or value.startswith(("res://", "uid://", "user://")):
            continue
        if any(token in value for token in ("%s", "{", "}")):
            cant_check.append(
                CantCheck(
                    file=rel,
                    line=line_no,
                    snippet=value,
                    reason="relative path built from a string",
                    scope=scope_for(rel),
                )
            )
            continue
        resolved = resolve_relative(rel, value)
        check_res_path(
            index,
            findings,
            cant_check,
            rel,
            line_no,
            "res://" + resolved,
        )


def scan_plugin_cfg(
    index: ProjectIndex,
    findings: list[Finding],
    cant_check: list[CantCheck],
    rel: str,
) -> None:
    text = read_text(index.files[rel])
    if not text:
        return
    for line_no, _original, code in iter_uncommented_lines(text, "ini"):
        match = re.search(r'^script\s*=\s*"([^"]+)"', code.strip())
        if not match:
            continue
        value = match.group(1)
        if value.startswith("res://"):
            check_res_path(index, findings, cant_check, rel, line_no, value)
        else:
            resolved = resolve_relative(rel, value)
            check_res_path(
                index, findings, cant_check, rel, line_no, "res://" + resolved
            )


def check_orphan_sidecars(index: ProjectIndex, findings: list[Finding]) -> None:
    for rel in sorted(index.files):
        if rel.endswith(".import"):
            owner = rel[: -len(".import")]
            if owner not in index.files and not path_exists_exact(index, owner):
                findings.append(
                    Finding(
                        check="orphan_sidecar",
                        severity="error",
                        scope=scope_for(rel),
                        file=rel,
                        message=f"orphan .import sidecar; missing source {owner}",
                        path="res://" + owner,
                    )
                )
        elif rel.endswith(".uid"):
            owner = rel[: -len(".uid")]
            if owner not in index.files and not path_exists_exact(index, owner):
                findings.append(
                    Finding(
                        check="orphan_sidecar",
                        severity="error",
                        scope=scope_for(rel),
                        file=rel,
                        message=f"orphan .uid sidecar; missing source {owner}",
                        path="res://" + owner,
                    )
                )


def parse_script(index: ProjectIndex, rel: str) -> dict:
    text = read_text(index.files[rel]) or ""
    class_name = None
    extends = None
    exports = []
    for line_no, _original, code in iter_uncommented_lines(text, "gd"):
        stripped = code.strip()
        if not stripped:
            continue
        class_match = CLASS_NAME_RE.match(stripped)
        if class_match and class_name is None:
            class_name = class_match.group(1)
        extends_match = EXTENDS_RE.match(stripped)
        if extends_match and extends is None:
            extends = extends_match.group(1) or extends_match.group(2) or extends_match.group(3)
        if stripped.startswith("@export"):
            parsed = _parse_export(stripped)
            if parsed:
                parsed["line"] = line_no
                exports.append(parsed)
    return {
        "class_name": class_name,
        "extends": extends,
        "exports": exports,
        "rel": rel,
    }


def _parse_export(stripped: str) -> dict | None:
    annot = "export"
    annot_match = re.match(r"@([A-Za-z0-9_]+)", stripped)
    if annot_match:
        annot = annot_match.group(1)
    if annot in SKIP_EXPORT_ANNOTATIONS:
        return None
    match = EXPORT_RE.match(stripped)
    if not match:
        # Try a looser parse for setters on the same line.
        loose = re.match(
            r"^@export(?:_[A-Za-z0-9_]+)?(?:\([^)]*\))?\s+var\s+"
            r"([A-Za-z_][A-Za-z0-9_]*)\s*(?::\s*([^=:\n]+))?",
            stripped,
        )
        if not loose:
            return None
        name = loose.group(1)
        type_name = (loose.group(2) or "").strip()
        has_default = "=" in stripped.split(":", 1)[-1]
        return {
            "name": name,
            "type": type_name,
            "has_default": has_default,
        }
    name = match.group(1)
    type_name = (match.group(2) or "").strip()
    default = match.group(3)
    return {
        "name": name,
        "type": type_name,
        "has_default": bool(default),
    }


def index_scripts(index: ProjectIndex) -> None:
    class_owners: dict[str, list[str]] = defaultdict(list)
    for rel in index.files:
        if not rel.endswith(".gd"):
            continue
        info = parse_script(index, rel)
        index.scripts[rel] = info
        if info["class_name"]:
            class_owners[info["class_name"]].append(rel)
            index.class_to_script.setdefault(info["class_name"], rel)
    return class_owners


def check_duplicate_class_names(
    index: ProjectIndex, findings: list[Finding], class_owners: dict[str, list[str]]
) -> None:
    for name, owners in sorted(class_owners.items()):
        unique = sorted(set(owners))
        if len(unique) < 2:
            continue
        scopes = {scope_for(path) for path in unique}
        scope = "project" if "project" in scopes else "addons"
        findings.append(
            Finding(
                check="duplicate_class_name",
                severity="error",
                scope=scope,
                file=unique[0],
                message=f"duplicate class_name {name} in {', '.join(unique)}",
                extra={"name": name, "files": unique},
            )
        )


def resolve_script_path(index: ProjectIndex, from_rel: str, extends: str | None) -> str | None:
    if not extends:
        return None
    if extends.startswith("res://"):
        return strip_res(extends)
    if extends.endswith(".gd") or "/" in extends:
        if extends.startswith("res://"):
            return strip_res(extends)
        return resolve_relative(from_rel, extends)
    return index.class_to_script.get(extends)


def script_kind(index: ProjectIndex, rel: str, seen: set[str] | None = None) -> str | None:
    if seen is None:
        seen = set()
    if rel in seen:
        return None
    seen.add(rel)
    info = index.scripts.get(rel)
    if not info:
        return None
    extends = info.get("extends")
    if not extends:
        return "node"
    if extends in NODE_TYPES:
        return "node"
    if extends in RESOURCE_TYPES:
        return "resource"
    parent = resolve_script_path(index, rel, extends)
    if parent and parent in index.scripts:
        return script_kind(index, parent, seen)
    if parent and parent in index.files:
        return script_kind(index, parent, seen)
    return None


def type_is_node_or_resource(index: ProjectIndex, type_name: str) -> bool:
    if not type_name:
        return False
    cleaned = type_name.strip()
    array_match = re.match(r"Array\[(.+)\]$", cleaned)
    if array_match:
        cleaned = array_match.group(1).strip()
    cleaned = cleaned.split("=")[0].strip()
    if cleaned in NODE_TYPES or cleaned in RESOURCE_TYPES:
        return True
    script = index.class_to_script.get(cleaned)
    if script:
        kind = script_kind(index, script)
        return kind in {"node", "resource"}
    return False


def collect_exports(index: ProjectIndex, script_rel: str) -> list[dict]:
    collected = []
    seen_scripts = set()
    seen_names = set()
    current = script_rel
    while current and current not in seen_scripts:
        seen_scripts.add(current)
        info = index.scripts.get(current)
        if not info:
            break
        for export in info["exports"]:
            if export["name"] in seen_names:
                continue
            seen_names.add(export["name"])
            collected.append(export)
        current = resolve_script_path(index, current, info.get("extends"))
        if current and current not in index.scripts and current in index.files:
            index.scripts[current] = parse_script(index, current)
    return collected


def parse_scene_nodes(text: str) -> tuple[dict[str, str], list[dict]]:
    ext = {}
    nodes = []
    current = None
    for line_no, line in enumerate(text.splitlines(), 1):
        header = line.strip()
        ext_match = EXT_RESOURCE_RE.match(header)
        if ext_match:
            attrs = dict(ATTR_RE.findall(ext_match.group(1)))
            if "id" in attrs:
                ext[attrs["id"]] = attrs
            current = None
            continue
        node_match = NODE_HEADER_RE.match(header)
        if node_match:
            attrs = dict(ATTR_RE.findall(node_match.group(1)))
            # instance=ExtResource("id") is unquoted in some versions; handle both.
            instance = None
            inst_match = re.search(r'instance=ExtResource\("([^"]+)"\)', header)
            if inst_match:
                instance = inst_match.group(1)
            current = {
                "name": attrs.get("name", ""),
                "parent": attrs.get("parent", ""),
                "type": attrs.get("type", ""),
                "instance": instance,
                "line": line_no,
                "props": {},
            }
            nodes.append(current)
            continue
        if header.startswith("["):
            current = None
            continue
        if current is None:
            continue
        if "=" not in line:
            continue
        key, value = line.split("=", 1)
        current["props"][key.strip()] = value.strip()
    return ext, nodes


def script_from_prop(ext: dict[str, dict], value: str) -> str | None:
    match = re.match(r'ExtResource\("([^"]+)"\)', value)
    if not match:
        return None
    info = ext.get(match.group(1), {})
    path = info.get("path")
    if path:
        return strip_res(path)
    return None


def check_unwired_exports(index: ProjectIndex, findings: list[Finding]) -> None:
    for rel in sorted(index.files):
        if not rel.endswith(".tscn"):
            continue
        text = read_text(index.files[rel])
        if not text:
            continue
        ext, nodes = parse_scene_nodes(text)
        for node in nodes:
            if node.get("instance"):
                continue
            script_prop = node["props"].get("script")
            if not script_prop:
                continue
            script_rel = script_from_prop(ext, script_prop)
            if not script_rel:
                uid_match = UID_RE.search(script_prop)
                if uid_match:
                    paths = index.uid_to_paths.get(uid_match.group(0), [])
                    script_rel = paths[0] if paths else None
            if not script_rel or script_rel not in index.scripts:
                if script_rel and script_rel in index.files and script_rel.endswith(".gd"):
                    index.scripts[script_rel] = parse_script(index, script_rel)
                else:
                    continue
            for export in collect_exports(index, script_rel):
                if export.get("has_default"):
                    continue
                if not type_is_node_or_resource(index, export.get("type", "")):
                    continue
                if export["name"] in node["props"]:
                    continue
                node_label = node["name"] or "<root>"
                findings.append(
                    Finding(
                        check="unwired_export",
                        severity="warning",
                        scope=scope_for(rel),
                        file=rel,
                        line=node["line"],
                        message=(
                            f"node {node_label} leaves exported "
                            f"{export.get('type') or 'variable'} "
                            f"{export['name']} unwired"
                        ),
                        extra={
                            "node": node_label,
                            "property": export["name"],
                            "script": script_rel,
                        },
                    )
                )


def scan_project(root: str) -> dict:
    index = ProjectIndex(root)
    walk_project(index)
    load_git_case(index)
    index_uids(index)
    class_owners = index_scripts(index)

    findings: list[Finding] = []
    cant_check: list[CantCheck] = []

    scan_files = []
    for rel in index.files:
        if rel == "project.godot" or rel.endswith(TEXT_SCAN_SUFFIXES):
            scan_files.append(rel)
        elif rel.endswith(".gd.uid") or rel.endswith(".uid"):
            continue
    for rel in sorted(scan_files):
        if rel.endswith("plugin.cfg"):
            scan_plugin_cfg(index, findings, cant_check, rel)
        scan_text_file(index, findings, cant_check, rel)

    check_orphan_sidecars(index, findings)
    check_duplicate_class_names(index, findings, class_owners)
    check_unwired_exports(index, findings)

    # Deduplicate identical findings.
    unique = []
    seen = set()
    for finding in findings:
        key = finding.fingerprint()
        if key in seen:
            continue
        seen.add(key)
        unique.append(finding)
    unique.sort(key=lambda item: (item.scope, item.check, item.file, item.line or 0, item.message))
    cant_check.sort(key=lambda item: (item.scope, item.file, item.line, item.snippet))

    return build_report(index, unique, cant_check)


def _count_by_check(findings: list[Finding], scope: str | None = None) -> dict:
    counts = {check: 0 for check in CHECKS}
    for finding in findings:
        if scope and finding.scope != scope:
            continue
        counts[finding.check] = counts.get(finding.check, 0) + 1
    return counts


def build_report(index: ProjectIndex, findings: list[Finding], cant_check: list[CantCheck]) -> dict:
    errors = [item for item in findings if item.severity == "error"]
    warnings = [item for item in findings if item.severity == "warning"]
    return {
        "root": index.root,
        "summary": {
            "errors": len(errors),
            "warnings": len(warnings),
            "cant_check": len(cant_check),
            "by_check": _count_by_check(findings),
            "project": {
                "errors": sum(1 for item in errors if item.scope == "project"),
                "warnings": sum(1 for item in warnings if item.scope == "project"),
                "by_check": _count_by_check(findings, "project"),
            },
            "addons": {
                "errors": sum(1 for item in errors if item.scope == "addons"),
                "warnings": sum(1 for item in warnings if item.scope == "addons"),
                "by_check": _count_by_check(findings, "addons"),
            },
        },
        "findings": [item.to_dict() for item in findings],
        "cant_check": [item.to_dict() for item in cant_check],
    }


def load_baseline(path: str) -> set[str]:
    with open(path, "r", encoding="utf-8") as handle:
        data = json.load(handle)
    ids = set()
    for item in data.get("findings", []):
        ids.add(item.get("id") or "")
    return ids


def print_human(report: dict, new_ids: set[str] | None = None) -> None:
    summary = report["summary"]
    print(f"Verified {report['root']}")
    print(
        f"Errors: {summary['errors']}  Warnings: {summary['warnings']}  "
        f"Can't check: {summary['cant_check']}"
    )
    print("Counts by check:")
    for check in CHECKS:
        print(f"  {check}: {summary['by_check'].get(check, 0)}")
    print(
        "Project: "
        f"{summary['project']['errors']} errors, {summary['project']['warnings']} warnings"
    )
    print(
        "Addons:  "
        f"{summary['addons']['errors']} errors, {summary['addons']['warnings']} warnings"
    )

    def dump(scope: str, title: str) -> None:
        items = [item for item in report["findings"] if item["scope"] == scope]
        print()
        print(title)
        if not items:
            print("  (none)")
            return
        current = None
        for item in items:
            if item["check"] != current:
                current = item["check"]
                print(f"  [{current}]")
            loc = item["file"]
            if "line" in item:
                loc += f":{item['line']}"
            flag = ""
            if new_ids is not None and item["id"] in new_ids:
                flag = "  NEW"
            print(f"    {item['severity']}: {loc}: {item['message']}{flag}")

    dump("project", "Project findings")
    dump("addons", "Addon findings")

    print()
    print("Can't check")
    if not report["cant_check"]:
        print("  (none)")
    else:
        for item in report["cant_check"]:
            print(
                f"  {item['scope']}: {item['file']}:{item['line']}: "
                f"{item['snippet']} ({item['reason']})"
            )


def parse_args(argv: list[str]) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Verify a Godot project without launching the editor."
    )
    parser.add_argument(
        "--root",
        default=".",
        help="Project root (directory containing project.godot). Default: current directory.",
    )
    parser.add_argument("--json", action="store_true", help="Print the report as JSON.")
    parser.add_argument(
        "--save",
        metavar="FILE",
        help="Write the JSON report to FILE.",
    )
    parser.add_argument(
        "--baseline",
        metavar="FILE",
        help="Compare against a saved JSON report; only new errors fail.",
    )
    parser.add_argument(
        "--warnings-as-errors",
        action="store_true",
        help="Treat unwired-export warnings as errors for the exit code.",
    )
    return parser.parse_args(argv)


def main(argv: list[str] | None = None) -> int:
    args = parse_args(argv if argv is not None else sys.argv[1:])
    root = os.path.abspath(args.root)
    if not os.path.isfile(os.path.join(root, "project.godot")):
        print(f"error: no project.godot in {root}", file=sys.stderr)
        return 2
    report = scan_project(root)
    new_ids = None
    baseline_ids = set()
    if args.baseline:
        baseline_ids = load_baseline(args.baseline)
        new_ids = {
            item["id"]
            for item in report["findings"]
            if item["id"] not in baseline_ids
        }
        report["summary"]["new_errors"] = sum(
            1
            for item in report["findings"]
            if item["id"] in new_ids and item["severity"] == "error"
        )
        report["summary"]["new_warnings"] = sum(
            1
            for item in report["findings"]
            if item["id"] in new_ids and item["severity"] == "warning"
        )

    if args.save:
        os.makedirs(os.path.dirname(os.path.abspath(args.save)) or ".", exist_ok=True)
        with open(args.save, "w", encoding="utf-8") as handle:
            json.dump(report, handle, indent=2)
            handle.write("\n")

    if args.json:
        json.dump(report, sys.stdout, indent=2)
        sys.stdout.write("\n")
    else:
        print_human(report, new_ids)

    def failing(item: dict) -> bool:
        if item["severity"] == "error":
            return True
        return args.warnings_as_errors and item["severity"] == "warning"

    if args.baseline:
        failed = any(
            failing(item) and item["id"] not in baseline_ids for item in report["findings"]
        )
    else:
        failed = any(failing(item) for item in report["findings"])
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
