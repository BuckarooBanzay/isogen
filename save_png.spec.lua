
mtt.register("save_png", function(callback)
    local calls = 0
    local function create_png()
        calls = calls + 1
        return "dummy"
    end

    -- invalid filenames, nothing should be rendered
    assert(not isogen.save_png(nil, create_png))
    assert(not isogen.save_png("", create_png))
    assert(not isogen.save_png("../test", create_png))
    assert(not isogen.save_png("some/dir", create_png))
    assert(not isogen.save_png("some\\dir", create_png))
    assert(calls == 0)

    -- valid filename
    assert(isogen.save_png("test_save-1.0", create_png))
    assert(calls == 1)
    local f = assert(io.open(minetest.get_worldpath() .. "/test_save-1.0.png", "rb"))
    assert(f:read("*all") == "dummy")
    f:close()

    -- failed write: the target path is a directory
    assert(minetest.mkdir(minetest.get_worldpath() .. "/test_save_dir.png"))
    local success = isogen.save_png("test_save_dir", create_png)
    assert(success == false)

    callback()
end)
