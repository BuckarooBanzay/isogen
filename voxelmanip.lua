
local BLOCKSIZE = 16
local floor = math.floor

-- upper limit of cached mapblocks, bounds the memory usage on large regions
local MAX_CACHED_BLOCKS = 1024

-- content_id/param2 -> { name, param2 }, shared between all results
local nodes = {}

-- creates a read-only and faster variant of "minetest.get_node"
-- mapblocks are read lazily with a voxelmanip and cached: only use it for a single, synchronous operation
-- NOTE: the returned node-tables are shared and must not be modified
function isogen.create_cached_get_node()
    local cache = {}
    local cache_count = 0

    local function load_block(bx, by, bz, key)
        if cache_count >= MAX_CACHED_BLOCKS then
            cache = {}
            cache_count = 0
        end

        local min = vector.new(bx * BLOCKSIZE, by * BLOCKSIZE, bz * BLOCKSIZE)
        local manip = minetest.get_voxel_manip()
        -- mapblock-aligned: the emerged area is exactly one mapblock
        manip:read_from_map(min, vector.add(min, BLOCKSIZE - 1))
        local block = {
            data = manip:get_data(),
            param2 = manip:get_param2_data()
        }

        cache[key] = block
        cache_count = cache_count + 1
        return block
    end

    return function(pos)
        local x, y, z = pos.x, pos.y, pos.z
        local bx, by, bz = floor(x / BLOCKSIZE), floor(y / BLOCKSIZE), floor(z / BLOCKSIZE)

        -- mapblock coordinates are in the range of -2048 to 2047
        local key = ((bz + 2048) * 4096 + (by + 2048)) * 4096 + (bx + 2048)
        local block = cache[key] or load_block(bx, by, bz, key)

        local i = ((z - bz * BLOCKSIZE) * BLOCKSIZE + (y - by * BLOCKSIZE)) * BLOCKSIZE + (x - bx * BLOCKSIZE) + 1
        local content_id, param2 = block.data[i], block.param2[i]

        local node_key = content_id * 256 + param2
        local node = nodes[node_key]
        if not node then
            node = { name = minetest.get_name_from_content_id(content_id), param2 = param2 }
            nodes[node_key] = node
        end
        return node
    end
end
