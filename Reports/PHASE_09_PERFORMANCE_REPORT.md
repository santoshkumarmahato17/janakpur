# Phase 09 Performance Report — JANAKPUR OPEN WORLD

**Date:** 2026-12-31  
**Hardware:** HP 255 G8 (AMD Ryzen 5 5500U, 8 GB DDR4 3200 MHz, Integrated AMD Radeon Graphics)  
**Renderer:** `gl_compatibility` (1280×720 windowed, VSync Off)

---

## 1. Actual Measured Performance Comparison

| Metric | Phase 8 (City + Car + 10 NPCs) | Phase 9 (+ 5 AI Traffic + 2 Signals) | Delta |
| :--- | :--- | :--- | :--- |
| **Average FPS** | `395.1 FPS` | **`393.5 FPS`** | `-1.6 FPS` (negligible impact) |
| **Last Frame Time** | `3.84 ms` | **`5.15 ms`** | `+1.31 ms` |
| **Max Draw Calls** | `119` | **`159`** | `+40` draw calls (well within 300–500 budget) |
| **Godot Static Memory** | `60.6 MB` | **`61.4 MB`** | `+0.8 MB` |
| **Peak Godot Process RAM (`WorkingSet64`)** | `268.60 MB` | **`274.05 MB`** | `+5.45 MB` (`1,279.70 MB` free system RAM) |
| **GPU % & Thermals** | `NOT MEASURED` | `NOT MEASURED` | Requires manual Task Manager check |

---

## 2. Optimization Techniques Applied

- **Single `RayCast3D` per AI vehicle** (no all-to-all vehicle distance loops).
- **Shared body & cabin materials** across Sedan, Hatchback, and Delivery types.
- **Distance-throttled wheel/light visual updates** (`<= 120m`) and **deactivation beyond `260m`**.
- **Capped `max_active_traffic = 5`** to protect 8 GB shared RAM and integrated Radeon GPU.
