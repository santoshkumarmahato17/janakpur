# Phase 07 Testing Report — JANAKPUR OPEN WORLD

**Date:** 2026-12-31  
**Test Command:** `Godot_v4.8-stable_win64_console.exe --path D:\JANAKPUR_OPEN_WORLD\Prototype\Janakpur_PC_Prototype -- --auto-phase7-test`

---

## 1. Automated Verification Results (Actual)

| # | Test Item | Status | Actual Output |
| :---: | :--- | :--- | :--- |
| 1 | **Vehicle Scene Loading & Spawning** | **PASS** | `PrototypeCar` instanced at `(18, 0.35, 3)` with `0` errors |
| 2 | **Player Entering Vehicle** | **PASS** | `TEST_VEHICLE_ENTER: true` |
| 3 | **Acceleration** | **PASS** | `TEST_VEHICLE_ACCEL_KMH: 38.16` |
| 4 | **Steering Left & Right** | **PASS** | `TEST_VEHICLE_STEER: true` |
| 5 | **Braking / Handbrake** | **PASS** | `TEST_VEHICLE_BRAKE: true` |
| 6 | **Reverse Movement** | **PASS** | `TEST_VEHICLE_REVERSE: true` |
| 7 | **Vehicle Collision (`ShopBlock_01`)** | **PASS** | `TEST_VEHICLE_COLLISION: true` |
| 8 | **Vehicle Camera Rotation** | **PASS** | `TEST_VEHICLE_CAM_ROT: true` |
| 9 | **Vehicle Reset (`R`)** | **PASS** | `TEST_VEHICLE_RESET: true` |
| 10 | **Player Exiting Vehicle** | **PASS** | `TEST_VEHICLE_EXIT: true` |
| 11 | **Player Movement After Exiting** | **PASS** | `TEST_POST_EXIT_PLAYER_MOVE: true` |
| 12 | **FPS & Frame Time** | **PASS** | `TEST_AVG_FPS: 400.0`, `TEST_LAST_FRAME_MS: 4.17 ms` |
| 13 | **RAM Usage** | **PASS** | `TEST_STATIC_MEM_MB: 59.9 MB`, `PEAK_GODOT_RAM_MB: 269.04 MB` |
| 14 | **Script Errors** | **PASS** | `0` errors in `STDERR` |

---

## 2. Manual Verification Required

Please open `Janakpur_PC_Prototype` in Godot 4.8 and press **F5** to manually verify:
1. Walking up to the car near Janak Chowk and seeing the `"Press [E] to Enter Vehicle"` prompt.
2. Driving with `W/A/S/D`, handbraking with `Space`, reversing with `S`, and resetting with `R` across the Candidate A roads and intersections.
3. Parking right next to a shop wall and pressing `E` to confirm safe-exit placement outside the wall.
4. Manual mouse-orbit and zoom feel in both on-foot and vehicle cameras.

**STOPPING HERE.** Waiting for your review and explicit approval before **Phase 8**.
