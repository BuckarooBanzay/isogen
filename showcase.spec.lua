-- builds a small scene and renders it from all sides, needs the "moreblocks" mod
-- results in the world-directory (copied to the "showcase" folder of this repository):
-- * showcase_{0,90,180,270}.png
-- * showcase.we (only if the "worldedit" mod is available)

local pos1 = vector.new(400, 100, 400)
local size = vector.new(28, 22, 28)
local pos2 = vector.subtract(vector.add(pos1, size), 1)

mtt.emerge_area(pos1, pos2)

-- all positions are relative to pos1: x=east, y=up, z=north
local function set(x, y, z, name, param2)
    assert(x >= 0 and y >= 0 and z >= 0 and x < size.x and y < size.y and z < size.z, "out of bounds")
    assert(name == "air" or isogen.get_color(name), "no color for " .. name)
    minetest.set_node(vector.add(pos1, vector.new(x, y, z)), { name = name, param2 = param2 })
end

-- "name" can be a nodename or a function(x, y, z)
local function fill(x1, y1, z1, x2, y2, z2, name, param2)
    for x=x1,x2 do
        for y=y1,y2 do
            for z=z1,z2 do
                set(x, y, z, type(name) == "function" and name(x, y, z) or name, param2)
            end
        end
    end
end

-- deterministic mix of two nodes, every n-th node is the second one
local function mix(name1, name2, n)
    return function(x, y, z)
        return (x*7 + y*13 + z*11 + x*z*3 + y*z*5) % n == 0 and name2 or name1
    end
end

local function build_ground()
    fill(0, 0, 0, 27, 0, 27, mix("default:stone", "default:cobble", 5))
    fill(0, 1, 0, 27, 1, 27, "default:dirt")
    fill(0, 2, 0, 27, 2, 27, "default:dirt_with_grass")
    -- path to the door
    fill(13, 2, 0, 14, 2, 9, mix("default:gravel", "default:cobble", 4))
    -- microblock posts along the path
    for z=0,6,2 do
        set(12, 3, z, "moreblocks:micro_stonebrick")
        set(15, 3, z, "moreblocks:micro_stonebrick")
    end

    -- pond in the south-east
    for x=15,27 do
        for z=0,12 do
            local distance = math.sqrt((x-21)^2 + (z-5)^2)
            if distance < 3.8 then
                set(x, 2, z, "default:water_source")
            elseif distance < 5.2 then
                set(x, 2, z, "default:sand")
            end
        end
    end
    -- jetty
    fill(17, 3, 5, 21, 3, 5, "moreblocks:slab_junglewood_2")
end

local function build_house()
    -- walls, foundation and corner posts
    fill(9, 3, 10, 18, 7, 17, "default:pine_wood")
    fill(9, 3, 10, 18, 3, 17, mix("default:cobble", "default:mossycobble", 3))
    for _, x in ipairs({ 9, 18 }) do
        fill(x, 3, 10, x, 7, 10, "default:tree")
        fill(x, 3, 17, x, 7, 17, "default:tree")
    end
    fill(10, 3, 11, 17, 7, 16, "air")

    -- door and windows
    fill(13, 3, 10, 14, 5, 10, "default:junglewood")
    for _, x in ipairs({ 11, 16 }) do
        fill(x, 5, 10, x, 6, 10, "default:glass")
        fill(x, 5, 17, x, 6, 17, "default:glass")
    end
    fill(9, 5, 13, 9, 6, 14, "default:glass")
    fill(18, 5, 12, 18, 6, 13, "default:glass")

    -- gable roof with closed gables
    for i=0,4 do
        fill(8, 7+i, 9+i, 19, 7+i, 9+i, "moreblocks:slope_acacia_wood", 0)
        fill(8, 7+i, 18-i, 19, 7+i, 18-i, "moreblocks:slope_acacia_wood", 2)
        if i > 0 and i < 4 then
            fill(9, 7+i, 10+i, 9, 7+i, 17-i, "default:pine_wood")
            fill(18, 7+i, 10+i, 18, 7+i, 17-i, "default:pine_wood")
        end
    end

    -- chimney on the east side
    fill(19, 3, 15, 20, 13, 16, mix("default:cobble", "default:stonebrick", 3))
    fill(19, 14, 15, 20, 14, 16, "moreblocks:slab_brick")
end

