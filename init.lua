-- ia_bday/init.lua

assert(minetest.get_modpath('ia_util'))
assert(ia_util ~= nil)
local modname                    = minetest.get_current_modname() or "ia_bday"
local storage                    = minetest.get_mod_storage()
ia_bday                          = {}
local modpath, S                 = ia_util.loadmod(modname)
local log                        = ia_util.get_logger(modname)
local assert                     = ia_util.get_assert(modname)

ia_bday.attrs                    = {
    ['bday']  = modname..':birthday',
    ['btime'] = modname..':birthtime',
}

minetest.register_chatcommand("birthday", {
    params = "[name]",
    description = "Check your birthday or another player's birthday.",
    func = function(name, param)
        -- Determine target: specific player or the sender
        local target_name = (param ~= "") and param or name
        local target_player = minetest.get_player_by_name(target_name)

        -- Edge Case: Target player not found
        if not target_player then
            return false, "Player '" .. target_name .. "' is not online."
        end

        -- Fetch the birthday from metadata
        local meta = target_player:get_meta()
        local bday = meta:get_int(ia_bday.attrs.bday)

        -- Handle case where birthday isn't initialized yet
        if bday == "" then
            return true, target_name .. " has not been assigned a birthday yet."
        end

        -- Return the result
        if target_name == name then
            return true, "Your birthday is: " .. bday
        else
            return true, target_name .. "'s birthday is: " .. bday
        end
    end,
})

function ia_bday.get_birthday(playername)
    assert(playername ~= nil)
    local player = minetest.get_player_by_name(playername)
    assert(player     ~= nil)
    local meta   = player:get_meta()
    assert(meta       ~= nil)
    local bday   = meta:get_int(ia_bday.attrs.bday)
    assert(bday     ~= nil)
    return bday
end

function ia_bday.set_birthday(playername, bday)
    assert(playername ~= nil)
    local player = minetest.get_player_by_name(playername)
    assert(player     ~= nil)
    local meta   = player:get_meta()
    assert(meta       ~= nil)
    meta:set_int(ia_bday.attrs.bday, bday)
    assert(ia_bday.get_birthday(playername) == bday)
end

function ia_bday.get_birthtime(playername)
    assert(playername ~= nil)
    local player = minetest.get_player_by_name(playername)
    assert(player     ~= nil)
    local meta   = player:get_meta()
    assert(meta       ~= nil)
    local btime  = meta:get_string(ia_bday.attrs.btime) -- TODO datatype
    assert(btime    ~= nil)
    return btime
end

function ia_bday.set_birthtime(playername, btime)
    assert(playername ~= nil)
    local player = minetest.get_player_by_name(playername)
    assert(player     ~= nil)
    local meta   = player:get_meta()
    assert(meta       ~= nil)
    meta:set_string(ia_bday.attrs.btime, btime) -- TODO datatype
    assert(ia_bday.get_birthtime(playername) == btime)
end

local function init_bday(player)
    assert(player ~= nil)
    local meta = player:get_meta()
    assert(meta   ~= nil)
    local bday = meta:get_int(ia_bday.attrs.bday)
    if (bday ~= nil) then return end
    bday       = minetest.get_day_count()
    meta:set_int(ia_bday.attrs.bday, bday)
    assert(meta:get_int(ia_bday.attrs.bday) == bday)
end

local function init_btime(player)
    assert(player ~= nil)
    local meta = player:get_meta()
    assert(meta   ~= nil)
    local btime = meta:get_string(ia_bday.attrs.btime) -- TODO datatype
    if (btime ~= nil) then return end
    btime       = minetest.get_current_time()
    meta:set_string(ia_bday.attrs.btime, btime) -- TODO datatype
    assert(meta:get_string(ia_bday.attrs.btime) == btime) -- TODO datatype
end

ia_bday.on_joinplayer = function(player)
    assert(player ~= nil)
    init_bday (player)
    init_btime(player)
end

minetest.register_on_joinplayer(ia_bday.on_joinplayer)
