# Phase 04 Prototype Report — JANAKPUR OPEN WORLD

**Date:** 2026-12-31  
**Phase:** Phase 4 — Godot 4 Setup and First PC Benchmark  
**Project Path:** `D:\JANAKPUR_OPEN_WORLD\Prototype\Janakpur_PC_Prototype`  
**Status:** Complete (Awaiting User Approval for Phase 5)

---

## 1. Prototype Scene & Architecture Created

Built a minimal, clean GDScript 3D project using **Godot 4.8 Standard Edition** and the **Compatibility (`gl_compatibility`)** renderer:

- `project.godot` — `1280×720` window, VSync off for benchmarking, MSAA off, `1024px` directional shadow limit, WASD/Arrow + Space + Shift input map.
- `scenes/main_test.tscn`:
  - `Ground800m` (`StaticBody3D` + `800m × 800m` flat ground plane).
  - `Roads` (`MainRoadEW` and `MainRoadNS` — `500m × 12m` visual road strips).
  - `GreyboxCity` (lightweight placeholder blocks for **Janaki Mandir**, **Ram Mandir**, 3 shop blocks, and flat blue water planes for **Ganga Sagar** and **Dhanush Sagar**).
  - `SunLight` (`DirectionalLight3D` with conservative `70m` orthogonal shadow distance) + `WorldEnvironment` (`ProceduralSkyMaterial`, no bloom/SSAO/SSR/volumetric fog).
  - `Player` (`CharacterBody3D` + `CapsuleShape3D` + `CameraPivot` + `SpringArm3D` + `Camera3D`).
  - `BenchmarkHUD` (`CanvasLayer` + `Label` showing live FPS, frame time, static RAM, and draw calls).
- `scripts/player_controller.gd` — Third-person movement (walk, sprint, jump, mouse look, `Esc` mouse toggle) plus `--auto-bench` mode for automated testing.
- `scripts/benchmark_hud.gd` — Live on-screen performance overlay and automated benchmark sampler.

---

## 2. Issues Found & Resolved During Phase 4

- **GDScript 4.8 Strict Type Inference Error:** During the first automated run, `benchmark_hud.gd` failed to parse on `var avg := total / max(1, _fps_samples.size())` because `max()` returns `Variant`. Fixed by explicitly typing `var avg: float = total / float(maxi(1, _fps_samples.size()))`. Re-ran cleanly with **0 errors**.

---

## 3. Validation Summary

| Check | Result | Notes |
| :--- | :--- | :--- |
| **Godot 4.8 Portable Installed** | **PASS** | `D:\JANAKPUR_OPEN_WORLD\Tools\Godot\Godot_v4.8-stable_win64.exe` (Valid signature) |
| **Prototype Project Opens in Editor** | **PASS** | Opened, imported, rendered 180 frames, exited cleanly (`870.93 MB` peak RAM) |
| **3D Scene Runs & Player Moves** | **PASS** | Automated `--auto-bench` walk/pan ran cleanly at `436.0 FPS` avg (`255.35 MB` peak RAM) |
| **Phase 1–3 Documents Untouched** | **PASS** | Verified no modifications outside Phase 4 scope |

---

## 4. Recommended Next Step

**STOPPING HERE.** Please open `D:\JANAKPUR_OPEN_WORLD\Tools\Godot\Godot_v4.8-stable_win64.exe`, load `D:\JANAKPUR_OPEN_WORLD\Prototype\Janakpur_PC_Prototype`, and press **F5** to test walking around with **WASD + Mouse** yourself.

When you are ready, please explicitly approve moving to **Phase 5** (e.g., expanding the Candidate A real-geography road/landmark greybox layout and adding FPP/TPP camera toggle + basic vehicle prototype).
