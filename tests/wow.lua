-- A simulated client for the plugin. ElvUI: E with its media and profile, SetTemplate and
-- CreateShadow as Toolkit.lua has them, the Skins module's handlers (each marks the frame with its
-- name), LibElvUIPlugin, AceLocale and LibAceConfigHelper. Eltruism and WindTools: their shadow
-- settings and makers. MapSeek 1.6.3, OpenMap v0.8.18, DockWatch 1.8.6 and OpenMap Flightmap 1.0.12:
-- the frames the skin looks for, built as their own code builds them, empty of what they show.
-- NewClient() resets the globals, loads the .toc's files, then logs in.

---@class TestClientOptions
---@field name string? the folder name the plugin is loaded under, default ElvUI_MapSkin
---@field mapseek boolean? MapSeek is loaded, default on
---@field openmap boolean? OpenMap is loaded, default on
---@field dockwatch boolean? DockWatch is loaded, default on
---@field flightmap boolean? OpenMap Flightmap is loaded, default on
---@field db table? the plugin's settings in the profile, over its defaults
---@field eltruism boolean? Eltruism (ElvUI_EltreumUI) is loaded, with its shadows on (true) or off
---@field windtools boolean? ElvUI_WindTools is loaded, with its skins on (true) or off
---@field windtoolsShadow boolean? WindTools' own shadow option, default on

---@param t table
---@return table
local function copy(t)
    local c = {}
    for k, v in pairs(t) do
        c[k] = type(v) == "table" and copy(v) or v
    end
    return c
end

-- The global frames of the addons, taken away again for every client.
local GLOBALS = {
    "MapSeekFrame",
    "MapSeekBox",
    "MapSeekLayer",
    "MapSeekList",
    "MapSeekListSide",
    "MapSeekMore",
    "MapSeekMiniMenu",
    "MapSeekSettings",
    "MapSeekCard",
    "MapSeekBooks",
    "MapSeekExplore",
    "MapSeekFarmList",
    "OpenMapMenu",
    "OpenMapPins",
    "OpenMapPinEditor",
    "OpenMapDungeonView",
    "DockWatchFrame",
    "DockWatchFlightCastBar",
    "DockWatchBugReportFrame",
    "STBU_OpenMapFlightContainer",
    "STBU_OpenMapFlightTimer",
    "STBU_OpenMapFlightALJDialog",
    "WorldMapFrame",
}

