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

---A strip drawn as a dark texture with a gold line under it: ElvUI's backdrop instead.
---@param frame Frame
local function strip(frame)
    Skin.HideTextures(frame, "BACKGROUND")
    Skin.HideTextures(frame, "BORDER")
    Skin.Backdrop(frame)
end

---On the bar: the status line (known by the fill it has while data is read) and the buttons.
---@param child Frame
local function barChild(child)
    if child.fill then
        strip(child)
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
        strip(box:GetParent() --[[@as Frame]])
        S:HandleEditBox(box)
    end)
    Watch.Await("MapSeekLayer", function(layer)
        Watch.Add(layer, layerChild)
    end)
end
