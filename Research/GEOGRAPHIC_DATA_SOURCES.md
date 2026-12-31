# Geographic Data Sources & Licensing — JANAKPUR OPEN WORLD

**Phase:** 2 — Geographic & Cultural Research  
**Important Rule:** *Publicly viewable* does **NOT** mean *free to reuse*. Every data source below is evaluated for both technical usefulness and legal/licensing compatibility with a free or commercial PC/Android game.

---

## 1. Source Comparison Table

| Source Name | URL | Information Available | License & Usage Restrictions | Suitable for Game Dev? |
| :--- | :--- | :--- | :--- | :--- |
| **OpenStreetMap (OSM)** | https://www.openstreetmap.org/ | Road networks, street names, building footprints, ponds, railway lines, landmarks/POIs | **Open Database License (ODbL).** Commercial & free game use **allowed** with mandatory attribution. Modifying/redistributing raw OSM database triggers Share-Alike; compiling into game assets/meshes is standard practice. | **YES — Primary Vector Source** |
| **NASA SRTM (Shuttle Radar Topography Mission)** | https://www.earthdata.nasa.gov/ / https://opentopography.org/ | Global terrain elevation / Digital Elevation Models (DEM, ~30m resolution) | **Public Domain / NASA Open Data.** Free for commercial and non-commercial use without royalties (avoid older CGIAR-CSI non-commercial derivatives). | **YES — Primary Terrain Height Source** |
| **Copernicus Sentinel-2 (ESA)** | https://www.copernicus.eu/ | Multispectral satellite imagery (10m/pixel resolution) | **Open & Free (Copernicus Data Policy).** Commercial use **allowed** with standard attribution (*"Contains modified Copernicus Sentinel data [Year]"*). | **YES — Macro Reference / Far Terrain** |
| **Survey Department of Nepal (National Geoportal)** | https://nationalgeoportal.gov.np/ *(verify exact active portal)* | Official Nepal topographic maps, administrative/ward boundaries, cadastral data | **Government Copyright / Restricted.** Viewing is public, but **commercial redistribution or bundling into a game is restricted** without explicit written permission/license. | **REFERENCE ONLY — Do NOT bundle raw data** |
| **Janakpurdham Sub-Metropolitan City Portal** | https://janakpurmun.gov.np/ *(verify exact active domain)* | Official municipal notices, ward info, civic announcements | **Government / Public Info.** Useful for verifying ward counts and civic names; **do not** copy proprietary map files without permission. | **FACT VERIFICATION ONLY** |
| **Google Maps / Google Earth** | https://maps.google.com/ | High-resolution satellite imagery, Street View, POI names | **Proprietary (Google Terms of Service).** **Strictly prohibited** to rip, screenshot, export, or trace into standalone game textures, heightmaps, or 3D assets for distribution. | **NO — Do NOT use for asset/map extraction** |

---

## 2. Recommended Legal Data Workflow (For Phase 3+)

1. **Roads, Ponds & Building Footprints:** Extract from **OpenStreetMap (ODbL)** and include proper OpenStreetMap attribution in the game's Credits/About screen.
2. **Elevation / Ground Height:** Use **NASA SRTM** (public domain) if needed for outer Terai elevation, though Janakpur's core is nearly flat (`74 m – 90 m`).
3. **Visual Style & Textures:** Create **original** textures and 3D models in Blender/GIMP/Krita inspired by real architectural styles—never rip imagery from Google Maps or copyrighted photos.
4. **No Downloads in Phase 2:** Per Phase 2 restrictions, no OSM extracts, satellite files, or datasets have been downloaded yet.
