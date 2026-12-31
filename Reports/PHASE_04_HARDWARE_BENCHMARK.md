# Phase 04 Hardware Benchmark Report — JANAKPUR OPEN WORLD

**Date:** 2026-12-31  
**Hardware:** HP 255 G8 (AMD Ryzen 5 5500U, 8 GB DDR4 3200 MHz, Integrated AMD Radeon Graphics)  
**Project:** `D:\JANAKPUR_OPEN_WORLD\Prototype\Janakpur_PC_Prototype`  
**Renderer:** `gl_compatibility` (`OpenGL API 3.3.0 Core Profile Context 22.20.44.08.221202 - Compatibility - Using Device: ATI Technologies Inc. - AMD Radeon(TM) Graphics`)

> **Rule:** Every number below is an **actual measurement** from this session. Anything not directly instrumented is marked **`NOT MEASURED`**.

---

## 1. Runtime 3D Benchmark (`--auto-bench`, 1280×720 Windowed, VSync Off)

The prototype ran an automated 6.5-second walk-and-camera-pan test inside the `800m × 800m` greybox scene (`main_test.tscn`).

| Metric | Actual Measured Value |
| :--- | :--- |
| **Total Run Duration** | `8.5 seconds` (clean exit, `0` errors) |
| **Average FPS (10 samples, t=1.5s–6.0s)** | **`436.0 FPS`** |
| **FPS Sample Range** | `349 FPS` (initial sample) to `462 FPS` |
| **Frame Time Range** | `9.02 ms` – `55.86 ms` |
| **Draw Calls per Frame** | `13 – 15` |
| **Godot Static Memory (`MEMORY_STATIC`)** | `57.5 MB` |
| **Peak Godot Process RAM (`WorkingSet64`)** | **`255.35 MB`** |
| **Peak Godot CPU Time** | `12.98 s` (across 8.5s wall time) |
| **System Free RAM After Run** | `1,975.73 MB` (~`1.93 GB` free) |
| **GPU % Utilization** | `NOT MEASURED` (requires Task Manager / Radeon overlay) |
| **CPU / GPU Temperature** | `NOT MEASURED` |

---

## 2. Godot Editor Benchmark (`--editor --quit-after 180`)

Tested launching the full Godot 4.8 Editor, importing `Janakpur_PC_Prototype`, rendering 180 editor frames, and exiting cleanly.

| Metric | Actual Measured Value |
| :--- | :--- |
| **Editor Launch + Import + 180 Frames Duration** | `11.51 seconds` (`0` errors) |
| **Peak Editor Process RAM (`WorkingSet64`)** | **`870.93 MB`** |
| **System Free RAM During/After Editor Run** | `1,945.34 MB` (~`1.90 GB` free) |
| **Interactive Editor UI Responsiveness** | `NOT MEASURED` (automated `--quit-after 180` run; no human mouse drag tested) |

---

## 3. Conclusions & Hardware Headroom

1. **RAM Headroom Is Healthy:** Even with the full Godot 4.8 Editor open, Godot used **`870.93 MB`** (~0.85 GB) and left ~`1.90 GB` of physical RAM free on your 8 GB laptop. Running the game alone used only **`255.35 MB`**.
2. **Integrated GPU Performance Is Strong for Greybox:** With the **Compatibility (OpenGL 3.3)** renderer and conservative settings, the `800m × 800m` greybox scene averaged **`436.0 FPS`** with only `13–15` draw calls. This gives us massive headroom before we add real roads, buildings, traffic, and NPCs in later phases.
3. **Important Caveat:** Interactive human playtest (manual WASD + mouse look + watching Task Manager GPU %) should still be done by you directly when you open the project, since automated runs did not sample GPU % or thermals.
