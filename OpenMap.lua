-- OpenMap's frames. Most are unnamed children of the world map, among Blizzard's and other addons':
-- there only what is known as OpenMap's is touched. Its windows outside the map go by global name.

local _, ns = ... ---@type string, ElvUIMapSkinNamespace
local Skin, Watch = ns.Skin, ns.Watch
local kinds = Skin.kinds

local OpenMap = {}
ns.OpenMap = OpenMap

-- The windows on UIParent.
local WINDOWS = {
    "OpenMapBench",
    "OpenMapNews",
    "OpenMapNoteEditor",
    "OpenMapNotesExport",
    "OpenMapPinEditor",
    "OpenMapPinsCode",
    "OpenMapReport",
}

-- What OpenMap makes straight on the map: windows, panels and dropdown lists.
local onMap = { [kinds.dropdown] = true, [kinds.panel] = true, [kinds.window] = true } ---@type table<string, boolean>

---A tab at the map's edge (RailTab, and the dungeon map's two): ElvUI's backdrop instead of the quest
---log's tab art, its border lit as the art's edge was.
---@param tab Frame
local function edgeTab(tab)
    if not (tab.selected and tab.hover) then return end
    Skin.HideTextures(tab, "BACKGROUND")
    Skin.HideTextures(tab, "HIGHLIGHT")
    Skin.Backdrop(tab)
    Skin.Glow(tab, tab.selected --[[@as Texture]])
end

---Whether a frame holds the title bar's search: its box, then its dropdown of results.
---@param frame Frame
---@return boolean
local function isSearch(frame)
    local box, results = frame:GetChildren()
    if not (box and results) then return false end
    return Skin.Kind(box --[[@as Frame]]) == kinds.editBox and Skin.Kind(results --[[@as Frame]]) == kinds.dropdown
end

---A child of the world map.
---@param child Frame
local function mapChild(child)
    if child.main and child.arrow and child.favs then
        Watch.Add(child, edgeTab)
    elseif child.list and child.list[1] and child.list[1].selected then
        Watch.Add(child, edgeTab)
    elseif isSearch(child) then
        Watch.Add(child, Skin.Part)
    elseif onMap[Skin.Kind(child)] then
        Skin.Part(child)
    end
end

---The dungeon map: its bar and side panel are plain dark textures.
---@param view Frame
local function dungeonView(view)
    for _, frame in ipairs({ view.back:GetParent(), view.side }) do
        Skin.HideTextures(frame, "BACKGROUND")
        Skin.Backdrop(frame)
    end
    Watch.Add(view, Skin.Part)
end

---A child of the map's view: the coordinates' two labels, each the parent of its text.
---@param child Frame
local function viewChild(child)
    if child.player and child.cursor then
        Skin.Backdrop(child.player:GetParent())
        Skin.Backdrop(child.cursor:GetParent())
    end
end

---Says what to look for.
function OpenMap.Start()
    for _, name in ipairs(WINDOWS) do
        Watch.Await(name, Skin.Part)
    end
    Watch.Await("OpenMapDungeonView", dungeonView)
    Watch.Await("WorldMapFrame", function(map)
        Watch.Add(map, mapChild)
        Watch.Add(map.ScrollContainer --[[@as Frame]], viewChild)
    end)
end
