# Phase 12 Dynamic Day/Night Cycle & Weather Report — JANAKPUR OPEN WORLD

**Date:** 2027-01-01  
**Phase:** Phase 12 — Dynamic Day/Night Cycle & Weather System  
**Renderer:** Godot 4.8 Standard Edition — Compatibility (`gl_compatibility`)  
**Hardware:** HP 255 G8 (AMD Ryzen 5 5500U, 8 GB RAM, Integrated AMD Radeon Graphics)

---

## 1. Backup & Files Created / Modified

- **Backup Created:** `D:\JANAKPUR_OPEN_WORLD\Backups\Phase_12_PreWeather\` (`main_test.tscn`, `janakpur_materials.gd`, `janakpur_world_builder.gd`, `benchmark_hud.gd`).
- **Created:**
  - `scripts/day_night_manager.gd` — 24-hour dynamic day/night cycle (`day_duration_seconds = 1200.0` = 20 real-world minutes, configurable `time_speed_multiplier`), 7 smooth stages (`SUNRISE`, `MORNING`, `NOON`, `AFTERNOON`, `SUNSET`, `EVENING`, `NIGHT`), automatic streetlight & hub-light activation (`18:15–06:00`).
  - `scripts/weather_manager.gd` — 4 weather states (`CLEAR`, `CLOUDY`, `LIGHT_RAIN`, `HEAVY_RAIN`), smooth `cloudiness` and `wetness` transitions, camera-following `CPUParticles3D` rain (`220` / `420` streaks), and wet-road/pond material adjustments.
  - `Reports/Screenshots_Phase12/` — 8 rendered inspection screenshots.
- **Modified:**
  - `scripts/janakpur_materials.gd` & `scripts/janakpur_world_builder.gd` — Added `mat_lamp_bulb` for streetlights so bulbs glow warm amber at night without affecting gold temple spires.
  - `scenes/main_test.tscn` — Added `WeatherManager` and `DayNightManager` nodes.
  - `scripts/player_controller.gd` & `scripts/benchmark_hud.gd` — Added Time/Weather HUD readout, dev debug hotkeys (`F6`: Time Preset, `F7`: Cycle Weather, `F8`: Auto-Advance), `--auto-phase12-test`, and `--auto-phase12-visuals`.

---

## 2. Implementation Details

- **Day/Night Lighting:** Smoothly interpolates `DirectionalLight3D` pitch/yaw/color/energy, `ProceduralSkyMaterial` top/horizon/ground colors, and `WorldEnvironment` ambient light across 10 ordered 24-hour keyframes.
- **Nighttime City Lighting:**
  - `JMats.mat_lamp_bulb.emission_enabled` turns on automatically between `18:15` and `06:00`.
  - 3 lightweight, shadowless `OmniLight3D` hub lights (`Janak Chowk`, `Janaki Mandir Plaza`, `Ram Mandir`, `omni_range = 42m`) fade on at night so key landmarks remain recognizable without creating dozens of expensive real-time lights.
  - Vehicle headlights, taillights, brake lights, and reverse lights remain functional.
- **Rain & Wet Roads:**
  - `CPUParticles3D` (`RainParticles`) follows the active camera (`+14m` Y), keeping particle count low (`220–420`).
  - Wetness smoothly transitions `JMats.mat_asphalt` roughness (`0.92 → 0.28`), metallic (`0.0 → 0.16`), and albedo darkening (`1.0 → 0.62`), and adjusts `JMats.mat_water` for stormy skies.

---

## 3. Visual Inspection (8 Actual Screenshots)

All 8 views in `D:\JANAKPUR_OPEN_WORLD\Reports\Screenshots_Phase12\` were rendered and visually inspected:
1. `01_sunrise_janaki_mandir.png` — Warm golden sunrise & long shadows across Janaki Mandir and Vivah Mandap.
2. `02_noon_main_avenue.png` — Bright midday sun over Main Avenue & Janak Chowk.
3. `03_sunset_janak_chowk.png` — Coral-amber sunset sky over Janak Chowk.
4. `04_night_janaki_mandir.png` — Moonlight & warm hub illumination on Janaki Mandir entrance.
5. `05_night_market_street.png` — Glowing streetlight heads & distant vehicle lights along market street.
6. `06_clear_dhanush_sagar.png` — Clear sky & blue water at Dhanush Sagar.
7. `07_light_rain_main_avenue.png` — Overcast sky, rain streaks, and darkened wet asphalt.
8. `08_heavy_rain_ganga_sagar.png` — Stormy sky, rain streaks, and darker stormy water at Ganga Sagar.

---

## 4. Automated Test & Performance Comparison (Actual)

- **Phase 12 Day/Night & Weather (`--auto-phase12-test`):**
  - `P12_SUNRISE_OK: true`, `P12_NOON_OK: true`, `P12_SUNSET_OK: true`, `P12_NIGHT_STREETLIGHTS_OK: true`, `P12_RAIN_WET_ROAD_OK: true (dry=0.92 wet=0.28)`, `0` errors.
  - **`136.8 FPS` avg**, `323` max draw calls, `67.6 MB` static RAM, `658.25 MB` peak RAM.
- **Traffic Regression (`--auto-phase9-test`):** 10/10 PASS, `0` errors — **`193.6 FPS` avg**, `342` max draw calls, `67.3 MB` static RAM, `630.67 MB` peak RAM *(vs. Phase 11: `188.5 FPS`, `373` draws)*.
- **Player & Vehicle Regression (`--auto-phase95-gameplay`):** 8/8 PASS, `0` errors — **`133.3 FPS` avg**, `435` max draw calls, `67.7 MB` static RAM, `630.67 MB` peak RAM *(vs. Phase 11: `140.7 FPS`, `432` draws)*.

---

## 5. Known Limitations

- Rain audio is not included (per Phase 12 no-external-download rules and no existing audio files in `Assets/Audio/`).
- Driving physics remain dry-grip (slippery rain physics excluded per Phase 12 scope).
