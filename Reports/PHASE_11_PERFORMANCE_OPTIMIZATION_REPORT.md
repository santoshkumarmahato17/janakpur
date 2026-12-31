# Phase 11 Performance Optimization & LOD Report — JANAKPUR OPEN WORLD

**Date:** 2027-01-01  
**Phase:** Phase 11 — World Performance Optimization & Level of Detail System  
**Renderer:** Godot 4.8 Standard Edition — Compatibility (`gl_compatibility`)  
**Hardware:** HP 255 G8 (AMD Ryzen 5 5500U, 8 GB RAM, Integrated AMD Radeon Graphics)

---

## 1. Backup & Files Modified

- **Backup Created:** `D:\JANAKPUR_OPEN_WORLD\Backups\Phase_11_PreOptimization\` (all 13 `.gd` scripts).
- **Modified:**
  - `scripts/vehicle_mesh_builder.gd` — Static vehicle sub-mesh merging by shared material (`_merge_static_parts`), wheel alloy rim/hubcap/5-spoke merging (`MergedAlloyRim`), and distance LOD culling (`visibility_range_end = 110.0m` on interior/chrome/rims, `260–280m` on tires/body).
  - `scripts/janakpur_world_builder.gd` — Batched Trees (`TreeTrunks`, `TreeCanopies`) and Streetlights (`LampPosts`, `LampArms`, `LampHeads`) into `MultiMeshInstance3D`s; added `visibility_range_end` (`140–240m`) on fine building details (windows, doors, shutters, balcony rails, parapets, water tanks, overhead wires) while keeping main building silhouettes visible.
  - `scripts/janakpur_landmark_builder.gd` — Added `visibility_range_end = 175.0m` on ghat railing post `MultiMeshInstance3D`s while preserving full visibility of all main landmark structures (`JanakiMandir`, `VivahMandap`, `RamMandir`, `JanakChowk`, `DhanushSagar`, `GangaSagar`).
  - `scripts/player_controller.gd` & `scripts/benchmark_hud.gd` — Added `--auto-phase11-visuals` screenshot capture.

---

## 2. Bottleneck Analysis

In Phase 10, draw calls rose from `159` (Phase 9) to `632–709` due to:
1. ~288 draw calls from unmerged per-part vehicle `MeshInstance3D`s (6 vehicles × ~48 parts, including 20 individual wheel spokes per car).
2. ~268 draw calls from unmerged market/residential window, balcony, and shutter `MeshInstance3D`s with infinite `visibility_range_end = 0.0`.
3. ~51 draw calls from individual tree and streetlight nodes.

---

## 3. Before / After Performance Measurements (Actual)

*(1280×720 windowed, VSync Off, Compatibility Renderer)*

| Test Suite | Metric | Phase 10 (Before) | Phase 11 (After) | Measured Change |
| :--- | :--- | :---: | :---: | :---: |
| **Traffic & Signals** (`--auto-phase9-test`) | **Max Draw Calls** | `632` | **`373`** | **`-259` (`-41.0%`)** |
| **Traffic & Signals** (`--auto-phase9-test`) | **Average FPS** | `165.1 FPS` | **`188.5 FPS`** | **`+23.4 FPS` (`+14.2%`)** |
| **Traffic & Signals** (`--auto-phase9-test`) | **Static Memory** | `69.4 MB` | **`66.2 MB`** | **`-3.2 MB`** |
| **Traffic & Signals** (`--auto-phase9-test`) | **Peak Process RAM** | `630.54 MB` | `630.12 MB` | `-0.42 MB` |
| **Player & Vehicle** (`--auto-phase95-gameplay`) | **Max Draw Calls** | `709` | **`432`** | **`-277` (`-39.1%`)** |
| **Player & Vehicle** (`--auto-phase95-gameplay`) | **Average FPS** | `126.1 FPS` | **`140.7 FPS`** | **`+14.6 FPS` (`+11.6%`)** |
| **Player & Vehicle** (`--auto-phase95-gameplay`) | **Static Memory** | `69.5 MB` | **`66.6 MB`** | **`-2.9 MB`** |
| **Player & Vehicle** (`--auto-phase95-gameplay`) | **Peak Process RAM** | `630.54 MB` | `630.46 MB` | `-0.08 MB` |

---

## 4. Regression Testing & Visual Inspection

- **Traffic & Signal Tests (`--auto-phase9-test`):** 10/10 PASS (`TEST_TRAFFIC_COUNT: 5`, `TEST_TRAFFIC_MOVE: true`, `TEST_TRAFFIC_TURN: true`, `TEST_SIGNAL_RED_STOP: true`, `TEST_SIGNAL_GREEN_GO: true`, `TEST_OBSTACLE_STOP: true`, `TEST_PLAYER_CAR_BLOCK: true`, `TEST_PEDESTRIAN_BLOCK: true`, `TEST_STUCK_RECOVERY: true`, `TEST_TRAFFIC_DESPAWN: true`), `0` script errors.
- **Player & Vehicle Tests (`--auto-phase95-gameplay`):** 8/8 PASS (`GP_ENTER: true`, `GP_ACCEL_KMH: 38.16`, `GP_STEER: true`, `GP_BRAKE: true`, `GP_REVERSE: true`, `GP_COLLISION: true`, `GP_RESET: true`, `GP_EXIT: true`), `0` script errors.
- **Visual Inspection (`Reports/Screenshots_Phase11/`):** Inspected `02_janaki_mandir_front.png`, `01_main_avenue.png`, `07_market_street.png`, `08_residential_area.png`, `09_dhanush_sagar.png`, and `10_ganga_sagar.png`. Visual quality is identical to Phase 10 with zero missing landmarks, zero floating geometry, and zero visible popping at normal gameplay distances.

---

## 5. Remaining Limitations

- Individual building decorative sub-meshes (windows/balconies on `ShopBlock_*` and `House_*`) still render as separate `MeshInstance3D`s within `150–170m`; merging each building's static sub-meshes per material (like `VehicleMeshBuilder._merge_static_parts`) could reduce draw calls by another ~150–200 in a future Android-prep phase.
