# Graph Report - design  (2026-12-28)

## Corpus Check
- Corpus is ~1,245 words - fits in a single context window. You may not need a graph.

## Summary
- 66 nodes · 123 edges · 6 communities
- Extraction: 90% EXTRACTED · 10% INFERRED · 0% AMBIGUOUS · INFERRED: 12 edges (avg confidence: 0.75)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- Already Empty Coffins التوابيت الفارغة
- Exposure الانكشاف
- Digging System نظام الحفر
- Core Systems الأنظمة
- Worms And Insects الديدان والحشرات
- Cemetery Food Source المقبرة

## God Nodes (most connected - your core abstractions)
1. `Digging System نظام الحفر` - 10 edges
2. `Core Systems الأنظمة` - 10 edges
3. `Already Empty Coffins التوابيت الفارغة` - 8 edges
4. `Hungry Sorrow اللعبة` - 6 edges
5. `Gameplay Loop حلقة اللعب` - 6 edges
6. `Exposure الانكشاف` - 6 edges
7. `Cemetery Keeper الحارس` - 6 edges
8. `Mobile And Claude Code Constraints قيود الهاتف` - 6 edges
9. `Phase 1 Digging And One Grave المرحلة 1` - 6 edges
10. `Phase 2 Survival المرحلة 2` - 6 edges

## Surprising Connections (you probably didn't know these)
- `Exploration Over Text الاستكشاف قبل النص` --conceptually_related_to--> `Already Empty Coffins التوابيت الفارغة`  [INFERRED]
  VISION.md → STORY.md
- `Cemetery Food Source المقبرة` --references--> `Reusable Grave Unit وحدة القبر`  [INFERRED]
  VISION.md → TECH.md
- `Rejected Amnesia Story مرفوض النسيان` --rationale_for--> `Already Empty Coffins التوابيت الفارغة`  [INFERRED]
  VISION.md → STORY.md
- `Empty Tunnel Reference مرجع النفق الفارغ` --rationale_for--> `Digging System نظام الحفر`  [EXTRACTED]
  VISUALS.md → TECH.md
- `Hungry Sorrow اللعبة` --conceptually_related_to--> `Natural Soil Look التراب الطبيعي`  [EXTRACTED]
  VISION.md → VISUALS.md

## Hyperedges (group relationships)
- **Six Connected Zones المناطق الست** — story_zonea, story_zoneb, story_zonec, story_zoned, story_zonee, story_zonef [EXTRACTED 1.00]

## Communities (6 total, 0 thin omitted)

### Community 0 - "Already Empty Coffins التوابيت الفارغة"
Cohesion: 0.17
Nodes (16): Detective Christopher كريستوفر, Already Empty Coffins التوابيت الفارغة, Endings النهايات, Hunger الجوع, Rare Live Hunts الصيد الحي, Rival In The Deep المنافس, Zone F Deep الأعماق, Keeper And Searcher AI ذكاء الخصوم (+8 more)

### Community 1 - "Exposure الانكشاف"
Cohesion: 0.26
Nodes (13): Chapter One الفصل الأول, Corpse Ripeness نضج الجثة, Exposure الانكشاف, Visited Graves Hold Sorrow الحزن في القبور المزارة, Cemetery Keeper الحارس, Gameplay Loop حلقة اللعب, Zone A Burrow الجحر, Zone B Fresh Rows القبور الجديدة (+5 more)

### Community 2 - "Digging System نظام الحفر"
Cohesion: 0.24
Nodes (11): Mobile And Claude Code Constraints قيود الهاتف, Digging System نظام الحفر, Godot 4.7.2 Compatibility المحرك, Godot MCP Link الربط, Modular Tunnel Meshes قطع الأنفاق, Touch Controls تحكم اللمس, Excluded Features المستبعد, Exploration Over Text الاستكشاف قبل النص (+3 more)

### Community 3 - "Core Systems الأنظمة"
Cohesion: 0.24
Nodes (10): Internal Monologue النصوص الداخلية, Data Driven Text Events ملفات البيانات, Core Systems الأنظمة, English Only In Game الإنجليزية فقط, Hidden Conscious Creature المخلوق, I Live Under Your House المرجع, Survive As The Monster النجاة كوحش, Original Assets Rule أصالة الأيقونات والنصوص (+2 more)

### Community 4 - "Worms And Insects الديدان والحشرات"
Cohesion: 0.24
Nodes (10): Zone C Old Rows القبور القديمة, Zone D Crypt السرداب, Zone E Drain المجاري, Worms And Insects الديدان والحشرات, Fear Pillars أعمدة الخوف, Corpses And Body Horror الجثث والتشوه, Darkness And Single Light الظلام ومصدر الضوء, PS1 Low Poly Style أسلوب بصري (+2 more)

### Community 5 - "Cemetery Food Source المقبرة"
Cohesion: 0.40
Nodes (6): Nobody Knows The Grave Is Empty لا أحد يعرف, Weeks Between Nights الزمن بين الليالي, Night Cycle And Save دورة الليل والحفظ, Phase 5 Release المرحلة 5, Cemetery Food Source المقبرة, Rejected Single Street مرفوض الشارع

## Knowledge Gaps
- **4 isolated node(s):** `English Only In Game الإنجليزية فقط`, `Rejected Amnesia Story مرفوض النسيان`, `Godot 4.7.2 Compatibility المحرك`, `Godot MCP Link الربط`
  These have ≤1 connection - possible missing edges. (Counts symbols only; 4 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Zone B Fresh Rows القبور الجديدة` connect `Exposure الانكشاف` to `Worms And Insects الديدان والحشرات`?**
  _High betweenness centrality (0.022) - this node is a cross-community bridge._
- **What connects `English Only In Game الإنجليزية فقط`, `Rejected Amnesia Story مرفوض النسيان`, `Godot 4.7.2 Compatibility المحرك` to the rest of the system?**
  _4 weakly-connected nodes found - possible missing edges._
- **Why does `Digging System نظام الحفر` connect `Digging System نظام الحفر` to `Exposure الانكشاف`?**
  _High betweenness centrality (0.018) - this node is a cross-community bridge._