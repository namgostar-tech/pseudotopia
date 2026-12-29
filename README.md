<p align="center">
  <img src="icon.svg" alt="Pseudotopia Logo" width="128" height="128">
</p>

<h1 align="center">Pseudotopia</h1>

<p align="center">
  <strong>An immersive, narrative-driven first-person psychological thriller and corporate simulation built in Godot 4.6 (Forward+).</strong>
</p>

<p align="center">
  <a href="https://godotengine.org/"><img src="https://img.shields.io/badge/Engine-Godot%204.6+-478CBF?logo=godotengine&logoColor=white" alt="Godot 4.6+"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="License: MIT"></a>
  <a href="https://github.com/namgostar-tech/pseudotopia/actions"><img src="https://img.shields.io/badge/CI-Passing-brightgreen?logo=githubactions&logoColor=white" alt="CI Status"></a>
  <a href="https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/"><img src="https://img.shields.io/badge/Language-GDScript-355570" alt="Language: GDScript"></a>
  <a href="https://github.com/namgostar-tech/pseudotopia/releases"><img src="https://img.shields.io/badge/Version-1.0.0-orange" alt="Version 1.0.0"></a>
</p>

---

## Overview

**Pseudotopia** is an open-source, narrative-rich first-person experience exploring themes of hyper-corporate compliance, anxiety, and surveillance. Players navigate a meticulously crafted weekly routine—commuting from their apartment, grabbing morning coffee at Cafe Sairas, reporting for duty at the Utopi Data Center, monitoring co-workers on surveillance systems, and unraveling reality as the day fades into night.

---

## System Architecture

Pseudotopia is built with a modular, decoupling-first architecture separating global persistence, level contracts, player state machines, diegetic operating systems, and behavior-tree NPC AI.

```mermaid
graph TD
    subgraph GlobalSingletons ["Global Singletons"]
        Global["Global (Calendar, Day/Night, Save)"]
        TaskManager["TaskManager (Quests & Time Warp)"]
        SettingsManager["SettingsManager (Display & Video)"]
        Dialogic["Dialogic 2 (Branching Narrative)"]
    end

    subgraph LevelContract ["Level Contract (GameScene)"]
        Apartment["Apartment Level"]
        Cafe["Cafe Level"]
        DataCenter["Data Center Level"]
    end

    subgraph PlayerSystem ["Player Controller"]
        PlayerFSM["StateMachine (Idle, Walk, Sprint, Crouch, Operate)"]
        Inventory["InventoryInterface (Drops, Hand Stowing)"]
        PhoneOS["PhoneOS Viewport (Maps, Sloppr, Wallet)"]
    end

    subgraph WorldSystems ["World Entities & Workstations"]
        DesktopOS["DesktopOS (CCTV Security, Manager)"]
        NPCs["Worker & Barista (Beehave Behavior Trees)"]
        Sentinel["Sentinel Entity (Threat FSM)"]
    end

    GlobalSingletons --> LevelContract
    LevelContract --> PlayerSystem
    PlayerSystem --> WorldSystems
```

*For comprehensive architecture specifications, sequence workflows, and class diagrams, see the [Technical Documentation](docs/ARCHITECTURE.md).*

---

## Key Features

- 📱 **Diegetic Smartphone OS (`PhoneOS`)**: Rendered directly onto the 3D phone model via a 192×336 SubViewport. Includes functioning Maps (world travel), Sloppr (social distraction feed), Wallet (finances & stocks), Flashlight, and Dynamic Island widgets.
- 🖥️ **Interactive Workstation PC (`DesktopOS`)**: Sit down at your office cubicle to operate the DataCenter desktop. Monitor live security CCTV camera feeds, check in or terminate workers via the Manager app, and review mandatory corporate broadcasts.
- 📋 **Dynamic Task & Objective Engine (`TaskManager`)**: Objective-driven pacing system where active tasks dynamically dilate and advance in-game simulation time and unlock travel destinations.
- 🧠 **NPC Behavior Trees (`Beehave`) & Branching Narrative (`Dialogic 2`)**: Autonomous AI routines for data center employees and cafe staff with contextual conversation trees and signal events.
- 👁️ **Anxiety & Psychological Perception Matrix**: Dynamic post-processing shaders (Vignette, Sharpen, Chromatic Aberration) and audio bus volume curves that adapt in real time to the player's psychological stress levels.
- 📦 **Physics-Driven Inventory & Drops System**: Pick up, carry, throw, inspect, and consume physical 3D objects with automatic inventory stowage on level transitions.

---

## Project Structure

