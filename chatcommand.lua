
worldedit.register_command("isogen", {
    params = "<filename> [rotation]",
    description = "Generate an isometric image of the world region",
    privs = {worldedit=true},
    require_pos = 2,
    parse = isogen.parse_command_params,
    func = function(name, filename, rotation)
        local pos1, pos2 = worldedit.pos1[name], worldedit.pos2[name]
        local success, msg = isogen.check_limits(pos1, pos2, function(size)
            return isogen.calculate_image_size(size, 24) -- default cube_len
        end)
        if not success then
            return false, msg
        end

        return isogen.save_png(filename, function()
            return isogen.draw(pos1, pos2, { rotation = rotation })
        end)
    end
})

worldedit.register_command("isogen_map", {
    params = "<filename> [rotation]",
    description = "Generate a map image of the world region",
    privs = {worldedit=true},
    require_pos = 2,
    parse = isogen.parse_command_params,
    func = function(name, filename, rotation)
        local pos1, pos2 = worldedit.pos1[name], worldedit.pos2[name]
        local success, msg = isogen.check_limits(pos1, pos2, function(size)
            return size.x, size.z
        end)
        if not success then
            return false, msg
        end

        return isogen.save_png(filename, function()
            return isogen.draw_map(pos1, pos2, { rotation = rotation })
        end)
    end
})