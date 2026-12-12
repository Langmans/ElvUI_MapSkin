-- Finds the addons' frames. Neither tells when it makes one, and most come on first use, so a few
-- times a second this looks for the global names still awaited, and at the number of children of
-- every frame watched while it shows; only a frame that got more is gone through.

local _, ns = ... ---@type string, ElvUIMapSkinNamespace

local Watch = {}
ns.Watch = Watch

-- Seconds between two looks.
Watch.INTERVAL = 0.1

-- Global names not there yet, with what to do once they are.
local awaited = {} ---@type table<string, fun(frame: Frame)>
-- Watched frames: what is done with each new child, and the number of children last seen.
local visitors = setmetatable({}, { __mode = "k" }) ---@type table<Frame, fun(child: Frame)>
local counts = setmetatable({}, { __mode = "k" }) ---@type table<Frame, number>
-- Children already given to a visitor.
local seen = setmetatable({}, { __mode = "k" }) ---@type table<Frame, boolean>
-- The watched frames that got children since the last look; reused, as a visit watches new frames.
local changed = {} ---@type Frame[]

---Waits for a frame by its global name.
---@param name string
---@param found fun(frame: Frame) run once, when it is there
function Watch.Await(name, found)
    awaited[name] = found
end

---Gives a frame's new children to its visitor, each child once.
---@param frame Frame
local function visit(frame)
    counts[frame] = frame:GetNumChildren()
    local visitor = visitors[frame]
    for _, child in ipairs({ frame:GetChildren() }) do
        if not seen[child] and not child:IsForbidden() then
            seen[child] = true
            visitor(child)
        end
    end
end

---Watches a frame: its children now, and those it gets later.
---@param frame Frame
---@param visitor fun(child: Frame)
function Watch.Add(frame, visitor)
    visitors[frame] = visitor
    visit(frame)
end

---One look.
local function look()
    for name, found in pairs(awaited) do
        local frame = _G[name] --[[@as Frame?]]
        if frame then
            awaited[name] = nil
            found(frame)
        end
    end
    for frame, count in pairs(counts) do
        if frame:GetNumChildren() ~= count and frame:IsVisible() then changed[#changed + 1] = frame end
    end
    for i = #changed, 1, -1 do
        visit(changed[i])
        changed[i] = nil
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
