# Contributing to Pseudotopia

Thank you for your interest in contributing to **Pseudotopia**! We welcome bug fixes, documentation improvements, performance optimizations, and feature enhancements from the open-source community.

---

## 1. Code of Conduct

All contributors and maintainers are expected to abide by our [Code of Conduct](CODE_OF_CONDUCT.md). Please read it before participating.

---

## 2. Getting Started

1. **Fork and Clone**:
   ```bash
   git clone https://github.com/<your-username>/pseudotopia.git
   cd pseudotopia
   ```

2. **Branching Strategy**:
   - Create a feature branch off of `main`:
     ```bash
     git checkout -b feature/my-new-feature
     # or
     git checkout -b fix/issue-description
     ```

3. **Install Dependencies**:
   - Install **Godot Engine 4.6+** (Forward+ renderer).
   - Ensure the engine executable is accessible from your system PATH.

---

## 3. Development Guidelines

### GDScript Style Guide
- Follow the official [Godot GDScript Style Guide](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_styleguide.html).
- **Indentation**: Use **tabs** for indentation (Godot standard).
- **Type Annotations**: Use static typing where applicable:
  ```gdscript
  var target_floor: int = 1
  func calculate_eta(distance: float) -> float:
      return distance / 5.0
  ```
- **Docstrings**: Provide documentation comments with `##` for public classes, signals, exported variables, and methods.
- **Node References**: Prefer `@onready var node_name: Type = $NodeName` or `@export var node_name: Type` over untyped `get_node()`.

### Scene & Resource Organization
- Place reusable gameplay components in `core/` or component-specific folders.
- Level scenes must extend `GameScene` (`res://core/game_scene.gd`).
- Do not commit temporary editor files (`*.tmp`), Blender backups (`*.blend1`), or OS artifacts (`.DS_Store`).

### No Debug Prints in Production Code
- Avoid committing raw `print()` calls in gameplay loops. Use `push_warning()`, `printerr()`, or route debug output through the developer console (`player/hud/cmd.gd`) or `DebugOverlay` (`player/hud/debug.gd`).

---

## 4. Testing & Verification

Before submitting a Pull Request, verify that:
1. The project loads cleanly in headless mode with 0 errors:
   ```bash
   godot --headless --quit
   ```
2. Automated unit tests pass:
   ```bash
   godot --headless --script tests/test_runner.gd
   ```

---

## 5. Commit & Pull Request Standards

### Commit Message Conventions
Use the Conventional Commits format:
```
<type>(<scope>): <short summary>

[optional body]
```
Examples:
- `feat(phone_os): add battery drain simulation to flashlight app`
- `fix(task_manager): resolve template ID collision during floor cleanup tasks`
- `docs(architecture): update sequence diagrams for day/night transition`
- `refactor(player): enhance state machine typing and transition validation`

### Pull Request Process
1. Push your branch to your fork on GitHub.
2. Open a Pull Request targeting `main`.
3. Complete the [Pull Request Template](.github/pull_request_template.md).
4. Ensure all GitHub Actions CI checks pass.
5. Address any review feedback promptly.
