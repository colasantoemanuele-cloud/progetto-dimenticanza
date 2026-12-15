# SPEC_WEEK09_SSOT_DATABASE — Phase 3 / Milestone 2 Complete SSOT `.tres` Database

> **Status:** Approved for Implementation (`feat/week-09`, Milestone 2)  
> **Generator Tool:** `tools/generate_ssot_database.py` (deterministic, reproducible from `docs/design/CATALOG_*.md`)  
> **Audit Suite:** `tests/unit/test_ssot_database_integrity.gd`

---

## 1. Directory Layout & Canonical Counts

| Directory | Resource Class | Exact SSOT Count | Source Catalog |
| :--- | :--- | :---: | :--- |
| `res://data/kinesis/schools/` | `KinesisData` | **6** | `CATALOG_KINESIS.md` |
| `res://data/kinesis/spells/` | `KinesisSpellData` | **138** (`18` Base + `30` Via + `90` Firma) | `CATALOG_KINESIS.md` |
| `res://data/kinesis/specializations/` | `SpecializationData` | **90** (`15` per school) | `CATALOG_KINESIS.md` |
| `res://data/grafts/` | `BodyModificationData` | **All SSOT grafts** (all 6 types, all layers, 6 organs, face/hands/feet, SNP, 6 SNC lobes) | `CATALOG_ANATOMY_GRAFTS.md` |
| `res://data/items/weapons/` | `WeaponData` | **28** (Tier 1–4) | `CATALOG_ITEMS_WEAPONS.md` |
| `res://data/items/armors/` | `ArmorData` | **12** (Tier 1–4) | `CATALOG_ITEMS_WEAPONS.md` |
| `res://data/items/consumables/` | `ConsumableData` | **25** (6 Trauma + 12 Drugs/Serums + 7 Throwables) | `CATALOG_ITEMS_WEAPONS.md` |
| `res://data/items/relics/` | `RelicData` | **10** (Tier 1–3) | `CATALOG_ITEMS_WEAPONS.md` |
| `res://data/items/tools/` | `ItemData` | **17** (5 Origin Option-B tools + 4 exploration tools + 4 ammo + 4 surgical materials) | `CATALOG_ITEMS_WEAPONS.md` & `CATALOG_MEMORIES_ORIGINS.md` |
| `res://data/enemies/ssot/` | `EnemyData` | **28** (`28 × 6 = 168` `AnatomicalPartData`) | `CATALOG_BESTIARY_INTERACTABLES.md` |
| `res://data/interactables/ssot/` | `InteractableData` | **36** (`6` per Macro-School) | `CATALOG_BESTIARY_INTERACTABLES.md` |
| `res://data/memories/operational/` | `OperationalMemoryData` | **30** initial operational memories | `CATALOG_MEMORIES_ORIGINS.md` |
| `res://data/memories/core/` | `CoreMemoryData` | **6** irreversible core memories | `CATALOG_MEMORIES_ORIGINS.md` |
| `res://data/origins/` | `OriginData` | **5** playable origins | `CATALOG_MEMORIES_ORIGINS.md` |

---

## 2. Cross-Reference & Integrity Invariants (`test_ssot_database_integrity.gd`)

1. Every generated `.tres` loads via Godot `ResourceLoader.load()` with `0 SCRIPT ERROR` and correct `class_name`.
2. **Zero AP Reduction Invariant:** For all 138 `KinesisSpellData`, `get_effective_stats_for_rank(1)["ap_cost"] == get_effective_stats_for_rank(2)["ap_cost"] == get_effective_stats_for_rank(3)["ap_cost"]` and `ap_cost in [1, 2]`.
3. **Enemy Excision Cross-References:** Every `clean_excision_graft_id` on all 168 enemy parts resolves to an existing `BodyModificationData` `.tres` in `data/grafts/`, and every `damaged_material_id` resolves to an existing `ItemData` `.tres` in `data/items/tools/`.
4. **Origin Cross-References:** Every `starter_weapon_id` resolves in `data/items/weapons/`, every `option_a_graft_ids` entry resolves in `data/grafts/`, and every `option_b_tool_id` resolves in `data/items/tools/`.
5. **WorldInteractable `world_tags` Cross-References:** Every `world_tag` key across all 36 `InteractableData` resources matches at least one `KinesisSpellData.world_tags` entry in `data/kinesis/spells/`.
6. **Zero Crafting:** No crafting recipe resources or schemas exist anywhere in `data/` or `src/data/`.
