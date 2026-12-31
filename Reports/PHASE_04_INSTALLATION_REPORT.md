# Phase 04 Installation Report — JANAKPUR OPEN WORLD

**Date:** 2026-12-31  
**Phase:** Phase 4 — Godot 4 Setup and First PC Benchmark  
**Status:** Complete

---

## 1. Pre-Installation System Check (Actual Readings)

| Check | Actual Measured Value |
| :--- | :--- |
| **OS** | Microsoft Windows 11 Pro (Version `10.0.26300`, `64-bit`) |
| **Total Visible RAM** | `7,667,720 KB` (~`7.31 GB` usable out of 8 GB physical) |
| **Free Physical RAM (Pre-Install)** | `1,606,400 KB` (~`1.53 GB` free at check time) |
| **GPU** | `AMD Radeon(TM) Graphics` |
| **GPU Driver Version & Date** | `31.0.12044.8005` (`12/2/2022`) — *Not modified* |
| **GPU Reserved Adapter RAM** | `536,870,912 bytes` (`512 MB`) |
| **D: Drive Free Space** | `181.73 GB` (`23.83 GB` used) |
| **Existing Godot in PATH** | `False` |
| **Existing Project Directory** | `D:\JANAKPUR_OPEN_WORLD` verified present |

---

## 2. Godot 4 Portable Download & Verification

- **Official Source URL:** `https://godotengine.org/download/windows/` → `https://downloads.godotengine.org/?version=4.8&flavor=stable&slug=win64.exe.zip`
- **Edition:** **Godot Engine v4.8.stable.official (Standard Edition, GDScript)** — *Non-.NET*
- **Install Location (Portable):** `D:\JANAKPUR_OPEN_WORLD\Tools\Godot`
- **Portable Marker:** Created `_sc_` inside `D:\JANAKPUR_OPEN_WORLD\Tools\Godot` so editor settings and cache remain self-contained inside `D:\JANAKPUR_OPEN_WORLD\Tools\Godot\editor_data` (no `%APPDATA%` clutter).

### File Verification
| Item | Verified Value |
| :--- | :--- |
| **Archive (`godot_win64.zip`)** | `66.76 MB` |
| **Archive SHA-256** | `A7E86C1DCBF8A1846F5F26C3D35A2BDD222459B5FC74C52F13F4422941E38001` |
| **Main Executable** | `D:\JANAKPUR_OPEN_WORLD\Tools\Godot\Godot_v4.8-stable_win64.exe` (`152.31 MB`) |
| **Console Executable** | `D:\JANAKPUR_OPEN_WORLD\Tools\Godot\Godot_v4.8-stable_win64_console.exe` |
| **Authenticode Signature** | `Valid` |
| **Verified `--version` Output** | `4.8.stable.official.6b1d9928d` |

---

## 3. Restrictions Compliance

- No `.NET` version downloaded.
- No Android export tools installed.
- No Visual Studio or extra IDEs installed.
- No Windows settings or graphics drivers modified.
- Phase 1, 2, and 3 documents untouched.
