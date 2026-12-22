
local red = { r=255, g=0, b=0 }
local green = { r=0, g=255, b=0 }
local blue = { r=0, g=0, b=255 }

mtt.register("full cube sprite matches draw_cube", function(callback)
    for cube_len=8,64,4 do
        local expected = isogen.create_canvas(cube_len, cube_len)
        isogen.draw_cube(expected, cube_len, 0, 0, red, green, blue)

        local canvas = isogen.create_canvas(cube_len, cube_len)
        local sprite = isogen.create_sprite({{ -0.5, -0.5, -0.5, 0.5, 0.5, 0.5 }}, cube_len)
        isogen.draw_sprite(canvas, sprite, 0, 0, red, green, blue)

        for x=0,cube_len-1 do
            for y=0,cube_len-1 do
                assert(
                    canvas:get_pixel(x, y) == expected:get_pixel(x, y),
                    "cube_len: " .. cube_len .. " x: " .. x .. " y: " .. y
                )
            end
        end
    end
    callback()
end)

mtt.register("slab sprite", function(callback)
    local canvas = isogen.create_canvas(24, 24)
    local sprite = isogen.create_sprite({{ -0.5, -0.5, -0.5, 0.5, 0, 0.5 }}, 24)
    isogen.draw_sprite(canvas, sprite, 0, 0, red, green, blue)

    assert(canvas:get_pixel(12, 3).a == 0) -- empty upper half
    assert(canvas:get_pixel(12, 12) == blue)
    assert(canvas:get_pixel(11, 20) == red)
    assert(canvas:get_pixel(12, 20) == green)
    callback()
end)

mtt.register("nodes behind shapes are visible", function(callback)
    local pos1 = vector.new(0, 0, 0)
    local pos2 = vector.new(1, 1, 1)
    local function get_node(pos)
        return { name = pos.y == 1 and "moreblocks:slab_stone" or "default:stone" }
    end

    local function get_names(get_shape)
        local list = {}
        isogen.probe_position(
            pos1, pos2, vector.new(0, 1, 0), vector.new(1, -1, 1), list, get_node, true, get_shape
        )
        local names = {}
        for i, entry in ipairs(list) do
            names[i] = entry.node.name
        end
        return table.concat(names, ",")
    end

    assert(get_names(isogen.get_shape) == "moreblocks:slab_stone,default:stone")
    assert(get_names() == "moreblocks:slab_stone")
    callback()
end)

mtt.register("cubes_only", function(callback)
    local pos = vector.new(0, 0, 0)
    local function draw(name, cubes_only)
        return isogen.draw(pos, pos, {
            cubes_only = cubes_only,
            get_node = function() return { name = name, param2 = 0 } end
        })
    end

    assert(isogen.get_color("moreblocks:slab_stone"))
    assert(draw("moreblocks:slab_stone") ~= draw("moreblocks:slab_stone", true))
    assert(draw("default:stone") == draw("default:stone", true))
    callback()
end)

mtt.register("rotated shapes", function(callback)
    local pos1 = vector.new(0, 0, 0)
    local pos2 = vector.new(2, 0, 0)

    -- upright and upside-down stairs
    for _, axis in ipairs({ { offset=0, turn=-1 }, { offset=20, turn=1 } }) do
        for facedir=0,3 do
            local function get_param2(x)
                return (facedir + x) % 4
            end

            for quarter=0,3 do
                local rotation = quarter * 90
                -- physically rotated build
                local build_max = quarter % 2 == 0 and pos2 or vector.new(0, 0, 2)
                local expected = isogen.draw(pos1, build_max, {
                    get_node = function(pos)
                        local x = ({ [0]=pos.x, pos.z, 2 - pos.x, 2 - pos.z })[quarter]
                        return {
                            name = "moreblocks:stair_stone",
                            param2 = axis.offset + (get_param2(x) + axis.turn * quarter) % 4
                        }
                    end
                })
                local image = isogen.draw(pos1, pos2, {
                    rotation = rotation,
                    get_node = function(pos)
                        return { name = "moreblocks:stair_stone", param2 = axis.offset + get_param2(pos.x) }
                    end
                })
                assert(image == expected, "facedir: " .. (axis.offset + facedir) .. " rotation: " .. rotation)
            end
        end
    end
    callback()
end)