local function build_tower()
    local wall = mix("default:sandstonebrick", "default:sandstone", 4)
    fill(2, 3, 20, 7, 16, 25, wall)
    fill(3, 3, 21, 6, 16, 24, "air")

    -- platform and battlements
    fill(1, 17, 19, 8, 17, 26, "default:stonebrick")
    -- supported by upside-down stairs
    fill(2, 16, 19, 7, 16, 19, "moreblocks:stair_stonebrick", 20) -- south
    fill(8, 16, 20, 8, 16, 25, "moreblocks:stair_stonebrick", 21) -- east
    fill(2, 16, 26, 7, 16, 26, "moreblocks:stair_stonebrick", 22) -- north
    fill(1, 16, 20, 1, 16, 25, "moreblocks:stair_stonebrick", 23) -- west
    set(1, 16, 19, "moreblocks:stair_stonebrick_outer", 20)
    set(8, 16, 19, "moreblocks:stair_stonebrick_outer", 21)
    set(8, 16, 26, "moreblocks:stair_stonebrick_outer", 22)
    set(1, 16, 26, "moreblocks:stair_stonebrick_outer", 23)
    for i=0,7 do
        if i % 7 == 0 or i % 3 ~= 0 then
            set(1+i, 18, 19, wall(i, 0, 0))
            set(1+i, 18, 26, wall(i, 0, 1))
            set(1, 18, 19+i, wall(i, 0, 2))
            set(8, 18, 19+i, wall(i, 0, 3))
        else
            -- lower parts between the battlements
            set(1+i, 18, 19, "moreblocks:slab_sandstonebrick")
            set(1+i, 18, 26, "moreblocks:slab_sandstonebrick")
            set(1, 18, 19+i, "moreblocks:slab_sandstonebrick")
            set(8, 18, 19+i, "moreblocks:slab_sandstonebrick")
        end
    end
    fill(4, 18, 22, 5, 18, 23, "default:stonebrick")
    fill(4, 19, 22, 5, 19, 23, "default:goldblock")
    -- pyramid
    set(5, 20, 22, "moreblocks:slope_goldblock_outer", 0)
    set(4, 20, 22, "moreblocks:slope_goldblock_outer", 1)
    set(4, 20, 23, "moreblocks:slope_goldblock_outer", 2)
    set(5, 20, 23, "moreblocks:slope_goldblock_outer", 3)

    -- different banner on each side
    fill(4, 9, 20, 5, 14, 20, "wool:red") -- south
    fill(2, 9, 22, 2, 14, 23, "wool:blue") -- west
    fill(4, 9, 25, 5, 14, 25, "wool:yellow") -- north
    fill(7, 9, 22, 7, 14, 23, "wool:orange") -- east

    fill(4, 3, 20, 5, 5, 20, "default:junglewood")
end

local function build_field()
    -- wheat in the north-east
    fill(18, 3, 20, 26, 3, 26, "moreblocks:slab_wood")
    fill(19, 3, 21, 25, 3, 25, "air")
    for x=19,25 do
        if x == 22 then
            fill(x, 2, 21, x, 2, 25, "default:water_source")
        else
            fill(x, 2, 21, x, 2, 25, "default:dirt")
            if x % 2 == 1 then
                fill(x, 3, 21, x, 3, 25, "farming:straw")
            end
        end
    end
end

local function build_tree(x, z, height, trunk, leaves)
    local top = 3 + height
    for dx=-2,2 do
        for dy=-2,2 do
            for dz=-2,2 do
                if dx*dx + dy*dy + dz*dz <= 6 then
                    set(x+dx, top+dy, z+dz, leaves(dx, dy, dz))
                end
            end
        end
    end
    fill(x, 3, z, x, top, z, trunk)
end

mtt.register("showcase", function(callback)
    minetest.load_area(pos1, pos2)
    fill(0, 0, 0, size.x-1, size.y-1, size.z-1, "air")

    build_ground()
    build_house()
    build_tower()
    build_field()
    build_tree(4, 5, 5, "default:tree", mix("default:acacia_leaves", "default:apple", 9))
    build_tree(9, 3, 4, "default:aspen_tree", mix("default:aspen_leaves", "default:acacia_leaves", 4))
    build_tree(3, 13, 4, "default:aspen_tree", mix("default:aspen_leaves", "default:acacia_leaves", 4))
    build_tree(13, 23, 5, "default:tree", mix("default:acacia_leaves", "default:apple", 9))

    -- render from all sides
    local images = {}
    for _, rotation in ipairs({ 0, 90, 180, 270 }) do
        local png = isogen.draw(pos1, pos2, { rotation = rotation, enable_transparency = true })
        for _, other_png in pairs(images) do
            assert(png ~= other_png)
        end
        images[rotation] = png
        assert(isogen.save_png("showcase_" .. rotation, function() return png end))
    end

    if minetest.get_modpath("worldedit") then
        local data, count = worldedit.serialize(pos1, pos2)
        assert(count > 0)
        assert(minetest.safe_file_write(minetest.get_worldpath() .. "/showcase.we", data))

        -- the schematic has to result in the same image
        fill(0, 0, 0, size.x-1, size.y-1, size.z-1, "air")
        assert(isogen.draw(pos1, pos2, { enable_transparency = true }) ~= images[0])
        assert(worldedit.deserialize(pos1, data) == count)
        assert(isogen.draw(pos1, pos2, { enable_transparency = true }) == images[0])
    end

    callback()
end)
