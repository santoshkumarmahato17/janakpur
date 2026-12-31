# Phase 08 Testing Report — JANAKPUR OPEN WORLD

**Date:** 2026-12-31  
**Test Command:** `Godot_v4.8-stable_win64_console.exe --path D:\JANAKPUR_OPEN_WORLD\Prototype\Janakpur_PC_Prototype -- --auto-phase8-test`

---

## 1. Automated Verification Results (Actual)

| # | Test Item | Status | Actual Output |
| :---: | :--- | :--- | :--- |
| 1 | **NPC Scene Loading & Spawning** | **PASS** | `TEST_NPC_COUNT: 10` (within 8–12 target) |
| 2 | **NPC Walking & Route Following** | **PASS** | `TEST_NPC_WALKING: true` |
| 3 | **NPC Turning** | **PASS** | `TEST_NPC_TURNING: true` |
| 4 | **NPC Procedural Animation** | **PASS** | `TEST_NPC_ANIMATION: true` |
| 5 | **NPC Waiting Behavior** | **PASS** | `TEST_NPC_WAITING: true` |
| 6 | **NPC Player Interaction (`E`)** | **PASS** | `TEST_NPC_INTERACTION: true` |
| 7 | **Interaction Disabled While Driving** | **PASS** | `TEST_DRIVING_NO_INTERACT: true` |
| 8 | **NPC Despawning / Deactivation** | **PASS** | `TEST_NPC_DESPAWN: true (active_far=0)` |
| 9 | **Building & Pond Boundary Safety** | **PASS** | `TEST_BOUNDARY_SAFETY: true` |
| 10 | **FPS & Frame Time** | **PASS** | `TEST_AVG_FPS: 395.1`, `TEST_LAST_FRAME_MS: 3.84 ms` |
| 11 | **RAM Usage** | **PASS** | `TEST_STATIC_MEM_MB: 60.6 MB`, `PEAK_GODOT_RAM_MB: 268.6 MB` |
| 12 | **Script Errors** | **PASS** | `0` errors in `STDERR` |

---

## 2. Manual Verification Required

Please open `Janakpur_PC_Prototype` in Godot 4.8 and press **F5** to manually verify:
1. Visual appearance of the 10 procedural pedestrians walking along Janak Chowk sidewalks, Janaki Mandir plaza, and pond ghats.
2. Walking up to an NPC, pressing `E` to read their greeting, and pressing `E` / walking away to close it.
3. Confirming `E` still enters/exits `PrototypeCar` cleanly without triggering NPC dialogue while driving.

**STOPPING HERE.** Waiting for your review and explicit approval before **Phase 9**.
