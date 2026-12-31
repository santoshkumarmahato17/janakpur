# Phase 07 Performance Report — JANAKPUR OPEN WORLD

**Date:** 2026-12-31  
**Hardware:** HP 255 G8 (AMD Ryzen 5 5500U, 8 GB DDR4 3200 MHz, Integrated AMD Radeon Graphics)  
**Renderer:** `gl_compatibility` (1280×720 windowed, VSync Off)

---

## 1. Actual Measured Performance Comparison

| Metric | Phase 6 (On-Foot City) | Phase 7 (City + Drivable Vehicle) | Delta |
| :--- | :--- | :--- | :--- |
| **Average FPS** | `430.8 FPS` | **`400.0 FPS`** | `-30.8 FPS` (still >6× above 60 FPS) |
| **Last Frame Time** | `3.52 ms` | **`4.17 ms`** | `+0.65 ms` |
| **Max Draw Calls** | `111` | **`120`** | `+9` draw calls for chassis, cabin, 4 wheels, 4 lights |
| **Godot Static Memory** | `59.2 MB` | **`59.9 MB`** | `+0.7 MB` |
| **Peak Godot Process RAM (`WorkingSet64`)** | `268.45 MB` | **`269.04 MB`** | `+0.59 MB` (`1,404.29 MB` free system RAM) |
| **GPU % & Thermals** | `NOT MEASURED` | `NOT MEASURED` | Requires manual Task Manager check |

---

## 2. Optimization Summary

- Replacing `VehicleBody3D` with `CharacterBody3D` eliminated rigid-body wheel raycast solver overhead and physics jitter.
- Reused `third_person_camera.gd` and kept vehicle geometry to simple `BoxMesh` / `CylinderMesh` primitives with `1` `BoxShape3D` body collider (`+9` draw calls total).
