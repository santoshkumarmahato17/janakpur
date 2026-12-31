# Phase 06 World Environment Report — JANAKPUR OPEN WORLD

**Date:** 2026-12-31  
**Phase:** Phase 6 — Janakpur City Environment & World Building  
**Prototype Area:** Candidate A — Central Sacred & Market Core (`~800m × 800m`)  
**Project Directory:** `D:\JANAKPUR_OPEN_WORLD\Prototype\Janakpur_PC_Prototype`

---

## 1. Files Created & Modified

| File | Action | Purpose |
| :--- | :--- | :--- |
| `scripts/janakpur_world_builder.gd` | **Created** | Modular world builder generating roads, sidewalks, 6 landmarks, 12 market shop blocks, 10 residential blocks + 2 boundary walls, and 22 street-furniture nodes using shared materials. |
| `scenes/main_test.tscn` | **Updated** | Reorganized into modular `World` hierarchy (`Environment`, `Terrain`, `Roads`, `Sidewalks`, `Landmarks`, `MarketBuildings`, `ResidentialBuildings`, `StreetFurniture`, `Player`, `BenchmarkHUD`), preserving Phase 5 `Player` and `CameraPivot`. |
| `scripts/benchmark_hud.gd` | **Updated** | Added Phase 6 HUD title/position readout and `--auto-phase6-test` automated world & collision test runner. |
| `scripts/player_controller.gd` | **Preserved** | Unchanged from Phase 5. |
| `scripts/third_person_camera.gd` | **Preserved** | Unchanged from Phase 5. |

---

## 2. World Coordinate System & Terrain

- **Local World Origin `(0, 0, 0)`:** Mapped to `26.7295° N, 85.9275° E` (approximate prototype center at Janak Chowk).
  - `-Z` = North, `+Z` = South (`0.0001° lat ≈ 11.08 m`)
  - `+X` = East, `-X` = West (`0.0001° lon ≈ 9.94 m`)
- **Terrain:** Flat `800m × 800m` ground plane (`Terrain/Ground800m`), justified by Janakpur's verified `74 m – 90 m` flat Terai alluvial plain elevation (`Research/Geography/JANAKPUR_GEOGRAPHIC_RESEARCH.md`).

---

## 3. Road Network, Buildings & Lighting

- **Roads (`10` segments) & Sidewalks (`6` segments/plazas):**
  - *Approximate Prototype Layout:* `MainAvenue_EW` (`14m` wide), `MainAvenue_NS` (`14m` wide), a secondary pond ring road (`PondRoad_North/South/West/East`) around Ram Mandir, Dhanush Sagar, and Ganga Sagar, plus narrower `6m` bazaar/market lanes (`MarketLane_North`, `MarketLane_South`, `BazaarAlley_01`) and open plazas at Janaki Mandir and Janak Chowk.
  - Raised sidewalks (`0.12m` high) with collision along main avenues.
- **Market & Residential Buildings:**
  - `12` modular 2-story `MarketBuildings` (`ShopBlock_01`–`ShopBlock_12`) with dark shutter ground floors and painted upper facades (ochre, pale blue, cream).
  - `10` `ResidentialBuildings` (`House_01`–`House_10`) plus `2` boundary walls (`BoundaryWall_West`, `BoundaryWall_South`).
- **Street Furniture (`22` nodes):**
  - `14` lamp-post/lamp-head geometry nodes (no extra dynamic lights) and `8` simple Terai trees (`Trunk` + `Canopy`).
- **Environment & Lighting:**
  - Single `DirectionalLight3D` (`SunLight`, conservative `85m` orthogonal shadow distance) + `WorldEnvironment` (`ProceduralSkyMaterial` daytime sky, ambient light `0.48`, no bloom/SSAO/SSR/volumetric fog).

---

## 4. Known Limitations

- Road widths, exact intersection angles, and shop block footprints are **approximate prototype geometry** pending OpenStreetMap vector extraction in a later phase.
- All buildings and landmarks are **placeholder primitive geometry** (no textures or detailed 3D models yet).
- No vehicles, traffic, NPCs, missions, or combat implemented (excluded per Phase 6 scope).
