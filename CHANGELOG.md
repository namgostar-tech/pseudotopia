# Changelog

All notable changes to **Pseudotopia** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [1.0.0] - 2026-08-14

### Initial Production Open Source Release

#### Structural & Hygiene Overhaul
- **Pruned Dead Artifacts**: Removed 30+ tracked `.tmp` editor autosave files and 15+ redundant `.blend1` Blender backup files, reclaiming over 40MB of repository size.
- **Removed Deprecated Modules**: Cleaned up legacy `PhoneOSDeprecated/` tree and obsolete root test relics (`Ball.gd`, `CSGBall.gd`, `test.tscn`, duplicate `demo/`).
- **Resource Path Normalization**: Updated `phone_os/apps/lock_screen/lock_screen.tscn` to reference active local assets (`phone_os/apps/lock_screen/desertnight.png`).
- **Path Sanitization**: Removed hardcoded Windows OneDrive and machine-specific local paths from `project.godot` and Material Maker terrain files.
- **Git & Environment Configuration**: Standardized `.gitignore` with comprehensive rules for Godot 4.x, Blender backups, temporary files, IDE configs, and OS artifacts. Added `.env.example`.

#### Code Refactoring & Quality
- **Docstrings & Type Annotations**: Added comprehensive documentation comments (`##`) and GDScript static type annotations across core singletons and base classes (`autoload/global.gd`, `autoload/task_manager.gd`, `GameScene.gd`, `Interactable.gd`, `Operable.gd`, `Door.gd`, `SettingsManager.gd`, `StateMachine.gd`, `State.gd`).
- **Clean Logging**: Eliminated raw debug `print()` statements from gameplay and UI loops in favor of intentional developer console commands.
- **Null Safety**: Hardened tree queries, node lookups, and inventory stowing operations against null references during scene transitions and headless execution.

#### Technical Documentation & Architecture
- **Showcase README**: Created a high-impact, professional root `README.md` featuring architecture badges, key gameplay systems, controls guide, and getting-started instructions.
- **Deep-Dive Architecture**: Created comprehensive technical specifications in `docs/`:
  - `docs/ARCHITECTURE.md`: High-level system design, autoload contracts, level lifecycle, and class hierarchy diagrams.
  - `docs/SYSTEMS.md`: Detailed breakdown of `PhoneOS`, `DesktopOS`, `TaskManager`, inventory, and persistence.
  - `docs/DATA_FLOW.md`: Mermaid sequence diagrams for scene transitions, task life-cycles, and raycast interactions.

#### Open Source Governance & CI/CD
- **Community Standards**: Added `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md` (Contributor Covenant 2.1), and `SECURITY.md`.
- **GitHub Templates**: Created bug report and feature request templates in `.github/ISSUE_TEMPLATE/` and a comprehensive `.github/pull_request_template.md`.
- **Automated Workflows**: Implemented `.github/workflows/ci.yml` (Godot headless validation and test execution) and `.github/workflows/linter.yml` (GDScript syntax checking).
- **Automated Test Runner**: Built `tests/test_runner.gd` covering `GameTime`, `TaskManager`, `TaskPresenter`, `Global`, and `SettingsManager` with 100% test pass rate.
