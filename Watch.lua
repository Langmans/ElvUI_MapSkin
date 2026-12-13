-- Finds the addons' frames. None tells when it makes one, and most come on first use, so a few
-- times a second this looks for the global names still awaited, and at the number of children of
-- every frame watched while it shows; only a frame that got more is gone through. A name can be
-- awaited and a frame watched more than once: the map is, by each addon's skin.

local _, ns = ... ---@type string, ElvUIMapSkinNamespace

local Watch = {}
ns.Watch = Watch

-- Seconds between two looks.
Watch.INTERVAL = 0.1

-- The global names not there yet.
local awaited = {} ---@type ElvUIMapSkinAwaited[]
-- The frames watched.
local watched = {} ---@type ElvUIMapSkinWatched[]
-- By visitor, the children already given to it.
local seen = {} ---@type table<fun(child: Frame), table<Frame, boolean>>

---Waits for a frame by its global name.
---@param name string
---@param found fun(frame: Frame) run once, when it is there
function Watch.Await(name, found)
    awaited[#awaited + 1] = { name = name, found = found }
end

---Whether a child is one ElvUI gave the frame: its shadow or an extra border.
---@param frame Frame
---@param child Frame
---@return boolean
local function isElvUIs(frame, child)
    return child == frame.shadow or child == frame.iborder or child == frame.oborder
end

---Gives a watched frame's new children to its visitor, each child once, ElvUI's own left out.
---@param entry ElvUIMapSkinWatched
local function visit(entry)
    local frame, visitor = entry.frame, entry.visitor
    entry.count = frame:GetNumChildren()
    local known = seen[visitor]
    for _, child in ipairs({ frame:GetChildren() }) do
        if not known[child] and not child:IsForbidden() and not isElvUIs(frame, child) then
            known[child] = true
            visitor(child)
        end
    end
end

---Watches a frame: its children now, and those it gets later.
---@param frame Frame
---@param visitor fun(child: Frame)
function Watch.Add(frame, visitor)
    if not seen[visitor] then seen[visitor] = {} end
    local entry = { frame = frame, visitor = visitor, count = 0 } ---@type ElvUIMapSkinWatched
    watched[#watched + 1] = entry
    visit(entry)
end

---One look.
local function look()
    for i = #awaited, 1, -1 do
        local frame = _G[awaited[i].name] --[[@as Frame?]]
        if frame then
            ns.Log("found", awaited[i].name)
            table.remove(awaited, i).found(frame)
        end
    end
    for i = 1, #watched do
        local entry = watched[i]
        if entry.frame:GetNumChildren() ~= entry.count and entry.frame:IsVisible() then visit(entry) end
    end
end

---Starts looking.
function Watch.Start()
    local wait = 0
    local frame = CreateFrame("Frame", nil, UIParent)
    ---@param _ Frame
    ---@param elapsed number
    local function onUpdate(_, elapsed)
        wait = wait + elapsed
        if wait < Watch.INTERVAL then return end
        wait = 0
        look()
    end
    frame:SetScript("OnUpdate", onUpdate)
end
