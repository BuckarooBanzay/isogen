
-- saves a png in the world-directory
-- "create_png" is only called if the filename is valid
-- returns: success, message
function isogen.save_png(filename, create_png)
    if not filename or filename == "" then
        return false, "please specify a filename"
    end
    if not filename:match("^[%w_%-%.]+$") then
        return false, "invalid filename, allowed characters: a-z, A-Z, 0-9, '_', '-' and '.'"
    end

    local png = create_png()
    local path = minetest.get_worldpath() .. "/" .. filename .. ".png"
    if not minetest.safe_file_write(path, png) then
        return false, "could not write to '" .. path .. "'"
    end

    return true, "png saved: " .. #png .. " bytes"
end
