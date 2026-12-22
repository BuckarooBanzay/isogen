
-- faces, same order as the "draw_cube" colors
local LEFT, RIGHT, TOP = 1, 2, 3

-- casts a ray through the boxes for every pixel of the cube
-- returns a list of visible pixels: { x, y, face }
function isogen.create_sprite(boxes, cube_len)
    local half_len = cube_len / 2
    local quarter_len = cube_len / 4
    local sprite = {}

    for py=0,cube_len-1 do
        for px=0,cube_len-1 do
            -- a point on the ray, relative to the front/bottom corner of the node
            -- the ray direction is (1, -1, 1)
            local ox = (px + 0.5 - half_len) / half_len / 2
            local oy = (cube_len - py - 0.5) / quarter_len / 2
            local oz = -ox

            local nearest, face
            for _, box in ipairs(boxes) do
                local tx = box[1] + 0.5 - ox
                local ty = oy - box[5] - 0.5
                local tz = box[3] + 0.5 - oz
                local t_enter = math.max(tx, ty, tz)
                local t_exit = math.min(box[4] + 0.5 - ox, oy - box[2] - 0.5, box[6] + 0.5 - oz)

                if t_enter < t_exit and (not nearest or t_enter < nearest) then
                    nearest = t_enter
                    face = (t_enter == ty and TOP) or (t_enter == tx and LEFT) or RIGHT
                end
            end

            if face then
                table.insert(sprite, { px, py, face })
            end
        end
    end

    return sprite
end

-- creates a function that returns the (cached) sprite for a shape and param2 value
function isogen.create_sprite_cache(cube_len, view_rotation)
    local cache = {}
    return function(shape, param2)
        local facedir = isogen.get_facedir(shape.paramtype2, param2)
        local key = facedir .. "/" .. shape.key
        local sprite = cache[key]
        if not sprite then
            local boxes = isogen.rotate_boxes(shape.boxes, facedir, view_rotation or 0)
            sprite = isogen.create_sprite(boxes, cube_len)
            cache[key] = sprite
        end
        return sprite
    end
end

function isogen.draw_sprite(canvas, sprite, x_offset, y_offset, color1, color2, color3)
    local colors = { [LEFT]=color1, [RIGHT]=color2, [TOP]=color3 }
    for _, pixel in ipairs(sprite) do
        canvas:add_pixel(x_offset+pixel[1], y_offset+pixel[2], colors[pixel[3]])
    end
end
