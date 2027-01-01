# PHASE 27.5 REPORT — ADVANCED RENDERING OPTIMIZATION & GRAPHICS PERFORMANCE

**Project:** JANAKPUR OPEN WORLD  
**Engine:** Godot 4.8 Standard Edition (GDScript, Compatibility Renderer)  
**Hardware:** HP 255 G8 Notebook PC (AMD Ryzen 5 5500U, 8 GB DDR4 RAM, Integrated AMD Radeon Graphics)  

---

## 1. Backups Created
- `D:\JANAKPUR_OPEN_WORLD\Backups\Phase_27_5_PreOptimization\` (84 files)
- `D:\JANAKPUR_OPEN_WORLD\Backups\Phase_27_5_IndoorCamFix\` (3 files)

---

## 2. Optimizations & Visual Clarity Fixes Implemented

1. **Reflection Probe ([main_test.tscn](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scenes/main_test.tscn), [settings_manager.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/save/settings_manager.gd))**:
   - Bounded `CityReflectionProbe` to `180 x 48 x 180` (`max_distance = 120.0`, `enable_shadows = false`, `UPDATE_ONCE`), disabled on `LOW` preset, and separated probe warm-up from steady-state gameplay benchmarks.
2. **Clouds & Night Lights ([day_night_manager.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/day_night_manager.gd))**:
   - Reduced cloud planes from `2400 x 2400` to `1400 x 1400`, skipped UV updates on hidden cloud layers, and disabled `NightHubLight_0..2` during daytime.
   - Tuned peak noon sunlight (`1.02`), night ambient (`0.28`), and gentle fog (`0.0007` clear to `0.0018` heavy rain) for clear visibility without overexposed whites or pitch-black shadows.
3. **Particles ([weather_manager.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/weather_manager.gd))**:
   - Increased camera-recentering threshold to `2.5 m` and disabled `RainMistParticles` and `EnvDustParticles` on `LOW` preset (`_particle_scale < 0.5`).
4. **Shadow Draw Call Reduction ([passenger_train.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/railway/passenger_train.gd), [railway_station.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/railway/railway_station.gd))**:
   - Disabled shadow casting on non-colliding train details (wheels, windows, couplers) and small/trim station meshes (`PlatformSafetyLine`, `StationRoofTrim`, `StationCentralDomeBase`, `StationDomeSpire`).
5. **Texture Clarity & Preset Sharpness ([janakpur_materials.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/janakpur_materials.gd), [settings_manager.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/save/settings_manager.gd))**:
   - Enabled `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC` on textured materials and softened `mat_janaki_white` (`0.88, 0.86, 0.82`).
   - Raised preset render scales & view distances to preserve clarity (`LOW`: `0.85` / `340 m`, `MEDIUM`: `0.95` / `400 m`, `HIGH`: `1.0` / `480 m`).
6. **Indoor & Platform Camera Fix ([third_person_camera.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/third_person_camera.gd), [interior_building.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/interiors/interior_building.gd), [building_interior_manager.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/interiors/building_interior_manager.gd), [railway_station.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/railway/railway_station.gd))**:
   - Added indoor camera mode (`2.2 m`, snapped immediately on entry, restored on exit) and moved `spawn_local_pos` further inside each room (`z = 2.8` / `4.6`) so the camera starts cleanly inside the room in front of `ExitDoor` while preserving `SpringArm3D` collision.
   - Adjusted `PLATFORM_SPAWN_POS` to `Vector3(123.5, 1.35, -240.5)` between canopy pillars.

---

## 3. 30-Second Post-Warmup Benchmark (`--auto-phase27-5-test`)

- **Warm-up / Probe Bake (`2.5 s`):** `P27_5_WARMUP_PROBE_MEM_MB: 83.6` | `P27_5_WARMUP_MAX_DRAWS: 650`
- **LOW Preset (`10 s`, Clear Daytime):** `samples = 2105` | `avg_fps = 200.8` | `low_1pct = 74.0` | `max_draws = 373`
- **MEDIUM Preset (`10 s`, Sunset / Night / Rainy Full City):** `samples = 752` | `avg_fps = 95.2` | `low_1pct = 50.0` | `max_draws = 727`
- **HIGH Preset (`10 s`, Full City Clear Daytime + 3 Cloud Layers):** `samples = 837` | `avg_fps = 83.9` | `low_1pct = 58.0` | `max_draws = 779`
- **Final Frame Time & Static RAM:** `P27_5_FINAL_FRAME_MS: 27.46 ms` | `P27_5_FINAL_MEM_MB: 84.1 MB`

---

## 4. Nine-Camera Clarity Validation (`--auto-clarity-visuals`)
All 9 views captured in `D:\JANAKPUR_OPEN_WORLD\Reports\Screenshots_Clarity\` and visually verified:
1. `01_cam_walking.png` — Sharp, unobstructed walking camera
2. `02_cam_running.png` — Sharp running camera
3. `03_cam_car.png` — Clear third-person car view
4. `04_cam_motorcycle.png` — Clear motorcycle view
5. `05_cam_erickshaw.png` — Clear e-rickshaw view
6. `06_cam_airplane.png` — Clear runway airplane view
7. `07_cam_helicopter.png` — Clear helipad helicopter view
8. `08_cam_indoor.png` — Clear indoor shop view (camera inside room, counter/shopkeeper/shelves/back room visible)
9. `09_cam_railway_station.png` — Clear platform view between canopy pillars

---

## 5. Regression Suite (All Passed, Exit Code 0)
- `--auto-phase27-test`: PASS (`17.2` avg FPS, `869` max draws, `83.3 MB`)
- `--auto-phase26-test`: PASS (`32.0` avg FPS, `672` max draws, `83.6 MB`)
- `--auto-phase25-test`: PASS (`63.7` avg FPS, `650` max draws, `83.8 MB`)
- `--auto-phase24-test`: PASS (`65.6` avg FPS, `605` max draws, `83.7 MB`)
- `--auto-phase23-test`: PASS (`243.6` avg FPS, `605` max draws, `83.7 MB`)
- `--auto-phase22-test`: PASS (`bal=710`, `650` max draws, `83.6 MB`)
- `--auto-phase21-test`: PASS (`16.6` avg FPS, `650` max draws, `83.6 MB`)
- `--auto-phase20-test`: PASS (`15.3` avg FPS, `650` max draws, `83.6 MB`)
- `--auto-phase19-test`: PASS (`2.0` avg FPS, `650` max draws, `83.6 MB`)
- `--auto-phase18-soak`: PASS (`66.5` avg FPS, `35.0` 1% low, `885` max draws, `1293` samples, `83.2 -> 84.3 MB`)
- `--auto-phase17-test`: PASS (`26.6` avg FPS, `679` max draws, `83.7 MB`)
- `--auto-phase16-test`: PASS (`72.5` avg FPS, `835` max draws, `score=250`)
- `--auto-phase15-test`: PASS (`152.3` avg FPS, `605` max draws, `83.6 MB`)
- `--auto-phase13-test`: PASS (`76.3` avg FPS, `823` max draws, `84.1 MB`)
- `--auto-phase14-test`: PASS (`137.8` avg FPS, `650` max draws, `83.7 MB`)
- `--auto-phase9-test`: PASS (`91.4` avg FPS, `670` max draws, `83.6 MB`)

---

## 6. Remaining Limitations
- Compatibility renderer (OpenGL 3.3) on integrated Radeon Graphics (8 GB RAM) does not support `SSR`, `SDFGI`, `VoxelGI`, or true volumetric raymarched clouds.
- Short 1–2 s automated test runs include initial `ReflectionProbe` bake in their reported average FPS, whereas the `30 s` post-warmup benchmark (`--auto-phase27-5-test`) reflects sustained gameplay (`83.9–200.8` avg FPS).