```
pseudotopia/
├── .github/                 # CI/CD workflows and GitHub issue/PR templates
│   ├── workflows/           # Automated testing & linting actions
│   └── ISSUE_TEMPLATE/      # Bug reports and feature request forms
├── addons/                  # Third-party plugins (Dialogic, Beehave, Resonate, etc.)
├── art_source/              # Source art & Blender files (excluded via .gdignore)
├── autoload/                # Singletons (global.gd, task_manager.gd, settings_manager.gd)
├── core/                    # Base classes & utilities (GameScene, LevelRegistry, Interactable, Door, Drop, GameTime, TaskPresenter)
├── desktop_os/              # Corporate workstation OS (Manager, Security CCTV, Stocks, Clock, Daily Briefing, Sloppr)
├── docs/                    # Deep-dive architecture and subsystem specifications
│   ├── ARCHITECTURE.md      # High-level architecture and class hierarchy
│   ├── SYSTEMS.md           # Subsystems breakdown (PhoneOS, DesktopOS, TaskManager)
│   └── DATA_FLOW.md         # Sequence diagrams for scene transitions & task flow
├── entities/                # NPC entities, AI behavior trees, and Sentinel threat models
│   ├── behaviors/           # Shared Beehave behavior leaves
│   ├── human/               # Worker, Barista, and Logan Hoffman character rigs & dialogue
│   └── sentinel/            # Threat detection & jumpscare state machine
├── inventory/               # Item Resources, Slot model, and Inventory UI
├── levels/                  # Playable levels extending GameScene plus TheEnd credits
│   ├── apartment/           # Morning/night apartment, elevator, and props
│   ├── cafe/                # Cafe Sairas meeting location
│   ├── data_center/         # Workplace, day/mess/task helpers, server room & utility closet
│   └── the_end/             # End credits scene (Control)
├── menus/                   # Main menu, date/time transition screen, death & settings menus
├── phone_os/                # Diegetic smartphone OS (LockScreen, Maps, Sloppr + SlopprHandles, Wallet, Flashlight)
├── player/                  # First-person controller, hand/consumables helpers, state machine, and HUD
├── props/                   # Shared interactive world props (vending machine, messes, drinks, catwalk)
├── shared/                  # Shared fonts, audio, shaders, themes, and videos
├── tests/                   # Headless automated test runner and pre-move save fixtures
├── tools/                   # Static project verifier (verify_project.py), self-tests, and model viewer
├── project.godot            # Godot Engine project configuration manifest
└── default_bus_layout.tres  # Audio bus routing (Master, Sound, Music, Ambient, Anxiety)
```

---

## Getting Started

### Prerequisites

- **Godot Engine 4.6+ (Forward+ renderer)**: Download from [godotengine.org](https://godotengine.org/download) or install via package manager:
  ```bash
  # macOS (Homebrew)
  brew install --cask godot
  
  # Linux (Flathub)
  flatpak install flathub org.godotengine.Godot
  ```

### Installation

1. **Clone the Repository**:
   ```bash
   git clone https://github.com/namgostar-tech/pseudotopia.git
   cd pseudotopia
   ```

2. **Open in Godot Editor**:
   - Open Godot Engine.
   - Click **Import** and select the `project.godot` file in this repository.
   - Click **Import & Edit**.

3. **Run the Game**:
   - Press **F5** (or click the **Play** button in the upper right) to launch from the main scene.

---

## Controls & Keybindings

| Action | Primary Keybinding | Controller (Xbox / PS) |
| :--- | :--- | :--- |
| **Move** | <kbd>W</kbd> <kbd>A</kbd> <kbd>S</kbd> <kbd>D</kbd> | Left Stick |
| **Look** | Mouse | Right Stick |
| **Sprint** | <kbd>Shift</kbd> | <kbd>L3</kbd> (Left Stick Click) |
| **Jump** | <kbd>Space</kbd> | <kbd>A</kbd> / <kbd>Cross</kbd> |
| **Crouch** | <kbd>Ctrl</kbd> / <kbd>C</kbd> | <kbd>B</kbd> / <kbd>Circle</kbd> |
| **Interact / Pick Up** | <kbd>Left Mouse Click</kbd> / <kbd>E</kbd> | <kbd>X</kbd> / <kbd>Square</kbd> |
| **Equip Phone / Inventory** | <kbd>Tab</kbd> | <kbd>Y</kbd> / <kbd>Triangle</kbd> |
| **Exit / Pause Menu** | <kbd>Escape</kbd> | <kbd>Start</kbd> / <kbd>Options</kbd> |
| **Developer Console** | <kbd>`</kbd> (Tilde / Backtick) | — |

---

## Developer Console (`/cmd`)

Press <kbd>`</kbd> (Tilde) in-game to toggle the built-in developer console for rapid debugging:

```bash
/give <item_name> [quantity]   # Give specific inventory item (e.g. /give coffee 1)
/add_anxiety <float>          # Adjust player anxiety value (e.g. /add_anxiety 0.5)
/mouse                        # Release mouse lock
/freecam                      # Toggle free-flying debug camera
/task_list                    # Print all active tasks and completion states to output
```

---

## Testing & Quality Assurance

Pseudotopia includes an automated headless test harness verifying core singletons, game time calculations, task presenter formatting, and save persistence.

```bash
# Run headless automated test suite
godot --headless --script tests/test_runner.gd
```

---

## Contributing

We welcome open-source contributions! Please review [CONTRIBUTING.md](CONTRIBUTING.md) for coding style standards, scene structuring conventions, and pull request guidelines.

---

## License

Pseudotopia is distributed under the **MIT License**. See [LICENSE](LICENSE) for full details.
