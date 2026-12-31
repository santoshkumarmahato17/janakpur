# Phase 13 Motorcycle & E-Rickshaw System Report — JANAKPUR OPEN WORLD

**Date:** 2027-01-01  
**Phase:** Phase 13 — Motorcycle & E-Rickshaw System  
**Renderer:** Godot 4.8 Standard Edition — Compatibility (`gl_compatibility`)  
**Hardware:** HP 255 G8 (AMD Ryzen 5 5500U, 8 GB RAM, Integrated AMD Radeon Graphics)

---

## 1. Backup & Files Created / Modified

- **Backup Created:** `D:\JANAKPUR_OPEN_WORLD\Backups\Phase_13_PreTwoThreeWheelers\` (`main_test.tscn`, `vehicle_mesh_builder.gd`, `traffic_vehicle.gd`, `traffic_manager.gd`, `player_controller.gd`, `benchmark_hud.gd`).
- **Created:**
  - `scenes/motorcycle.tscn` & `scripts/motorcycle.gd` — Detailed 2-wheeled motorcycle with arcade driving, visual lean (`±22°`), nighttime headlight boost, and safe-exit check.
  - `scenes/erickshaw.tscn` & `scripts/erickshaw.gd` — Detailed 3-wheeled passenger e-rickshaw with electric arcade driving, nighttime headlight boost, reverse lights, and safe-exit check.
  - `Reports/Screenshots_Phase13/` — 4 rendered screenshots (`01_motorcycle_3q.png`, `02_motorcycle_side.png`, `03_erickshaw_3q.png`, `04_erickshaw_side.png`).
- **Modified:**
  - `scripts/vehicle_mesh_builder.gd` — Added `populate_motorcycle()`, `populate_erickshaw()`, and `_build_custom_wheel()` with merged static parts and merged 5-spoke alloy rims.
  - `scripts/prototype_car.gd` — Added `vehicle_display_name = "Car"`.
  - `scripts/traffic_vehicle.gd` & `scripts/traffic_manager.gd` — Added `MOTORCYCLE` and `ERICKSHAW` to `VehicleType` while keeping `max_active_traffic = 5`.
  - `scenes/main_test.tscn`, `scripts/player_controller.gd`, `scripts/benchmark_hud.gd` — Spawned `PrototypeMotorcycle` (`-15, 0.2, 4`) and `PrototypeERickshaw` (`12, 0.2, -4`), implemented nearest-vehicle `E` selection, and added `--auto-phase13-test` & `--auto-phase13-visuals`.

---

## 2. Vehicle Modelling & Driving Mechanics

### Motorcycle (`Motorcycle`)
- **Procedural Geometry:** Two grounded wheels (`0.31m` radius, 5-spoke alloy rims), front/rear fenders, tubular frame & swingarm, engine block & head, chrome exhaust pipe & muffler, lofted fuel tank, stepped rider/pillion seat, angled front forks, handlebars, grips, mirrors, footrests, round headlight, amber indicators, taillight, and rear plate.
- **Driving:** `85 km/h` max forward, `16 km/h` reverse, `15.0 m/s²` acceleration, `2.8 rad/s` steering, smooth visual lean (`±22°`) while turning without falling over, `Space` handbrake, `R` reset, `E` enter/exit with safe-exit check.

### E-Rickshaw (`ERickshaw`)
- **Procedural Geometry:** Three grounded wheels (`0.24m` radius, front steering wheel + 2 rear wheels), sculpted front cowling, tinted windshield, handlebar, driver seat & backrest, rear passenger compartment with facing benches & rear step, 4 corner roof supports, canopy roof with Mithila decorative trim, headlight, indicators, brake/reverse lights, and front/rear plates.
- **Driving:** `45 km/h` max forward, `20 km/h` reverse, `9.5 m/s²` acceleration, nimble `2.6 rad/s` turning, `Space` handbrake, `R` reset, `E` enter/exit.

---

## 3. Traffic, Day/Night & Weather Integration

- `TrafficManager` distributes its `5` active AI vehicles across `SEDAN`, `ERICKSHAW`, `MOTORCYCLE`, `HATCHBACK`, and `DELIVERY` (total traffic count unchanged at `5`).
- All vehicles obey traffic signals, obstacle/pedestrian `RayCast3D` stopping, and brighten headlights automatically at night (`DayNightManager.are_streetlights_on()`).

---

## 4. Visual Inspection & Test Results (Actual)

- **Visual Inspection (`Reports/Screenshots_Phase13/`):** Inspected `01_motorcycle_3q.png`, `02_motorcycle_side.png`, `03_erickshaw_3q.png`, and `04_erickshaw_side.png` — all wheels grounded at `y = 0`, proportions and materials clean.
- **Phase 13 Tests (`--auto-phase13-test`):**
  - `P13_MOTO_ACCEL_KMH: 35.10`, `P13_MOTO_STEER: true`, `P13_MOTO_LEAN: true`, `P13_MOTO_BRAKE: true`, `P13_MOTO_COLLISION: true`, `P13_MOTO_EXIT: true`
  - `P13_ERICK_ACCEL_KMH: 45.00`, `P13_ERICK_STEER: true`, `P13_ERICK_COLLISION: true`, `P13_ERICK_EXIT: true`
  - `P13_NIGHT_RAIN_OK: true`, `0` errors — **`225.5 FPS` avg**, `482` max draws, `68.5 MB` static RAM, `637.38 MB` peak RAM.
- **Traffic Regression (`--auto-phase9-test`):** 10/10 PASS, `0` errors — **`164.6 FPS` avg**, `413` max draws, `68.3 MB` static RAM.
- **Sedan Regression (`--auto-phase95-gameplay`):** 8/8 PASS, `0` errors — **`134.5 FPS` avg**, `505` max draws, `68.4 MB` static RAM.

---

## 5. Known Limitations

- Motorcycle and e-rickshaw riders/drivers are hidden when inside (`visible = false`), matching the sedan behavior (visible seated rider meshes can be added in a future character-animation phase).
