# Hardware Benchmark Plan — JANAKPUR OPEN WORLD

**Phase:** 3 — Game Engine Selection & Hardware Benchmarking  
**Purpose:** A safe, step-by-step plan to verify that **Godot 4** runs smoothly on the HP 255 G8 *after* the user approves installation in Phase 4.  
**Important:** **No benchmarks have been run yet.** All numbers below are targets/estimates, not measured results.

---

## 1. Software & Storage Plan (After User Approval)

To keep disk usage minimal on `D:` (~181 GB free) and avoid cluttering Windows:
- **Primary Engine:** Godot 4 Standard (Windows 64-bit portable/zip executable) — **~200 MB**.
- **Optional Export Templates (Later for Android):** Godot Export Templates — **~1.5 GB** + lightweight **Android Command-Line Tools & OpenJDK 17** (~1.5–2 GB), avoiding full Android Studio (~10+ GB) unless needed.
- **No Visual Studio Required:** Using Godot's built-in GDScript editor avoids installing Visual Studio (10–20+ GB).
- **Total Initial Footprint:** **< 500 MB** for PC benchmarking; **< 4 GB** once Android export tools are added.

---

## 2. Monitoring Tools (Built into Windows — \$0)

Before starting any test, close web browsers and unnecessary background apps, then monitor:
- **Windows Task Manager (`Ctrl + Shift + Esc` → Performance tab):**
  - Watch **Memory** (Target: total system RAM usage **< 5.5 GB / 6.0 GB** out of 8 GB).
  - Watch **CPU** utilization and clock speed (check for thermal throttling).
  - Watch **GPU** (Integrated Radeon) utilization and shared GPU memory.
- **Godot Built-in Profiler & Monitors:**
  - Track **FPS** (Target: **30+ FPS** minimum, **60 FPS** goal in greybox), **Draw Calls** (Target: **< 300–500**), and **Video RAM** usage.

---

## 3. Safe 4-Step Benchmark Procedure

### Test 1: Editor Responsiveness (Empty Project)
- **Action:** Launch Godot 4, create an empty 3D project inside `Prototype/`, and move around the 3D viewport.
- **Pass Criteria:** Editor opens in < 10 seconds; total system RAM stays **< 4.5 GB**; no UI freezes.

### Test 2: Lightweight 800m × 800m Greybox Scene (Candidate A Scale)
- **Action:** Place a flat `800m × 800m` ground plane, ~100–150 simple box meshes (placeholder buildings + Janaki Mandir/Ram Mandir blocks + 2 flat pond planes), 1 directional sun light, and 1 moving camera.
- **Test Both Renderers:** Compare **Mobile (Vulkan)** vs. **Compatibility (OpenGL 3.3)**.
- **Pass Criteria:** Smooth **30–60 FPS** at `1280×720` windowed; total system RAM **< 5.5 GB**; draw calls kept low via simple materials.

### Test 3: Standalone Windows Export Test
- **Action:** Export the greybox scene as a Windows `.exe` and run it *with the Godot Editor closed*.
- **Pass Criteria:** Confirms how the actual game performs for players (without editor overhead).

### Test 4: Android Export Feasibility Check (Later Sub-Step)
- **Action:** Export a minimal 3D test `.apk` (using Compatibility/OpenGL ES 3.0 or Mobile renderer) to verify the build pipeline completes on 8 GB RAM without running out of memory.

---

## 4. Prototype Configuration for Candidate A (~800m × 800m)

To ensure our first Janakpur slice runs well on integrated graphics:
- **Terrain:** Flat `800m × 800m` plane (Janakpur is 74–90m flat Terai plain) divided into `200m × 200m` chunks (`4 × 4` grid, loading `3 × 3` around player).
- **Buildings:** Low-poly greybox blocks (100–500 triangles each initially) with 1–2 shared grid/plaster materials.
- **Landmarks:** Simple silhouette placeholders for Janaki Mandir, Vivah Mandap, Ram Mandir, Ganga Sagar, and Dhanush Sagar.
- **Lighting:** 1 DirectionalLight3D (Sun) with simple shadow distance (`60m–100m`) + basic WorldEnvironment sky (no volumetric fog, no SSR, no heavy bloom).
- **NPCs & Vehicles:** Capped pool of 5–10 simple vehicles and 10–15 NPCs in Phase 6.
- **Textures:** 512×512 or 1024×1024 max, compressed (VRAM/ETC2/BPTC).
