isogen = {}

local MP = minetest.get_modpath("isogen")
dofile(MP.."/common.lua")
dofile(MP.."/rotate.lua")
dofile(MP.."/colors.lua")
dofile(MP.."/voxelmanip.lua")
dofile(MP.."/limits.lua")
dofile(MP.."/canvas.lua")
dofile(MP.."/draw_cube.lua")
dofile(MP.."/shapes.lua")
dofile(MP.."/draw_shape.lua")
dofile(MP.."/draw_map.lua")
dofile(MP.."/draw.lua")
dofile(MP.."/save_png.lua")

if minetest.get_modpath("worldedit_commands") then
    dofile(MP.."/chatcommand.lua")
end

if minetest.get_modpath("mtt") and mtt.enabled then
    dofile(MP.."/common.spec.lua")
    dofile(MP.."/rotate.spec.lua")
    dofile(MP.."/colors.spec.lua")
    dofile(MP.."/voxelmanip.spec.lua")
    dofile(MP.."/limits.spec.lua")
    dofile(MP.."/canvas.spec.lua")
    dofile(MP.."/draw_cube.spec.lua")
    dofile(MP.."/shapes.spec.lua")
    dofile(MP.."/draw_shape.spec.lua")
    dofile(MP.."/draw_map.spec.lua")
    dofile(MP.."/draw.spec.lua")
    dofile(MP.."/save_png.spec.lua")
    dofile(MP.."/showcase.spec.lua")
end