-- OpenMap Flightmap's frames: its window at the flight master, the timer during a flight and its
-- AtlasLoot dialog. The header, toolbar and footer of the window have no name and no backdrop, only
-- art of their own; the map has a backdrop, and what is on it is left alone.

local _, ns = ... ---@type string, ElvUIMapSkinNamespace
local Skin, Watch = ns.Skin, ns.Watch

local FlightMap = {}
ns.FlightMap = FlightMap

---A child of the window: the map, a bar with buttons, or a button.
---@param child Frame
local function windowChild(child)
    if child.backdropInfo then
        Skin.Backdrop(child)
        return
    end
    if not child:IsObjectType("Button") then Skin.HideTextures(child) end
    Skin.Part(child)
end

---A child of the timer: the icon's frame, or the one that holds the bar.
---@param child Frame
local function timerChild(child)
    if not child.backdropInfo then
        Skin.HideTextures(child)
        Watch.Add(child, Skin.BarTexture)
    end
    Skin.Backdrop(child)
end

---Says what to look for.
function FlightMap.Start()
    Watch.Await("STBU_OpenMapFlightContainer", function(window)
        -- The game's flight map stays under the window, with the shadow an ElvUI edit gave it.
        local taxi = window:GetParent() --[[@as Frame]]
        local paint = taxi.shadow and Skin.Backdrop or Skin.Panel
        paint(window)
        Watch.Add(window, windowChild)
    end)
    Watch.Await("STBU_OpenMapFlightTimer", function(timer)
        Skin.Panel(timer)
        Watch.Add(timer, timerChild)
    end)
    Watch.Await("STBU_OpenMapFlightALJDialog", function(dialog)
        Skin.Panel(dialog)
        Skin.Backdrop(dialog.editBox --[[@as Frame]])
        Watch.Add(dialog, Skin.Part)
    end)
end
