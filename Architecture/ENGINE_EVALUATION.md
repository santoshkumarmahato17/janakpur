# Game Engine Evaluation — JANAKPUR OPEN WORLD

**Phase:** 3 — Game Engine Selection & Hardware Benchmarking  
**Target Laptop:** HP 255 G8 (AMD Ryzen 5 5500U, 8 GB DDR4 3200 MHz shared RAM, Integrated AMD Radeon Graphics, ~181 GB free on `D:`, \$0 budget)  
**Approved Prototype Area:** Candidate A — Central Sacred & Market Core (~800m × 800m)

---

## 1. Side-by-Side Comparison of Candidate Engines

| Criterion | Godot 4 | Unity (Unity 6 Personal) | Unreal Engine 5 (UE5) |
| :--- | :--- | :--- | :--- |
| **Official RAM Requirement** | **4 GB minimum** (8 GB recommended) | **8 GB minimum** (16 GB+ recommended for mid/large projects) | **32 GB recommended** (64 GB+ for open worlds) |
| **Estimated Editor RAM Usage** *(Theoretical)* | **Low (~300 MB – 1.2 GB)** | **Moderate–High (~1.5 GB – 3.5+ GB)** | **Very High (~6 GB – 16+ GB)** |
| **CPU & GPU Requirement** | SSE2/SSE4.2 CPU; OpenGL 3.3 or Vulkan 1.0+ GPU | X64 SSE2 CPU; DX10/11/12 or Vulkan GPU | Quad-core 2.5+ GHz CPU (12–16 cores for builds); DX12 GPU with **8 GB dedicated VRAM** |
| **Disk Footprint** | **~200 MB** base (+ ~1.5 GB export templates) | **~10 – 20+ GB** (with Android SDK/NDK/IL2CPP) | **~50 – 100+ GB** base (150–300+ GB with caches/SDKs) |
| **3D Graphics Capabilities** | Forward+ (Vulkan), **Mobile (Vulkan)**, **Compatibility (OpenGL 3.3/ES 3.0)** | URP (Universal Render Pipeline) & HDRP | Lumen, Nanite, Virtual Shadow Maps (too heavy for iGPU) |
| **Open-World & Streaming** | Manual/modular chunk streaming (`ResourceLoader.load_threaded_request`), `VisibilityRange` LODs, Occlusion Culling | Scene/Addressables streaming, LOD Groups, Occlusion Culling | World Partition & HLOD (designed for high-RAM/SSD systems) |
| **Vehicle Development** | `VehicleBody3D` or custom lightweight raycast suspension scripts | `WheelCollider` or custom raycast vehicle scripts | Chaos Vehicles (heavier physics overhead) |
| **NPC & AI Systems** | Built-in `NavigationServer3D` & `NavigationAgent3D` + GDScript/C# state machines | NavMesh (`AI Navigation` package) + C# state machines | Behavior Trees, EQS, MassEntity (steep learning curve) |
| **PC & Android Support** | Built-in Windows & Android (`.apk`/`.aab`) export; OpenGL ES 3.0 & Vulkan | Built-in Windows & Android (API 23+); OpenGL ES 3.1+ & Vulkan | Heavy Android APKs; high minimum device requirements |
| **Licensing & Cost** | **MIT License — 100% Free**, open-source, \$0 royalties, no splash screen | **Free** under \$200k USD/year revenue; no runtime fee; no forced splash screen in Unity 6 | **Free** to develop; **5% royalty** after \$1M USD lifetime gross revenue |
| **Long-Term Scalability** | Scales well if world is kept chunked and low/mid-poly | Scales well to large teams/platforms on stronger hardware | Industry AAA standard, but requires workstation-class hardware |

---

## 2. Laptop Compatibility Analysis (HP 255 G8)

### 1. Godot 4 — **High Compatibility**
- **Editor:** Starts in seconds and leaves plenty of your 8 GB RAM free for Windows, documentation, and Blender.
- **3D Scenes:** Practical for our 800m × 800m Candidate A prototype when using the **Mobile** or **Compatibility** renderer with low-poly models and baked/simple lighting.
- **Build & Android:** Lightweight export templates; fast iteration on PC. Android `.apk` builds require OpenJDK + Android SDK command-line tools (no heavy Android Studio IDE needed).

### 2. Unity 6 — **Borderline Compatibility**
- **Editor:** Your 8 GB RAM sits right at Unity's **minimum** floor. With Windows using ~3 GB and Unity + a code editor open, your laptop may hit memory pressure and slow down (disk swapping).
- **Rendering & Builds:** Using **URP** keeps 3D scenes viable, but C# script recompilation and **IL2CPP Android builds** can be slow and memory-intensive on 8 GB RAM.

### 3. Unreal Engine 5 — **Not Compatible / Impractical**
- **Memory Problems:** UE5 expects **32 GB RAM** and **8 GB dedicated VRAM**. On an 8 GB *shared* RAM laptop, opening a 3D open-world template or compiling shaders can freeze or crash the system.
- **Storage & GPU:** Consumes ~50–100+ GB of your 181 GB free space and relies on Shader Model 6 / heavy rendering features unsuitable for integrated Radeon Graphics and mid-range Android phones.

---

## 3. Official Documentation Sources

- **Godot 4 System Requirements:** https://docs.godotengine.org/en/stable/about/system_requirements.html
- **Godot 4 License (MIT):** https://godotengine.org/license/
- **Godot 4 Android Export:** https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html
- **Unity 6 System Requirements:** https://docs.unity3d.com/6000.0/Documentation/Manual/system-requirements.html
- **Unity Plans & Personal Threshold:** https://unity.com/products/unity-personal
- **Unreal Engine 5 Hardware & Software Specs:** https://dev.epicgames.com/documentation/en-us/unreal-engine/hardware-and-software-specifications-for-unreal-engine
