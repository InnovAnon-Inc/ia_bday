-- ia_bday/init.lua

-- core.get_timeofday

assert(minetest.get_modpath('ia_util'))
assert(ia_util ~= nil)
local modname                    = minetest.get_current_modname() or "ia_bday"
local storage                    = minetest.get_mod_storage()
ia_bday                          = {}
ia_bday.mod                      = 'ia'
local modpath, S                 = ia_util.loadmod(modname)
local log                        = ia_util.get_logger(modname)
local assert                     = ia_util.get_assert(modname)

ia_bday.attrs                    = {
    ['day_count']  = modname..':day_count',
    ['os_date']    = modname..':os_date',
    ['os_hour']    = modname..':os_hour',
    ['os_min']     = modname..':os_minute',
    ['os_sec']     = modname..':os_second',
    ['gametime']   = modname..':gametime',
    ['timeofday']  = modname..':timeofday',
}

minetest.register_chatcommand("birthday", {
    params      = "[name]",
    description = "Check your birthday or another player's birthday.",
    func        = function(name, param)
        local target_name   = (param ~= "") and param or name
        local target_player = minetest.get_player_by_name(target_name)
        if (not target_player) then
	    assert(name ~= target_name)
            return false, "Player '" .. target_name .. "' is not online."
        end
	assert(target_player)

        local bday          = ia_bday.get_birthday (target_name)
	local btime         = ia_bday.get_brithtime(target_name)

	assert(bday ~= nil)
        if (bday == 0 and target_name == name) then
            return true, "You have not been assigned a birthday yet."
        end
        if (bday == 0 and target_name ~= name) then
	    -- TODO return partial result
            return true, target_name .. " has not been assigned a birthday yet."
	end
	assert(bday ~= 0)

	local bday_msg
        if (target_name == name) then
            bday_msg        = "Your birthday is: " .. tostring(bday)
	else
            bday_msg        = target_name .. "'s birthday is: " .. tostring(bday)
        end
	assert(bday_msg)

	assert(btime ~= nil)
	--if (btime == "" and target_name == name) then
	if (btime == 0 and target_name == name) then
            return true, "You have not been assigned a birth time yet."
	end
	--if (btime == "" and target_name ~= name) then
	if (btime == 0 and target_name ~= name) then
	    -- TODO return partial result
            return true, target_name .. " has not been assigned a birth time yet."
	end
	assert(btime ~= nil)

	local btime_msg
        if (target_name == name) then
            btime_msg        = "Your birth time is: " .. tostring(btime)
	else
            btime_msg        = target_name .. "'s birth time is: " .. tostring(btime)
        end
	assert(btime_msg)

	local msg            = bday_msg .. '\n' .. btime_msg
	return true, msg
    end,
})

function ia_bday.get_birthday(playername)
    assert(playername ~= nil)
    local player = minetest.get_player_by_name(playername)
    assert(player     ~= nil)
    local meta   = player:get_meta()
    assert(meta       ~= nil)
    local bday   = meta:get_int(ia_bday.attrs.day_count)
    assert(bday     ~= nil)
    return bday
end

function ia_bday.set_birthday(playername, bday)
    assert(playername ~= nil)
    local player = minetest.get_player_by_name(playername)
    assert(player     ~= nil)
    local meta   = player:get_meta()
    assert(meta       ~= nil)
    meta:set_int(ia_bday.attrs.day_count, bday)
    assert(ia_bday.get_birthday(playername) == bday)
end

function ia_bday.get_birthtime(playername)
    assert(playername ~= nil)
    local player = minetest.get_player_by_name(playername)
    assert(player     ~= nil)
    local meta   = player:get_meta()
    assert(meta       ~= nil)
    local btime  = meta:get_float(ia_bday.attrs.gametime) -- TODO datatype
    assert(btime      ~= nil)
    return btime
end

