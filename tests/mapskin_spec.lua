-- The plugin on the test client (tests/wow.lua): the addons' frames found and painted in
-- ElvUI's look however late they are made, the lit states, the shadows, and the options page.

---@param c ElvUIColor
---@param a number?
---@return number[]
local function rgba(c, a)
    return { c.r, c.g, c.b, a or 1 }
end

describe("the plugin", function()
    it("takes every name the game sees from its folder", function()
        local client = NewClient({ name = "Tester" })
        assert.are.equal("Tester", client.plugin)
        assert.are.equal("Tester", client.registered)
        assert.is_table(client.E.db.Tester)
        assert.is_table(client:LoadOptions())
    end)

    it("does nothing without the addons it skins", function()
        local client = NewClient({ openmap = false, mapseek = false, dockwatch = false, flightmap = false })
        client:Tick()
        client.E:UpdateMedia()
        assert.is_nil(client.map.template)
    end)
end)

describe("the watch", function()
    it("looks only now and then, and finds frames made after a look", function()
        local client = NewClient()
        client:Tick()
        local list = client:MapSeekPanel("MapSeekList")
        client:Tick(0.01)
        assert.is_nil(list.template)
        client:Tick()
        assert.are.equal("Transparent", list.template)
    end)

    it("paints what a window gets later, once, and not while it is hidden", function()
        local client = NewClient()
        local settings = client:MapSeekPanel("MapSeekSettings")
        client:Tick()
        settings:Hide()
        local check = CreateFrame("CheckButton", nil, settings)
        client:Tick()
        assert.is_nil(check.handled)
        settings:Show()
        client:Tick()
        client:Tick()
        assert.are.equal("HandleCheckBox", check.handled)
        assert.are.equal(1, settings.templated)
    end)

    it("leaves the map's other frames and forbidden ones alone", function()
        local client = NewClient()
        local other = CreateFrame("Frame", nil, client.map)
        local button = CreateFrame("Button", nil, other, "UIPanelButtonTemplate")
        local forbidden = client.Panel(CreateFrame("Frame", nil, client.map))
        forbidden.forbidden = true
        client:Tick()
        assert.is_nil(button.handled)
        assert.is_nil(forbidden.omBackdrop.template)
        assert.is_nil(client.map.BorderFrame.template)
        assert.are.equal(1, client.map.BorderFrame.NineSlice.TopEdge.alpha)
    end)
end)

