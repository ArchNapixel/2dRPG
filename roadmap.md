# Roadmap

Pillars are from `GAME_THEME.md`.

## Done
- [x] Godot project setup (pixel settings, 480x270)
- [x] Tilemap and ASCII map
- [x] Player movement
- [x] Player sprite with animation
- [x] CLAUDE.md and GAME_THEME.md
- [x] Real tileset (Kenney Tiny Town)

## Next: world
- [x] Y-sorting (Exploration, Fantasy)
- [x] Six fixed 60x60 zones with biomes and danger levels (Exploration, Fantasy)
- [x] Zone transitions through border gaps (Exploration)
- [x] Swap to Starter Village art: ground tiles, nature sprites, hero (Fantasy, Exploration)
- [ ] Doors into buildings (Exploration, Village building)
- [ ] World map screen (Exploration)
- [ ] Buildings and village layout (Village building)

## Next: character

### Camera zoom (Exploration)
- [x] Zoom controls: mouse wheel plus `=` / `-` (hardcoded keys, not input actions)
- [x] Discrete zoom steps: 0.5, 1, 2, 3 (integer steps keep pixels even)
- [x] Max zoom out 0.5x: view is 960x540, matches the zone width, no void past camera limits
- [x] Max zoom in 3x
- [x] Keep zoom level across zone transitions (scene reloads, so stored in `Zones`)
- [ ] Check HUD is unaffected (it is on a CanvasLayer)
- [ ] Optional: smooth tween between steps

### Inventory (RPG, Cooking, Baking, Farming)
- [x] Item definitions in `inventory.gd`: id, name, icon, stack size (placeholders: wood, stone, mushroom, grain)
- [x] `Inventory` autoload so state survives zone reloads
- [x] Fixed slot grid with stacking; `add` / `remove` / `count`; handle overflow when full
- [x] Open/close key (`Tab` or `I`), game paused while open
- [x] Ark-style inventory screen: grid, icons, stack counts, selected slot, item info, search, hero portrait
- [x] Dev key `F1` gives test items (remove when pickups exist)
- [ ] "You" panel stat bars: health, stamina, food, water, level (with Stats and leveling)
- [ ] Equipment slots: hands, armor (needs an equipment system)
- [ ] Crafting tab (with Cooking and Baking recipes)
- [ ] Pixel font for the UI (default font is blurry at 480x270)
- [ ] World pickups: walk over or press interact (needs the interaction key)
- [ ] Hotbar of 5 slots with number keys (once something is usable: tools, seeds)
- [ ] Use and drop actions (needs farming or cooking)
- [ ] Item icons: Kenney tileset or new 16px art
- [ ] Save/load: inventory serializes to a dictionary (built with Save and load)
- Order: zoom, item data and autoload, UI, pickups, hotbar and use
- Skipped for now: equipment slots, rarity, weight, drag-and-drop

## Then: gameplay
- [ ] NPCs and dialogue box (RPG, Fantasy)
- [ ] Interaction key (RPG)
- Items and inventory: see "Next: character"
- [ ] Farming: plant, water, harvest (Farming)
- [ ] Animals: feed and raise (Growing animals)
- [ ] Cooking and baking recipes (Cooking, Baking)
- [ ] Combat and monsters (Fighting, Monsters)
- [ ] Magic spells (Magic)
- [ ] Village/kingdom building (Village building)
- [ ] Stats and leveling (RPG)

## Later: polish
- [ ] Save and load
- [x] Title menu (play, about, settings, quit)
- [ ] Pause menu
- [ ] Music and sound effects
- [ ] Windows export build
