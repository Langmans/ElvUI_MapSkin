---@meta
-- Editor-only types: the parts of ElvUI, Eltruism, WindTools, MapSeek and OpenMap the plugin
-- touches, as their own code defines them, and the plugin's own tables. Not in the .toc, not in
-- releases.

---ElvUI's global: { E, L, V, P, G }; the plugin uses the engine and the profile defaults.
---@class ElvUIGlobal
---@field [1] ElvUIEngine
---@field [4] table<string, table> profile defaults (P)

---@type ElvUIGlobal
ElvUI = nil

---An ElvUI colour: a table with r, g, b and sometimes a.
---@class ElvUIColor
---@field r number
---@field g number
---@field b number
---@field a? number

---@class ElvUIMedia
---@field backdropcolor ElvUIColor
---@field backdropfadecolor ElvUIColor
---@field bordercolor ElvUIColor
---@field rgbvaluecolor ElvUIColor
---@field normTex string the status bar texture

---@class ElvUIEngine
---@field media ElvUIMedia
---@field db table<string, any> the profile; the plugin's settings under its folder name
---@field public private table<string, any> the private settings
---@field Libs {ACH: LibAceConfigHelper}
---@field Options {args: table<string, table>}
---@field ShowPopup? boolean ElvUI asks for a reload when its options close
---@field NewModule fun(self: ElvUIEngine, name: string, ...: string): ElvUIMapSkinModule
---@field RegisterModule fun(self: ElvUIEngine, name: string)
---@field GetModule fun(self: ElvUIEngine, name: string): any
---@field UpdateMedia fun(self: ElvUIEngine, mediaType: string?)

---@class ElvUIMapSkinModule
---@field GetName fun(self: ElvUIMapSkinModule): string
---@field SecureHook fun(self: ElvUIMapSkinModule, object: table, method: string, handler: string)

---ElvUI's Skins module (Skins.lua): the handlers the plugin uses.
---@class ElvUISkins
---@field HandleButton fun(self: ElvUISkins, button: Frame, strip: boolean?)
---@field HandleCheckBox fun(self: ElvUISkins, checkBox: Frame)
---@field HandleCloseButton fun(self: ElvUISkins, button: Frame)
---@field HandleEditBox fun(self: ElvUISkins, editBox: Frame)
---@field HandleScrollBar fun(self: ElvUISkins, scrollBar: Frame)
---@field HandleSliderFrame fun(self: ElvUISkins, slider: Frame)
---@field HandleStepSlider fun(self: ElvUISkins, slider: Frame, minimal: boolean?)
---@field HandleTrimScrollBar fun(self: ElvUISkins, scrollBar: Frame)

---@class LibElvUIPlugin
---@field RegisterPlugin fun(self: LibElvUIPlugin, name: string, callback: fun())

---ElvUI's LibAceConfigHelper: the option builders the page uses.
---@class LibAceConfigHelper
---@field Group fun(self: LibAceConfigHelper, name: string, desc: string?, order: number, childGroups: string?, get: function?, set: function?, disabled: function?): {args: table<string, table>}
---@field Toggle fun(self: LibAceConfigHelper, name: string, desc: string?, order: number, tristate: boolean?, confirm: boolean?, width: (string|number)?, get: function?, set: function?, disabled: function?, hidden: function?): table
---@field Description fun(self: LibAceConfigHelper, name: string, order: number): table

---ElvUI's Toolkit adds the first few to every frame; the rest are the fields Blizzard's templates
---and the two addons give the frames the plugin knows them by.
---@class Frame
---@field SetTemplate fun(self: Frame, template: string?)
---@field CreateShadow fun(self: Frame, size: number?)
---@field shadow? Frame the shadow CreateShadow made
---@field iborder? Frame SetTemplate's inner border, without ElvUI's thin borders
---@field oborder? Frame SetTemplate's outer border, without ElvUI's thin borders
---@field customBackdropAlpha? number the alpha SetTemplate gives the backdrop over the template's
---@field callbackBackdropColor? fun(self: Frame) colours the backdrop in SetTemplate's place
---@field GetBackdropColor fun(self: Frame): number?, number?, number?, number?
---@field SetBackdropColor fun(self: Frame, r: number, g: number, b: number, a: number?)
---@field isDockWatch? boolean DockWatch's pins and box on the map
---@field SetBackdropBorderColor fun(self: Frame, r: number, g: number, b: number, a: number?)
---@field backdropInfo? table BackdropTemplate's, while it has a backdrop
---@field NineSlice? Frame the border of Blizzard's own windows
---@field TopLeftCorner? Texture a nine-slice's or backdrop's piece
---@field TopEdge? Texture a nine-slice's or backdrop's piece
---@field Left? Texture UIPanelButtonTemplate's, InputBoxTemplate's and MinimalTabTemplate's
---@field Middle? Texture
---@field Right? Texture
---@field NarrationGetName? function UIPanelCloseButton's narration mixin
---@field SetSelected? fun(self: Frame, selected: boolean) MinimalTabTemplate's
---@field IsSelected fun(self: Frame): boolean MinimalTabTemplate's
---@field GetThumb? fun(self: Frame): Frame MinimalScrollBar's
---@field Track? Frame MinimalScrollBar's
---@field ScrollUpButton? Frame UIPanelScrollBarTemplate's
---@field Slider? Frame MinimalSliderWithSteppersTemplate's
---@field Back? Frame MinimalSliderWithSteppersTemplate's
---@field ScrollContainer? Frame the world map's view
---@field icon? Texture a button's icon (MapSeek and OpenMap)
---@field edge? Texture MapSeek's MakeSquare: its gold edge
---@field bg? Texture MapSeek's MakeSquare and OpenMap's edge tabs: the face
---@field lit? Texture MapSeek's bar: the glow of the search that is on
---@field fill? Texture MapSeek's status line: how far the data is read
---@field pickup? Frame MapSeek's route steps: the flight path box
---@field text? FontString MapSeek's pinned spot: its line
---@field omBackdrop? Frame OpenMap's Look:Panel
---@field boxed? boolean OpenMap's menu tiles
---@field glow? Texture OpenMap's tiles: lit
---@field selected? Texture OpenMap's edge tabs: the selected edge
---@field hover? Texture OpenMap's edge tabs: the pointer's light
---@field main? Frame OpenMap's rail: its own tab
---@field arrow? Frame OpenMap's rail: the arrow that folds the favourites
---@field favs? Frame[] OpenMap's rail: the favourites' tabs
---@field list? Frame[] OpenMap's dungeon tabs
---@field _craftSheen? Texture OpenMap Flightmap's buttons: the gleam along the top
---@field IconSep? Texture OpenMap Flightmap's header buttons: the line after the icon
---@field CheckBox? Frame OpenMap Flightmap's switches
---@field _checked? boolean OpenMap Flightmap's switches: on
---@field editBox? Frame OpenMap Flightmap's AtlasLoot dialog: the link
---@field back Frame OpenMap's dungeon map: the button back to the world
---@field side Frame OpenMap's dungeon map: the side panel
---@field player? FontString OpenMap's coordinates: yours
---@field cursor? FontString OpenMap's coordinates: the pointer's

