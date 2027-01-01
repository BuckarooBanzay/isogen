
mtt.register("get_color", function(callback)
    local c = isogen.get_color({ name = "default:stone" })
    assert(c.r == 91)
    assert(c.g == 88)
    assert(c.b == 87)

    c = isogen.get_color({ name="unifiedbricks:brickblock", param2=1 })
    assert(c.r == 255)
    assert(c.g == 207)
    assert(c.b == 191)

    c = isogen.get_color({ name="homedecor:piano" })
    assert(c.r == 61)
    assert(c.g == 61)
    assert(c.b == 61)

    c = isogen.get_color("stuff")
    assert(not c)

    assert(isogen.get_color("scifi_nodes:rock"))
    assert(isogen.get_color("pick_and_place:handle"))
    assert(isogen.get_color("super_sam:stone"))
    assert(isogen.get_color("super_sam:slab_clay_red"))
    assert(isogen.get_color("super_sam:water_source").a == 128)

    callback();
end)

minetest.register_node("isogen:test_mapcolor_string", { mapcolor = "#ff8000" })
minetest.register_node("isogen:test_mapcolor_table", { mapcolor = { r=1, g=2, b=3 } })
minetest.register_node("isogen:test_mapcolor_invalid", { mapcolor = "not-a-color" })

mtt.register("get_color palette with param2=0", function(callback)
    -- no simple color: first palette entry
    for _, node in ipairs({
        { name="unifiedbricks:brickblock", param2=0 },
        { name="unifiedbricks:brickblock" }
    }) do
        local c = isogen.get_color(node)
        assert(c.r == 255)
        assert(c.g == 191)
        assert(c.b == 191)
    end

    callback()
end)

mtt.register("get_color mapcolor", function(callback)
    local c = isogen.get_color("isogen:test_mapcolor_string")
    assert(c.r == 255)
    assert(c.g == 128)
    assert(c.b == 0)

    c = isogen.get_color("isogen:test_mapcolor_table")
    assert(c.r == 1)
    assert(c.g == 2)
    assert(c.b == 3)

    assert(not isogen.get_color("isogen:test_mapcolor_invalid"))

    callback()
end)
