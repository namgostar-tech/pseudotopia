# Pseudotopia — Technical Architecture Specification

This document provides a comprehensive technical overview of the **Pseudotopia** architecture, describing the core subsystems, lifecycle contracts, data persistence pipelines, and component relationships within the Godot 4.6 (Forward+) engine.

---

## 1. High-Level System Architecture

Pseudotopia operates on an interconnected architecture uniting global autoload singletons, level-scoped `GameScene` environments, a modular `Player` finite state machine, diegetic viewport operating systems, behavior-tree NPC controllers, and an adaptive quest engine.

```mermaid
graph TD
    subgraph Singletons ["Autoload Singletons (Global Scope)"]
        Global["Global<br/>(Calendar, Day/Night, Transitions, user:// Save)"]
        TaskManager["TaskManager<br/>(Quest Templates, Active Instances, Time Effects)"]
        SettingsManager["SettingsManager<br/>(Video Modes, Resolutions, Apply/Revert Timers)"]
        DialogicSingleton["Dialogic 2<br/>(Timelines, Characters, Dialogue Events)"]
        SoundMgr["SoundManager / MusicManager<br/>(Resonate Audio Framework)"]
    end

    subgraph LevelLayer ["Level Lifecycle (GameScene)"]
        GameScene["GameScene Base<br/>(Apartment / DataCenter / Cafe)"]
        LevelRegistry["LevelRegistry<br/>(Scene Path Constants)"]
        TimeEngine["Dynamic Game Time Engine<br/>(Task-linked Time Scaling)"]
        AudioCurves["Audio Attenuation Matrix<br/>(Ambient vs Anxiety Curves)"]
    end

    subgraph PlayerLayer ["Player Subsystem"]
        PlayerController["Player Controller (CharacterBody3D)"]
        PlayerFSM["StateMachine & States<br/>(Idle, Walk, Sprint, Crouch, Jump, Climb, Operate)"]
        InterRay["InteractionRay<br/>(Raycast3D Target Query)"]
        InventorySubsystem["InventoryInterface & Hand<br/>(PrimaryInventory, Slots, Stowing)"]
    end

    subgraph DiegeticLayer ["Diegetic Subsystems"]
        PhoneSubsystem["PhoneOS (SubViewport)<br/>(LockScreen, Maps, Sloppr, Wallet, Flashlight)"]
        DesktopSubsystem["DesktopOS (Workstation)<br/>(Manager, Security CCTV, News, Terminal)"]
    end

    subgraph WorldEntities ["World Objects & AI"]
        Interactables["Interactable / Operable / Door / Drop<br/>(Physics & Raycast Targets)"]
        NPCs["NPCs (Worker, Barista)<br/>(Beehave Behavior Trees + Dialogic)"]
        SentinelAI["Sentinel AI<br/>(Aggression State Machine)"]
    end

    Global --> GameScene
    TaskManager --> GameScene
    SettingsManager -.-> GameScene
    GameScene --> PlayerController
    GameScene --> TimeEngine
    GameScene --> AudioCurves
    PlayerController --> PlayerFSM
    PlayerController --> InterRay
    PlayerController --> InventorySubsystem
    PlayerController --> PhoneSubsystem
    InterRay --> Interactables
    Interactables --> DesktopSubsystem
    DialogicSingleton <--> NPCs
    TaskManager <--> NPCs
    TaskManager <--> DesktopSubsystem
```

---

## 2. Core Autoload Singletons

| Singleton | Script Path | Architectural Responsibility |
| :--- | :--- | :--- |
| **`Global`** | `res://autoload/global.gd` | Manages day-of-week calendar (`DAYS` enum), `day` / `night` state phases, typed active level reference (`level: GameScene`), global persistence (`user://global_save.tres` with legacy path translation via `OLD_LEVEL_SCENE_PATHS`), level transitions with eye-closing fade animations, and inventory hand stowing before level unloads. |
| **`TaskManager`** | `res://autoload/task_manager.gd` | Master catalog of quest templates, runtime instantiation with parameter payloads, task completion events, travel prerequisites, and time dilation metadata. |
| **`SettingsManager`** | `res://autoload/settings_manager.gd` | Hardware video settings manager with resolution scaling, VSync modes, display server integration, and a 10-second countdown revert mechanism. |
| **`Dialogic`** | `res://addons/dialogic/...` | Branching narrative subsystem handling visual novel timelines, character text boxes, layout overrides, and timeline signal events. |
| **`Beehave`** | `res://addons/beehave/...` | Global debugger and execution metrics engine for Behavior Tree nodes. |

---

## 3. GameScene Level Lifecycle Contract

Every playable level inherits from `GameScene` (`res://core/game_scene.gd`). Scene path constants and transition labels live in `LevelRegistry` (`res://core/level_registry.gd`). Non-playable screens (such as `main_menu.tscn`, `date_time.tscn`, `disclaimer.tscn`, and `the_end.tscn`) do not extend `GameScene`; `Global.level` is set in `GameScene._enter_tree()` and cleared in `GameScene._exit_tree()` only when `Global.level == self`.

### Decoupled Helpers & Shared Utilities
- **DataCenter (`levels/data_center/`)**: `data_center.gd` delegates to `DataCenterDaySetup`, `DataCenterMesses`, and `DataCenterTasks` (`RefCounted`), and connects to `Elevator.player_arrived(station_floor: int)` / `Elevator.player_departed` to manage floor themes and the Music bus delay `dry` fade.
- **Player (`player/`)**: `player.gd` delegates hand tweening/dropping and vape/food routines to `PlayerHand` and `PlayerConsumables` (`RefCounted`), keeping all `@export`s and signals on the root `Player` node.
- **Presenters & Resources**: `DesktopOS` and `PhoneOS` format clocks through `GameTime` (`core/game_time.gd`). `Sloppr` formats active tasks through `TaskPresenter` (`core/task_presenter.gd`) and loads its 12×64 handle lists from `SlopprHandles` (`phone_os/apps/sloppr/sloppr_handles.tres`).

