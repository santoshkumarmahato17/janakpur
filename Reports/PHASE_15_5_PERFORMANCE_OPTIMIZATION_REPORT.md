# Phase 15.5 Performance Optimization Report — JANAKPUR OPEN WORLD

**Date:** 2027-01-01  
**Phase:** Phase 15.5 — Police, Emergency Vehicle & World Performance Optimization  
**Renderer:** Godot 4.8 Standard Edition — Compatibility (`gl_compatibility`)  
**Hardware:** HP 255 G8 (AMD Ryzen 5 5500U, 8 GB RAM, Integrated AMD Radeon Graphics)

---

## 1. Backup & Audit

- **Backup Created:** `D:\JANAKPUR_OPEN_WORLD\Backups\Phase_15_5_PreOptimization\` (`31` files from `scripts/` and `scenes/`).

### Identified Bottlenecks
1. **Per-Frame Police AI & Raycasts (`police_vehicle.gd`, `wanted_manager.gd`):** All 5 emergency units executed `_update_ai_state()` every 60 Hz physics frame. During active wanted levels, all police units fired `has_line_of_sight_to_player()` raycasts every frame regardless of distance or recent sightings by another unit.
2. **Idle Parked Standby Overhead (`police_vehicle.gd`):** Parked standby units (`PoliceCar_02`, `Ambulance_01`, `FireTruck_01` when `wanted_level < 4`) kept `forward_ray.enabled = true`, ran `move_and_slide()`, and wrote siren material `emission_enabled = false` every physics frame.
3. **Unmerged Emergency Sub-Meshes & Duplicate Assets (`vehicle_mesh_builder.gd`):** `populate_emergency_vehicle()` added side stripes as 2 separate meshes after `_merge_static_parts()` and allocated fresh paint, taillight, and reverse-light materials per unit. Lofted vehicle bodies and wheel tire/rim meshes were also regenerated per vehicle instance instead of being shared/cached.
4. **Overly Distant Interior & Detail LODs (`vehicle_mesh_builder.gd`):** Hidden vehicle interiors (`mat_interior`) and chrome/rim details remained visible out to `110.0m`, adding unnecessary draw calls at medium-to-far distances.

---

## 2. Files Modified & Optimizations Implemented

| File | Optimizations |
| :--- | :--- |
| `scripts/vehicle_mesh_builder.gd` | Added `build_lofted_body_cached()`, `_wheel_tire_cache`, `_wheel_rim_cache`, `_emerg_paint_cache`, and shared `mat_emerg_taillight` / `mat_emerg_reverselight`. Merged emergency side stripes into `MergedSideStripes` (1 mesh instead of 2). Tightened `visibility_range_end` LODs (interior `45.0m`, chrome `65.0m`, alloy rims `65–70m`, plates/indicators `100.0m`, glass `180.0m`, tires `190–200m`). |
| `scripts/police_vehicle.gd` | Added configurable distance-based AI intervals (`ai_update_interval_near = 0.15s`, `ai_update_interval_far = 0.45s`, `ai_near_distance = 70.0m`) with immediate wakeup on wanted-level changes. Skipped LOS raycasts outside `max_detection_range + 4.0m` or when another unit just spotted the player. Disabled `forward_ray`, `move_and_slide()`, and per-frame siren material writes when parked standby and settled on floor; skipped siren flashing beyond `180.0m`. |
| `scripts/wanted_manager.gd` | Added `should_skip_redundant_los()` (`120 ms` shared sighting window) to prevent multiple nearby police units from repeating identical LOS raycasts every frame. |
| `scripts/police_manager.gd` | Added configurable `max_active_emergency_units = 5` and duplicate-dispatch guard (`_last_dispatched_wl`, `_last_dispatched_pos`) for Level 4–5 emergency dispatches. |

---

## 3. Before-and-After Performance Comparison (Actual Measurements)

| Test Suite | Before FPS | After FPS | Before Max Draws | After Max Draws | Before Frame (ms) | After Frame (ms) | After Static RAM |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `--auto-phase15-test` (Police/Wanted) | 38.5 | **241.7** | 471 | **467** | 51.10 | **4.09** | 71.6 MB |
| `--auto-phase9-test` (Traffic AI) | 51.2 | **237.3** | 535 | **531** | 48.06 | **9.31** | 71.7 MB |
| `--auto-phase13-test` (Moto/E-Rickshaw) | 43.8 | **234.9** | 726 | **702** | 44.19 | **4.77** | 72.0 MB |
| `--auto-phase14-test` (Pedestrians) | 58.7 | **208.0** | 516 | **511** | 20.38 | **7.35** | 71.8 MB |
| `--auto-phase12-test` (Day/Night/Rain) | 36.9 | **97.9** | 516 | **511** | 35.67 | **13.77** | 71.3 MB |
| `--auto-phase95-gameplay` (Car Drive) | 92.5 | **176.4** | 770 | **752** | 20.77 | **8.33** | 71.8 MB |

---

## 4. Automated Regression Test Results

- **`--auto-phase15-test`:** PASS (`P15_UNITS_COUNT: 5`, `P15_OFFICERS_COUNT: 3`, `P15_OFFICER_INTERACT: true`, `P15_LOS_BLOCKED_BY_BLDG: true`, `P15_PURSUIT_ACTIVE: true`, `P15_EMERGENCY_DISPATCH: true`, `P15_SEARCH_MODE: true`, `P15_ESCAPE_COOLDOWN: true (wl=1)`), `0` script errors.
- **`--auto-phase9-test`:** 10/10 PASS (`TEST_TRAFFIC_COUNT: 5`, signals, obstacle/player/pedestrian stopping, stuck recovery, despawn), `0` script errors.
- **`--auto-phase13-test`:** 11/11 PASS (motorcycle & e-rickshaw acceleration, steering, lean, braking, collision, exit, night/rain), `0` script errors.
- **`--auto-phase14-test`:** 8/8 PASS (10 NPCs, walking, animation, shopping, look-around, vehicle avoidance, varied dialogue, rain umbrellas), `0` script errors.
- **`--auto-phase12-test`:** 5/5 PASS (sunrise, noon, sunset, night streetlights, rain wet road), `0` script errors.
- **`--auto-phase95-gameplay`:** 8/8 PASS (car enter, accelerate, steer, brake, reverse, collision, reset, exit), `0` script errors.

---

## 5. Acceptance Targets & Remaining Limitations

- **60+ FPS Target:** Achieved across all 6 test suites (`97.9` to `241.7` FPS avg).
- **Draw Calls & Memory:** Reduced maximum draw calls in every suite while keeping static memory at `71.3–72.0 MB`.
- **Remaining Limitations:**
  - `PrototypeCar`, `PrototypeMotorcycle`, `PrototypeERickshaw`, and `TrafficVehicle` still keep separate `taillight`/`reverselight` materials per instance so brake/reverse lights can illuminate independently.
  - `--auto-phase12-test` remains the heaviest scene (`97.9 FPS`, `13.77 ms` frame time) due to active rain particle rendering and dynamic streetlight activation at night.
