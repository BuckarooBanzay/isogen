
local rotations = { 0, 90, 180, 270 }

mtt.register("rotate_view visits every node once", function(callback)
    local min = vector.new(-10, 20, 30)
    local max = vector.add(min, vector.new(2, 1, 4))

    for _, rotation in ipairs(rotations) do
        local visited = {}
        local count = 0
        local view_max, get_node = isogen.rotate_view(min, max, function(pos)
            assert(vector.in_area(pos, min, max), "outside of region: " .. minetest.pos_to_string(pos))
            local key = minetest.pos_to_string(pos)
            assert(not visited[key], "visited twice: " .. key)
            visited[key] = true
            count = count + 1
        end, rotation)

        for x=min.x,view_max.x do
            for y=min.y,view_max.y do
                for z=min.z,view_max.z do
                    get_node(vector.new(x, y, z))
                end
            end
        end
        assert(count == 3*2*5)
    end

    callback()
end)

mtt.register("rotate_view front corner", function(callback)
    local min = vector.new(10, 20, 30)
    local max = vector.new(12, 21, 34)
    local expected = {
        [0] = vector.new(10, 20, 30), -- south-west
        [90] = vector.new(10, 20, 34), -- north-west
        [180] = vector.new(12, 20, 34), -- north-east
        [270] = vector.new(12, 20, 30) -- south-east
    }

    for _, rotation in ipairs(rotations) do
        local _, get_node = isogen.rotate_view(min, max, function(pos) return pos end, rotation)
        assert(vector.equals(get_node(min), expected[rotation]))
    end

    assert(not pcall(isogen.rotate_view, min, max, minetest.get_node, 45))
    callback()
end)

mtt.register("rotated images", function(callback)
    local names = {
        "default:stone", "air", "default:stone_with_diamond", "default:stone_with_gold", "air", "default:lava_source"
    }
    local size = vector.new(3, 2, 5)
    local pos1 = vector.new(0, 0, 0)
    local pos2 = vector.subtract(size, 1)

    local function get_name(x, y, z)
        return names[(x*x + y*3 + z*z*2 + x*z) % #names + 1]
    end

    -- positions in the physically rotated build
    local rotate = {
        [0] = function(x, z) return x, z end,
        [90] = function(x, z) return pos2.z - z, x end,
        [180] = function(x, z) return pos2.x - x, pos2.z - z end,
        [270] = function(x, z) return z, pos2.x - x end
    }

    for _, fn in ipairs({ isogen.draw, isogen.draw_map }) do
        local images = {}
        for _, rotation in ipairs(rotations) do
            local build = {}
            for x=0,pos2.x do
                for y=0,pos2.y do
                    for z=0,pos2.z do
                        local rx, rz = rotate[rotation](x, z)
                        build[minetest.pos_to_string(vector.new(rx, y, rz))] = { name = get_name(x, y, z) }
                    end
                end
            end

            local rx, rz = pos2.x, pos2.z
            if rotation == 90 or rotation == 270 then
                rx, rz = rz, rx
            end

            local expected = fn(pos1, vector.new(rx, pos2.y, rz), {
                get_node = function(pos) return build[minetest.pos_to_string(pos)] end
            })
            local image = fn(pos1, pos2, {
                rotation = rotation,
                get_node = function(pos) return { name = get_name(pos.x, pos.y, pos.z) } end
            })
            assert(image == expected, "rotation: " .. rotation)

            -- every rotation looks different
            for _, other in ipairs(images) do
                assert(image ~= other)
            end
            table.insert(images, image)
        end

        -- not rotated by default
        assert(images[1] == fn(pos1, pos2, {
            get_node = function(pos) return { name = get_name(pos.x, pos.y, pos.z) } end
        }))
    end

    callback()
end)

mtt.register("parse_command_params", function(callback)
    local function check(param, expected_filename, expected_rotation)
        local success, filename, rotation = isogen.parse_command_params(param)
        assert(success)
        assert(filename == expected_filename)
        assert(rotation == expected_rotation)
    end

    check("test", "test", 0)
    check(" test  90 ", "test", 90)
    check("test 270", "test", 270)

    for _, param in ipairs({ "", " ", "test 45", "test abc", "test nan", "test 90 1" }) do
        local success, msg = isogen.parse_command_params(param)
        assert(success == false)
        assert(type(msg) == "string")
    end

    callback()
end)
