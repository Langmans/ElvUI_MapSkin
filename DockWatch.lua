-- DockWatch's frames: its window of departures, the same as a box on the map, the bar during a
-- flight and the bug report form. All but the box have a global name.

local _, ns = ... ---@type string, ElvUIMapSkinNamespace
local Skin, Watch = ns.Skin, ns.Watch

local DockWatch = {}
ns.DockWatch = DockWatch

---A child of the map's view. DockWatch's layer is known by the box in it, made along with it; the
---pins there are marked as DockWatch's too, but have no backdrop.
---@param layer Frame
local function viewChild(layer)
    for _, child in ipairs({ layer:GetChildren() }) do
        ---@cast child Frame
        if not child:IsForbidden() and child.isDockWatch and child.backdropInfo then Skin.FadedPanel(child) end
    end
end

---Says what to look for.
function DockWatch.Start()
    Watch.Await("DockWatchFrame", Skin.FadedPanel)
    Watch.Await("DockWatchFlightCastBar", function(frame)
        local bar = frame --[[@as DockWatchFlightBar]]
        Skin.StatusBar(bar)
        bar.icon:SetTexCoords()
    end)
    Watch.Await("DockWatchBugReportFrame", function(form)
        Skin.Panel(form)
        Watch.Add(form, Skin.Part)
    end)
    Watch.Await("WorldMapFrame", function(map)
        Watch.Add(map.ScrollContainer --[[@as Frame]], viewChild)
    end)
end
