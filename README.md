# ElvUI Map Skin

An ElvUI plugin that puts **OpenMap** and **MapSeek** in ElvUI's look, for WoW: Forever. Each has
its own switch; with only one of them installed, only that one is skinned.

- **MapSeek**: the buttons on its bar, the search strip and box, the list of results, the menus,
  the settings, the vendor card, the farm list, Explore Azeroth, the library books, the route's
  steps and the pinned spot.
- **OpenMap**: its menu and other windows, the "Find a place" box and its results, the tabs at the
  map's edge, the coordinates, and the dungeon maps' bar, side panel and card.
- A button that is on, or a tab that is picked, has its border in ElvUI's value colour.
- **Shadows**: with Eltruism or WindTools loaded and that addon's own shadows on, the windows and
  lists get its shadow.

Not skinned: markers and icons on the map, MapSeek's gold Clear button, and OpenMap's corner
buttons (used when its tabs at the map's edge are off).

## Use

`/ec` > **Map Skin**: a switch for each addon (needs a reload), opaque or see-through backdrops,
and the shadows.

## How it works

Neither addon tells when it makes a frame, and most frames come on first use. `Watch.lua` looks ten
times a second for the global names still awaited, and compares the number of children of the frames
it watches while they show; only a frame that got more is gone through.

`Skin.lua` knows a frame's kind by the Blizzard template or the addon's own maker it comes from
(`Skin.Kind`) and paints it once, mostly with ElvUI's own handlers. `MapSeek.lua` and `OpenMap.lua`
say where to look. Many of OpenMap's frames are unnamed children of the world map; there only what
is known as OpenMap's is touched. No file, function or script of either addon is changed; the
plugin only hooks the glow textures and tabs whose state a border shows.

Backdrops and borders are painted again after `E:UpdateMedia` and after an option changes.

## Development

`lua tests/check.lua` runs StyLua, WoW Lua LS, the busted specs and the coverage check (100%).
`tests/setup-lua.ps1` sets up Lua 5.1 and the test rocks in `.lua\`. `InGame/Tests.lua` holds
WoWUnit tests that check, in the game, what the specs' test client assumes about ElvUI and
Blizzard's templates; it is only in development builds.

## License

MIT, see [LICENSE](LICENSE).