describe("MapSeek", function()
    local panels = {
        "MapSeekList",
        "MapSeekListSide",
        "MapSeekMore",
        "MapSeekMiniMenu",
        "MapSeekSettings",
        "MapSeekCard",
        "MapSeekBooks",
        "MapSeekExplore",
        "MapSeekFarmList",
    }

    it("gets ElvUI's backdrop on every list, menu and window", function()
        local client = NewClient({ eltruism = true })
        local frames = {}
        for i, name in ipairs(panels) do
            frames[i] = client:MapSeekPanel(name)
        end
        client:Tick()
        for i, name in ipairs(panels) do
            assert.are.equal("Transparent", frames[i].template, name)
            assert.is_true(frames[i].shadow.colored, name)
        end
    end)

    it("gets ElvUI's controls in its windows", function()
        local client = NewClient()
        local card = client:MapSeekPanel("MapSeekCard", UIParent)
        local scroll = CreateFrame("ScrollFrame", nil, card, "UIPanelScrollFrameTemplate")
        local close = CreateFrame("Button", nil, card, "UIPanelCloseButton")
        local settings = client:MapSeekPanel("MapSeekSettings")
        local page = CreateFrame("Frame", nil, settings)
        local button = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
        local edit = CreateFrame("EditBox", nil, page, "InputBoxTemplate")
        local plainEdit = CreateFrame("EditBox", nil, page)
        local slider = CreateFrame("Slider", nil, page)
        local bar = CreateFrame("EventFrame", nil, page, "MinimalScrollBar")
        local row = CreateFrame("Button", nil, page)
        client:Tick()
        assert.are.equal("HandleScrollBar", scroll.ScrollBar.handled)
        assert.are.equal("HandleCloseButton", close.handled)
        assert.are.equal("HandleButton", button.handled)
        assert.are.equal("HandleEditBox", edit.handled)
        assert.is_nil(plainEdit.handled)
        assert.are.equal("HandleSliderFrame", slider.handled)
        assert.are.equal("HandleTrimScrollBar", bar.handled)
        assert.is_nil(row.handled)
    end)

    it("gets ElvUI's backdrop on the search strip and the status line, their own art gone", function()
        local client = NewClient({ eltruism = true })
        local parts = client:BuildMapSeek()
        client:Tick()
        for _, frame in ipairs({ parts.strip, parts.status }) do
            assert.are.equal(0, frame.bg.alpha)
            assert.are.equal(0, frame.rim.alpha)
            assert.is_nil(frame.shadow)
        end
        assert.are.equal("Transparent", parts.status.template)
        assert.are.equal(1, parts.status.fill.alpha)
        assert.are.equal("HandleEditBox", parts.box.handled)
    end)

    it("covers the breadcrumbs behind the search strip, under the box and the star", function()
        local client = NewClient()
        local parts = client:BuildMapSeek()
        client:Tick()
        local strip = parts.strip
        local cover = strip.children[#strip.children]
        assert.are.equal("Transparent", cover.template)
        assert.are.same({
            { "TOPLEFT", strip, "TOPLEFT", -2, 2 },
            { "BOTTOMRIGHT", strip, "BOTTOMRIGHT", 0, -2 },
        }, cover.points)
        assert.are.equal(strip:GetFrameLevel(), cover:GetFrameLevel())
        assert.is_true(cover:GetFrameLevel() < parts.box:GetFrameLevel())
        assert.is_true(cover:GetFrameLevel() < parts.star:GetFrameLevel())
    end)

    it("gets ElvUI's buttons on its bar, the border in ElvUI's colour while a search is on", function()
        local client = NewClient()
        local parts = client:BuildMapSeek()
        client:Tick()
        local media, search = client.E.media, parts.search
        assert.are.equal("Default", search.template)
        assert.are.equal("Default", parts.near.template)
        assert.are.equal(0, search.edge.alpha)
        assert.are.equal(0, search.bg.alpha)
        assert.are.same(rgba(media.bordercolor), search.borderColor)
        search.lit:SetShown(true)
        assert.are.same(rgba(media.rgbvaluecolor), search.borderColor)
        search.lit:Hide()
        assert.are.same(rgba(media.bordercolor), search.borderColor)
        search.lit:Show()
        search.lit:SetAlpha(1)
        assert.are.equal(0, search.lit.alpha)
        assert.are.same(rgba(media.rgbvaluecolor), search.borderColor)
    end)

    it("gets ElvUI's backdrop on the route's steps and the pinned spot, not on its markers", function()
        local client = NewClient()
        local layer = client:BuildMapSeek().layer
        local route = CreateFrame("Frame", nil, layer)
        route:SetBackdrop({ edgeSize = 1 })
        route.pickup = CreateFrame("CheckButton", nil, route)
        local spot = CreateFrame("Button", nil, layer)
        spot:SetBackdrop({ edgeSize = 1 })
        spot.text = spot:CreateFontString()
        local marker = CreateFrame("Button", nil, layer)
        client:Tick()
        assert.are.equal("Transparent", route.template)
        assert.are.equal("HandleCheckBox", route.pickup.handled)
        assert.are.equal("Transparent", spot.template)
        assert.is_nil(marker.template)
    end)

    it("keeps its own look with its switch off", function()
        local client = NewClient({ db = { mapseek = false } })
        local list = client:MapSeekPanel("MapSeekList")
        client:Tick()
        assert.is_nil(list.template)
    end)
end)

describe("OpenMap", function()
    it("gets ElvUI's backdrop on its windows instead of the metal border and rock", function()
        local client = NewClient({ eltruism = true })
        local menu = client:BuildOpenMap().menu
        local editor = client.Window(CreateFrame("Frame", "OpenMapPinEditor", UIParent))
        local ask = client.Window(CreateFrame("Frame", nil, client.map))
        client:Tick()
        for _, window in ipairs({ menu, editor, ask }) do
            assert.are.equal("Transparent", window.template)
            assert.is_true(window.shadow.colored)
            assert.are.equal(0, window.nine.TopEdge.alpha)
            assert.are.equal(0, window.rock.alpha)
            assert.are.equal(0, window.shade.alpha)
            assert.are.equal(1, window.title.alpha)
            assert.are.equal("HandleCloseButton", window.x.handled)
        end
    end)

    it("gets ElvUI's controls in its menu", function()
        local client = NewClient()
        local parts = client:BuildOpenMap()
        client:Tick()
        assert.are.equal("HandleSliderFrame", parts.bodyBar.handled)
        assert.are.equal("HandleStepSlider", parts.slider.handled)
        assert.is_nil(parts.slider.Slider.handled)
        assert.are.equal("HandleButton", parts.defaults.handled)
        assert.is_nil(parts.grip.handled)
    end)

    it("gets ElvUI's tiles and tabs in its menu, the lit or picked one in ElvUI's colour", function()
        local client = NewClient()
        local parts = client:BuildOpenMap()
        client:Tick()
        local media = client.E.media
        for _, set in ipairs({
            function(on)
                parts.tile:SetLit(on)
                return parts.tile
            end,
            function(on)
                parts.tab:SetSelected(on)
                return parts.tab
            end,
        }) do
            local button = set(false)
            assert.are.equal("Default", button.template)
            assert.are.same(rgba(media.bordercolor), button.borderColor)
            set(true)
            assert.are.same(rgba(media.rgbvaluecolor), button.borderColor)
        end
        assert.are.equal(0, parts.tab.Left.alpha)
    end)

    it("gets ElvUI's tabs at the map's edge, also those made later", function()
        local client = NewClient()
        local rail = client:BuildOpenMap().rail
        client:Tick()
        local fav = client.EdgeTab(rail)
        client:Tick()
        for _, tab in ipairs({ rail.main, fav }) do
            assert.are.equal("Transparent", tab.template)
            assert.are.equal(0, tab.bg.alpha)
            assert.are.equal(0, tab.hover.alpha)
            assert.are.equal(1, tab.icon.alpha)
            tab.glow:SetShown(true)
            assert.are.same(rgba(client.E.media.rgbvaluecolor), tab.borderColor)
        end
        assert.is_nil(rail.arrow.template)
    end)

    it("gets ElvUI's search box on the title bar, and its results", function()
        local client = NewClient()
        local parts = client:BuildOpenMap()
        client:Tick()
        assert.are.equal("HandleEditBox", parts.find.handled)
        assert.are.equal("Transparent", parts.found.template)
        assert.are.equal(0, parts.found.art.alpha)
    end)

    it("gets ElvUI's backdrop under the coordinates, without a shadow", function()
        local client = NewClient({ eltruism = true })
        local coords = client:BuildOpenMap().coords
        client:Tick()
        for _, key in ipairs({ "player", "cursor" }) do
            assert.are.equal("Transparent", coords[key]:GetParent().template)
            assert.is_nil(coords[key]:GetParent().shadow)
        end
    end)

    it("gets ElvUI's backdrop on its plain panels and what is in them", function()
        local client = NewClient()
        local card = client.Panel(CreateFrame("Frame", nil, client.map))
        local back = CreateFrame("Button", nil, card, "UIPanelButtonTemplate")
        client:Tick()
        assert.are.equal("Transparent", card.omBackdrop.template)
        assert.are.equal("HandleButton", back.handled)
    end)

    it("gets ElvUI's look on the dungeon map's bar, side panel and tabs", function()
        local client = NewClient()
        local view = client:BuildDungeonView()
        client:Tick()
        assert.are.equal("Transparent", view.bar.template)
        assert.are.equal(0, view.bar.bg.alpha)
        assert.are.equal("Transparent", view.side.template)
        assert.are.equal(0, view.side.bg.alpha)
        assert.are.equal("HandleButton", view.back.handled)
        assert.are.equal("HandleScrollBar", view.side.scroll.ScrollBar.handled)
        for _, tab in ipairs(view.sideTabs.list) do
            assert.are.equal("Transparent", tab.template)
        end
    end)

    it("keeps its own look with its switch off", function()
        local client = NewClient({ db = { openmap = false } })
        local parts = client:BuildOpenMap()
        client:Tick()
        assert.is_nil(parts.menu.template)
        assert.is_nil(parts.rail.main.template)
    end)
end)

describe("DockWatch", function()
    ---The faded backdrop colour with an alpha.
    ---@param client table
    ---@param a number
    ---@return number[]
    local function faded(client, a)
        return rgba(client.E.media.backdropfadecolor, a)
    end

    it("gets ElvUI's backdrop on its window and the map's box, as see-through as its own settings say", function()
        local client = NewClient({ eltruism = true })
        local parts = client:BuildDockWatch()
        client:Tick()
        for frame, alpha in pairs({ [parts.window] = 0.7, [parts.box] = 0.75 }) do
            assert.are.equal("Transparent", frame.template)
            assert.are.same(faded(client, alpha), frame.backdropColor)
            assert.is_true(frame.shadow.colored)
        end
    end)

    it("keeps that when DockWatch colours them again, and follows its slider", function()
        local client = NewClient()
        local box = client:BuildDockWatch().box
        client:Tick()
        box:SetBackdropColor(0, 0, 0, 0.75)
        assert.are.same(faded(client, 0.75), box.backdropColor)
        box:SetBackdropColor(0, 0, 0, 0.3)
        assert.are.same(faded(client, 0.3), box.backdropColor)
        client:Set("opaque", false)
        client:Set("opaque", true)
        assert.are.same(faded(client, 0.3), box.backdropColor)
        client.E.media.backdropfadecolor = { r = 1, g = 0.5, b = 0, a = 0.8 }
        client.E:UpdateMedia()
        assert.are.same({ 1, 0.5, 0, 0.3 }, box.backdropColor)
    end)

    it("is found on the map with OpenMap's frames there too, its pins and others' frames left alone", function()
        local client = NewClient()
        local coords = client:BuildOpenMap().coords
        local parts = client:BuildDockWatch()
        local forbidden = CreateFrame("Frame", nil, parts.overlay)
        forbidden.forbidden, forbidden.isDockWatch = true, true
        forbidden:SetBackdrop({ edgeSize = 1 })
        client:Tick()
        assert.are.equal("Transparent", parts.box.template)
        assert.are.equal("Transparent", coords.player:GetParent().template)
        assert.is_nil(parts.pin.template)
        assert.is_nil(forbidden.template)
    end)

    it("gets ElvUI's bar texture, icon and shadow on the flight bar", function()
        local client = NewClient({ eltruism = true })
        local bar = client:BuildFlightBar()
        client:Tick()
        assert.are.equal(client.E.media.normTex, bar.barTexture)
        assert.is_true(bar.icon.cropped)
        assert.is_true(bar.shadow.colored)
        client.E.media.normTex = "Interface\\New"
        client.E:UpdateMedia()
        assert.are.equal("Interface\\New", bar.barTexture)
    end)

    it("gets ElvUI's look on the bug report form", function()
        local client = NewClient()
        local report = client:MapSeekPanel("DockWatchBugReportFrame", UIParent)
        local close = CreateFrame("Button", nil, report, "UIPanelCloseButton")
        local scroll = CreateFrame("ScrollFrame", nil, report, "UIPanelScrollFrameTemplate")
        client:Tick()
        assert.are.equal("Transparent", report.template)
        assert.are.equal("HandleCloseButton", close.handled)
        assert.are.equal("HandleScrollBar", scroll.ScrollBar.handled)
    end)

    it("is skinned without OpenMap and MapSeek, and not with its switch off", function()
        local alone = NewClient({ openmap = false, mapseek = false })
        local box = alone:BuildDockWatch().box
        alone:Tick()
        assert.are.equal("Transparent", box.template)
        local off = NewClient({ db = { dockwatch = false } })
        local parts = off:BuildDockWatch()
        off:Tick()
        assert.is_nil(parts.box.template)
        assert.is_nil(parts.window.template)
    end)
end)

describe("OpenMap Flightmap", function()
    ---@param client table
    ---@param button table
    local function assertPlain(client, button)
        assert.are.same(rgba(client.E.media.backdropcolor), button.backdropColor)
        assert.are.same(rgba(client.E.media.bordercolor), button.borderColor)
    end

    ---@param client table
    ---@param button table
    local function assertLit(client, button)
        assert.are.same(rgba(client.E.media.backdropcolor), button.backdropColor)
        assert.are.same(rgba(client.E.media.rgbvaluecolor), button.borderColor)
    end

    it("gets ElvUI's backdrops on its window and map, its bars' own art gone", function()
        local client = NewClient({ eltruism = true })
        local parts = client:BuildFlightMap()
        client:Tick()
        assert.are.equal("Transparent", parts.window.template)
        assert.is_true(parts.window.shadow.colored)
        assert.are.equal("Transparent", parts.map.template)
        for _, bar in ipairs({ parts.header, parts.toolbar }) do
            assert.is_nil(bar.template)
            assert.are.equal(0, bar.bg.alpha)
            assert.are.equal(0, bar.divider.alpha)
        end
        assert.are.equal("HandleEditBox", parts.search.handled)
        assert.is_nil(parts.portrait.template)
        assert.are.equal(1, parts.portrait.art.alpha)
    end)

    it("leaves what ElvUI adds to its frames alone", function()
        local client = NewClient({ eltruism = true })
        local window = client:BuildFlightMap().window
        window.iborder, window.oborder = CreateFrame("Frame", nil, window), CreateFrame("Frame", nil, window)
        window.iborder:SetBackdrop({ edgeSize = 1 })
        window.oborder:SetBackdrop({ edgeSize = 1 })
        local timer = client:BuildFlightTimer().timer
        client:Tick()
        assert.is_nil(window.shadow.template)
        assert.is_nil(window.iborder.template)
        assert.is_nil(window.oborder.template)
        assert.is_nil(timer.shadow.template)
    end)

    it("gets no second shadow when the game's flight map under it has one", function()
        local client = NewClient({ eltruism = true })
        local window = client:BuildFlightMap().window
        window:GetParent():CreateShadow(4)
        client:Tick()
        assert.are.equal("Transparent", window.template)
        assert.is_nil(window.shadow)
    end)

    it("gets ElvUI's buttons, lit under the pointer, whatever it colours them itself", function()
        local client = NewClient()
        local world = client:BuildFlightMap().world
        client:Tick()
        assert.is_false(world._craftSheen.shown)
        assert.is_false(world.IconSep.shown)
        assertPlain(client, world)
        world:Fire("OnEnter")
        assertLit(client, world)
        world:Fire("OnLeave")
        assertPlain(client, world)
    end)

    it("keeps a switch that is on lit, its check box too", function()
        local client = NewClient()
        local quests = client:BuildFlightMap().quests
        client:Tick()
        assertLit(client, quests)
        assertLit(client, quests.CheckBox)
        quests:Fire("OnEnter")
        quests:Fire("OnLeave")
        assertLit(client, quests)
        quests:SetChecked(false)
        assertPlain(client, quests)
        assertPlain(client, quests.CheckBox)
        client.E.media.bordercolor = { r = 0.5, g = 0.5, b = 0.5 }
        client.E:UpdateMedia()
        assertPlain(client, quests)
    end)

    it("gets ElvUI's look on the flight timer, with the shadow round the whole", function()
        local client = NewClient({ eltruism = true })
        local parts = client:BuildFlightTimer()
        client:Tick()
        assert.are.equal("Transparent", parts.timer.template)
        assert.is_true(parts.timer.shadow.colored)
        assert.are.equal("Transparent", parts.icon.template)
        assert.are.equal("Transparent", parts.holder.template)
        assert.are.equal(0, parts.holder.bg.alpha)
        assert.are.equal(client.E.media.normTex, parts.bar.barTexture)
        assert.is_nil(parts.bar.shadow)
    end)

    it("gets ElvUI's look on its AtlasLoot dialog", function()
        local client = NewClient()
        local dialog = client:MapSeekPanel("STBU_OpenMapFlightALJDialog", UIParent)
        dialog.editBox = CreateFrame("EditBox", nil, dialog)
        local close = CreateFrame("Button", nil, dialog, "UIPanelButtonTemplate")
        client:Tick()
        assert.are.equal("Transparent", dialog.template)
        assert.are.equal("Transparent", dialog.editBox.template)
        assert.are.equal("HandleButton", close.handled)
    end)

    it("keeps its own look with its switch off", function()
        local client = NewClient({ db = { flightmap = false } })
        local parts = client:BuildFlightMap()
        client:Tick()
        assert.is_nil(parts.window.template)
        assert.is_nil(parts.world.template)
    end)
end)

describe("a change of settings or media", function()
    it("paints the backdrops again, opaque or see-through", function()
        local client = NewClient()
        local list = client:MapSeekPanel("MapSeekList")
        client:Tick()
        local fade = client.E.media.backdropfadecolor
        assert.are.same(rgba(fade, 1), list.backdropColor)
        client:Set("opaque", false)
        assert.are.same(rgba(fade, fade.a), list.backdropColor)
        client:Set("opaque", true)
        assert.are.same(rgba(fade, 1), list.backdropColor)
    end)

    it("paints a lit tab's backdrop again too, and keeps it lit", function()
        local client = NewClient()
        local tab = client:BuildOpenMap().rail.main
        client:Tick()
        tab.glow:SetShown(true)
        client:Set("opaque", false)
        assert.are.equal(client.E.media.backdropfadecolor.a, tab.backdropColor[4])
        assert.are.same(rgba(client.E.media.rgbvaluecolor), tab.borderColor)
    end)

    it("keeps a lit button lit in ElvUI's new colour, and ignores new fonts", function()
        local client = NewClient()
        local search = client:BuildMapSeek().search
        client:Tick()
        search.lit:Show()
        client.E.media.rgbvaluecolor = { r = 1, g = 0.5, b = 0 }
        client.E:UpdateMedia("font")
        assert.are.same({ 0.2, 0.6, 1, 1 }, search.borderColor)
        client.E:UpdateMedia()
        assert.are.same({ 1, 0.5, 0, 1 }, search.borderColor)
    end)
end)

describe("the shadows", function()
    ---@param opts TestClientOptions
    ---@return table list, table client
    local function list(opts)
        local client = NewClient(opts)
        local frame = client:MapSeekPanel("MapSeekList")
        client:Tick()
        return frame, client
    end

    it("are Eltruism's or WindTools' while that addon's are on", function()
        assert.are.equal(4, list({ eltruism = true }).shadow.length)
        assert.is_true(list({ windtools = true }).shadow.wind)
    end)

    it("are not there while that addon's are off, nor without it", function()
        for _, opts in ipairs({
            { eltruism = false },
            { windtools = false },
            { windtools = true, windtoolsShadow = false },
            {},
        }) do
            assert.is_nil(list(opts).shadow)
        end
    end)

    it("hide and show with the shadow switch", function()
        local frame, client = list({ eltruism = true })
        client:Set("shadow", false)
        assert.is_false(frame.shadow.shown)
        client:Set("shadow", true)
        assert.is_true(frame.shadow.shown)
    end)
end)

describe("the options page", function()
    it("greys out the shadow switch without Eltruism and WindTools", function()
        assert.is_true(NewClient():LoadOptions().args.shadow.disabled())
        assert.is_false(NewClient({ windtools = true }):LoadOptions().args.shadow.disabled())
    end)

    it("greys out the switch of an addon that is not there", function()
        local args = NewClient({ mapseek = false, dockwatch = false, flightmap = false }):LoadOptions().args
        assert.is_true(args.flightmap.disabled())
        assert.is_true(args.mapseek.disabled())
        assert.is_true(args.dockwatch.disabled())
        assert.is_false(args.openmap.disabled())
    end)

    it("asks for a reload after an addon's switch, not after the others", function()
        local client = NewClient()
        client:Set("opaque", false)
        assert.is_false(client.E.db.ElvUI_MapSkin.opaque)
        assert.is_nil(client.E.ShowPopup)
        client:Set("mapseek", false)
        assert.is_false(client.E.db.ElvUI_MapSkin.mapseek)
        assert.is_false(client:LoadOptions().get({ "mapseek" }))
        assert.is_true(client.E.ShowPopup)
    end)
end)
