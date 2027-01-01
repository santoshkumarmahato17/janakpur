# PHASE 27 REPORT — ADVANCED SKY, ATMOSPHERE, LIGHTING & ENVIRONMENT VISUAL REALISM

**Project:** JANAKPUR OPEN WORLD  
**Engine:** Godot 4.8 Standard Edition (GDScript, Compatibility Renderer)  
**Hardware:** HP 255 G8 Notebook PC (AMD Ryzen 5 5500U, 8 GB DDR4 RAM, Integrated AMD Radeon Graphics)  

---

## 1. Backup Created
- `D:\JANAKPUR_OPEN_WORLD\Backups\Phase_27_PreVisualUpgrade\` (84 files verified).

---

## 2. Files Modified
1. **[day_night_manager.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/day_night_manager.gd)**:
   - Upgraded procedural cloud texture to a `128x128` 3-octave FBM-like pattern with softer feathered edges.
   - Added 3-layer parallax cloud system: `CloudLayer` (`y = 135m`), `CloudLayer_Upper` (`y = 185m`), and `CloudLayer_Cirrus` (`y = 240m`, High preset) with distinct UV scales and drift speeds (implemented as layered 2D cloud planes, **not** true volumetric raymarched clouds).
   - Added `NightMoon` (`SphereMesh`) and `NightStars` (`MultiMeshInstance3D`, 90 instanced stars in 1 draw call) with smooth evening/dawn alpha fades and weather-cloudiness attenuation.
   - Configured sky-contributed ambient lighting (`AMBIENT_SOURCE_SKY`, `ambient_light_sky_contribution = 0.65`) and atmospheric distance fog (`fog_density` & `fog_sky_affect`).
2. **[janakpur_materials.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/janakpur_materials.gd)**:
   - Added procedural water wave normal map (`_make_water_normal_tex`) with `mat_water.roughness = 0.07`, `metallic = 0.38`, `normal_scale = 0.32`.
   - Tuned PBR roughness/metallic consistency across `mat_janaki_white` (`0.58`), `mat_janaki_cream` (`0.64`), `mat_gold` (`metallic = 0.82`, `roughness = 0.22`), `mat_railing` (`metallic = 0.72`, `roughness = 0.42`), `mat_glass` (`metallic = 0.55`, `roughness = 0.08`), and dry/wet `mat_asphalt`.
3. **[weather_manager.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/weather_manager.gd)**:
   - Added camera-following `RainMistParticles` (active during `LIGHT_RAIN` / `HEAVY_RAIN`) and `EnvDustParticles` (subtle warm daytime motes during `CLEAR` / `CLOUDY`).
   - Added `set_particle_quality_scale(scale)` for `LOW` (`0.35x`), `MEDIUM` (`0.75x`), and `HIGH` (`1.0x`) presets.
4. **[settings_manager.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/save/settings_manager.gd)**:
   - Updated `apply_to_world()` for `LOW` / `MEDIUM` / `HIGH` presets: shadow toggle & max distance (`45m` / `90m` / `135m`), shadow biases, fog toggle, cloud layer visibility (`0` / `2` / `3` layers), and particle scaling.
5. **[main_test.tscn](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scenes/main_test.tscn)**:
   - Added `CityReflectionProbe` (`ReflectionProbe`, `update_mode = UPDATE_ONCE`, `size = Vector3(240, 60, 240)`, `enable_shadows = false`).
6. **[player_controller.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/player_controller.gd)** & **[benchmark_hud.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/benchmark_hud.gd)**:
   - Added `--auto-phase27-test` and `--auto-phase27-visuals` (10 screenshots in `Reports/Screenshots_Phase27/`).

---

## 3. Global Illumination & Reflection Limitations (Compatibility Renderer)
- **Global Illumination**: Godot 4's Compatibility renderer (OpenGL 3.3) does **not** support real-time `SDFGI` or `VoxelGI`, and static `LightmapGI` baking cannot cover procedurally generated runtime buildings. Sky-contributed hemisphere ambient lighting (`AMBIENT_SOURCE_SKY`) + warm night hub `OmniLight3D`s are used instead.
- **Reflections**: Screen Space Reflections (`SSR`) are **not** supported in Compatibility renderer. Reflections on water, glass, and wet asphalt use a lightweight `UPDATE_ONCE` `ReflectionProbe` plus PBR roughness/metallic tuning.
- **Clouds**: Multi-layered UV-scrolling procedural cloud planes are used for depth separation; true volumetric clouds are not supported in Compatibility renderer on integrated Radeon Graphics.

---

## 4. Automated Test & Performance Results

### Phase 27 Automated Verification (`--auto-phase27-test`)
- `P27_SKY_CLOUDS_PROBE_OK: true`
- `P27_CLOUD_MOVEMENT_OK: true`
- `P27_DAYNIGHT_MOON_OK: true`
- `P27_SHADOWS_OK: true`
- `P27_WEATHER_FOG_OK: true`
- `P27_WATER_PBR_OK: true`
- `P27_PARTICLES_OK: true`
- `P27_PRESETS_SAVE_OK: true`
- **Performance:** `P27_AVG_FPS: 9.7` (1.4s run including startup `ReflectionProbe` bake & preset switches) | `P27_MAX_DRAWS: 869` | `P27_LAST_FRAME_MS: 78.70 ms` | `P27_STATIC_MEM_MB: 83.5 MB`

### Regression Suite (All Passed, Exit Code 0)
- `--auto-phase26-test`: PASS (`23.0` avg FPS, `672` max draws, `83.5 MB`)
- `--auto-phase25-test`: PASS (`30.7` avg FPS, `650` max draws, `83.6 MB`)
- `--auto-phase24-test`: PASS (`63.4` avg FPS, `605` max draws, `83.9 MB`)
- `--auto-phase23-test`: PASS (`169.9` avg FPS, `605` max draws, `83.5 MB`)
- `--auto-phase22-test`: PASS (`bal=710`, `650` max draws, `83.4 MB`)
- `--auto-phase21-test`: PASS (`11.7` avg FPS, `650` max draws, `83.4 MB`)
- `--auto-phase20-test`: PASS (`9.6` avg FPS, `650` max draws, `83.4 MB`)
- `--auto-phase19-test`: PASS (`8.2` avg FPS, `650` max draws, `83.4 MB`)
- `--auto-phase18-soak`: PASS (`52.9` avg FPS, `885` max draws, `1023` samples, `83.0 -> 84.3 MB`)
- `--auto-phase17-test`: PASS (`19.1` avg FPS, `679` max draws, `83.5 MB`)
- `--auto-phase16-test`: PASS (`31.9` avg FPS, `835` max draws, `score=250`)
- `--auto-phase15-test`: PASS (`96.0` avg FPS, `605` max draws, `83.7 MB`)
- `--auto-phase13-test`: PASS (`53.0` avg FPS, `826` max draws, `83.7 MB`)
- `--auto-phase14-test`: PASS (`45.9` avg FPS, `650` max draws, `83.9 MB`)
- `--auto-phase9-test`: PASS (`53.0` avg FPS, `670` max draws, `83.8 MB`)

---

## 5. Visual Verification (`Reports/Screenshots_Phase27/`)
All 10 screenshots captured via `--auto-phase27-visuals` and inspected:
1. `01_clear_daytime_sky.png`
2. `02_morning_sky.png`
3. `03_sunset_sky.png`
4. `04_night_sky.png`
5. `05_cloud_layers.png`
6. `06_janaki_mandir_day.png`
7. `07_janaki_mandir_night.png`
8. `08_dhanush_sagar_water.png`
9. `09_wet_road_rain.png`
10. `10_railway_station_night.png`