---ElvUI's Toolkit on textures.
---@class Texture
---@field SetTexCoords fun(self: Texture) crops an icon's border off

---DockWatch's bar during a flight.
---@class DockWatchFlightBar : StatusBar
---@field icon Texture

---A UIPanelScrollFrameTemplate frame, in the in-game tests.
---@class ElvUIMapSkinScrollFrame : Frame
---@field ScrollBar Frame

---Eltruism's addon object: ShadowColor colours a shadow CreateShadow made.
---@class EltruismAddon
---@field ShadowColor fun(self: EltruismAddon, shadow: Frame?)

---@type EltruismAddon?
ElvUI_EltreumUI = nil

---Eltruism's shadow settings (E.db.ElvUI_EltreumUI.skins.shadow).
---@class EltruismShadowSettings
---@field enable boolean
---@field length number

---WindTools' skin settings (E.private.WT.skins).
---@class WindToolsSkinSettings
---@field enable boolean
---@field shadow boolean

---@class WindToolsAddon
---@field Modules {Skins: {CreateShadow: fun(self: table, frame: Frame)}}

---WindTools' global: { W, F, ... }.
---@class WindToolsGlobal
---@field [1] WindToolsAddon

---@type WindToolsGlobal?
WindTools = nil

---The plugin's settings in the profile (Core.lua's P[NAME]).
---@class ElvUIMapSkinSettings
---@field openmap boolean skin OpenMap
---@field mapseek boolean skin MapSeek
---@field dockwatch boolean skin DockWatch
---@field flightmap boolean skin OpenMap Flightmap
---@field shadow boolean Eltruism's or WindTools' shadow round the windows and lists
---@field opaque boolean the backdrops without ElvUI's see-through alpha

---Shadow.lua.
---@class ElvUIMapSkinShadow
---@field variants {eltruism: string, windtools: string}
---@field AddonLoaded fun(): boolean
---@field Variant fun(): string?
---@field Update fun(frame: Frame)

---Watch.lua.
---@class ElvUIMapSkinWatch
---@field INTERVAL number
---@field Await fun(name: string, found: fun(frame: Frame))
---@field Add fun(frame: Frame, visitor: fun(child: Frame))
---@field Start fun()

---A global name Watch.lua waits for.
---@class ElvUIMapSkinAwaited
---@field name string
---@field found fun(frame: Frame)

---A frame Watch.lua watches.
---@class ElvUIMapSkinWatched
---@field frame Frame
---@field visitor fun(child: Frame)
---@field count number the children it had at the last visit

---Skin.lua.
---@class ElvUIMapSkinSkin
---@field kinds table<string, string>
---@field Kind fun(frame: Frame): string?
---@field HideTextures fun(frame: Frame, layer: string?)
---@field Backdrop fun(frame: Frame)
---@field Panel fun(frame: Frame)
---@field FadedPanel fun(frame: Frame)
---@field BarTexture fun(bar: StatusBar)
---@field StatusBar fun(bar: StatusBar)
---@field Glow fun(button: Frame, glow: Texture)
---@field Part fun(frame: Frame)
---@field Refresh fun()

---_DebugLog's global (a window of log tabs); nil when it is not loaded.
---@class DebugLogApi
---@field DebugLog fun(tab: string, format: string, ...: string) adds a line to the tab, made on first use

---@type DebugLogApi?
DLAPI = nil

---The addon's private namespace, shared by its files.
---@class ElvUIMapSkinNamespace
---@field NAME string
---@field addons table<string, string> the folders of the addons this skins, by their switch's key
---@field db fun(): ElvUIMapSkinSettings
---@field Update fun()
---@field InsertOptions fun()
---@field Shadow ElvUIMapSkinShadow
---@field Watch ElvUIMapSkinWatch
---@field Skin ElvUIMapSkinSkin
---@field MapSeek {Start: fun()}
---@field OpenMap {Start: fun()}
---@field DockWatch {Start: fun()}
---@field FlightMap {Start: fun()}
---@field Log fun(category: string, text: string, problem: string?)
