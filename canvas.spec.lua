
local function check(c, r, g, b, a)
    assert(c.r == r and c.g == g and c.b == b and c.a == a, dump(c))
end

mtt.register("canvas transparency", function(callback)
    local canvas = isogen.create_canvas(4, 4)

    -- on empty background: color is unchanged
    canvas:add_pixel(0, 0, { r=200, g=100, b=50, a=128 })
    check(canvas:get_pixel(0, 0), 200, 100, 50, 128)

    -- fully transparent: no change
    canvas:add_pixel(0, 0, { r=10, g=10, b=10, a=0 })
    check(canvas:get_pixel(0, 0), 200, 100, 50, 128)
    canvas:add_pixel(1, 0, { r=10, g=10, b=10, a=0 })
    check(canvas:get_pixel(1, 0), 0, 0, 0, 0)

    -- on solid background
    canvas:set_pixel(2, 0, { r=0, g=0, b=255 })
    canvas:add_pixel(2, 0, { r=255, g=0, b=0, a=51 })
    check(canvas:get_pixel(2, 0), 51, 0, 204, 255)

    callback()
end)

mtt.register("canvas bounds", function(callback)
    local canvas = isogen.create_canvas(4, 4)
    local red = { r=255, g=0, b=0 }
    local transparent_red = { r=255, g=0, b=0, a=128 }

    for _, pos in ipairs({{4,0}, {-1,1}, {0,4}, {0,-1}}) do
        canvas:set_pixel(pos[1], pos[2], red)
        canvas:add_pixel(pos[1], pos[2], transparent_red)
        assert(not canvas:get_pixel(pos[1], pos[2]))
    end

    -- nothing drawn or appended
    assert(#canvas.png_data == 16)
    for i=1,16 do
        assert(canvas.png_data[i].a == 0)
    end

    callback()
end)
