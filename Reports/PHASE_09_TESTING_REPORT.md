# Phase 09 Testing Report — JANAKPUR OPEN WORLD

**Date:** 2026-12-31  
**Test Command:** `Godot_v4.8-stable_win64_console.exe --path D:\JANAKPUR_OPEN_WORLD\Prototype\Janakpur_PC_Prototype -- --auto-phase9-test`

---

## 1. Automated Verification Results (Actual)

| # | Test Item | Status | Actual Output |
| :---: | :--- | :--- | :--- |
| 1 | **Traffic Scene Loading & Spawning** | **PASS** | `TEST_TRAFFIC_COUNT: 5` (within 4–6 target) |
| 2 | **Straight-Road Movement & Waypoints** | **PASS** | `TEST_TRAFFIC_MOVE: true` |
| 3 | **Turning at Road Corner** | **PASS** | `TEST_TRAFFIC_TURN: true` |
| 4 | **Traffic Signal RED Stop** | **PASS** | `TEST_SIGNAL_RED_STOP: true` |
| 5 | **Traffic Signal GREEN Resume** | **PASS** | `TEST_SIGNAL_GREEN_GO: true` |
| 6 | **Obstacle Detection & Stop** | **PASS** | `TEST_OBSTACLE_STOP: true` |
| 7 | **Player Vehicle (`PrototypeCar`) Blocking** | **PASS** | `TEST_PLAYER_CAR_BLOCK: true` |
| 8 | **Pedestrian Blocking & Safety** | **PASS** | `TEST_PEDESTRIAN_BLOCK: true` |
| 9 | **Stuck Vehicle Recovery** | **PASS** | `TEST_STUCK_RECOVERY: true` |
| 10 | **Traffic Despawning** | **PASS** | `TEST_TRAFFIC_DESPAWN: true (active_far=0)` |
| 11 | **FPS & Frame Time** | **PASS** | `TEST_AVG_FPS: 393.5`, `TEST_LAST_FRAME_MS: 5.15 ms` |
| 12 | **RAM Usage** | **PASS** | `TEST_STATIC_MEM_MB: 61.0–61.4 MB`, `PEAK_GODOT_RAM_MB: 274.05 MB` |
| 13 | **Script Errors** | **PASS** | `0` errors in `STDERR` |

---

## 2. Manual Verification Required

Please open `Janakpur_PC_Prototype` in Godot 4.8 and press **F5** to manually verify:
1. Watching Sedan, Hatchback, and Delivery AI vehicles drive along `MainAvenue_EW` and the `PondRoad` loop.
2. Watching vehicles stop for Red/Yellow lights at `Signal_JanakiApproach` (`-135, 0`) and `Signal_PondRingWest` (`45, 0`).
3. Driving `PrototypeCar` alongside AI traffic, parking in front of an AI vehicle to see it brake, and confirming walking/NPC dialogue still work cleanly.

**STOPPING HERE.** Waiting for your review and explicit approval before **Phase 10**.
