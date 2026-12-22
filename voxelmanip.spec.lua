minetest.register_node("isogen:test_param2", {
    paramtype2 = "facedir",
    mapcolor = { r=100, g=150, b=200 }
})

-- crosses mapblock borders and the origin
local pos1 = vector.new(-20, -20, -20)
local pos2 = vector.new(20, 20, 20)

mtt.emerge_area(pos1, pos2)

mtt.register("create_cached_get_node", function(callback)
    minetest.load_area(pos1, pos2)

    local param2 = 0
    for x=pos1.x,pos2.x,5 do
        for y=pos1.y,pos2.y,5 do
            for z=pos1.z,pos2.z,5 do
                param2 = (param2 + 1) % 256
                minetest.set_node(vector.new(x, y, z), { name = "isogen:test_param2", param2 = param2 })
            end
        end
    end

    -- same result as minetest.get_node
    local get_node = isogen.create_cached_get_node()
    local count = 0
    for x=pos1.x,pos2.x do
        for y=pos1.y,pos2.y do
            for z=pos1.z,pos2.z do
                local pos = vector.new(x, y, z)
                local expected, node = minetest.get_node(pos), get_node(pos)
                assert(node.name == expected.name, minetest.pos_to_string(pos))
                assert(node.param2 == expected.param2, minetest.pos_to_string(pos))
                if node.name == "isogen:test_param2" then
                    count = count + 1
                end
            end
        end
    end
    assert(count == 9*9*9)

    -- same image as with minetest.get_node
    local opts = { get_node = minetest.get_node, cube_len = 8 }
    assert(isogen.draw(pos1, pos2, { cube_len = 8 }) == isogen.draw(pos1, pos2, opts))
    assert(isogen.draw_map(pos1, pos2) == isogen.draw_map(pos1, pos2, opts))

    callback()
end)
