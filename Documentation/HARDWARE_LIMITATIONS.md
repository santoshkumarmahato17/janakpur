# Hardware Limitations & Development Strategy

This document records the exact hardware available for developing **JANAKPUR OPEN WORLD**, explains what those limits mean in simple terms, and defines the free engineering strategies we will use so the project succeeds without crashes or unplayable frame rates.

---

## 1. Current Development Hardware

| Component | Specification | Practical Meaning for Game Dev |
| :--- | :--- | :--- |
| **Laptop Model** | HP 255 G8 Notebook PC | Thin-and-light consumer laptop; limited cooling under long 3D workloads |
| **CPU** | AMD Ryzen 5 5500U (6 cores / 12 threads) | Good multi-core CPU for coding, scripts, and light Blender work |
| **RAM** | 8 GB DDR4 3200 MHz | **Primary bottleneck.** Windows uses ~2.5–3.5 GB, leaving only ~4.5–5.5 GB for the game engine + game + browser |
| **GPU** | Integrated AMD Radeon Graphics | **Primary bottleneck.** No dedicated VRAM—shares the 8 GB system RAM; limited 3D shader and pixel-fill power |
| **Storage** | ~181 GB free on `D:` | Plenty for 1 lightweight engine, project files, and optimized assets; **not** enough for giant uncompressed 4K asset packs |
| **Budget** | \$0 | No paid software, no paid asset packs, no hardware upgrades |

---

## 2. Key Technical Limitations & Risks

### A. Memory (8 GB Shared RAM)
- **The Problem:** Because the laptop has integrated graphics, both the CPU and GPU share the same 8 GB of RAM. If Windows uses 3 GB and a heavy game engine editor uses 4–5 GB, the system will run out of memory, freeze, or crash.
- **The Risk:** Choosing a heavy engine (like Unreal Engine 5 with default high-end settings) or loading an entire city into memory at once will cause Out-Of-Memory (OOM) crashes.

### B. GPU Power (Integrated Radeon Graphics)
- **The Problem:** Integrated GPUs are built for everyday tasks and light gaming, not modern AAA photorealistic rendering. Features like real-time raytracing, dynamic global illumination (e.g., Lumen), or millions of triangles per frame will drop frame rates below 10 FPS.
- **The Risk:** Aiming for "PS5-level photorealism" on this laptop will make the game unplayable even while editing it.

### C. Thermal Throttling
- **The Problem:** Thin laptops heat up quickly when the CPU and GPU both run at 100%, causing the laptop to slow itself down to stay cool.
- **The Risk:** Long unoptimized playtests or 3D renders can lag unexpectedly.

### D. Android Parity
- **The Problem:** Android phones have strict RAM limits (often 4–6 GB total), smaller batteries, and weaker GPUs than desktop PCs.
- **The Risk:** Anything that barely runs at 25 FPS on the HP 255 G8 will likely crash or overheat on an average Android phone.

---

## 3. Suitable Free Development Approaches

To turn these limitations into strengths (if it runs well on this laptop, it will run great on most PCs and Android phones!), we will follow these rules:

### 1. Choose a Lightweight, Free Engine
- Prioritize engines that open fast, use little RAM, and export cleanly to Windows and Android (evaluated in [TECHNICAL_ARCHITECTURE.md](../Architecture/TECHNICAL_ARCHITECTURE.md)).

### 2. "Stylized-Realistic" Instead of Heavy Photorealism
- Use **clean, recognizable real-world proportions** and Janakpur architectural details (colors, arches, temple silhouettes, shopfronts) with **low-to-mid polygon models** rather than millions of polygons.
- Keep textures small (**512×512** or **1024×1024**), compressed, and grouped into **texture atlases** (one image shared by many buildings) to save RAM and draw calls.

### 3. Chunked World Streaming & Aggressive Culling
- Never load the whole city at once. Divide Janakpur into small **grid chunks** (e.g., 200m × 200m).
- Only keep nearby chunks in full detail; distant chunks either unload or swap to ultra-simple low-poly silhouettes (**LODs — Level of Detail**).
- Use **frustum culling** and **occlusion culling** so buildings behind walls or behind the camera are not drawn.

### 4. Simple, Fast Lighting & Weather
- Use **baked lighting** (pre-calculated shadows for static buildings) or a single directional sun/moon light with simple shadow cascades.
- Avoid heavy post-processing (no heavy bloom, ambient occlusion, or volumetric fog on mobile/low-end presets).

### 5. Object Pooling for Traffic, Pedestrians & Police
- Instead of constantly creating and destroying NPCs and cars (which causes stutters), keep a **fixed small pool** (e.g., 10–15 vehicles, 15–25 pedestrians) that recycle around the player's current area.

### 6. Free & Open-Source Toolchain
| Purpose | Free Tool Options |
| :--- | :--- |
| **3D Modeling & UV Mapping** | Blender (free, open-source) |
| **2D Textures & UI** | GIMP or Krita (free, open-source) |
| **Audio Editing** | Audacity (free, open-source) |
| **Real-World Map / GIS Data** | OpenStreetMap + QGIS (free, open-source) |
| **Version Control / Backups** | Git (local repo + `Backups/` snapshots) |
