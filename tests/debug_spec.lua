-- The log for _DebugLog (Debug.lua), on a stand-in for that addon's DLAPI.

describe("the debug log", function()
    local lines
    before_each(function()
        lines = {}
        _G.DLAPI = {
            DebugLog = function(tab, format, ...)
                lines[#lines + 1] = tab .. ": " .. format:format(...)
            end,
        }
    end)
    after_each(function()
        _G.DLAPI = nil
    end)

    it("says of each addon whether it is skinned, and why not, in a tab under the folder name", function()
        NewClient({ name = "Tester", mapseek = false, db = { dockwatch = false } })
        table.sort(lines)
        assert.are.same({
            "Tester: WARN~start~not loaded: MapSeek",
            "Tester: WARN~start~switched off: DockWatch",
            "Tester: start~OpenMap",
            "Tester: start~STBU_OpenMapFlightmap",
        }, lines)
    end)

    it("has each frame as it is found, once", function()
        local client = NewClient()
        client:MapSeekPanel("MapSeekList")
        client:Tick()
        client:Tick()
        local found = 0
        for _, line in ipairs(lines) do
            if line == "ElvUI_MapSkin: found~MapSeekList" then found = found + 1 end
        end
        assert.are.equal(1, found)
    end)

    it("keeps a | from colouring the line, a ~ from ending a flag, and a % as it is", function()
        local log = NewClient().ns.Log
        lines = {}
        log("skin", "a | b ~8 100%")
        assert.are.same({ "ElvUI_MapSkin: skin~a || b ≈8 100%" }, lines)
    end)
end)
