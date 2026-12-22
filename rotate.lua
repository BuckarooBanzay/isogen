
local valid_rotations = { [0]=true, [90]=true, [180]=true, [270]=true }

-- rotates the view on the region between min and max around the y axis
-- returns the max position and the get_node function of the rotated view
function isogen.rotate_view(min, max, get_node, rotation)
    rotation = rotation or 0
    assert(valid_rotations[rotation], "rotation must be 0, 90, 180 or 270")
    if rotation == 0 then
        return max, get_node
    end

    -- size of the rotated view
    local view_size = vector.subtract(max, min)
    if rotation ~= 180 then
        view_size.x, view_size.z = view_size.z, view_size.x
    end

    return vector.add(min, view_size), function(pos)
        local rel_pos = vector.subtract(pos, min)
        return get_node(vector.add(min, isogen.rotate_pos(rel_pos, view_size, rotation)))
    end
end

-- parses the "filename [rotation]" chat command params
-- returns: true, filename, rotation or false, message
function isogen.parse_command_params(param)
    local parts = {}
    for str in string.gmatch(param or "", "%S+") do
        table.insert(parts, str)
    end

    if #parts == 0 then
        return false, "please specify a filename"
    elseif #parts > 2 then
        return false, "too many parameters, expected: <filename> [rotation]"
    end

    local rotation = 0
    if parts[2] then
        rotation = tonumber(parts[2])
        if not valid_rotations[rotation or -1] then
            return false, "invalid rotation '" .. parts[2] .. "', expected: 0, 90, 180 or 270"
        end
    end

    return true, parts[1], rotation
end