---@param opts TestClientOptions?
function NewClient(opts)
    opts = opts or {}
    local name = opts.name or "ElvUI_MapSkin"
    local client = { modules = {}, ns = {}, NAME = name }
    for _, global in ipairs(GLOBALS) do
        _G[global] = nil
    end

    function hooksecurefunc(object, method, hook)
        local original = object[method]
        object[method] = function(...)
            local results = { original(...) }
            hook(...)
            return unpack(results)
        end
    end

    function wipe(t)
        for k in pairs(t) do
            t[k] = nil
        end
        return t
    end

    ---A region: a texture with its layer, atlas, alpha and whether it shows, or a font string.
    ---@param kind string
    ---@param parent table
    ---@param layer string?
    ---@return table
    local function Region(kind, parent, layer)
        local r = { kind = kind, parent = parent, layer = layer or "ARTWORK", shown = true, alpha = 1 }
        function r:IsObjectType(objectType)
            return self.kind == objectType
        end
        function r:GetParent()
            return self.parent
        end
        function r:GetDrawLayer()
            return self.layer
        end
        function r:SetAlpha(a)
            self.alpha = a
        end
        function r:Show()
            self.shown = true
        end
        function r:Hide()
            self.shown = false
        end
        function r:SetShown(shown)
            self.shown = shown and true or false
        end
        function r:IsShown()
            return self.shown
        end
        if kind == "Texture" then
            function r:SetAtlas(atlas)
                self.atlas = atlas
            end
            function r:GetAtlas()
                return self.atlas
            end
            -- ElvUI's toolkit: an icon without its border.
            function r:SetTexCoords()
                self.cropped = true
            end
        end
        return r
    end

    ---A frame as the client makes one, with the backdrop API on every frame (ElvUI's SetTemplate
    ---adds BackdropTemplate where it is missing), ElvUI's toolkit, and the scripts a test can fire.
    ---@param kind string? the object type, default "Frame"
    ---@param parent table?
    ---@param frameName string? a global name, as CreateFrame's
    ---@return table
    local function Frame(kind, parent, frameName)
        local f = { kind = kind or "Frame", children = {}, regions = {}, scripts = {}, shown = true, alpha = 1 }
        f.parent, f.points = parent, {}
        f.level = parent and parent.level + 1 or 0
        if parent then parent.children[#parent.children + 1] = f end
        if frameName then _G[frameName] = f end
        function f:IsObjectType(objectType)
            return self.kind == objectType or (objectType == "Button" and self.kind == "CheckButton")
        end
        function f:IsForbidden()
            return self.forbidden == true
        end
        function f:GetParent()
            return self.parent
        end
        function f:SetPoint(...)
            self.points[#self.points + 1] = { ... }
        end
        function f:GetFrameLevel()
            return self.level
        end
        function f:SetFrameLevel(level)
            self.level = level
        end
        function f:GetChildren()
            return unpack(self.children)
        end
        function f:GetNumChildren()
            return #self.children
        end
        function f:GetRegions()
            return unpack(self.regions)
        end
        function f:CreateTexture(_, layer)
            local t = Region("Texture", self, layer)
            self.regions[#self.regions + 1] = t
            return t
        end
        function f:CreateFontString(_, layer)
            local fs = Region("FontString", self, layer)
            self.regions[#self.regions + 1] = fs
            return fs
        end
        function f:Show()
            self.shown = true
        end
        function f:Hide()
            self.shown = false
        end
        function f:IsShown()
            return self.shown
        end
        function f:IsVisible()
            return self.shown and (self.parent == nil or self.parent:IsVisible())
        end
        function f:SetScript(script, fn)
            self.scripts[script] = fn
        end
        function f:HookScript(script, fn)
            local original = self.scripts[script]
            self.scripts[script] = function(...)
                if original then original(...) end
                fn(...)
            end
        end
        ---Runs a script as the client does, the hooks after it included.
        function f:Fire(script)
            self.scripts[script](self)
        end
        -- Backdrop.lua's ApplyBackdrop: a new backdrop starts out white, through the frame's methods.
        function f:SetBackdrop(info)
            self.backdropInfo = info
            self:SetBackdropColor(1, 1, 1, 1)
            self:SetBackdropBorderColor(1, 1, 1, 1)
        end
        function f:SetBackdropColor(r, g, b, a)
            self.backdropColor = { r, g, b, a or 1 }
        end
        function f:GetBackdropColor()
            if self.backdropColor then return unpack(self.backdropColor) end
        end
        function f:SetBackdropBorderColor(r, g, b, a)
            self.borderColor = { r, g, b, a or 1 }
        end
        function f:SetTemplate(...)
            return client.E:SetTemplate(self, ...)
        end
        function f:CreateShadow(size)
            self.shadow = Frame("Frame", self)
            self.shadow:SetBackdrop({ edgeSize = size })
            self.shadow.length = size
        end
        return f
    end
    client.Frame = Frame
    client.ticks = {}

    UIParent = Frame("Frame")
    function CreateFrame(kind, frameName, parent, template)
        local f = Frame(kind, parent, frameName)
        if template == "UIPanelButtonTemplate" then
            f.Left, f.Middle, f.Right = f:CreateTexture(), f:CreateTexture(), f:CreateTexture()
        elseif template == "UIPanelCloseButton" then
            function f:NarrationGetName() end
        elseif template == "InputBoxTemplate" or template == "SearchBoxTemplate" then
            f.Left, f.Middle, f.Right = f:CreateTexture(), f:CreateTexture(), f:CreateTexture()
        elseif template == "MinimalTabTemplate" then
            f.Left, f.Middle, f.Right = f:CreateTexture(), f:CreateTexture(), f:CreateTexture()
            function f:SetSelected(on)
                self.selected = on
            end
            function f:IsSelected()
                return self.selected == true
            end
        elseif template == "UIPanelScrollFrameTemplate" then
            f.ScrollBar = Frame("Slider", f)
            f.ScrollBar.ScrollUpButton = Frame("Button", f.ScrollBar)
        elseif template == "MinimalScrollBar" then
            f.Track = Frame("Frame", f)
            function f:GetThumb() end
        elseif template == "MinimalSliderWithSteppersTemplate" then
            f.Slider = Frame("Slider", f)
            f.Back, f.Forward = Frame("Button", f), Frame("Button", f)
        elseif template == "NineSlicePanelTemplate" then
            for _, piece in ipairs({ "TopLeftCorner", "TopEdge", "BottomEdge" }) do
                f[piece] = f:CreateTexture()
            end
        end
        return f
    end

    -- LibStub with the libraries the plugin asks for.
    local locales = {}
    local ACH = {}
    function ACH:Group(groupName, desc, order, childGroups, get, set)
        return { type = "group", name = groupName, desc = desc, order = order, get = get, set = set, args = {} }
    end
    function ACH:Toggle(toggleName, desc, order, _, _, width, get, set, disabled)
        return {
            type = "toggle",
            name = toggleName,
            desc = desc,
            order = order,
            width = width,
            get = get,
            set = set,
            disabled = disabled,
        }
    end
    function ACH:Description(descName, order)
        return { type = "description", name = descName, order = order }
    end
    local libs = {
        ["AceLocale-3.0"] = {
            NewLocale = function(_, app, _, isDefault)
                if not isDefault then return nil end
                locales[app] = {}
                return locales[app]
            end,
            GetLocale = function(_, app)
                return locales[app]
            end,
        },
        ["LibElvUIPlugin-1.0"] = {
            RegisterPlugin = function(_, pluginName, callback)
                client.plugin = pluginName
                client.optionsCallback = callback
            end,
        },
    }
    -- ElvUI's LibStub: the libraries above, and those the .toc loads (Libs/) registered anew.
    LibStub = setmetatable({}, {
        __call = function(_, libName)
            return assert(libs[libName], "no library " .. libName)
        end,
    })
    function LibStub:NewLibrary(libName)
        libs[libName] = {}
        return libs[libName]
    end

    -- ElvUI: the engine, its profile defaults (P) and media.
    local E = { Libs = { ACH = ACH }, Options = { args = {} }, private = {} }
    local P = {}
    E.media = {
        backdropcolor = { r = 0.1, g = 0.1, b = 0.1 },
        backdropfadecolor = { r = 0.06, g = 0.06, b = 0.06, a = 0.8 },
        bordercolor = { r = 0, g = 0, b = 0 },
        rgbvaluecolor = { r = 0.2, g = 0.6, b = 1 },
        blankTex = "Interface\\ElvUI\\Blank",
        normTex = "Interface\\ElvUI\\Norm",
    }
    client.E = E

    ---Toolkit.lua's SetTemplate: ElvUI's blank backdrop, its colours (the faded one for
    ---"Transparent", the frame's customBackdropAlpha over the alpha) unless the frame has a
    ---callbackBackdropColor to do that, the border colour.
    function E:SetTemplate(frame, template)
        frame.template = template or "Default"
        frame.templated = (frame.templated or 0) + 1
        frame:SetBackdrop({ edgeFile = self.media.blankTex, bgFile = self.media.blankTex, edgeSize = 1 })
        if frame.callbackBackdropColor then
            frame:callbackBackdropColor()
        else
            local c = template == "Transparent" and self.media.backdropfadecolor or self.media.backdropcolor
            local a = frame.customBackdropAlpha or (template == "Transparent" and c.a) or 1
            frame:SetBackdropColor(c.r, c.g, c.b, a)
        end
        local b = self.media.bordercolor
        frame:SetBackdropBorderColor(b.r, b.g, b.b, 1)
    end
    function E:UpdateMedia(_) end

    -- Skins.lua's handlers: each adds its name to the frame's list.
    local S = {}
    for _, handler in ipairs({
        "HandleButton",
        "HandleCloseButton",
        "HandleEditBox",
        "HandleCheckBox",
        "HandleScrollBar",
        "HandleTrimScrollBar",
        "HandleSliderFrame",
        "HandleStepSlider",
    }) do
        S[handler] = function(_, frame)
            frame.handled = (frame.handled and frame.handled .. " " or "") .. handler
        end
    end
    function E:GetModule(moduleName)
        return ({ Skins = S })[moduleName]
    end
    function E:NewModule(moduleName)
        local module = { name = moduleName }
        function module:GetName()
            return self.name
        end
        function module:SecureHook(object, method, handler)
            hooksecurefunc(object, method, function(...)
                self[handler](self, ...)
            end)
        end
        client.modules[moduleName] = module
        return module
    end
    function E:RegisterModule(moduleName)
        client.registered = moduleName
    end
    ElvUI = { E, {}, {}, P, {} }

    local map = Frame("Frame", UIParent, "WorldMapFrame")
    map.ScrollContainer = Frame("ScrollFrame", map)
    map.BorderFrame = Frame("Frame", map)
    map.BorderFrame.NineSlice = CreateFrame("Frame", nil, map.BorderFrame, "NineSlicePanelTemplate")
    client.map = map

    ---MapSeek's MakeSquare (UI.lua), with the glow its searches have.
    ---@param parent table
    ---@param lit boolean?
    ---@return table
    local function Square(parent, lit)
        local b = CreateFrame("Button", nil, parent)
        b.edge, b.bg, b.icon = b:CreateTexture(nil, "BACKGROUND"), b:CreateTexture(nil, "BACKGROUND"), b:CreateTexture()
        if lit then
            b.lit = b:CreateTexture(nil, "OVERLAY")
            b.lit:Hide()
        end
        return b
    end

    ---A flat panel of MapSeek's by its global name.
    ---@param panelName string
    ---@param parent table?
    ---@return table
    function client:MapSeekPanel(panelName, parent)
        local f = CreateFrame("Frame", panelName, parent or map)
        f:SetBackdrop({ edgeSize = 1 })
        return f
    end

    ---MapSeek's bar, search strip, status line and layer, as UI.Create and Pins.lua make them.
    ---@return table parts
    function client:BuildMapSeek()
        local bar = CreateFrame("Frame", "MapSeekFrame", map)
        local parts = { bar = bar, search = Square(bar, true), near = Square(bar) }
        local strip = CreateFrame("Frame", nil, map)
        parts.star = CreateFrame("Button", nil, strip)
        strip.bg, strip.rim = strip:CreateTexture(nil, "BACKGROUND"), strip:CreateTexture(nil, "BORDER")
        parts.strip = strip
        parts.box = CreateFrame("EditBox", "MapSeekBox", strip, "SearchBoxTemplate")
        local status = CreateFrame("Frame", nil, bar)
        status.bg, status.rim = status:CreateTexture(nil, "BACKGROUND"), status:CreateTexture(nil, "BORDER")
        status.fill = status:CreateTexture(nil, "ARTWORK")
        parts.status = status
        parts.layer = CreateFrame("Frame", "MapSeekLayer", map.ScrollContainer)
        self.mapseek = parts
        return parts
    end

    ---OpenMap's Look:Window (Core.lua): the nine-slice, the rock and its shade, a title, a close button.
    ---@param f table
    ---@return table f
    local function Window(f)
        f.nine = CreateFrame("Frame", nil, f, "NineSlicePanelTemplate")
        f.rock, f.shade = f:CreateTexture(nil, "BACKGROUND"), f:CreateTexture(nil, "BACKGROUND")
        f.title = f:CreateFontString(nil, "OVERLAY")
        f.x = CreateFrame("Button", nil, f, "UIPanelCloseButton")
        return f
    end
    client.Window = Window

    ---OpenMap's Look:Panel.
    ---@param f table
    ---@return table f
    local function Panel(f)
        f.omBackdrop = CreateFrame("Frame", nil, f)
        f.omBackdrop:SetBackdrop({ edgeSize = 1 })
        return f
    end
    client.Panel = Panel

    ---OpenMap's Look:Dropdown.
    ---@param f table
    ---@return table f
    local function Dropdown(f)
        f.art = f:CreateTexture(nil, "BACKGROUND")
        f.art:SetAtlas("common-dropdown-bg")
        return f
    end
    client.Dropdown = Dropdown

    ---A tab at the map's edge (Panel.lua's RailTab, Dungeons.lua's side tabs).
    ---@param parent table
    ---@return table
    function client.EdgeTab(parent)
        local b = CreateFrame("Button", nil, parent)
        b.bg, b.hover = b:CreateTexture(nil, "BACKGROUND"), b:CreateTexture(nil, "HIGHLIGHT")
        b.selected, b.icon = b:CreateTexture(nil, "OVERLAY"), b:CreateTexture()
        b.selected:Hide()
        b.glow = b.selected
        return b
    end

    ---OpenMap's menu, rail, title search and coordinates.
    ---@return table parts
    function client:BuildOpenMap()
        local parts = {}
        local menu = Window(CreateFrame("Frame", "OpenMapMenu", map))
        parts.menu = menu
        -- A tile (Panel.lua's Tile with an icon size): SetLit gives the border its own colour first.
        local tile = CreateFrame("Button", nil, menu)
        tile.boxed, tile.icon, tile.glow = true, tile:CreateTexture(), tile:CreateTexture(nil, "OVERLAY")
        tile:SetBackdrop({ edgeSize = 1 })
        function tile:SetLit(lit)
            self:SetBackdropBorderColor(0.55, 0.42, 0.25, 1)
            self.glow:SetShown(lit)
        end
        tile:SetLit(false)
        parts.tile = tile
        parts.tab = CreateFrame("Button", nil, menu, "MinimalTabTemplate")
        parts.bodyBar = CreateFrame("Slider", nil, menu)
        parts.grip = CreateFrame("Button", nil, menu)
        parts.checks = CreateFrame("Frame", nil, CreateFrame("ScrollFrame", nil, menu))
        parts.slider = CreateFrame("Frame", nil, parts.checks, "MinimalSliderWithSteppersTemplate")
        parts.defaults = CreateFrame("Button", nil, parts.checks, "UIPanelButtonTemplate")

        local rail = CreateFrame("Frame", nil, map)
        rail.main, rail.arrow, rail.favs = self.EdgeTab(rail), CreateFrame("Button", nil, rail), {}
        parts.rail = rail

        local holder = CreateFrame("Frame", nil, map)
        parts.find = CreateFrame("EditBox", nil, holder, "SearchBoxTemplate")
        parts.found = Dropdown(CreateFrame("Frame", nil, holder))

        local coords = CreateFrame("Frame", nil, map.ScrollContainer)
        for _, key in ipairs({ "player", "cursor" }) do
            local pill = CreateFrame("Frame", nil, coords)
            pill:SetBackdrop({ edgeSize = 1 })
            coords[key] = pill:CreateFontString()
        end
        parts.coords = coords
        self.openmap = parts
        return parts
    end

    ---The dungeon map (Dungeons.lua's view): its top bar, side panel and side tabs.
    ---@return table view
    function client:BuildDungeonView()
        local view = CreateFrame("Frame", "OpenMapDungeonView", map.ScrollContainer)
        local bar = CreateFrame("Frame", nil, view)
        view.bar, bar.bg = bar, bar:CreateTexture(nil, "BACKGROUND")
        view.back = CreateFrame("Button", nil, bar, "UIPanelButtonTemplate")
        view.side = CreateFrame("Frame", nil, view)
        view.side.bg = view.side:CreateTexture(nil, "BACKGROUND")
        view.side.scroll = CreateFrame("ScrollFrame", nil, view.side, "UIPanelScrollFrameTemplate")
        view.sideTabs = CreateFrame("Frame", nil, map)
        view.sideTabs.list = { self.EdgeTab(view.sideTabs), self.EdgeTab(view.sideTabs) }
        return view
    end

    ---DockWatch's window, and what it puts on the map (DockWatchMap.lua's init): a layer over the
    ---view with a pin and the box of departures.
    ---@return table parts
    function client:BuildDockWatch()
        local window = self:MapSeekPanel("DockWatchFrame", UIParent)
        window:SetBackdropColor(0, 0, 0, 0.7)
        local overlay = CreateFrame("Frame", nil, map.ScrollContainer)
        local pin, box = CreateFrame("Frame", nil, overlay), CreateFrame("Frame", nil, overlay)
        pin.isDockWatch, box.isDockWatch = true, true
        box:SetBackdrop({ edgeSize = 12 })
        box:SetBackdropColor(0, 0, 0, 0.75)
        return { window = window, overlay = overlay, pin = pin, box = box }
    end

    ---DockWatch's bar during a flight, made when the first one starts.
    ---@return table bar
    function client:BuildFlightBar()
        local bar = CreateFrame("StatusBar", "DockWatchFlightCastBar", UIParent)
        function bar:SetStatusBarTexture(texture)
            self.barTexture = texture
        end
        bar.icon = bar:CreateTexture()
        return bar
    end

    ---A bar of OpenMap Flightmap's window: a plain frame with a background and a line.
    ---@param window table
    ---@return table
    local function FlightBar(window)
        local f = CreateFrame("Frame", nil, window)
        f.bg, f.divider = f:CreateTexture(nil, "BACKGROUND"), f:CreateTexture(nil, "ARTWORK")
        return f
    end

    ---TaxiMap.lua's StyleMasterButton: gold, brighter while on or under the pointer.
    ---@param b table
    ---@param bright boolean?
    local function StyleMasterButton(b, bright)
        b:SetBackdropColor(0.12, 0.09, 0.065, 0.95)
        b:SetBackdropBorderColor(bright and 0.98 or 0.54, 0.41, 0.21, 0.9)
    end

    ---@param parent table
    ---@return table
    local function MasterButton(parent)
        local b = CreateFrame("Button", nil, parent)
        b:SetBackdrop({ edgeSize = 10 })
        b._craftSheen = b:CreateTexture(nil, "BACKGROUND")
        b:SetScript("OnEnter", function(self)
            StyleMasterButton(self, true)
        end)
        b:SetScript("OnLeave", function(self)
            StyleMasterButton(self, self._checked)
        end)
        StyleMasterButton(b)
        return b
    end

    ---OpenMap Flightmap's window at the flight master (TaxiMap.lua's BuildUI), over the game's own.
    ---@return table parts
    function client:BuildFlightMap()
        local taxi = CreateFrame("Frame", nil, UIParent)
        local window = self:MapSeekPanel("STBU_OpenMapFlightContainer", taxi)
        local parts = { window = window, header = FlightBar(window), toolbar = FlightBar(window) }
        parts.portrait = CreateFrame("Button", nil, window)
        parts.portrait.art = parts.portrait:CreateTexture()
        parts.world = MasterButton(parts.header)
        parts.world.IconSep = parts.world:CreateTexture()
        parts.search = CreateFrame("EditBox", nil, parts.toolbar, "SearchBoxTemplate")
        local quests = MasterButton(parts.toolbar)
        quests.CheckBox = CreateFrame("Frame", nil, quests)
        quests.CheckBox:SetBackdrop({ edgeSize = 1 })
        function quests:SetChecked(on)
            self._checked = on
            self.CheckBox:SetBackdropBorderColor(on and 0.95 or 0.45, 0.36, 0.2, 0.8)
            StyleMasterButton(self, on)
        end
        quests:SetChecked(true)
        parts.quests = quests
        parts.map = CreateFrame("Frame", nil, window)
        parts.map:SetBackdrop({ edgeSize = 10 })
        return parts
    end

    ---Its timer during a flight (FlightTimer.lua's EnsureUI).
    ---@return table parts
    function client:BuildFlightTimer()
        local timer = self:MapSeekPanel("STBU_OpenMapFlightTimer", UIParent)
        local icon, holder = CreateFrame("Frame", nil, timer), FlightBar(timer)
        icon:SetBackdrop({ edgeSize = 1 })
        local bar = CreateFrame("StatusBar", nil, holder)
        function bar:SetStatusBarTexture(texture)
            self.barTexture = texture
        end
        return { timer = timer, icon = icon, holder = holder, bar = bar }
    end

    -- The plugin's files, then login: ElvUI reads the profile, defaults included.
    for _, file in ipairs(TOC_FILES) do
        assert(loadfile(file))(name, client.ns)
    end
    E.db = copy(P)
    for k, v in pairs(opts.db or {}) do
        E.db[name][k] = v
    end
    -- WindTools: its skin settings and its Skins module's CreateShadow.
    _G.WindTools = nil
    if opts.windtools ~= nil then
        E.private.WT = { skins = { enable = opts.windtools, shadow = opts.windtoolsShadow ~= false } }
        local W = {
            Modules = {
                Skins = {
                    CreateShadow = function(_, frame)
                        frame.shadow = Frame("Frame", frame)
                        frame.shadow.wind = true
                    end,
                },
            },
        }
        _G.WindTools = { W }
    end
    -- Eltruism: its shadow settings and ShadowColor.
    _G.ElvUI_EltreumUI = nil
    if opts.eltruism ~= nil then
        E.db.ElvUI_EltreumUI = { skins = { shadow = { enable = opts.eltruism, length = 4 } } }
        _G.ElvUI_EltreumUI = {
            ShadowColor = function(_, shadow)
                shadow.colored = true
            end,
        }
    end
    C_AddOns = {
        IsAddOnLoaded = function(addon)
            local loaded = { MapSeek = opts.mapseek, OpenMap = opts.openmap, DockWatch = opts.dockwatch }
            loaded.STBU_OpenMapFlightmap = opts.flightmap
            return loaded[addon] ~= false
        end,
    }
    for _, module in pairs(client.modules) do
        module:Initialize()
    end

    ---Lets time pass: the OnUpdate of every frame on UIParent that shows.
    ---@param elapsed number? default 1 second
    function client:Tick(elapsed)
        for _, frame in ipairs({ UIParent:GetChildren() }) do
            local update = frame.scripts.OnUpdate
            if update and frame:IsVisible() then update(frame, elapsed or 1) end
        end
    end
    ---Loads ElvUI_Options: LibElvUIPlugin runs the plugin's callback.
    function client:LoadOptions()
        self.optionsCallback()
        return E.Options.args[name]
    end
    ---Changes a setting as its option on the page does.
    function client:Set(key, value)
        local page = self:LoadOptions();
        (page.args[key].set or page.set)({ key }, value)
    end
    return client
end