### Contract Requirements & Exports
1. **Player Reference (`@export var player: Player`)**: Direct node pointer to the local player CharacterBody3D.
2. **Persistence Paths**:
   - `save_path`: Destination file for level save upon transition.
   - `load_path_day`: Daytime baseline configuration.
   - `load_path_night`: Nighttime baseline configuration.
3. **Time Simulation Engine**:
   - `game_time`: Current simulation time `Vector2(minutes, hours)`.
   - `time_scale`: `Curve` controlling non-linear time progression based on objective completion progress.
4. **Anxiety & Audio Bus Modulation**:
   - Level scripts sample `player.anxiety` against `music_to_silence_curve` and `anxiety_to_silence_curve` to modulate the `Ambient` and `Anxiety` audio buses in real time.

```mermaid
sequenceDiagram
    autonumber
    participant Engine as Godot SceneTree
    participant GameScene as GameScene Level
    participant TaskMgr as TaskManager
    participant Global as Global Singleton
    participant Player as Player

    Engine->>GameScene: _ready()
    GameScene->>TaskMgr: clear_tasks()
    GameScene->>TaskMgr: connect(task_completed, task_created)
    alt Global.night is true
        GameScene->>GameScene: load_data(load_path_night)
    else Global.night is false
        GameScene->>GameScene: load_data(load_path_day)
    end
    GameScene->>Global: save_global()
    loop Every 1 Second
        GameScene->>GameScene: increment_time()
        GameScene->>TaskMgr: get_first_incomplete_task()
        GameScene->>GameScene: sample time_scale & update audio buses
    end
```

---

## 4. Player Controller & Finite State Machine

The player character (`player/player.gd`) uses a child `StateMachine` (`player/states/state_machine.gd`) to encapsulate movement modes and user interactions.

```mermaid
stateDiagram-v2
    [*] --> IdlePlayerState
    
    IdlePlayerState --> WalkingPlayerState: Move Input
    WalkingPlayerState --> IdlePlayerState: Velocity ~ 0
    
    WalkingPlayerState --> SprintingPlayerState: Sprint Input
    SprintingPlayerState --> WalkingPlayerState: Sprint Released / Stamina Depleted
    
    IdlePlayerState --> CrouchingPlayerState: Crouch Pressed
    WalkingPlayerState --> CrouchingPlayerState: Crouch Pressed
    CrouchingPlayerState --> IdlePlayerState: Crouch Released & Unobstructed
    
    IdlePlayerState --> JumpingPlayerState: Jump Pressed
    WalkingPlayerState --> JumpingPlayerState: Jump Pressed
    JumpingPlayerState --> WalkingPlayerState: Landed & Moving
    JumpingPlayerState --> IdlePlayerState: Landed & Stationary
    
    IdlePlayerState --> ClimbingPlayerState: Ladder Area Entered
    ClimbingPlayerState --> IdlePlayerState: Ladder Exited
    
    IdlePlayerState --> OperatingPlayerState: Interact with Operable (Desk/Seat)
    OperatingPlayerState --> IdlePlayerState: Exit Operable
    
    IdlePlayerState --> InMenuPlayerState: Open Pause / Inventory
    InMenuPlayerState --> IdlePlayerState: Close Menu
    
    IdlePlayerState --> JumpscarePlayerState: Threat Encountered
    JumpscarePlayerState --> [*]: Death Menu
```

---

## 5. Interaction & World Object Hierarchy

All interactable entities extend from `Interactable` (`res://core/interactable.gd`), providing unified physics and crosshair raycasting support.

```mermaid
classDiagram
    class RigidBody3D {
        <<Engine Built-in>>
    }

    class Interactable {
        +CollisionShape3D COLLISION_SHAPE_3D
        +bool can_interact
        +Player PLAYER
        +GameScene current_scene
        +interact()
        +signal interacted()
    }

    class Operable {
        +Node3D LOOK_FROM
        +float custom_fov
        +float enter_duration
        +float exit_duration
        +bool can_enter_menus
        +bool can_use_items
        +bool operating
        +interact()
        +signal entering()
        +signal entered()
        +signal exiting()
        +signal exited()
    }

    class Door {
        +bool opens_away
        +bool locked
        +bool opens_opposite
        +Light3D light_spilling_in
        +FlourescentLight from_light
        +MeshInstance3D mesh_instance
        +bool open
        +toggle_door()
        +interact()
    }

    class Drop {
        +Item item
        +int quantity
        +MeshInstance3D mesh
        +Label3D quantity_label
        +Decal shadow
        +int current_floor
        +pick_up()
        +interact()
    }

    RigidBody3D <|-- Interactable
    Interactable <|-- Operable
    Interactable <|-- Door
    Interactable <|-- Drop
```

---

## 6. NPC & Dialogue Architecture

1. **Beehave Behavior Trees**:
   - NPC entities (e.g. `Worker`, `Barista`) execute Beehave behavior trees evaluating player proximity, work assignments, and idle routines.
   - Dialogue leaves trigger `Dialogic.start(timeline_id)` and suspend tree execution until `Dialogic.timeline_ended` fires.
2. **Sentinel Threat Model**:
   - Dedicated threat entity (`entities/sentinel/`) using sensory raycasting, dynamic pursuit pathfinding (`NavigationAgent3D`), and state-driven jumpscare events.
