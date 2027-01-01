# Phase 21 Visual Quality, Lighting & Graphics Polish Report — JANAKPUR OPEN WORLD

**Date:** 2027-01-01  
**Phase:** Phase 21 — Visual Quality, Lighting & Graphics Polish  
**Renderer:** Godot 4.8 Standard Edition — Compatibility (`gl_compatibility`)  
**Hardware:** HP 255 G8 (AMD Ryzen 5 5500U, 8 GB RAM, Integrated AMD Radeon Graphics)

---

## 1. Initial Visual Audit & Backup

- **Backup Created:** `D:\JANAKPUR_OPEN_WORLD\Backups\Phase_21_PreVisualPolish\` (`57` files).
- **Identified Visual Weaknesses:**
  - Flat sky with no cloud layer, default `ProceduralSkyMaterial` curves, and no atmospheric distance fog.
  - Flat single-color `Ground800m` terrain and untextured plaster/brick walls on landmarks, shops, and houses.
  - Dark unlit building windows at night (`mat_glass` had no nighttime emission).

---

## 2. Files Created & Modified

| File | Improvements |
| :--- | :--- |
| `scripts/janakpur_materials.gd` | Added `mat_terrain` (64×64 triplanar Terai soil/grass noise texture), textured `mat_narrow_road`, `mat_janaki_white`, `mat_janaki_cream`, `mat_brick_red`, `shop_wall_mats`, and `res_wall_mats`. Refined PBR roughness/metallic on `mat_water` (`0.09`/`0.32`), `mat_gold` (`0.24`/`0.78`), and `mat_glass` (`0.08`/`0.55` + warm amber night emission). |
| `scripts/janakpur_world_builder.gd` | Applied `JMats.mat_terrain` to `Ground800m`. |
| `scripts/day_night_manager.gd` | Tuned `ProceduralSkyMaterial` (`sky_curve = 0.22`, `ground_curve = 0.08`, `sun_angle_max = 12.0`), added single-draw-call `CloudLayer` (`2400×2400m` procedural alpha clouds drifting and tinted by time/weather), enabled subtle `Environment` distance fog (`0.0011–0.0028` synced to horizon color), repositioned Janaki Mandir night hub light (`(-179, 10, -70)`), and toggled `JMats.mat_glass.emission_enabled` at night. |
| `scripts/third_person_camera.gd` | Increased `follow_smoothness` (`14.0`) and `rotation_smoothness` (`18.0`) for smoother orbiting. |
| `scripts/save/settings_manager.gd` | Wired `quality_preset` (`Low`/`Medium`/`High`) to toggle `Environment.fog_enabled` and `CloudLayer.visible` in addition to shadows, render scale, and view distance. |
| `scripts/benchmark_hud.gd` & `scripts/player_controller.gd` | Added `--auto-phase21-test` and `--auto-phase21-visuals` (10 required screenshots). |

---

## 3. Visual Inspection (`Reports/Screenshots_Phase21/`)

All 10 screenshots were captured and inspected:
1. `01_janaki_mandir_day.png` — Janaki Mandir & Vivah Mandap with textured plaza, crisp shadows, and seamless sky clouds.
2. `02_janaki_mandir_sunset.png` — Warm golden-coral sunset lighting and tinted clouds.
3. `03_janaki_mandir_night.png` — Nighttime facade illumination and warm amber window glow on Janaki Mandir & nearby shops.
4. `04_janak_chowk_day.png` — Janak Chowk plaza, monument, textured roads, traffic, and pedestrians.
5. `05_dhanush_sagar_ghats.png` — Dhanush Sagar water surface, stone ghats, railings, and Ganga Sagar in the distance.
6. `06_market_streets.png` — Market shops, awnings, sidewalks, and Main Avenue.
7. `07_residential_streets.png` — Residential houses with textured concrete walls, balconies, and Ram Mandir in the background.
8. `08_rainy_street.png` — `HEAVY_RAIN` with wet asphalt specular highlights, overcast clouds, and rain streaks.
9. `09_sedan_and_moto.png` — Sedan, E-Rickshaw, and pedestrian with umbrella at Janak Chowk crosswalk.
10. `10_third_person_player.png` — Third-person player view facing Janak Chowk.

---

## 4. Automated Test & Regression Results (Actual)

- **Phase 21 Visual & Preset Test (`--auto-phase21-test`):**
  - `P21_LANDMARKS_OK: true`, `P21_SKY_CLOUDS_FOG_OK: true`, `P21_NIGHT_GLOW_OK: true`, `P21_PRESETS_LOW_HIGH_OK: true`, `0` script errors (`518` max draws, `76.1 MB` static RAM).

### All 11 Regression Suites After Phase 21 (All `0` Script Errors)

| Test Suite | Avg FPS | Max Draws | Last Frame (ms) | Static RAM | Status |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `--auto-phase20-test` (Audio) | `16.7` | `518` | `46.33` | `76.1 MB` | PASS |
| `--auto-phase19-test` (Save/Load) | `59.7` | `518` | `15.07` | `76.1 MB` | PASS |
| `--auto-phase18-soak` (Extended Soak) | `158.9` | `776` | `3.72` | `75.9 -> 77.1 MB` | PASS (`1% low: 88.0`) |
| `--auto-phase17-test` (Map/GPS) | `74.3` | `542` | `7.21` | `76.2 MB` | 9/9 PASS |
| `--auto-phase16-test` (Missions) | `128.6` | `675` | `9.97` | `76.7 MB` | 8/8 PASS |
| `--auto-phase15-test` (Police/Wanted) | `197.4` | `476` | `9.11` | `76.2 MB` | 8/8 PASS |
| `--auto-phase9-test` (Traffic AI) | `199.6` | `538` | `8.01` | `76.5 MB` | 10/10 PASS |
| `--auto-phase13-test` (Moto/E-Rickshaw) | `205.0` | `708` | `8.42` | `76.9 MB` | 11/11 PASS |
| `--auto-phase14-test` (Pedestrians) | `129.9` | `518` | `79.40` | `76.6 MB` | 8/8 PASS |
| `--auto-phase12-test` (Day/Night/Rain) | `110.3` | `518` | `8.79` | `76.5 MB` | 5/5 PASS |
| `--auto-phase95-gameplay` (Car Drive) | `156.8` | `759` | `28.96` | `76.7 MB` | 8/8 PASS |

---

## 5. Known Limitations & Final Status

- Clouds are a single lightweight unshaded procedural plane (`1` draw call) rather than volumetric raymarched clouds, preserving Compatibility renderer performance on integrated Radeon graphics.
- Global illumination and screen-space reflections are not used due to Compatibility renderer and integrated GPU limits.
- **Final Status:** Phase 21 is complete, visually verified across all 10 screenshots, and passes all 12 automated test suites with `0` script errors.
