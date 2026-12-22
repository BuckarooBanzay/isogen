
mtt.register("check_limits", function(callback)
    local pos1 = vector.new(0, 0, 0)
    local pos2 = vector.new(9, 9, 9)
    local function image_size()
        return 20, 10
    end

    -- default limits
    assert(isogen.check_limits(pos1, pos2, image_size))
    assert(not isogen.check_limits(pos1, vector.new(999, 99, 999), image_size))
    assert(not isogen.check_limits(pos1, pos2, function() return 10000, 10000 end))

    -- volume, exactly at the limit and above, independent of the position order
    minetest.settings:set("isogen_max_volume", "1000")
    assert(isogen.check_limits(pos2, pos1, image_size))
    minetest.settings:set("isogen_max_volume", "999")
    local success, msg = isogen.check_limits(pos2, pos1, image_size)
    assert(success == false)
    assert(msg:find("isogen_max_volume", 1, true))

    -- disabled
    minetest.settings:set("isogen_max_volume", "0")
    assert(isogen.check_limits(pos1, vector.new(999, 999, 999), image_size))
    minetest.settings:remove("isogen_max_volume")

    -- pixels
    minetest.settings:set("isogen_max_pixels", "200")
    assert(isogen.check_limits(pos1, pos2, image_size))
    minetest.settings:set("isogen_max_pixels", "199")
    success, msg = isogen.check_limits(pos1, pos2, image_size)
    assert(success == false)
    assert(msg:find("isogen_max_pixels", 1, true))
    minetest.settings:remove("isogen_max_pixels")

    callback()
end)
