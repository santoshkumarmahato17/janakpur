# Phase 06 Testing Report — JANAKPUR OPEN WORLD

**Date:** 2026-12-31  
**Test Command:** `Godot_v4.8-stable_win64_console.exe --path D:\JANAKPUR_OPEN_WORLD\Prototype\Janakpur_PC_Prototype -- --auto-phase6-test`

---

## 1. Automated & Manual Verification Matrix

| # | Test Item | Status | Actual Evidence / Notes |
| :---: | :--- | :--- | :--- |
| 1 | **Project Startup** | **PASS** | Launched and completed automated run in `7.95 seconds` with exit code `0`. |
| 2 | **Terrain Visibility** | **MANUAL CHECK RECOMMENDED** | `Terrain/Ground800m` present in scene tree; automated run confirmed rendering without errors (`111` draw calls), visual look requires human F5 check. |
| 3 | **Road Layout** | **PASS (Structure) / MANUAL VISUAL** | `WORLD_COUNTS roads=10` verified in scene tree; visual alignment requires human F5 check. |
| 4 | **Landmark Visibility & Positioning** | **PASS** | `TEST_LANDMARKS_PRESENT: true` (JanakiMandir, VivahMandap, RamMandir, GangaSagar, DhanushSagar, JanakChowk all present & visible). |
| 5 | **Water Body Visibility** | **PASS (Structure) / MANUAL VISUAL** | `GangaSagar/WaterSurface` and `DhanushSagar/WaterSurface` built & visible in scene tree; visual look requires human F5 check. |
| 6 | **Player Movement Across Environment** | **PASS** | `TEST_PLAYER_MOVEMENT: true` (player ran >10m along `MainAvenue_EW` from Janak Chowk toward Janaki Mandir). |
| 7 | **Player Collision with Buildings** | **PASS** | `TEST_BUILDING_COLLISION: true` (collided cleanly with `ShopBlock_01`). |
| 8 | **Camera Collision & Config** | **PASS** | `TEST_CAMERA_CONFIG: true` (`SpringArm3D` active on `collision_mask = 1`, `Camera3D.current = true`). |
| 9 | **FPS & Frame Time** | **PASS** | `TEST_AVG_FPS: 430.8`, `TEST_LAST_FRAME_MS: 3.52 ms`. |
| 10 | **RAM Usage** | **PASS** | `TEST_STATIC_MEM_MB: 59.2 MB`, `PEAK_GODOT_RAM_MB: 268.45 MB`, `SYS_FREE_RAM_MB: 1,897.04 MB`. |
| 11 | **Script Errors** | **PASS** | `0` errors in `STDERR`. |

---

## 2. Manual Verification Required

Please open `D:\JANAKPUR_OPEN_WORLD\Tools\Godot\Godot_v4.8-stable_win64.exe`, load `Janakpur_PC_Prototype`, and press **F5** to visually inspect:
1. Overall look and proportions of **Janaki Mandir**, **Vivah Mandap**, **Ram Mandir**, **Ganga Sagar**, **Dhanush Sagar**, and **Janak Chowk**.
2. Walking on the raised sidewalks and pond *ghats*.
3. Camera collision pull-in when standing right next to a shop wall or temple plinth.

**STOPPING HERE.** Waiting for your review and explicit approval before beginning **Phase 7**.
