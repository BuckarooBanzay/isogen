
local slab = { -0.5, -0.5, -0.5, 0.5, 0, 0.5 }

mtt.register("get_boxes", function(callback)
    local function nodebox(fixed, paramtype2)
        return { drawtype = "nodebox", paramtype2 = paramtype2, node_box = { type = "fixed", fixed = fixed } }
    end

    -- single box and list
    assert(#isogen.get_boxes(nodebox(slab)) == 1)
    assert(#isogen.get_boxes(nodebox({ slab, { -0.5, 0, 0, 0.5, 0.5, 0.5 } })) == 2)

    -- limited to the node size
    local boxes = isogen.get_boxes(nodebox({ -2, -0.5, -0.5, 0.5, 0, 3 }))
    assert(table.concat(boxes[1], ",") == table.concat(slab, ","))

    -- moreblocks slope
    local box = { type = "fixed", fixed = { slab } }
    assert(#isogen.get_boxes({ drawtype = "mesh", mesh = "moreblocks_slope.obj", collision_box = box }) == 1)

    -- full cubes
    assert(not isogen.get_boxes({}))
    assert(not isogen.get_boxes({ drawtype = "normal", node_box = box }))
    assert(not isogen.get_boxes({ drawtype = "mesh", mesh = "other.obj", collision_box = box }))
    assert(not isogen.get_boxes({ drawtype = "nodebox" }))
    assert(not isogen.get_boxes({ drawtype = "nodebox", node_box = { type = "connected", fixed = slab } }))
    assert(not isogen.get_boxes(nodebox({})))
    assert(not isogen.get_boxes(nodebox({ -0.5, -0.5, -0.5, 0.5, 0.5, 0.5 })))
    assert(not isogen.get_boxes(nodebox(slab, "wallmounted")))
    callback()
end)

mtt.register("get_facedir", function(callback)
    assert(isogen.get_facedir("facedir", nil) == 0)
    assert(isogen.get_facedir("facedir", 23) == 23)
    assert(isogen.get_facedir("colorfacedir", 32 + 5) == 5)
    assert(isogen.get_facedir("color4dir", 4 + 3) == 3)
    assert(isogen.get_facedir("color", 7) == 0)
    assert(isogen.get_facedir(nil, 7) == 0)
    callback()
end)

mtt.register("rotate_boxes matches the engine facedir", function(callback)
    -- center of a small box on one side of the node after the rotation
    local function get_dir(box, facedir)
        local b = isogen.rotate_boxes({ box }, facedir, 0)[1]
        return vector.round(vector.new(b[1] + b[4], b[2] + b[5], b[3] + b[6]))
    end

    local up_dirs = {
        [0] = vector.new(0, 1, 0), vector.new(0, 0, 1), vector.new(0, 0, -1),
        vector.new(1, 0, 0), vector.new(-1, 0, 0), vector.new(0, -1, 0)
    }

    for facedir=0,23 do
        local back = get_dir({ -0.1, -0.1, 0.4, 0.1, 0.1, 0.5 }, facedir)
        local up = get_dir({ -0.1, 0.4, -0.1, 0.1, 0.5, 0.1 }, facedir)
        assert(vector.equals(back, minetest.facedir_to_dir(facedir)), "back, facedir: " .. facedir)
        assert(vector.equals(up, up_dirs[math.floor(facedir / 4)]), "up, facedir: " .. facedir)
    end
    callback()
end)

mtt.register("get_shape", function(callback)
    local stone_slab = isogen.get_shape({ name = "moreblocks:slab_stone" })
    local wood_slab = isogen.get_shape({ name = "moreblocks:slab_wood" })
    assert(stone_slab and wood_slab and stone_slab.key == wood_slab.key)
    assert(isogen.get_shape({ name = "moreblocks:slope_stone" }))
    assert(isogen.get_shape({ name = "moreblocks:stair_stone" }))
    assert(not isogen.get_shape({ name = "default:stone" }))
    assert(not isogen.get_shape({ name = "unknown:node" }))
    callback()
end)
