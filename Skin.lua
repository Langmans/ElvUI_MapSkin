-- The painters. A frame is matched to a kind (Skin.Kind) by the Blizzard template or the addon's own
-- maker it comes from, and painted once. Backdrops and buttons that light up are kept, to be painted
-- again by Refresh.

local _, ns = ... ---@type string, ElvUIMapSkinNamespace
local E = ElvUI[1]
local S = E:GetModule("Skins") ---@type ElvUISkins

local Skin = {}
ns.Skin = Skin

-- The kinds of part the skin knows.
Skin.kinds = {
    button = "button",
    checkBox = "checkBox",
    close = "close",
    dropdown = "dropdown",
    editBox = "editBox",
    master = "master",
    panel = "panel",
    scrollBar = "scrollBar",
    slider = "slider",
    square = "square",
    stepSlider = "stepSlider",
    tab = "tab",
    tile = "tile",
    trimBar = "trimBar",
    window = "window",
}
local kinds = Skin.kinds

-- OpenMap's dropdown lists are drawn on the game's menu art.
local DROPDOWN_ATLAS = "common-dropdown-bg"

-- Backdrops painted again on Refresh, with their painter.
local kept = setmetatable({}, { __mode = "k" }) ---@type table<Frame, fun(frame: Frame)>
-- Buttons whose border shows a state, with what tells that state.
local lit = setmetatable({}, { __mode = "k" }) ---@type table<Frame, fun(): boolean>

---@param frame Frame
---@param repaint fun(frame: Frame)
local function keep(frame, repaint)
    kept[frame] = repaint
    repaint(frame)
end

---Makes a frame's own textures invisible: all of them, or those on one draw layer.
---@param frame Frame
---@param layer string?
function Skin.HideTextures(frame, layer)
    for _, region in ipairs({ frame:GetRegions() }) do
        if region:IsObjectType("Texture") and (not layer or region:GetDrawLayer() == layer) then region:SetAlpha(0) end
    end
end

---The metal border of OpenMap's Look:Window: a nine-slice that is not the frame's NineSlice, as
---Blizzard's own windows have it. A backdrop has pieces by the same names, and its backdropInfo.
---@param frame Frame
---@return Frame?
local function ownNineSlice(frame)
    for _, child in ipairs({ frame:GetChildren() }) do
        ---@cast child Frame
        if child.TopLeftCorner and child.TopEdge and not child.backdropInfo and child ~= frame.NineSlice then
            return child
        end
    end
    return nil
end

---@param frame Frame
---@return boolean
local function isDropdown(frame)
    local region = frame:GetRegions() --[[@as Texture?]]
    return region ~= nil and region:IsObjectType("Texture") and region:GetAtlas() == DROPDOWN_ATLAS
end

---@param button Frame
---@return string? kind
local function buttonKind(button)
    if button.edge and button.bg and button.icon then return kinds.square end -- MapSeek's MakeSquare
    if button.boxed then return kinds.tile end -- OpenMap's Tile
    if button._craftSheen then return kinds.master end -- OpenMap Flightmap's ApplyMasterButtonBackdrop
    if button.SetSelected and button.Left then return kinds.tab end -- MinimalTabTemplate
    if button.NarrationGetName then return kinds.close end -- UIPanelCloseButton
    if button.Left and button.Middle and button.Right then return kinds.button end -- UIPanelButtonTemplate
    return nil
end

---What kind of part a frame is.
---@param frame Frame
---@return string? kind one of Skin.kinds
function Skin.Kind(frame)
    if frame:IsObjectType("EditBox") then return frame.Left and kinds.editBox or nil end
    if frame:IsObjectType("CheckButton") then return kinds.checkBox end
    if frame:IsObjectType("Button") then return buttonKind(frame) end
    if frame:IsObjectType("Slider") then return frame.ScrollUpButton and kinds.scrollBar or kinds.slider end
    if frame.GetThumb and frame.Track then return kinds.trimBar end -- MinimalScrollBar
    if frame.Slider and frame.Back then return kinds.stepSlider end -- MinimalSliderWithSteppersTemplate
    if frame.omBackdrop then return kinds.panel end -- OpenMap's Look:Panel
    if ownNineSlice(frame) then return kinds.window end
    if isDropdown(frame) then return kinds.dropdown end
    return nil
