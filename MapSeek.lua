-- MapSeek's frames: its lists, menus and windows by their global names, its bar with the status line
-- under it, the strip round its search box, and on its layer over the map the route's steps and the
-- pinned spot.

local _, ns = ... ---@type string, ElvUIMapSkinNamespace
local E = ElvUI[1]
local S = E:GetModule("Skins") ---@type ElvUISkins
local Skin, Watch = ns.Skin, ns.Watch

local MapSeek = {}
ns.MapSeek = MapSeek

-- The lists, menus and windows, each on a backdrop of its own.
local PANELS = {
    "MapSeekBooks",
    "MapSeekCard",
    "MapSeekExplore",
    "MapSeekFarmList",
    "MapSeekList",
    "MapSeekListSide",
    "MapSeekMiniMenu",
    "MapSeekMore",
    "MapSeekSettings",
}

---@param frame Frame
local function panel(frame)
    Skin.Panel(frame)
    Watch.Add(frame, Skin.Part)
end

---Hides a strip's own art: a dark texture with a gold line under it.
---@param frame Frame
local function hideStrip(frame)
    Skin.HideTextures(frame, "BACKGROUND")
    Skin.HideTextures(frame, "BORDER")
end

---The strip round the search box lies over the map's breadcrumbs, which with ElvUI's borders are
---30 high against its 26 and start 2 to its left. Its backdrop is a frame of its own that reaches
---over them, level with the strip and so under the box and the star.
---@param strip Frame
local function searchStrip(strip)
    hideStrip(strip)
    local cover = CreateFrame("Frame", nil, strip)
    cover:SetFrameLevel(strip:GetFrameLevel())
    cover:SetPoint("TOPLEFT", strip, "TOPLEFT", -2, 2)
    cover:SetPoint("BOTTOMRIGHT", strip, "BOTTOMRIGHT", 0, -2)
    Skin.Backdrop(cover)
end

---On the bar: the status line (known by the fill it has while data is read) and the buttons.
---@param child Frame
local function barChild(child)
    if child.fill then
        hideStrip(child)
        Skin.Backdrop(child)
    else
        Skin.Part(child)
    end
end

---On the layer over the map: the route's steps (with the flight path box) and the pinned spot (a
---line of text) have a backdrop; markers have none.
---@param child Frame
local function layerChild(child)
    if child.backdropInfo and (child.pickup or child.text) then panel(child) end
end

---Says what to look for.
function MapSeek.Start()
    for _, name in ipairs(PANELS) do
        Watch.Await(name, panel)
    end
    Watch.Await("MapSeekFrame", function(bar)
        Watch.Add(bar, barChild)
    end)
    Watch.Await("MapSeekBox", function(box)
        searchStrip(box:GetParent() --[[@as Frame]])
        S:HandleEditBox(box)
    end)
    Watch.Await("MapSeekLayer", function(layer)
        Watch.Add(layer, layerChild)
    end)
end
