# ElvUI Map Skin

An ElvUI plugin that puts **OpenMap**, **OpenMap Flightmap**, **MapSeek** and **DockWatch** in
ElvUI's look, for WoW: Forever. Each has its own switch; only what is installed is skinned.

> [!NOTE]
> **Inspiration:** my world map, where OpenMap and MapSeek each brought their own look. With
> ElvUI around them, I wanted one.

- **MapSeek**: the buttons on its bar, the search strip and box, the list of results, the menus,
  the settings, the vendor card, the farm list, Explore Azeroth, the library books, the route's
  steps and the pinned spot.
- **OpenMap**: its menu and other windows, the "Find a place" box and its results, the tabs at the
  map's edge, the coordinates, and the dungeon maps' bar, side panel and card.
- **DockWatch**: its window of departures, the box on the map, the flight bar and the bug report
  form. How see-through the window and the box are stays DockWatch's own setting, as do its fonts.
- **OpenMap Flightmap**: its window at the flight master with the buttons, switches and search box,
  the timer during a flight, and its AtlasLoot dialog. The faction medallion stays.
- A button that is on, or a tab that is picked, has its border in ElvUI's value colour.
- **Shadows**: with Eltruism or WindTools loaded and that addon's own shadows on, the windows and
  lists get its shadow.

Not skinned: markers and icons on the map, MapSeek's gold Clear button, and OpenMap's corner
buttons (used when its tabs at the map's edge are off).

## Use

`/ec` > **Map Skin**: a switch for each addon (needs a reload), opaque or see-through backdrops,
and the shadows.

## How it works

None of the addons tells when it makes a frame, and most frames come on first use. `Watch.lua` looks ten
times a second for the global names still awaited, and compares the number of children of the frames
it watches while they show; only a frame that got more is gone through.

`Skin.lua` knows a frame's kind by the Blizzard template or the addon's own maker it comes from
(`Skin.Kind`) and paints it once, mostly with ElvUI's own handlers. `MapSeek.lua`, `OpenMap.lua`,
`DockWatch.lua` and `FlightMap.lua` say where to look. Many of OpenMap's frames are unnamed children of the world map;
there only what is known as OpenMap's is touched. No file, function or script of the addons is
changed; the plugin only hooks the glow textures and tabs whose state a border shows, and the
colouring of DockWatch's window and box and of OpenMap Flightmap's buttons, which those addons do
again and again.

Backdrops and borders are painted again after `E:UpdateMedia` and after an option changes.

With _DebugLog installed, `Debug.lua` logs what the plugin finds and skins in a tab of its own under
`/dl`.

## Development

`lua tests/check.lua` runs StyLua, WoW Lua LS, the busted specs and the coverage check (100%).
It first fetches the libraries in `.pkgmeta`'s externals into `Libs\` (`lua tests/check.lua libs`
alone): [LibElvLook-1.0](https://github.com/Langmans/LibElvLook-1.0), which makes the shadows.
`Libs\` is not committed; a game folder that is a worktree needs a copy of it.
`tests/setup-lua.ps1` sets up Lua 5.1 and the test rocks in `.lua\`. `InGame/Tests.lua` holds
WoWUnit tests that check, in the game, what the specs' test client assumes about ElvUI and
Blizzard's templates; it is only in development builds.

## License

MIT, see [LICENSE](LICENSE).
