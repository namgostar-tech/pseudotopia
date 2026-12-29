# Pseudotopia Data Flow & Sequence Workflows

This document outlines key execution sequences and data flow pathways across Pseudotopia's core gameplay systems.

---

## 1. Scene Transition & Persistence Sequence

When transitioning between locations (e.g. Apartment -> Cafe -> Data Center), the sequence guarantees that physical inventory items in the player's hands are safely stowed, level states are serialized to disk, and screen fades execute smoothly.

```mermaid
sequenceDiagram
    autonumber
    actor PlayerUser as Player
    participant Phone as PhoneOS (Maps App)
    participant GlobalSingleton as Global Singleton
    participant ActiveLevel as Active GameScene
    participant Disk as Local Storage (user://)
    participant SceneTree as Godot SceneTree
    participant NewLevel as New GameScene

    PlayerUser->>Phone: Select Destination in Maps App
    Phone->>GlobalSingleton: change_to_scene(dest_scene_path, show_date_time)
    GlobalSingleton->>ActiveLevel: player.close_eyes()
    Note over ActiveLevel: Screen fades to black (1.0s)
    GlobalSingleton->>GlobalSingleton: close_out_inventory()
    Note over GlobalSingleton: Moves held drops from player.HAND<br/>to player.INVENTORY_INTERFACE
    GlobalSingleton->>ActiveLevel: save_data()
    ActiveLevel->>Disk: FileAccess.store_var(save_dictionary)
    GlobalSingleton->>Disk: save_global()
    alt show_date_time is true
        GlobalSingleton->>SceneTree: change_scene_to_file("res://menus/date_time.tscn")
        SceneTree->>NewLevel: Transition after clock display
    else direct transition
        GlobalSingleton->>SceneTree: change_scene_to_file(dest_scene_path)
    end
    SceneTree->>NewLevel: _ready()
    NewLevel->>Disk: load_data(load_path)
    NewLevel->>GlobalSingleton: save_global()
```

---

## 2. Task Lifecycle & Time Warp Pipeline

The simulation time advances dynamically as tasks are created, progressed, and completed.

```mermaid
sequenceDiagram
    autonumber
    participant EventSource as Trigger / Dialogue / Interaction
    participant TaskMgr as TaskManager
    participant Presenter as TaskPresenter
    participant PlayerHUD as Player HUD (Notification)
    participant GameSceneRef as GameScene Level
    participant Clock as GameTime Engine

    EventSource->>TaskMgr: create_task_instance(template_id, custom_data)
    TaskMgr->>TaskMgr: assign instance_id, copy template
    TaskMgr->>PlayerHUD: task_notify()
    TaskMgr-->>GameSceneRef: emit task_created(instance_id)
    
    Note over PlayerHUD: Displays slide-down toast with title & body
    Presenter->>PlayerHUD: apply_to_labels(task_dict)
    
    loop Every 1 Second
        GameSceneRef->>Clock: increment_time()
        Clock->>TaskMgr: get_first_incomplete_task()
        Clock->>Clock: calculate remaining minutes & progress ratio
        Clock->>Clock: advance game_time.x (minutes)
    end

    EventSource->>TaskMgr: complete_task(template_id, correct)
    TaskMgr->>TaskMgr: mark_task_instance_completed(instance_id)
    TaskMgr-->>GameSceneRef: emit task_completed(instance_id, correct)
    GameSceneRef->>Clock: set_pending_game_time()
```

---

## 3. Player Interaction & Seated Operation Pipeline

Crosshair raycasting continuously detects interactable physics objects and routes operations cleanly through the player's finite state machine.

```mermaid
sequenceDiagram
    autonumber
    actor PlayerUser as Player
    participant Raycast as InteractionRay (Raycast3D)
    participant Reticle as Reticle UI
    participant OperableObj as Operable Object (Desk/Seat)
    participant FSM as StateMachine
    participant OperState as OperatingPlayerState
    participant CamController as CameraController3D

    loop Every Physics Frame
        Raycast->>Raycast: _physics_process()
        alt Collider is Interactable and can_interact
            Raycast->>Reticle: set_interactable(true)
        else Collider is null or non-interactable
            Raycast->>Reticle: set_interactable(false)
        end
    end

    PlayerUser->>Raycast: Press "interact" (Left Click / E)
    Raycast->>OperableObj: interact()
    OperableObj->>FSM: on_child_transition("OperatingPlayerState", payload)
    FSM->>OperState: enter(payload)
    OperState->>CamController: Tween camera transform to Operable.LOOK_FROM
    OperState->>OperableObj: emit entered()
    Note over PlayerUser,OperState: Player movement locked; mouse operates computer screen

    PlayerUser->>OperState: Press "exit" (Escape / Right Click)
    OperState->>CamController: Tween camera back to default height
    OperState->>OperableObj: emit exited()
    OperState->>FSM: transition("IdlePlayerState")
```