end

---ElvUI's transparent backdrop, opaque while the setting says so.
---@param frame Frame
local function paintBackdrop(frame)
    frame.customBackdropAlpha = ns.db().opaque and 1 or nil
    frame:SetTemplate("Transparent")
end

---@param frame Frame
local function paintPanel(frame)
    paintBackdrop(frame)
    ns.Shadow.Update(frame)
end

---Puts ElvUI's backdrop on a small frame: a strip, a label.
---@param frame Frame
function Skin.Backdrop(frame)
    keep(frame, paintBackdrop)
end

---Puts ElvUI's backdrop on a window or list, with Eltruism's or WindTools' shadow.
---@param frame Frame
function Skin.Panel(frame)
    keep(frame, paintPanel)
end

---Skin.Panel for a window whose addon has a setting of its own for how see-through it is, and
---colours it again and again: the colour is ElvUI's, the alpha the addon's. ElvUI leaves the colour
---to a frame's callbackBackdropColor. SetTemplate sets a new backdrop, which the game colours white
---first; like the skin's own colour, that is not the addon's.
---@param frame Frame
function Skin.FadedPanel(frame)
    local _, _, _, alpha = frame:GetBackdropColor()
    local painting = false
    local function paint()
        local c = E.media.backdropfadecolor
        painting = true
        frame:SetBackdropColor(c.r, c.g, c.b, alpha)
        painting = false
    end
    local function repaint()
        painting = true
        frame:SetTemplate("Transparent")
        painting = false
        ns.Shadow.Update(frame)
    end
    frame.callbackBackdropColor = paint
    ---@param _ Frame
    ---@param _r number
    ---@param _g number
    ---@param _b number
    ---@param a number?
    local function recolored(_, _r, _g, _b, a)
        if painting then return end
        alpha = a or 1
        paint()
    end
    hooksecurefunc(frame, "SetBackdropColor", recolored)
    keep(frame, repaint)
end

---@param bar StatusBar
local function paintBarTexture(bar)
    bar:SetStatusBarTexture(E.media.normTex)
end

---@param bar StatusBar
local function paintStatusBar(bar)
    paintBarTexture(bar)
    ns.Shadow.Update(bar)
end

---Gives a bar inside a panel ElvUI's bar texture.
---@param bar StatusBar
function Skin.BarTexture(bar)
    keep(bar, paintBarTexture)
end

---Gives a bar that is flat already ElvUI's bar texture, and the shadow.
---@param bar StatusBar
function Skin.StatusBar(bar)
    keep(bar, paintStatusBar)
end

---A button's border: ElvUI's value colour while it is lit, else its border colour.
---@param button Frame
local function paintBorder(button)
    local c = lit[button]() and E.media.rgbvaluecolor or E.media.bordercolor
    button:SetBackdropBorderColor(c.r, c.g, c.b, 1)
end

---Has a button's border show a state, painted again whenever one of the object's methods is called.
---@param button Frame
---@param isLit fun(): boolean
---@param object table
---@param ... string the methods that change the state
local function light(button, isLit, object, ...)
    lit[button] = isLit
    local function repaint()
        paintBorder(button)
    end
    for i = 1, select("#", ...) do
        hooksecurefunc(object, (select(i, ...)), repaint)
    end
    repaint()
end

---Has a button's border show what a glow texture of the addon shows, and the glow itself no more:
---OpenMap gives it its alpha back when its menu opens or closes.
---@param button Frame
---@param glow Texture
function Skin.Glow(button, glow)
    glow:SetAlpha(0)
    ---@param self Texture
    ---@param alpha number
    local function stayHidden(self, alpha)
        if alpha ~= 0 then self:SetAlpha(0) end
    end
    hooksecurefunc(glow, "SetAlpha", stayHidden)
    ---@return boolean
    local function isLit()
        return glow:IsShown()
    end
    light(button, isLit, glow, "SetShown", "Show", "Hide")
end

