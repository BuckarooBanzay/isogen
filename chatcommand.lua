
worldedit.register_command("isogen", {
    params = "[filename]",
    description = "Generate an isometric image of the world region",
    privs = {worldedit=true},
    require_pos = 2,
    parse = function(param)
        return true, param
    end,
    func = function(name, filename)
        local pos1, pos2 = worldedit.pos1[name], worldedit.pos2[name]
        return isogen.save_png(filename, function()
            return isogen.draw(pos1, pos2)
        end)
    end
})

worldedit.register_command("isogen_map", {
    params = "[filename]",
    description = "Generate a map image of the world region",
    privs = {worldedit=true},
    require_pos = 2,
    parse = function(param)
        return true, param
    end,
    func = function(name, filename)
        local pos1, pos2 = worldedit.pos1[name], worldedit.pos2[name]
        return isogen.save_png(filename, function()
            return isogen.draw_map(pos1, pos2)
        end)
    end
})