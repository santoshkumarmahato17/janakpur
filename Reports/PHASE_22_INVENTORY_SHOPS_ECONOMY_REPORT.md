# Phase 22 Player Inventory, Shops & Economy System Report — JANAKPUR OPEN WORLD

**Date:** 2027-01-01  
**Phase:** Phase 22 — Player Inventory, Shops & Economy System  
**Renderer:** Godot 4.8 Standard Edition — Compatibility (`gl_compatibility`)  
**Hardware:** HP 255 G8 (AMD Ryzen 5 5500U, 8 GB RAM, Integrated AMD Radeon Graphics)

---

## 1. Backup & Architecture

- **Backup Created:** `D:\JANAKPUR_OPEN_WORLD\Backups\Phase_22_PreInventoryEconomy\` (`57` files).

### New & Modified Files
| File | Purpose |
| :--- | :--- |
| `scripts/economy/item_data.gd` | Item definition (`ItemCategory`: `FOOD`, `DRINKS`, `MISSION_ITEMS`, `UTILITY_ITEMS`, `COLLECTIBLES`), stack limits, price, and usability. |
| `scripts/economy/item_database.gd` | Static registry of 10 Janakpur items (`samosa`, `mithai_box`, `chana_chat`, `masala_tea`, `lassi`, `bottled_water`, `deepak_parcel`, `torch`, `repair_kit`, `mithila_souvenir`) with duplicate-ID prevention. |
| `scripts/economy/inventory_manager.gd` | Autoload `InventoryManager` (`max_slots = 16`) supporting add/remove/has/quantity/use validation and safe JSON serialization/deserialization. |
| `scripts/economy/currency_manager.gd` | Autoload `CurrencyManager` (`STARTING_BALANCE = 500` NPR) preventing negative balances and emitting `balance_changed`. |
| `scripts/economy/shop_manager.gd` | Places 4 interactive shops at existing Main Avenue storefronts with green marker rings and full purchase validation. |
| `scenes/ui/inventory_ui.tscn` & `scripts/ui/inventory_ui.gd` | `I` key inventory UI displaying items, categories, quantities, descriptions, `Use / Inspect`, and `Rs.` balance. |
| `scenes/ui/shop_ui.tscn` & `scripts/ui/shop_ui.gd` | `E` key shop UI with item list, descriptions, prices, quantity `SpinBox`, `Purchase` button, balance, and transaction feedback. |
| `project.godot`, `scenes/main_test.tscn`, `scripts/missions/mission_manager.gd`, `scripts/save/save_manager.gd`, `scripts/player_controller.gd`, `scripts/ui/pause_menu.gd`, `scripts/benchmark_hud.gd` | Registered autoloads, integrated `deepak_parcel` collection/delivery + `+250` NPR reward, persisted `currency` & `inventory` in `user://saves/slot_1.json`, added HUD balance + shop prompt, and added `--auto-phase22-test`. |

---

## 2. Shop Locations (Verified Main Avenue Storefronts)

| Shop ID | Name | World Position | Stock |
| :--- | :--- | :--- | :--- |
| `grocery_01` | Mithila General Grocery | `(-42.0, 0.2, 13.5)` | `samosa`, `mithai_box`, `bottled_water`, `mithila_souvenir` |
| `food_01` | Janakpur Chaat & Snacks | `(36.0, 0.2, -13.5)` | `samosa`, `chana_chat`, `mithai_box` |
| `drinks_01` | Maithili Tea & Lassi Corner | `(-102.0, 0.2, 13.5)` | `masala_tea`, `lassi`, `bottled_water` |
| `utility_01` | Bazaar Utility & Hardware | `(96.0, 0.2, -13.5)` | `torch`, `repair_kit`, `mithila_souvenir` |

---

## 3. Automated Test & Regression Results (Actual)

### Phase 22 Tests (`--auto-phase22-test`, `0` Script Errors)
- `P22_INV_INIT_ADD_REM_INVALID: true` (init, add, remove, invalid ID & negative qty rejected)
- `P22_CURRENCY_OK: true` (add, spend, insufficient balance rejected)
- `P22_SHOP_BUY_CONSUME: true` (shop UI open/close, valid purchase, invalid/expensive purchase rejected, item consumption)
- `P22_SAVE_LOAD_ECON: true` (currency & inventory saved and restored cleanly)
- `P22_MISSION_ITEM_REWARD: true (bal=710)` (`deepak_parcel` added on pickup, missing-item delivery blocked, removed on delivery, `+250` NPR awarded)
- `519` max draws, `18.32 ms` last frame, `77.2 MB` static RAM.

### Regression Suites After Phase 22 (All `0` Script Errors)

| Test Suite | Avg FPS | Max Draws | Last Frame (ms) | Static RAM | Status |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `--auto-phase21-test` (Visuals/Sky) | `45.0` | `519` | `21.52` | `77.2 MB` | PASS |
| `--auto-phase20-test` (Audio) | `41.9` | `519` | `18.62` | `77.2 MB` | PASS |
| `--auto-phase19-test` (Save/Load) | `27.5` | `519` | `17.39` | `77.2 MB` | PASS |
| `--auto-phase18-soak` (Extended Soak) | `191.0` | `777` | `7.92` | `77.0 -> 78.2 MB` | PASS (`1% low: 133.0`) |
| `--auto-phase17-test` (Map/GPS) | `92.7` | `543` | `16.98` | `77.6 MB` | 9/9 PASS |
| `--auto-phase16-test` (Missions) | `100.3` | `676` | `16.98` | `77.4 MB` | 8/8 PASS |
| `--auto-phase15-test` (Police/Wanted) | `206.6` | `483` | `4.56` | `77.6 MB` | 8/8 PASS |
| `--auto-phase13-test` (Moto/E-Rickshaw) | `203.5` | `709` | `7.71` | `77.9 MB` | 11/11 PASS |
| `--auto-phase14-test` (Pedestrians) | `201.0` | `519` | `12.61` | `77.7 MB` | 8/8 PASS |

---

## 4. Known Limitations

- Food and drink consumption provides immediate feedback and updates inventory without modifying a health/stamina bar (no survival/health system is present in the prototype).
- Shops have unlimited stock rather than per-shop restock timers.
