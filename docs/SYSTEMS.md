# Pseudotopia Subsystems Reference

This document provides detailed technical breakdowns of the specialized subsystems operating within Pseudotopia.

---

## 1. TaskManager & Objective Engine

The `TaskManager` singleton (`autoload/task_manager.gd`) acts as the central coordinator for quest tracking, objective notifications, travel gates, and narrative pacing.

### 1.1 Task Template Schema
Static templates are defined in `TaskManager.task_templates`:
```gdscript
"clean_up_mess_server_room": {
    "name": "Clean Up the Mess on Floor #",
    "description": "Someone made a mess. Go find it and clean it up. You'll need supplies from the janitorial closet.",
    "scene": "data_center",
    "dependencies": [],
    "required_for_travel": false,
    "estimated_time": 180.0,
    "game_time_effect": 30.0
}
```

### 1.2 Runtime Instantiation & Dynamic Payloads
When a quest triggers, `TaskManager.create_task_instance(template_id, custom_data)` spawns an instance with a unique integer `instance_id` and copies all template metadata:
- Dynamic variables (such as target employee IDs or target floor numbers) are injected into `custom_data`.
- If no prior incomplete tasks exist, a notification popup is triggered on the player HUD via `player.NOTIFICATION.task_notify()`.

### 1.3 UI Presentation (`TaskPresenter`)
[`core/task_presenter.gd`](../core/task_presenter.gd) handles string interpolation for tasks that require runtime context (e.g. appending target floor numbers or employee IDs to `name` without mutating base template schemas).

---

## 2. PhoneOS Subsystem

`PhoneOS` is a fully functional in-game smartphone operating system rendered into a `SubViewport` on the 3D player phone model.

```mermaid
graph TD
    PhoneModel["3D Phone Model (props/phone/phone.tscn)"] --> Viewport["Phone SubViewport (192 x 336)"]
    Viewport --> OS["OperatingSystem (phone_os/operating_system.gd)"]
    OS --> Lock["LockScreen (phone_os/apps/lock_screen/)"]
    OS --> Home["HomeScreen (phone_os/apps/home_screen/)"]
    OS --> AppsContainer["App Container"]
    AppsContainer --> MapsApp["Maps App (Destination Travel)"]
    AppsContainer --> SlopprApp["Sloppr App (Relaxation & Social Feed)"]
    AppsContainer --> WalletApp["Wallet App (Balance & Stocks)"]
    AppsContainer --> FlashlightApp["Flashlight App (Toggleable Light Source)"]
    OS --> DynamicIsland["Dynamic Island (Status & Quick Toggles)"]
```

### Key Technical Properties:
- **Viewport Resolution**: 192 × 336 px native rendering.
- **Input Routing**: Mouse and touch interactions on the phone screen are translated from player raycasts directly into 2D UI coordinates.
- **App Lifecycle (`phone_os/app.gd`)**: Apps implement `open()` and `close()` lifecycle methods and are instantiated on demand within `AppContainer`.

---

## 3. DesktopOS Workstation Subsystem

`DesktopOS` simulates an enterprise office computer used during the DataCenter workday.

### Applications:
1. **Manager (`manager.gd`)**:
   - Manages employee check-ins, termination logs, and station assignments.
   - Updates `get_tree().get_nodes_in_group("worker")` state in real time.
2. **Security CCTV (`security.gd`)**:
   - Multi-camera surveillance monitor capturing remote camera SubViewports situated on each data center floor and office wing.
   - Supports 3-column overview grid and single-camera maximized view.
3. **News / Daily Briefing**:
   - Displays mandatory corporate broadcasts and updates dialogue flags.
4. **Terminal (`cmd.gd`)**:
   - CLI diagnostics and administrative overrides.

---

## 4. Inventory & Physical Drops System

### 4.1 Item Data (`Item.gd`)
Items are defined as Godot Resource files (`.tres`) containing:
- `name`: Display name.
- `texture`: 2D inventory icon.
- `scene`: PackedScene of the physical 3D drop node.
- `consumable`: Boolean flag for consumable food/drink.
- `caloric_value`: Float calorie payload for eating mechanics.

### 4.2 Hand & Stowing Lifecycle
- When holding an item, the physical drop instance is reparented to `player.HAND`.
- Prior to scene unload, `Global.close_out_inventory()` automatically transfers any object attached to `player.HAND` back into `player.INVENTORY_INTERFACE.PRIMARY_INVENTORY` to prevent memory leaks or dangling world references.

---

## 5. Persistence Architecture (`user://`)

Pseudotopia uses binary `FileAccess.store_var()` serialization for fast, tamper-resistant local saves.

| File Path | Payload | Lifecycle |
| :--- | :--- | :--- |
| `user://global_save.tres` | Current scene path, Day of week (`DAYS`), Night boolean | Saved on level transitions and day phase switches. |
| `user://apartment_save.tres` | Apartment items, player transform, dropped items | Saved on leaving the apartment level. |
| `user://data_center_save.tres` | Data center switches, employees terminated, dropped items | Saved on leaving the data center level. |
| `user://cafe_save.tres` | Cafe state, order status, dropped items | Saved on leaving the cafe level. |
| `user://video_settings.tres` | Window resolution, VSync mode, FPS limits, GUI scale | Saved from Settings menu. |
