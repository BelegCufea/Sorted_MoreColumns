-- luacheck config: run `luacheck .` from the repo root.
--
-- The shared WoW config (Lua 5.1 dialect, ignore rules, WoW API names) lives
-- one folder up, in Programming/Lua/.luacheckrc. luacheck reads only one
-- config, so this one loads the shared file and appends this addon's own
-- names. A new WoW API name goes in the shared file; a name only this addon
-- writes or reads goes below.
local shared = {}
local chunk = loadfile("../.luacheckrc", "t", shared)
if chunk then
    chunk()
    for k, v in pairs(shared) do _ENV[k] = v end
else
    print("luacheck: ../.luacheckrc (shared WoW config) not found; using plain lua51")
    std = "lua51"
    max_line_length = false
end

local function Append(list, names)
    list = list or {}
    for _, name in ipairs(names) do list[#list + 1] = name end
    return list
end

-- AceConfig option callbacks all take `info`; most of them do not use it.
ignore = Append(ignore, { "212/info" })

-- Globals this addon writes: its SavedVariables.
globals = Append(globals, {
    "Sorted_MoreColumnsDB",
})

-- Other addons' globals this addon reads (Sorted, TradeSkillMaster).
read_globals = Append(read_globals, {
    "Sorted_Data", "Sorted_AccountData", "TSM_API",
})
