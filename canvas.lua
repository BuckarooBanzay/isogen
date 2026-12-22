local transparent = { a=0, r=0, g=0, b=0 }

local Canvas = {}
local Canvas_mt = { __index = Canvas }

-- x and y is 0-based, returns nil if out of bounds
function Canvas:get_index(x, y)
    if x < 0 or y < 0 or x >= self.width or y >= self.height then
        return
    end
    return (self.width * y) + x + 1
end

local function round(v)
    return math.floor(v + 0.5)
end

-- add pixel with transparency ("over" compositing, non-premultiplied alpha)
function Canvas:add_pixel(x, y, fg)
    if not fg.a or fg.a == 255 then
        -- solid color, no transparency
        return self:set_pixel(x, y, fg)
    end

    local i = self:get_index(x, y)
    if not i or fg.a == 0 then
        -- out of bounds or nothing to draw
        return
    end

    local bg = self.png_data[i]
    local fg_a = fg.a / 255
    -- remaining background contribution
    local bg_a = (bg.a or 255) / 255 * (1 - fg_a)
    local a = fg_a + bg_a

    self.png_data[i] = {
        r = round(((fg.r * fg_a) + (bg.r * bg_a)) / a),
        g = round(((fg.g * fg_a) + (bg.g * bg_a)) / a),
        b = round(((fg.b * fg_a) + (bg.b * bg_a)) / a),
        a = round(a * 255)
    }
end

-- set a pixel
function Canvas:set_pixel(x, y, colorspec)
    local i = self:get_index(x, y)
    if i then
        self.png_data[i] = colorspec
    end
end

function Canvas:get_pixel(x, y)
    local i = self:get_index(x, y)
    return i and self.png_data[i]
end

function Canvas:png()
    return minetest.encode_png(self.width, self.height, self.png_data)
end

function isogen.create_canvas(width, height)
    local png_data = {}
    for i=1,width*height do
        png_data[i] = transparent
    end

    local self = {
        png_data = png_data,
        width = width,
        height = height
	}
	return setmetatable(self, Canvas_mt)
end