---Puts ElvUI's button backdrop on a frame whose addon colours it again at every change: after each
---time the colours are ElvUI's, the border showing the state.
---@param frame Frame
---@param isLit fun(): boolean
---@return fun() repaint
local function recolor(frame, isLit)
    frame:SetTemplate()
    lit[frame] = isLit
    local painting = false
    local function repaint()
        if painting then return end
        painting = true
        local c = E.media.backdropcolor
        frame:SetBackdropColor(c.r, c.g, c.b, 1)
        paintBorder(frame)
        painting = false
    end
    hooksecurefunc(frame, "SetBackdropBorderColor", repaint)
    repaint()
    return repaint
end

---OpenMap Flightmap's button: lit while it is on or under the pointer, its check box while it is on.
---@param button Frame
local function paintMaster(button)
    local sheen, separator = button._craftSheen, button.IconSep
    if sheen then sheen:Hide() end
    if separator then separator:Hide() end
    local hovered = false
    ---@return boolean
    local function isOn()
        return button._checked == true
    end
    local repaint = recolor(button, function()
        return hovered or isOn()
    end)
    button:HookScript("OnEnter", function()
        hovered = true
        repaint()
    end)
    button:HookScript("OnLeave", function()
        hovered = false
        repaint()
    end)
    if button.CheckBox then recolor(button.CheckBox, isOn) end
end

-- How each kind is painted.
local painters = {
    [kinds.master] = paintMaster,
    [kinds.button] = function(frame)
        S:HandleButton(frame, true)
    end,
    [kinds.checkBox] = function(frame)
        S:HandleCheckBox(frame)
    end,
    [kinds.close] = function(frame)
        S:HandleCloseButton(frame)
    end,
    [kinds.dropdown] = function(frame)
        Skin.HideTextures(frame, "BACKGROUND")
        Skin.Panel(frame)
    end,
    [kinds.editBox] = function(frame)
        S:HandleEditBox(frame)
    end,
    ---@param frame Frame
    [kinds.panel] = function(frame)
        Skin.Panel(frame.omBackdrop --[[@as Frame]])
    end,
    [kinds.scrollBar] = function(frame)
        S:HandleScrollBar(frame)
    end,
    [kinds.slider] = function(frame)
        S:HandleSliderFrame(frame)
    end,
    [kinds.square] = function(frame)
        Skin.HideTextures(frame, "BACKGROUND")
        frame:SetTemplate()
        if frame.lit then
            Skin.Glow(frame, frame.lit --[[@as Texture]])
        end
    end,
    [kinds.stepSlider] = function(frame)
        S:HandleStepSlider(frame, true)
    end,
    [kinds.tab] = function(frame)
        Skin.HideTextures(frame)
        frame:SetTemplate()
        ---@return boolean
        local function isSelected()
            return frame:IsSelected()
        end
        light(frame, isSelected, frame, "SetSelected")
    end,
    [kinds.tile] = function(frame)
        frame:SetTemplate()
        Skin.Glow(frame, frame.glow --[[@as Texture]])
    end,
    [kinds.trimBar] = function(frame)
        S:HandleTrimScrollBar(frame)
    end,
    [kinds.window] = function(frame)
        Skin.HideTextures(ownNineSlice(frame) --[[@as Frame]])
        Skin.HideTextures(frame, "BACKGROUND")
        Skin.Panel(frame)
    end,
} ---@type table<string, fun(frame: Frame)>

-- The kinds that hold other parts.
local holders = { [kinds.dropdown] = true, [kinds.panel] = true, [kinds.window] = true } ---@type table<string, boolean>

---Paints a frame by its kind, and watches what is in it when it holds other parts or is a plain frame.
---@param frame Frame
function Skin.Part(frame)
    local kind = Skin.Kind(frame)
    if kind then painters[kind](frame) end
    if holders[kind] or not (kind or frame:IsObjectType("Button") or frame:IsObjectType("EditBox")) then
        ns.Watch.Add(frame, Skin.Part)
    end
end

---Paints everything again that follows ElvUI's media or a setting: the backdrops, and over them the
---borders that show a state.
function Skin.Refresh()
    for frame, repaint in pairs(kept) do
        repaint(frame)
    end
    for button in pairs(lit) do
        paintBorder(button)
    end
end
