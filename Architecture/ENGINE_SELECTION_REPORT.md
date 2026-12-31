# Engine Selection Report — JANAKPUR OPEN WORLD

**Phase:** 3 — Game Engine Selection & Hardware Benchmarking  
**Recommended Primary Engine:** **Godot 4 (Standard Edition, GDScript)**  
**Recommended Alternative (Backup):** **Unity 6 (Personal, URP)**

---

## 1. Why Godot 4 Is Recommended

1. **Fits Your 8 GB RAM Laptop Comfortably:** Godot 4's editor is tiny (~200 MB on disk, ~300 MB–1.2 GB in RAM), leaving plenty of breathing room for Windows and Blender. Unlike Unreal Engine 5 (32 GB recommended) or Unity 6 (8 GB bare minimum), Godot will not constantly choke your laptop with disk swapping.
2. **Built for Integrated Graphics & Android:** Godot 4 includes **Mobile (Vulkan)** and **Compatibility (OpenGL 3.3 / OpenGL ES 3.0)** renderers out of the box—perfect for both your integrated AMD Radeon Graphics and mid-range Android phones.
3. **100% Free & Open Source (MIT License):** Zero cost, zero royalties, zero revenue limits, and no forced splash screen—matching your \$0 budget forever.
4. **Beginner-Friendly Workflow:** **GDScript** is clean and Python-like, and Godot's built-in script editor means you don't need to install heavy external IDEs like Visual Studio.
5. **Modular Scene System:** Godot's node/scene tree makes it natural to build independent modules (Player, Camera, Vehicle, City Chunk, Mission) and combine them cleanly.

---

## 2. Advantages & Disadvantages of Godot 4

### Advantages
- Extremely fast startup and iteration speed on modest laptops.
- Tiny disk footprint (~200 MB + ~1.5 GB templates vs. 10–100+ GB for others).
- Clean 1-click export workflow for both Windows PC and Android.
- No licensing surprises or corporate fee changes.

### Disadvantages & Mitigations
- **Smaller 3D Open-World Ecosystem:** Fewer ready-made "GTA-style template packs" than Unity/Unreal. *Mitigation:* We are building custom, modular, lightweight systems tailored to Janakpur anyway—which is actually better for 8 GB RAM performance.
- **Manual World Streaming:** No automatic "World Partition" button like UE5. *Mitigation:* A simple `200m × 200m` grid chunk manager using Godot's background `ResourceLoader` is easy to build and gives us full control over RAM.
- **3D Rendering Ceiling:** Not meant for AAA raytraced photorealism. *Mitigation:* Our laptop and Android targets require **optimized stylized-realism** anyway.

---

## 3. Alternative Engine (If Benchmark Fails)

- **Unity 6 (Personal, URP):** If Godot 4 exhibits driver bugs with your specific AMD Radeon Vulkan/OpenGL drivers during the Phase 4 benchmark, **Unity 6** is the backup choice—provided we use the lightweight Universal Render Pipeline (URP) and keep all other apps closed to survive within 8 GB RAM.
- **Unreal Engine 5:** Officially **rejected** for this hardware profile (32 GB RAM / 8 GB VRAM recommendation makes it unsafe and impractical on an 8 GB shared-memory laptop).

---

## 4. Future PC & Android Outlook

- **PC (Windows):** Godot 4 exports compact, fast-launching executables that run well on integrated-GPU laptops.
- **Android:** Using the **Mobile** or **Compatibility** renderer with 512px–1024px compressed textures and pooled NPCs keeps APK sizes small and frame rates playable on everyday Android phones.
