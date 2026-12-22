-- The plugin's page in ElvUI's options (/ec > Map Skin): every option read and written by its own
-- key in the profile. An addon's switch asks for a reload: a skin cannot come off again.

local NAME, ns = ... ---@type string, ElvUIMapSkinNamespace
local E = ElvUI[1]
local L = LibStub("AceLocale-3.0"):GetLocale(NAME)
local look = LibStub("LibElvLook-1.0") --[[@as LibElvLook]]

---@param info string[]
---@return boolean
local function get(info)
    return ns.db()[info[#info]] --[[@as boolean]]
end

---@param info string[]
---@param value boolean
local function set(info, value)
    ns.db()[info[#info]] = value
    ns.Update()
end

---@param info string[]
---@param value boolean
local function setAddon(info, value)
    ns.db()[info[#info]] = value
    E.ShowPopup = true
end

---The shadow switch does something only with Eltruism or WindTools loaded.
---@return boolean
local function noShadow()
    return not look:HasShadowAddon()
end

---@param key string
---@param order number
---@return table option an addon's switch, greyed out without that addon
local function addonSwitch(key, order)
    ---@return boolean
    local function missing()
        return not C_AddOns.IsAddOnLoaded(ns.addons[key])
    end
    local title, desc = L[key .. "_TITLE"], L[key .. "_DESC"]
    return E.Libs.ACH:Toggle(title, desc, order, nil, nil, "full", nil, setAddon, missing)
end

---Adds the page; LibElvUIPlugin calls it once ElvUI_Options is loaded.
function ns.InsertOptions()
    local ACH = E.Libs.ACH
    local page = ACH:Group(L.TITLE, nil, 50, nil, get, set)
    page.args.desc = ACH:Description(L.DESC, 1)
    page.args.openmap = addonSwitch("openmap", 2)
    page.args.mapseek = addonSwitch("mapseek", 3)
    page.args.dockwatch = addonSwitch("dockwatch", 4)
    page.args.flightmap = addonSwitch("flightmap", 5)
    page.args.opaque = ACH:Toggle(L.opaque_TITLE, L.opaque_DESC, 6, nil, nil, "full")
    page.args.shadow = ACH:Toggle(L.shadow_TITLE, L.shadow_DESC, 7, nil, nil, "full", nil, nil, noShadow)
    E.Options.args[NAME] = page
end
