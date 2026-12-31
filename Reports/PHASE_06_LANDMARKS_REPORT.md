# Phase 06 Landmarks Report — JANAKPUR OPEN WORLD

**Date:** 2026-12-31  
**Phase:** Phase 6 — Janakpur City Environment & World Building  
**Important Disclaimer:** All landmarks below are **recognizable placeholder 3D silhouettes** built from primitive Godot geometry. They are **not** claimed to be historically or architecturally exact.

---

## 1. Landmark Placement & Geography Alignment

| Landmark Node | Placement Basis | Prototype Position `(X, Y, Z)` | Placeholder Silhouette & Materials |
| :--- | :--- | :--- | :--- |
| **`Landmarks/JanakiMandir`** | **Verified relative offset** from `26.7304° N, 85.9257° E` | `(-179, 0, -100)` | White-cream (`#F0EBE0`) 3-tier Rajput-Mughal-inspired palace massing (`62×50m` plinth, `54×42m` body, `36×28m` upper gallery), central dome & gold spire, 4 corner turrets, entrance gate (`StaticBody3D` collision). |
| **`Landmarks/VivahMandap`** | **Verified relative proximity** (SW corner of Janaki Mandir complex) | `(-215, 0, -70)` | Stepped plaza plinth (`22×22m`), 4 corner pillars, two-tier gold/white ceremonial pavilion roof & finial (`StaticBody3D` collision). |
| **`Landmarks/RamMandir`** | **Verified relative offset** from `26.7289° N, 85.9285° E` | `(99, 0, 66)` | Traditional Nepali pagoda-inspired silhouette: stone plinth, brick-red sanctum (`#9E4536`), 3-tier dark-wood/bronze pagoda roofs, and gold *gajur* spire (`StaticBody3D` collision). |
| **`Landmarks/DhanushSagar`** | **Verified relative offset** from `26.7281° N, 85.9283° E` | `(80, 0, 155)` | `85m × 60m` rectangular sacred pond with lightweight blue-teal `WaterSurface` and 4 walkable stepped stone `Ghat` borders (`StaticBody3D` collision). |
| **`Landmarks/GangaSagar`** | **Verified relative offset** from `26.7283° N, 85.9302° E` | `(268, 0, 133)` | `105m × 72m` rectangular sacred pond with lightweight blue-teal `WaterSurface` and 4 walkable stepped stone `Ghat` borders (`StaticBody3D` collision). |
| **`Landmarks/JanakChowk`** | **Approximate prototype placement** (central intersection) | `(0, 0, 0)` | `32m × 32m` open intersection plaza with circular stepped monument base, white pillar, and gold cap (`StaticBody3D` collision). |

---

## 2. Asset & Licensing Compliance

- **100% Original Primitive Geometry:** Built procedurally using Godot `BoxMesh` and `CylinderMesh` nodes.
- **Zero External Assets:** No downloaded 3D models, no Google Maps imagery, and no commercial asset packs used.
