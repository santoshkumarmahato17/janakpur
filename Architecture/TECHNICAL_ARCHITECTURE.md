# Technical Architecture — JANAKPUR OPEN WORLD

This document defines the modular software architecture for **JANAKPUR OPEN WORLD**. Every system is designed to be **independent, expandable, and lightweight** so it runs on the development laptop (HP 255 G8, 8 GB RAM, integrated Radeon GPU) and exports cleanly to **Windows PC** and **Android**.

---

## 1. Game Engine Evaluation (Decision Kept Open)

Per Phase 1 rules, **no game engine is locked in yet**. Below is an objective hardware and workflow evaluation of the leading free engines. In **Phase 3**, we will run a small benchmark on the HP 255 G8 before making the final choice.

| Criterion | Godot 4 (Forward+ / Mobile) | Unity (Personal / Free) | Unreal Engine 5 |
| :--- | :--- | :--- | :--- |
| **8 GB RAM Comfort** | **Excellent.** ~100–200 MB editor footprint; fast startup | **Moderate.** ~1.5–2.5 GB editor footprint; slower compile/import | **Poor.** Often requires 16–32 GB RAM; heavy editor freezes on 8 GB |
| **Integrated GPU Fit** | **Excellent.** Mobile & Compatibility renderers run well on Radeon iGPU | **Good.** URP (Universal Render Pipeline) scales down well | **Poor.** Default Lumen/Nanite are too heavy; stripping them down is complex |
| **Storage Footprint** | **~150 MB** (very light on 181 GB free space) | **~10–20 GB** with Android SDK/NDK | **~50–100+ GB** (consumes half of free disk space) |
| **PC & Android Export** | Built-in, free, no royalties or splash screen | Built-in, mature Android pipeline, free tier terms apply | Heavy Android APK sizes; high min-spec |
| **Beginner Friendliness** | **High.** GDScript is Python-like and easy to learn | **Medium-High.** Huge C# tutorial ecosystem | **Medium-Low.** Steep C++/Blueprint complexity for 8 GB systems |
| **Preliminary Status** | **Top Candidate** for benchmarking | **Strong Alternative** for benchmarking | **Not Recommended** unless benchmarked stripped-down |

---

## 2. High-Level Modular System Diagram

```text
+-------------------------------------------------------------------+
|                        GAME ENTRY & BOOT                          |
|   Platform Detector (PC vs Android) | Settings | Save Loader      |
+-------------------------------------------------------------------+
        |                       |                       |
        v                       v                       v
+---------------+       +---------------+       +---------------+
|  WORLD SYSTEM |       | PLAYER & CAM  |       |  MISSION & AI |
| - Chunk Mgr   |       | - Input Layer |       | - Traffic AI  |
| - LODs        |       | - FPP / TPP   |       | - Crowd AI    |
| - Weather/Time|       | - Vehicles    |       | - Police AI   |
+---------------+       +---------------+       +---------------+
        |                       |                       |
        +-----------------------+-----------------------+
                                |
                                v
+-------------------------------------------------------------------+
|                      CORE EVENT BUS & UI                          |
|   HUD (Minimap, Health, Wanted) | Audio Manager | Pause/Save UI   |
+-------------------------------------------------------------------+
```

---

## 3. Subsystem Breakdown

### A. Rendering & Performance Pipeline
- **Renderer Target:** Mobile / Forward+ low-overhead pipeline.
- **Asset Budgets:**
  - Characters & NPCs: ~1,500–4,000 triangles.
  - Vehicles: ~3,000–8,000 triangles.
  - Buildings: ~300–2,500 triangles using shared **texture atlases** (512px–1024px).
- **Culling:** Frustum culling, occlusion culling (buildings hide objects behind them), and distance-based LODs (Level of Detail).

### B. World & Geographic Data Pipeline
- **Real-World Coordinate Mapping:**
  - Real latitude/longitude from `Research/Geography/` is projected into a local flat 2D/3D coordinate system centered at a chosen Janakpur origin `(0, 0, 0)` to avoid floating-point jitter.
- **Chunk Streaming (`WorldChunkManager`):**
  - City divided into grid cells (e.g., `200m × 200m`).
  - Only the **3×3 grid** (9 chunks) around the player is loaded in full detail; outer chunks are unloaded or shown as ultra-lightweight distant silhouettes.

### C. Input Abstraction & Player Controller
- **Unified Input Layer (`InputManager`):**
  - Translates PC (Keyboard/Mouse) and Android (Touch/Virtual Stick) into abstract actions: `MoveVector`, `LookVector`, `Jump`, `Sprint`, `Interact`, `Attack`, `ToggleCamera`.
  - Gameplay scripts never check raw keys directly—they only read `InputManager`.
- **Player State Machine:** Clean states (`Idle`, `Walk`, `Sprint`, `Jump`, `InVehicle`, `Dead`) to prevent spaghetti `if/else` code.
- **Camera Rig:** Single rig holding both FPP and TPP anchor points with raycast wall-collision checks.

### D. Vehicle & Physics System
- **Lightweight Vehicle Controller:** Raycast-based or simplified 4-wheel/2-wheel physics (far cheaper than full rigid-body suspension simulation).
- **Enter/Exit Interface:** Any enterable vehicle implements a simple `InteractableVehicle` interface so the player controller works identically with bikes, cars, or rickshaws.

### E. AI & Living City Systems
- **Object Pooling (`EntityPool`):** Pre-allocates a fixed number of traffic vehicles and pedestrian NPCs and recycles them as the player moves.
- **Road Graph (`RoadNetwork`):** Waypoints and lane splines imported/built from verified Janakpur road data (`Research/Roads/`).
- **Police AI (`WantedManager`):**
  - Tracks `wanted_level` (0–4), `alert_state` (`Calm`, `Chase`, `Search`), and spawns/despawns police units within the active chunk ring.

### F. Mission, Inventory & Event Bus
- **Decoupled Event Bus:** Systems broadcast events (e.g., `on_player_entered_zone`, `on_crime_committed`, `on_npc_interacted`).
- **Data-Driven Missions:** Missions stored as structured JSON/resource definitions (objectives, target coordinates, rewards) so new missions don't require modifying engine core code.

### G. Save / Load & Persistence
- **Local Save Format:** Human-readable, versioned JSON (with optional lightweight compression) saved to the OS user-data directory (`%APPDATA%` on Windows, internal app storage on Android).
- **Saved Data:** Player position/chunk, money, inventory, unlocked vehicles, mission completion flags, settings (graphics preset, camera sensitivity).

### H. UI & Platform Adaptation
- **Responsive Anchors:** UI scales cleanly across 16:9 PC monitors and varied Android aspect ratios.
- **Dynamic Touch Controls:** Touch overlay automatically hides on PC and appears on Android (with a PC debug toggle for testing mobile layout).
