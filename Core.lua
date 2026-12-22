-- The plugin's ElvUI module. Its settings live in ElvUI's profile under the folder name
-- (E.db[NAME]). MapSeek.lua, OpenMap.lua, DockWatch.lua and FlightMap.lua each say what Watch.lua
-- looks for; they start here, at login, when their addon is loaded and its switch is on.

local NAME, ns = ... ---@type string, ElvUIMapSkinNamespace
local E, P = ElvUI[1], ElvUI[4]

ns.NAME = NAME

-- The folders of the addons this skins, by the key of their switch.
ns.addons = {
    openmap = "OpenMap",
    mapseek = "MapSeek",
    dockwatch = "DockWatch",
    flightmap = "STBU_OpenMapFlightmap",
}

P[NAME] = {
    openmap = true,
    mapseek = true,
    dockwatch = true,
    flightmap = true,
    shadow = true,
    opaque = true,
}

local M = E:NewModule(NAME, "AceHook-3.0")

---The plugin's settings in the current profile.
---@return ElvUIMapSkinSettings
function ns.db()
    return E.db[NAME] --[[@as ElvUIMapSkinSettings]]
end

local look = LibStub("LibElvLook-1.0") --[[@as LibElvLook]]

---Shows Eltruism's or WindTools' shadow round a frame while the player has those on and the
---plugin's option is on, and hides it otherwise.
---@param frame Frame
function ns.Shadow(frame)
    look:SetShadow(frame, ns.db().shadow)
end

---Paints everything skinned again with the current settings and ElvUI's media.
function ns.Update()
    ns.Skin.Refresh()
end

---Whether an addon is loaded and its switch is on; the log has which, at login.
---@param key string one of ns.addons' keys
---@return boolean
local function wanted(key)
    local folder = ns.addons[key]
    local loaded = C_AddOns.IsAddOnLoaded(folder)
    local on = ns.db()[key] == true
    ns.Log("start", folder, not loaded and "not loaded" or not on and "switched off" or nil)
    return loaded and on
end

---After ElvUI read its media again. With a media type it is SharedMedia announcing a new font or
---texture, which changes nothing of ElvUI's own.
---@param _ table E
---@param mediaType string?
function M:MediaChanged(_, mediaType)
    if not mediaType then ns.Update() end
end

function M:Initialize()
    LibStub("LibElvUIPlugin-1.0"):RegisterPlugin(NAME, ns.InsertOptions)
    self:SecureHook(E, "UpdateMedia", "MediaChanged")
    local mapseek, openmap = wanted("mapseek"), wanted("openmap")
    local dockwatch, flightmap = wanted("dockwatch"), wanted("flightmap")
    if mapseek then ns.MapSeek.Start() end
    if openmap then ns.OpenMap.Start() end
    if dockwatch then ns.DockWatch.Start() end
    if flightmap then ns.FlightMap.Start() end
    if mapseek or openmap or dockwatch or flightmap then ns.Watch.Start() end
end

E:RegisterModule(M:GetName())
