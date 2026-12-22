
-- size limits for the chat commands, 0 disables a limit
local DEFAULT_MAX_VOLUME = 4000000
local DEFAULT_MAX_PIXELS = 16000000

local function check_limit(name, default, value, description)
    local limit = tonumber(minetest.settings:get(name)) or default
    if limit > 0 and value > limit then
        return false, string.format(
            "region too large: %d %s, the limit is %d (setting: '%s')",
            value, description, limit, name
        )
    end
    return true
end

-- checks the region against the configured limits
-- image_size_fn(size) returns the width and height of the resulting image
-- returns: success, message
function isogen.check_limits(pos1, pos2, image_size_fn)
    local min, max = vector.sort(pos1, pos2)
    local size = vector.add(vector.subtract(max, min), 1)

    local success, msg = check_limit(
        "isogen_max_volume", DEFAULT_MAX_VOLUME, size.x * size.y * size.z, "nodes"
    )
    if not success then
        return false, msg
    end

    local width, height = image_size_fn(size)
    return check_limit("isogen_max_pixels", DEFAULT_MAX_PIXELS, width * height, "pixels")
end
