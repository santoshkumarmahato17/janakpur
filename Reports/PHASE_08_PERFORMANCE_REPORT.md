# Phase 08 Performance Report — JANAKPUR OPEN WORLD

**Date:** 2026-12-31  
**Hardware:** HP 255 G8 (AMD Ryzen 5 5500U, 8 GB DDR4 3200 MHz, Integrated AMD Radeon Graphics)  
**Renderer:** `gl_compatibility` (1280×720 windowed, VSync Off)

---

## 1. Actual Measured Performance Comparison

| Metric | Phase 7 (City + Vehicle) | Phase 8 (City + Vehicle + 10 NPCs) | Delta |
| :--- | :--- | :--- | :--- |
| **Average FPS** | `400.0 FPS` | **`395.1 FPS`** | `-4.9 FPS` (virtually zero impact) |
| **Last Frame Time** | `4.17 ms` | **`3.84 ms`** | `-0.33 ms` |
| **Max Draw Calls** | `120` | **`119`** | Within same ~120 draw-call envelope |
| **Godot Static Memory** | `59.9 MB` | **`60.6 MB`** | `+0.7 MB` for 10 pooled NPCs |
| **Peak Godot Process RAM (`WorkingSet64`)** | `269.04 MB` | **`268.60 MB`** | Flat (`1,295.78 MB` free system RAM) |
| **GPU % & Thermals** | `NOT MEASURED` | `NOT MEASURED` | Requires manual Task Manager check |

---

## 2. Optimization Techniques Applied

- **Pooled `max_active_npcs = 10`** with distance deactivation (`> 220m`).
- **Shared clothing & skin materials** (`_shirt_mats`, `_pants_mats`, `_skin_mat`) across all NPCs.
- **Distance-throttled animation:** Limb swing skipped beyond `70m`.
- **No NPC-to-NPC physics solving:** `collision_mask = 1` keeps physics fast on Ryzen 5 5500U.