function ia_bday.set_birthtime(playername, btime)
    assert(playername ~= nil)
    local player = minetest.get_player_by_name(playername)
    assert(player     ~= nil)
    local meta   = player:get_meta()
    assert(meta       ~= nil)
    meta:set_float(ia_bday.attrs.gametime, btime) -- TODO datatype
    assert(ia_bday.get_birthtime(playername) == btime)
end

function ia_bday.get_day_count_delta(playername)
    assert(playername ~= nil)
    local bday   = ia_bday.get_birthday(playername)
    local day    = minetest.get_day_count()
    assert(day >= bday)
    return (day - bday)
end

local function init_bday(player)
    assert(player ~= nil)
    local meta = player:get_meta()
    assert(meta   ~= nil)
    local bday = meta:get_int(ia_bday.attrs.day_count)
    assert(bday ~= nil)
    if (bday ~= 0)   then return end
    bday       = minetest.get_day_count()
    meta:set_int(ia_bday.attrs.day_count, bday)
    assert(meta:get_int(ia_bday.attrs.day_count) == bday)
end

-- TODO more getters/setters

local function init_btime(player)
    assert(player ~= nil)
    local meta = player:get_meta()
    assert(meta   ~= nil)
    local btime = meta:get_float(ia_bday.attrs.gametime) -- TODO datatype
    assert(btime ~= nil)
    if (btime ~= "")  then return end
    btime       = minetest.get_gametime()
    --local now   = os.date("*t")
    --local time  = now.hour * 3600 + now.min * 60 + now.sec
    --local btime = tostring(time)
    meta:set_float(ia_bday.attrs.gametime, btime) -- TODO datatype
    --meta:set_int   (ia_bday.attrs.bhour, now.hour)
    --meta:set_int   (ia_bday.attrs.bmin,  now.min)
    --meta:set_int   (ia_bday.attrs.msec,  now.sec)
    assert(meta:get_float(ia_bday.attrs.gametime) == btime) -- TODO datatype
end

local function init_tod(player)
    assert(player ~= nil)
    local meta = player:get_meta()
    assert(meta   ~= nil)
    local tod = meta:get_float(ia_bday.attrs.timeofday) -- TODO datatype
    assert(tod ~= nil)
    if (tod ~= "")  then return end
    tod       = minetest.get_timeofday()
    --local now   = os.date("*t")
    --local time  = now.hour * 3600 + now.min * 60 + now.sec
    --local tod = tostring(time)
    meta:set_float(ia_bday.attrs.timeofday, tod) -- TODO datatype
    --meta:set_int   (ia_bday.attrs.bhour, now.hour)
    --meta:set_int   (ia_bday.attrs.bmin,  now.min)
    --meta:set_int   (ia_bday.attrs.msec,  now.sec)
    assert(meta:get_float(ia_bday.attrs.timeofday) == tod) -- TODO datatype
end

local function init_os_time(player)
    assert(player ~= nil)
    local meta = player:get_meta()
    assert(meta   ~= nil)
    local os_date = meta:get_string(ia_bday.attrs.os_date) -- TODO datatype
    assert(os_date ~= nil)
    if (os_date ~= "")  then return end
    local now     = os.date("*t")
    -- TODO other fields
    local time    = now.hour * 3600 + now.min * 60 + now.sec
    local os_time = tostring(time)
    -- TODO formatting
    meta:set_string(ia_bday.attrs.os_date, os_time) -- TODO datatype
    meta:set_int   (ia_bday.attrs.os_hour, now.hour)
    meta:set_int   (ia_bday.attrs.os_min,  now.min)
    meta:set_int   (ia_bday.attrs.os_sec,  now.sec)
    assert(meta:get_string(ia_bday.attrs.os_date) == os_time) -- TODO datatype
end

ia_bday.on_joinplayer = function(player)
    assert(player ~= nil)
    init_bday   (player)
    init_btime  (player)
    init_tod    (player)
    init_os_time(player)
end

minetest.register_on_joinplayer(ia_bday.on_joinplayer)
