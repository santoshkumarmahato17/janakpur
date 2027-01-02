# PHASE 32.5 — VEHICLE CAMERA CORRECTIONS, INTERIOR VISUAL POLISH & PERFORMANCE VALIDATION

**Project:** JANAKPUR OPEN WORLD  
**Engine:** Godot 4.8 Standard Edition (GDScript, Compatibility Renderer)  
**Hardware:** HP 255 G8 (AMD Ryzen 5 5500U, 8 GB DDR4 RAM, Integrated AMD Radeon Graphics)  
**Project Directory:** `D:\JANAKPUR_OPEN_WORLD\Prototype\Janakpur_PC_Prototype`  

---

## 1. Backup Location

- **Backup Path:** `D:\JANAKPUR_OPEN_WORLD\Backups\Phase_32_5_PreVehiclePolish\` (`67` script files verified before edits).

---

## 2. Root Causes Identified

1. **Obstructed Dashboard Gauges (`02_car_first_person_interior.png`):**
   - `SteeringWheel` was a solid `CylinderMesh` (`radius = 0.15`, `y = 0.96`, tilted `65°`), placing its top edge at `y ≈ 1.096` in the driver's line of sight and blocking `SpeedoDial`, `RpmDial`, and `SpeedoNeedle` at `y = 0.99`.
   - `InstrumentCluster` (`y = 0.99`) sat half-recessed in `Dashboard` (`y_top = 1.00`) without an upper sun-visor hood separation.
   - `_merge_static_parts()` merged `SpeedoDial` and `RpmDial`, so `vis_car.get_node_or_null("SpeedoDial")` returned `null` during automated inspection.
2. **Phase 32 Automated Test `15.5 FPS` (`--auto-phase32-test`):**
   - `_run_phase32_tests()` previously appended `Engine.get_frames_per_second()` from `t = 0.0` to `t = 1.5s`, capturing engine startup, world initialization, and `CityReflectionProbe` initial frame cost rather than steady-state gameplay FPS.
   - Skipping the `1.5s` initialization window and sampling steady-state frames (`1.5s`–`3.5s`) increased `P32_AVG_FPS` from `15.5` to `68.8 FPS`, confirming `15.5 FPS` was startup/initialization overhead.
   - `836` maximum draw calls in `MEDIUM` preset aligns with the `910` max draw calls measured in the 30-second `MEDIUM` benchmark.
3. **Public Transport Interior Visual Framing:**
   - `04_bus_interior.png` and `05_minibus_interior.png` previously positioned `_vis_cam` outside the vehicles on the shaded side rather than inside the passenger/driver cabin.

---

## 3. Files Changed

- `D:\JANAKPUR_OPEN_WORLD\Prototype\Janakpur_PC_Prototype\scripts\vehicle_mesh_builder.gd`
  - Raised `InstrumentCluster` (`y = 1.07`), added `InstrumentHood` (`y = 1.125`), raised `SpeedoDial`, `RpmDial`, and `SpeedoNeedle` (`y = 1.075`, `dial_mat.emission_energy_multiplier = 1.15`), and lowered/resized `SteeringWheel` (`y = 0.87`, `radius = 0.12`, `rotation.x = 68°`) so both dials and the needle are unobstructed above the wheel.
  - Excluded `SpeedoDial` and `RpmDial` from `_merge_static_parts()` so they remain individually addressable.
- `D:\JANAKPUR_OPEN_WORLD\Prototype\Janakpur_PC_Prototype\scripts\prototype_car.gd`
  - Adjusted `FirstPersonCam` to `Vector3(-0.34, 1.18, -0.14)`, `rotation_degrees = Vector3(-10.5, 0.0, 0.0)`, `fov = 74.0` for clear forward and gauge visibility without roof or seat clipping.
- `D:\JANAKPUR_OPEN_WORLD\Prototype\Janakpur_PC_Prototype\scripts\benchmark_hud.gd`
  - Added `1.5s` warmup before FPS sampling in `_run_phase32_tests()` and extended camera restoration checks to verify `not _car.vehicle_camera.current`, plus `motorcycle` and `erickshaw` enter/exit camera restoration.
  - Repositioned `_vis_cam` inside the bus and minibus cabins for `04_bus_interior.png` and `05_minibus_interior.png`.

---

## 4. Camera Corrections & Verification

- **Car 1P/3P Switching:** `V` toggles `FirstPersonCam` (`_first_person_cam.current = true`, `vehicle_camera.current = false`) and `vehicle_camera` cleanly.
- **Vehicle Exit Restoration:** `prototype_car.gd`, `motorcycle.gd`, `erickshaw.gd`, and `bus_stop_manager.gd` disable their vehicle/ride cameras (`current = false`) on exit and restore `player_camera.current = true` via `driver.set_vehicle_occupied(false)`.
- **Automated Verification (`--auto-phase32-test`):**
  - `P32_CAR_INTERIOR_GAUGES_OK: true`
  - `P32_1P_3P_CAMERA_SWITCH_OK: true`
  - `P32_BUS_MOTO_ERICK_OK: true`
  - `P32_AVG_FPS: 68.8`
  - `P32_MAX_DRAWS: 836`
  - `P32_LAST_FRAME_MS: 17.26`
  - `P32_STATIC_MEM_MB: 87.3`

---

## 5. Visual Validation (Before / After Screenshots)

All 8 screenshots in `D:\JANAKPUR_OPEN_WORLD\Reports\Screenshots_Phase32\` were recaptured and inspected:

- `01_car_exterior.png` — Clean sedan exterior, wheels, lights, and markings.
- `02_car_first_person_interior.png` — **Before:** dark instrument bezel/steering wheel blocked both dials. **After:** both glowing cyan `SpeedoDial` and `RpmDial` plus the red `SpeedoNeedle` are clearly visible below `InstrumentHood`, with unobstructed windshield view and `RearViewMirror` at upper right.
- `03_car_third_person_camera.png` — Clean 3P follow camera restored after 1P toggle.
- `04_bus_interior.png` — **Before:** shaded exterior bus wall. **After:** interior cabin view showing `BusInteriorLightStrip`, `BusHandrail`, `SideWin` windows, and `BusSeat_L/R` rows.
- `05_minibus_interior.png` — **Before:** exterior side view. **After:** interior view over the minibus dash looking out through the front windshield toward Janak Chowk.
- `06_motorcycle.png` — Clear view of motorcycle handlebars, `MotoInstrumentCluster`, mirrors, headlight, and indicators.
- `07_erickshaw.png` — Clear view of e-rickshaw canopy, passenger benches, `ErickDashboard`, and lights.
- `08_night_vehicle_lights.png` — Clear nighttime headlight beam, taillights, and amber hazard indicators.

---

## 6. Benchmark Comparison (30-Second Post-Warmup `--auto-phase27-5-test`)

| Preset | Phase 32 Avg FPS | Phase 32 1% Low | Phase 32 Max Draws | Phase 32.5 Avg FPS | Phase 32.5 1% Low | Phase 32.5 Max Draws |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `LOW` | 165.5 | 64.0 | 494 | 183.3 | 61.0 | 497 |
| `MEDIUM` | 55.7 | 30.0 | 903 | 61.3 | 26.0 | 910 |
| `HIGH` | 68.9 | 39.0 | 1058 | 55.5 | 48.0 | 1065 |

- **Phase 32.5 Warmup:** `87.3 MB` static RAM, `836` max draws.
- **Phase 32.5 Final:** `24.15 ms` frame time, `88.0 MB` static RAM.

---

## 7. Regression Results

All required regression tests exited with code `0` and passed:

- `--auto-phase32-test`: `P32_CAR_INTERIOR_GAUGES_OK: true`, `P32_1P_3P_CAMERA_SWITCH_OK: true`, `P32_BUS_MOTO_ERICK_OK: true`, `68.8` avg FPS, `836` max draws, `87.3 MB` RAM.
- `--auto-phase30-test`: `P30_HUMANOID_ANIM_OK: true`, `P30_NPC_GREET_OK: true`, `P30_BUS_STOPS_OK: true`, `P30_BUS_BOARD_EXIT_OK: true`, `20.7` avg FPS, `836` max draws, `87.7 MB` RAM.
- `--auto-phase29-test`: `P29_CITY_BUS_ACTIVE_MOVE: true`, `P29_MINIBUS_ACTIVE_MOVE: true`, `P29_TRAFFIC_COUNT: 7 (active=5) ok=true`, `P29_NPC_COUNT: 12 (active=9) ok=true`, `27.1` avg FPS, `836` max draws, `87.7 MB` RAM.
- `--auto-phase27-test`: All 8 `P27_*` checks `true`, `4.6` avg FPS (includes reflection probe & multi-weather init), `1111` max draws, `87.8 MB` RAM.
- `--auto-phase25-test`: All 7 `P25_*` checks `true`, `40.2` avg FPS, `836` max draws, `87.9 MB` RAM.
- `--auto-phase23-test`: All 5 `P23_*` checks `true` (`max_alt=65.9m`), `177.0` avg FPS, `747` max draws, `87.7 MB` RAM.
- `--auto-phase9-test`: All 10 `TEST_*` checks `true`, `54.6` avg FPS, `848` max draws, `87.7 MB` RAM.

---

## 8. Remaining Limitations

- Procedural `BoxMesh` dials (`SpeedoDial`, `RpmDial`) do not yet feature painted numeric tick-mark textures; `SpeedoNeedle` animates over the cyan dial face.
- The `CITY_BUS` interior floor (`04_bus_interior.png`) is dark in daylight because the solid bus roof casts shadow over the lower cabin without an active interior `OmniLight3D` (intentionally omitted to preserve Compatibility renderer light/draw budgets).
