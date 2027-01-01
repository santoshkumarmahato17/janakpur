# PHASE 28 REPORT — ADVANCED WORLD DETAIL, REALISTIC STREETS & JANAKPUR CITY IMMERSION

**Project:** JANAKPUR OPEN WORLD  
**Engine:** Godot 4.8 Standard Edition (GDScript, Compatibility Renderer)  
**Hardware:** HP 255 G8 Notebook PC (AMD Ryzen 5 5500U, 8 GB DDR4 RAM, Integrated AMD Radeon Graphics)  

---

## 1. Backup Created
- `D:\JANAKPUR_OPEN_WORLD\Backups\Phase_28_PreWorldDetail\` (84 files verified).

---

## 2. Files Modified
1. **[janakpur_world_builder.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/janakpur_world_builder.gd)**:
   - **Street Realism**: Added North–South curbs (`Curb_NS_W`, `Curb_NS_E`), instanced intersection `StopLines` (`MultiMeshInstance3D`), and subtle weathered `AsphaltPatches` (`MultiMeshInstance3D`) along `MainAvenue_EW` and `MainAvenue_NS`.
   - **Market & Shop Facades**: Added Mithila-inspired decorative facade frieze bands (`MithilaFrieze`) on alternating shops and varied rooftop details (`RoofTank`, `RoofAC`, `RoofSolar` with `visibility_range_end = 160.0` and `cast_shadow = OFF`).
   - **Street Environment**: Added instanced `StreetBenches` (8 benches), `RoadsideBins` (7 bins), `StreetSignPosts` & `StreetSignPlates` (5 intersection signs), and 6 additional Terai roadside trees (`TreeTrunks` / `TreeCanopies` `MultiMeshInstance3D` + trunk colliders).
   - **Landmark Surroundings (`_build_landmark_surroundings`)**: Added 4 cream-and-gold `ChowkCornerPillars` & `ChowkCornerCaps` around Janak Chowk Plaza, 8 `GhatLanternPosts` & `GhatLanternHeads` around Dhanush Sagar and Ganga Sagar, and 2 Mithila-banded `JanakiPlanter`s at the east entrance of Janaki Mandir Plaza.
2. **[railway_station.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/railway/railway_station.gd)**:
   - Disabled unnecessary shadow casting on `PlatformSafetyLine`, `StationRoofTrim`, `StationCentralDomeBase`, and `StationDomeSpire`.

*Note: All Mithila-inspired bands, planters, ghat lanterns, and plaza pillars are original procedural designs inspired by Janakpur's cultural identity and are not claimed as exact historical replicas.*

---

## 3. Performance Comparison (30s Post-Warmup Benchmark `--auto-phase27-5-test`)

| Preset | Before Phase 28 (Avg FPS / 1% Low / Max Draws) | After Phase 28 (Avg FPS / 1% Low / Max Draws) |
|---|---|---|
| **LOW** | `200.8` / `74.0` / `373` | `216.8` / `83.0` / `388` |
| **MEDIUM** | `95.2` / `50.0` / `727` | `93.8` / `52.0` / `761` |
| **HIGH** | `83.9` / `58.0` / `779` | `78.9` / `69.0` / `798` |

- **Warm-up / Probe Bake:** `P27_5_WARMUP_PROBE_MEM_MB: 83.6` | `P27_5_WARMUP_MAX_DRAWS: 683`
- **Final Frame Time & Static RAM:** `18.41 ms` | `84.5 MB`

---

## 4. Nine-Camera Clarity Validation (`Reports/Screenshots_Clarity/`)
All 9 views captured and inspected after Phase 28 updates:
1. `01_cam_walking.png` — Janak Chowk plaza, corner pillars, street signs, bins, curbs
2. `02_cam_running.png` — Crisp running camera
3. `03_cam_car.png` — Clear third-person car view with street signs, benches, and distant train
4. `04_cam_motorcycle.png` — Clear motorcycle view with Ram Mandir & Chowk pillars
5. `05_cam_erickshaw.png` — Clear e-rickshaw view
6. `06_cam_airplane.png` — Clear runway airplane view
7. `07_cam_helicopter.png` — Clear helipad helicopter view
8. `08_cam_indoor.png` — Unobstructed indoor shop view
9. `09_cam_railway_station.png` — Clear platform view

---

## 5. Regression Suite (All Passed, Exit Code 0)
- `--auto-phase27-5-test`: PASS (`LOW 216.8`, `MEDIUM 93.8`, `HIGH 78.9` avg FPS)
- `--auto-phase27-test`: PASS (`14.3` avg FPS, `905` max draws, `83.8 MB`)
- `--auto-phase26-test`: PASS (`32.1` avg FPS, `705` max draws, `84.0 MB`)
- `--auto-phase25-test`: PASS (`56.1` avg FPS, `683` max draws, `84.2 MB`)
- `--auto-phase24-test`: PASS (`98.8` avg FPS, `639` max draws, `84.1 MB`)
- `--auto-phase23-test`: PASS (`239.3` avg FPS, `639` max draws, `84.1 MB`)
- `--auto-phase22-test`: PASS (`bal=710`, `683` max draws, `83.6 MB`)
- `--auto-phase21-test`: PASS (`17.0` avg FPS, `683` max draws, `83.6 MB`)
- `--auto-phase20-test`: PASS (`17.7` avg FPS, `683` max draws, `83.6 MB`)
- `--auto-phase19-test`: PASS (`12.2` avg FPS, `683` max draws, `83.6 MB`)
- `--auto-phase18-soak`: PASS (`74.5` avg FPS, `32.0` 1% low, `921` max draws, `1436` samples, `83.3 -> 84.8 MB`)
- `--auto-phase17-test`: PASS (`26.5` avg FPS, `708` max draws, `84.1 MB`)
- `--auto-phase16-test`: PASS (`70.5` avg FPS, `863` max draws, `score=250`)
- `--auto-phase15-test`: PASS (`147.3` avg FPS, `639` max draws, `84.0 MB`)
- `--auto-phase13-test`: PASS (`70.7` avg FPS, `863` max draws, `84.6 MB`)
- `--auto-phase14-test`: PASS (`133.1` avg FPS, `683` max draws, `83.8 MB`)
- `--auto-phase9-test`: PASS (`81.7` avg FPS, `703` max draws, `84.0 MB`)

---

## 6. Remaining Limitations
- Procedural primitive geometry and compact 64x64 / 128x128 textures are used instead of high-poly Blender assets to preserve 8 GB RAM / integrated Radeon Graphics performance.
- Compatibility renderer does not support `SSR`, `SDFGI`, `VoxelGI`, or volumetric raymarched clouds.
