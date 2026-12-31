# Phase 06 Performance Report — JANAKPUR OPEN WORLD

**Date:** 2026-12-31  
**Hardware:** HP 255 G8 (AMD Ryzen 5 5500U, 8 GB DDR4 3200 MHz, Integrated AMD Radeon Graphics)  
**Renderer:** `gl_compatibility` (OpenGL 3.3.0 Core Profile)  
**Resolution:** `1280×720` windowed (VSync Off)

---

## 1. Actual Measured Performance (Phase 6 Prototype)

| Metric | Phase 4 Baseline (Minimal) | Phase 6 Actual (Full Candidate A Greybox) | Notes |
| :--- | :--- | :--- | :--- |
| **Average FPS** | `436.0 FPS` | **`430.8 FPS`** | Nearly identical despite adding 6 landmarks, 10 roads, 24 buildings/walls, and 22 street-furniture nodes. |
| **Last Frame Time** | `9.02 ms` (min) | **`3.52 ms`** | Well under the `16.67 ms` (60 FPS) and `33.33 ms` (30 FPS) budgets. |
| **Max Draw Calls** | `15` | **`111`** | Comfortably below our `300–500` draw-call target. |
| **Godot Static Memory** | `57.5 MB` | **`59.2 MB`** | Only `+1.7 MB` increase for the entire city layout. |
| **Peak Godot Process RAM (`WorkingSet64`)** | `255.35 MB` | **`268.45 MB`** | Only `+13.1 MB` increase; leaves `1,897.04 MB` (~`1.85 GB`) free system RAM. |
| **GPU % & Thermals** | `NOT MEASURED` | `NOT MEASURED` | Requires manual Task Manager / Radeon overlay observation. |

---

## 2. Optimization Techniques Applied

1. **Shared `StandardMaterial3D` Pool:** Only `18` material instances are created in `_init_shared_materials()` and reused across every road, building, ghat, and landmark.
2. **Zero Extra Dynamic Lights:** Streetlamps use geometry only; the entire scene uses 1 `DirectionalLight3D` (`85m` shadow distance) + ambient sky light.
3. **Lightweight Water:** Ponds use simple low-roughness colored `BoxMesh` surfaces with zero real-time reflections or refraction passes.
4. **Selective Collision:** Visual-only details (road strips, lamp posts, tree canopies, upper dome caps) skip `StaticBody3D` physics shapes to keep physics overhead minimal.
