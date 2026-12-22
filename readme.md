
# isogen

![](https://github.com/buckaroobanzay/isogen/workflows/luacheck/badge.svg)
![](https://github.com/buckaroobanzay/isogen/workflows/test/badge.svg)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](license.txt)
[![Download](https://img.shields.io/badge/Download-ContentDB-blue.svg)](https://content.minetest.net/packages/buckaroobanzay/isogen)


Generate isometric images from ingame builds

![](./isogen.png)

# Commands

If the `worldedit` mod is present you can use the following commands to render the current we-region to a png-file in the world-directory:

* `//isogen <filename> [rotation]` renders an isometric image
* `//isogen_map <filename> [rotation]` renders a top-down map

The filename is specified without the `.png` extension and can only contain letters, digits, `_`, `-` and `.`

The optional rotation is one of the following values:

| rotation    | `//isogen`: view direction | `//isogen_map`: top of the image |
|-------------|----------------------------|----------------------------------|
| 0 (default) | north-east                 | south                            |
| 90          | south-east                 | west                             |
| 180         | south-west                 | north                            |
| 270         | north-west                 | east                             |

**NOTE**: larger regions require more memory and block the server while rendering, see the limits below

# Settings

Size limits for the chat commands (a value of `0` disables the limit). The api functions are not limited.

* `isogen_max_volume` maximum number of nodes in the region (default: `4000000`)
* `isogen_max_pixels` maximum number of pixels in the resulting image (default: `16000000`)

# Colors

Supported node-colors:
* `*.txt` files in the `/colors` directory
* palette-support for `unifieddyes_palette_extended`
* `mapcolor` node definition
* `colors.txt` file in the world-directory (if found)

# Shapes

Isometric images show the shape of the following nodes, everything else is drawn as a full cube:
* nodes with a `fixed` nodebox (stairs, slabs, `moreblocks` panels and microblocks, etc), except wallmounted ones
* `moreblocks` slopes (drawn with small steps)

**NOTE**: details smaller than a pixel are not visible, use a `cube_len` of 48 or more for thin shapes (1/16 of a node)

# Api

## `isogen.draw(pos1, pos2, opts?)`

Renders an isometric image and returns the png data

Example:
```lua
local pos1 = vector.new(0,0,0)
local pos2 = vector.new(16,16,16) -- NOTE: larger regions require more memory
local opts = { -- optional
    rotation = 0, -- optional: 0, 90, 180 or 270 degrees, see: "Commands"
    cube_len = 24, -- optional: multiple of 4 and greater than 4 pixels
    enable_transparency = false, -- optional: enable transparency
    cubes_only = false, -- optional: draw all nodes as full cubes, see: "Shapes"
    get_node = my_get_node -- optional: custom get_node(pos) function, reads from the map with a voxelmanip if not set
}

-- render and save to world-directory
local png = isogen.draw(pos1, pos2, opts)
local path = minetest.get_worldpath() .. "/iso.png"
minetest.safe_file_write(path, png)
```

## `isogen.draw_map(pos1, pos2, opts?)`

Renders a map image and returns the png data

Example:
```lua
local pos1 = vector.new(0,0,0)
local pos2 = vector.new(16,16,16) -- NOTE: larger regions require more memory
local opts = { -- optional
    rotation = 0, -- optional: 0, 90, 180 or 270 degrees, see: "Commands"
    get_node = my_get_node -- optional: custom get_node(pos) function, reads from the map with a voxelmanip if not set
}

-- render and save to world-directory
local png = isogen.draw_map(pos1, pos2, opts)
local path = minetest.get_worldpath() .. "/map.png"
minetest.safe_file_write(path, png)
```

## `isogen.create_canvas(width, height)`

Creates a canvas to set and get pixels

Example:
```lua
-- create a canvas, draw a pixel on the coords 0,0 and save the png to the world-directory
local c = isogen.create_canvas(240, 160)
c:set_pixel(0, 0, { r=255, g=0, b=0, a=255 })

local png = c:png()
local path = minetest.get_worldpath() .. "/iso.png"
minetest.safe_file_write(path, png)
```

## `isogen.save_png(filename, create_png)`

Saves a png to the world-directory and returns `success, message`.
The `create_png` function has to return the png data and is only called if the filename is valid (see: [Commands](#commands))

Example:
```lua
-- saves to "iso.png" in the world-directory
local success, message = isogen.save_png("iso", function()
    return isogen.draw(pos1, pos2)
end)
```

# License

* Code: `MIT`