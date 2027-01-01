-- nodename -> {r,g,b,a}
local node_colors = {}
local node_color_count = 0

-- nodename -> { {r,g,b,a}, {...}, ... }
local palette_colors = {}
local palette_color_count = 0

-- palette-name -> def
local palettes = {}


local MP = minetest.get_modpath("isogen")
local function parse_file(filename)
    for line in io.lines(filename) do
        if #line > 2 and line:sub(1,1) ~= "#" then
            local i = 1
            local name
            local color = { r=0, g=0, b=0 }
            for str in string.gmatch(line, "([^ \t]+)") do
                if i == 1 then name = str end
                if i == 2 then color.r = tonumber(str) end
                if i == 3 then color.g = tonumber(str) end
                if i == 4 then color.b = tonumber(str) end
                if i == 5 and #str > 0 then color.a = tonumber(str) end

                i = i + 1
            end
            node_colors[name] = color
            node_color_count = node_color_count + 1
        end
    end
end

local function parse_palette(name)
    local f = assert(io.open(MP .. "/colors/" .. name .. ".json", "rb"))
    local content = f:read("*all")
    f:close()
    local def = minetest.parse_json(content)
    palettes[name] = def

    for line in io.lines(MP .. "/colors/" .. name .. ".txt") do
        if #line > 2 and line:sub(1,1) ~= "#" then
            palette_colors[line] = def
            palette_color_count = palette_color_count + 1
        end
    end
end

-- converts any ColorSpec to {r,g,b,a}, returns nil if invalid
local function normalize_color(spec)
    if type(spec) == "table" and tonumber(spec.r) and tonumber(spec.g) and tonumber(spec.b) then
        return { r=tonumber(spec.r), g=tonumber(spec.g), b=tonumber(spec.b), a=tonumber(spec.a) }
    end
    if type(spec) ~= "string" and type(spec) ~= "number" then
        return
    end

    local bytes = minetest.colorspec_to_bytes(spec)
    if bytes then
        local r, g, b, a = bytes:byte(1, 4)
        return { r=r, g=g, b=b, a=a }
    end
end

local function parse_mapcolors()
    for name, def in pairs(minetest.registered_nodes) do
        -- mapcolor attribute
        if def.mapcolor then
            local color = normalize_color(def.mapcolor)
            if color then
                node_colors[name] = color
            else
                minetest.log("warning", "[isogen] ignoring invalid mapcolor of node '" .. name .. "'")
            end
        end

        -- unifieddyes palette
        if def.palette and def.palette == "unifieddyes_palette_extended.png" then
            palette_colors[name] = palettes["unifieddyes_palette_extended"]
        end
    end
end

local function init()
    parse_file(MP .. "/colors/" .. "advtrains.txt")
    parse_file(MP .. "/colors/" .. "everness.txt")
    parse_file(MP .. "/colors/" .. "mc2.txt")
    parse_file(MP .. "/colors/" .. "miles.txt")
    parse_file(MP .. "/colors/" .. "mtg.txt")
    parse_file(MP .. "/colors/" .. "naturalbiomes.txt")
    parse_file(MP .. "/colors/" .. "nodecore.txt")
    parse_file(MP .. "/colors/" .. "scifi_nodes.txt")
    parse_file(MP .. "/colors/" .. "super_sam.txt")
    parse_file(MP .. "/colors/" .. "vanessa.txt")
    parse_file(MP .. "/colors/" .. "void.txt")
    parse_file(MP .. "/colors/" .. "custom.txt")
    parse_palette("unifieddyes_palette_extended")
    parse_mapcolors()

    -- check for world-specific colors.txt file
    local world_colors_filename = minetest.get_worldpath() .. "/colors.txt"
    local world_colors_file = io.open(world_colors_filename)
    if world_colors_file then
        world_colors_file:close()
        parse_file(world_colors_filename)
    end

    minetest.log(
        "action",
        string.format("[isogen] loaded %d node colors and %d palette colors", node_color_count, palette_color_count)
    )
end

local is_initialized = false
function isogen.get_color(node)
    if not node then
        return
    end

    if type(node) == "string" then
        -- simple string arg
        node = { name = node }
    end

    if not is_initialized then
        init()
        is_initialized = true
    end

    if palette_colors[node.name] and node.param2 and node.param2 > 0 then
        -- param2 colored
        return palette_colors[node.name][node.param2+1]
    end

    if node_colors[node.name] then
        -- simple color
        return node_colors[node.name]
    end

    if palette_colors[node.name] then
        -- param2 is zero or not set and there is no simple color, use the first palette entry
        return palette_colors[node.name][1]
    end
end