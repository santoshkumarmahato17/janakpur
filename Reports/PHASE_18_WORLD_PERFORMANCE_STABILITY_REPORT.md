# Phase 18 World Streaming, Performance & Stability Report — JANAKPUR OPEN WORLD

**Date:** 2027-01-01  
**Phase:** Phase 18 — World Streaming, Performance & Stability  
**Renderer:** Godot 4.8 Standard Edition — Compatibility (`gl_compatibility`)  
**Hardware:** HP 255 G8 (AMD Ryzen 5 5500U, 8 GB RAM, Integrated AMD Radeon Graphics)

---

## 1. Backup & Audit

- **Backup Created:** `D:\JANAKPUR_OPEN_WORLD\Backups\Phase_18_PreOptimization\` (`42` files from `scripts/` and `scenes/`).

### Bottlenecks Discovered
1. **Per-Frame Day/Night Sky & Environment Updates (`day_night_manager.gd`):** `_apply_lighting()` ran every frame (60+ Hz), re-computing keyframes and mutating `ProceduralSkyMaterial`, `Environment`, `DirectionalLight3D`, and `OmniLight3D` properties continuously even for a 1200s day cycle.
2. **Idle Weather `_process` Overhead (`weather_manager.gd`):** Weather `_process()` ran every frame even during `CLEAR` weather with zero active rain or transitions.
3. **Unthrottled Distant/Stationary NPCs & Traffic (`pedestrian_npc.gd`, `traffic_vehicle.gd`):** Stationary and distant (`> 110m`) NPCs called `move_and_slide()` every physics frame; distant traffic (`> 130m`) evaluated traffic signal checks every frame.
4. **Redundant GPS & Map Redraws (`navigation_manager.gd`, `world_map.gd`):** Dijkstra road-graph routing recomputed even when start/end road nodes hadn't changed, and `WorldMap` redrew at `~6.7 Hz` even while the player was stationary.
5. **World Street Furniture Visibility (`janakpur_world_builder.gd`):** Street stalls, curbs, and station trim lacked `visibility_range_end` culling.

---

## 2. Files Modified & Optimizations Implemented

| File | Optimizations |
| :--- | :--- |
| `scripts/day_night_manager.gd` | Throttled automatic `_apply_lighting()` updates to `0.25s` (4 Hz) or on cloudiness change; updated `JMats.mat_lamp_bulb` & `NightHubLight` energy only when crossing the night threshold. |
| `scripts/weather_manager.gd` | Disabled `_process()` via `set_process(false)` when weather is idle/settled; only repositions `RainParticles` when the camera moves `> 1.5m`. |
| `scripts/pedestrian_npc.gd` & `scripts/npc_manager.gd` | Skipped `move_and_slide()` once stationary/idle NPCs settle on floor; throttled navigation for distant NPCs (`> 110m`) to 1/3 physics rate while keeping `obstacle_ray` enabled for crosswalks; preserved mission NPCs (`Deepak`, `Kavita`) during distance deactivation. |
| `scripts/traffic_vehicle.gd` | Throttled `_should_stop_for_signal()` checks to `0.25s` for distant vehicles (`> 130m`). |
| `scripts/navigation/navigation_manager.gd` | Disabled `_process()` when no manual waypoint is active (`set_process(has_waypoint)`); cached `_cached_start_node` & `_cached_end_node` to skip redundant Dijkstra runs. |
| `scripts/navigation/world_map.gd` | Redraws `MapCanvas` only when player moves `> 0.5m`, rotates `> 0.03 rad`, zooms, or changes destination. |
| `scripts/janakpur_world_builder.gd` | Added `visibility_range_end` culling (`150–220m`) to street stalls, road curbs, and station trim. |
| `scripts/benchmark_hud.gd` & `scripts/player_controller.gd` | Added `--auto-phase18-soak` extended multi-system free-roam test. |

---

## 3. Before-and-After Performance & Extended Soak Results (Actual)

### Extended Free-Roam Soak Test (`--auto-phase18-soak`)
Covers walking, mission start/collection/delivery (`A Helpful Neighbour`), Sedan & Motorcycle driving, WorldMap open/close + GPS routing, and `CLEAR -> LIGHT_RAIN -> NIGHT + HEAVY_RAIN -> CLEAR` transitions:
- **Mission Completed:** `P18_SOAK_MISSION_OK: true`
- **Samples:** `4086` frames
- **Average FPS:** **`221.0 FPS`**
- **1% Low FPS:** **`49.0 FPS`** (brief vehicle/weather transition spikes)
- **Max Draw Calls:** `775` | **Last Frame Time:** `8.00 ms`
- **Memory Stability:** `71.7 MB` start -> `74.2 MB` end (`+2.5 MB` across all systems, zero runaway growth)

### Regression Suite Comparison (All `0` Script Errors)

| Test Suite | Before FPS (P17 Baseline) | After FPS (P18) | Max Draws | Last Frame (ms) | Static RAM | Status |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| `--auto-phase17-test` (Map/GPS) | `52.0` | **`104.3`** | `541` | `12.73` | `73.3 MB` | 9/9 PASS |
| `--auto-phase16-test` (Missions) | `77.0` | **`152.7`** | `674` | `8.98` | `73.4 MB` | 8/8 PASS |
| `--auto-phase15-test` (Police/Wanted) | `113.5` | **`312.8`** | `472` | `4.49` | `73.3 MB` | 8/8 PASS |
| `--auto-phase9-test` (Traffic AI) | `158.2` | **`272.6`** | `537` | `7.13` | `73.3 MB` | 10/10 PASS |
| `--auto-phase13-test` (Moto/E-Rickshaw) | `153.2` | **`249.6`** | `707` | `7.81` | `73.6 MB` | 11/11 PASS |
| `--auto-phase14-test` (Pedestrians) | `133.9` | **`292.0`** | `517` | `8.49` | `73.4 MB` | 8/8 PASS |
| `--auto-phase12-test` (Day/Night/Rain) | `109.3` | **`166.0`** | `517` | `6.29` | `73.6 MB` | 5/5 PASS |
| `--auto-phase95-gameplay` (Car Drive) | `114.0` | **`213.8`** | `757` | `5.53` | `73.8 MB` | 8/8 PASS |

---

## 4. Remaining Limitations

- **1% Low FPS (`49.0 FPS`):** Brief frame-time spikes (`> 16.67 ms`) still occur during simultaneous `HEAVY_RAIN` (`420` alpha-blended particles) + vehicle switching + initial shader/material warm-up on integrated Radeon graphics.
- **Soak Duration:** The automated soak test executes a compressed `20s` multi-system tour rather than a 10-minute manual session.
