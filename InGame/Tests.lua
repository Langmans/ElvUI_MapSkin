--@debug@
-- Tests that run in the game, through WoWUnit (an addon of its own: install it to run them). They
-- check what the busted specs' test client only assumes: ElvUI's handlers and colours, and the parts
-- of Blizzard's templates Skin.Kind knows them by. The packager drops what is between the debug
-- markers. tests/ingame_spec.lua runs the same tests on the test client.

local NAME, ns = ... ---@type string, ElvUIMapSkinNamespace
local Unit = WoWUnit
if not Unit then return end

local E = ElvUI[1]
local AreEqual, IsTrue = Unit.AreEqual, Unit.IsTrue
local Tests = Unit(NAME, "PLAYER_LOGIN")
local Kind, kinds = ns.Skin.Kind, ns.Skin.kinds

---A hidden frame on a template.
---@param objectType string
---@param template string?
---@return Frame
local function make(objectType, template)
    local frame = CreateFrame(objectType --[[@as "Frame"]], nil, UIParent, template)
    frame:Hide()
    return frame
end

function Tests:ElvUIHasTheHandlersAndColoursUsed()
    local S = E:GetModule("Skins") --[[@as table<string, function>]]
    for _, handler in ipairs({
        "HandleButton",
        "HandleCloseButton",
        "HandleEditBox",
        "HandleCheckBox",
        "HandleScrollBar",
        "HandleTrimScrollBar",
        "HandleSliderFrame",
        "HandleStepSlider",
    }) do
        AreEqual("function", type(S[handler]))
    end
    AreEqual("number", type(E.media.rgbvaluecolor.r))
    AreEqual("number", type(E.media.bordercolor.r))
end

function Tests:BlizzardsButtonsAreKnown()
    AreEqual(kinds.button, Kind(make("Button", "UIPanelButtonTemplate")))
    AreEqual(kinds.close, Kind(make("Button", "UIPanelCloseButton")))
    AreEqual(kinds.tab, Kind(make("Button", "MinimalTabTemplate")))
    AreEqual(kinds.checkBox, Kind(make("CheckButton")))
    AreEqual(nil, Kind(make("Button")))
end

function Tests:BlizzardsEditBoxesAreKnown()
    AreEqual(kinds.editBox, Kind(make("EditBox", "InputBoxTemplate")))
    AreEqual(kinds.editBox, Kind(make("EditBox", "SearchBoxTemplate")))
end

function Tests:BlizzardsScrollBarsAndSlidersAreKnown()
    local scroll = make("ScrollFrame", "UIPanelScrollFrameTemplate") --[[@as ElvUIMapSkinScrollFrame]]
    AreEqual(kinds.scrollBar, Kind(scroll.ScrollBar))
    AreEqual(kinds.trimBar, Kind(make("EventFrame", "MinimalScrollBar")))
    AreEqual(kinds.stepSlider, Kind(make("Frame", "MinimalSliderWithSteppersTemplate")))
    AreEqual(kinds.slider, Kind(make("Slider")))
end

-- OpenMap's windows have a nine-slice of their own, its dropdown lists the game's menu art.
function Tests:OpenMapsWindowsAndListsAreKnown()
    local window = make("Frame")
    local nine = CreateFrame("Frame", nil, window, "NineSlicePanelTemplate") --[[@as NineSlicePanelTemplate]]
    if NineSliceUtil then NineSliceUtil.ApplyLayoutByName(nine, "ButtonFrameTemplateNoPortrait") end
    AreEqual(kinds.window, Kind(window))
    local list = make("Frame")
    list:CreateTexture(nil, "BACKGROUND"):SetAtlas("common-dropdown-bg")
    AreEqual(kinds.dropdown, Kind(list))
end

-- ElvUI's SetTemplate leaves the colour to the panel, and the backdrop tells its alpha.
function Tests:AFadedPanelKeepsItsOwnAlpha()
    local panel = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    panel:Hide()
    panel:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
    panel:SetBackdropColor(0, 0, 0, 0.5)
    ns.Skin.FadedPanel(panel)
    local r, _, _, a = panel:GetBackdropColor()
    IsTrue(math.abs(r - E.media.backdropfadecolor.r) < 0.01)
    IsTrue(math.abs(a - 0.5) < 0.01)
    panel:SetBackdropColor(0, 0, 0, 0.25)
    IsTrue(math.abs(select(4, panel:GetBackdropColor()) - 0.25) < 0.01)
end

-- A button like OpenMap Flightmap's: its own colours after ElvUI's are painted over at once.
function Tests:AButtonThatColoursItselfKeepsElvUIsColours()
    local button = CreateFrame("Button", nil, UIParent, "BackdropTemplate")
    button:Hide()
    button._craftSheen = button:CreateTexture()
    AreEqual(kinds.master, Kind(button))
    ns.Skin.Part(button)
    button:SetBackdropColor(1, 0, 1, 1)
    button:SetBackdropBorderColor(1, 0, 1, 1)
    local r, g = button:GetBackdropColor()
    IsTrue(math.abs(r - E.media.backdropcolor.r) < 0.01)
    IsTrue(math.abs(g - E.media.backdropcolor.g) < 0.01)
end

function Tests:AnAlphaStaysAfterAnAtlas()
    local texture = make("Frame"):CreateTexture()
    texture:SetAlpha(0)
    texture:SetAtlas("common-dropdown-bg")
    IsTrue((texture.GetAlpha and texture:GetAlpha() or 0) == 0)
end
--@end-debug@
