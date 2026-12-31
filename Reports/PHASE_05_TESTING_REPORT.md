# Phase 05 Testing Report — JANAKPUR OPEN WORLD

**Date:** 2026-12-31  
**Phase:** Phase 5 — Player Controller and Camera Systems  
**Test Command:** `Godot_v4.8-stable_win64_console.exe --path D:\JANAKPUR_OPEN_WORLD\Prototype\Janakpur_PC_Prototype -- --auto-phase5-test`  
**Renderer:** `gl_compatibility` (OpenGL 3.3.0 Core Profile on AMD Radeon Graphics)

---

## 1. Functional Verification Results (Actual Automated Run)

| Test Case | Result | Actual Measured Output |
| :--- | :--- | :--- |
| **Walking (`WASD`)** | **PASS** | `TEST_WALK_SPEED: 5.50 m/s` |
| **Running (`Shift`)** | **PASS** | `TEST_RUN_SPEED: 9.50 m/s` |
| **Jumping & Gravity (`Space`)** | **PASS** | `TEST_JUMP_DETECTED: true` (leaves ground, falls back to floor) |
| **Building Collision (`ShopBlock_01`)** | **PASS** | `TEST_BUILDING_COLLISION: true` (`get_slide_collision` registered) |
| **Camera Rotation** | **PASS** | `TEST_CAMERA_ROTATION: true` |
| **Camera Distance Adjustment** | **PASS** | `TEST_CAMERA_DISTANCE: true` |
| **Script / Scene Errors** | **PASS** | `0` errors in `STDERR` |

---

## 2. Performance & Memory Measurements (Actual)

| Metric | Actual Measured Value |
| :--- | :--- |
| **Test Duration** | `8.98 seconds` |
| **Average FPS (1280×720, VSync Off)** | **`445.3 FPS`** |
| **Last Frame Time** | `3.82 ms` |
| **Godot Static Memory (`MEMORY_STATIC`)** | `57.9 MB` |
| **Peak Godot Process RAM (`WorkingSet64`)** | **`261.66 MB`** |
| **System Free RAM After Run** | `1,632.36 MB` (~`1.59 GB` free) |
| **Manual Human Mouse-Look Feel** | `NOT MEASURED` (automated test only; ready for your manual F5 playtest) |

---

## 3. Validation & Next Step

All Phase 5 movement, camera, collision, animation-hook, and performance checks passed cleanly on the HP 255 G8. Phase 1–4 reports remain untouched.

**STOPPING HERE.** Please open `Janakpur_PC_Prototype` in Godot 4.8 and press **F5** to test walking, running, jumping, mouse camera rotation, mouse-wheel zoom, and `Esc` cursor release yourself. Wait for your explicit approval before starting **Phase 6**.
