
-- node shapes from the node definitions, nodes without a shape are drawn as a full cube

-- rotates a point around the center of the node, same semantics as the engine functions
local sin = { [0]=0, [90]=1, [180]=0, [270]=-1 }
local cos = { [0]=1, [90]=0, [180]=-1, [270]=0 }

local function rotate(p, axis1, axis2, degrees)
    local s, c = sin[degrees % 360], cos[degrees % 360]
    p[axis1], p[axis2] = p[axis1] * c - p[axis2] * s, p[axis1] * s + p[axis2] * c
end

-- axis direction (facedir / 4) -> tilt, followed by "facedir % 4" turns around the tilted axis
local axis_rotations = {
    [0] = { turn = {"x", "z", -90} }, -- y+
    [1] = { tilt = {"y", "z", 90}, turn = {"x", "y", 90} }, -- z+
    [2] = { tilt = {"y", "z", -90}, turn = {"x", "y", -90} }, -- z-
    [3] = { tilt = {"x", "y", -90}, turn = {"y", "z", 90} }, -- x+
    [4] = { tilt = {"x", "y", 90}, turn = {"y", "z", -90} }, -- x-
    [5] = { tilt = {"x", "y", 180}, turn = {"x", "z", 90} } -- y-
}

local function rotate_point(p, facedir, view_rotation)
    local r = axis_rotations[math.floor(facedir / 4)]
    if r.tilt then
        rotate(p, r.tilt[1], r.tilt[2], r.tilt[3])
    end
    rotate(p, r.turn[1], r.turn[2], r.turn[3] * (facedir % 4))
    -- same direction as "isogen.rotate_view"
    rotate(p, "x", "z", view_rotation)
end

-- rotates a list of boxes by the facedir (0-23) and the view rotation (0, 90, 180, 270)
function isogen.rotate_boxes(boxes, facedir, view_rotation)
    local result = {}
    for i, box in ipairs(boxes) do
        local p1 = { x=box[1], y=box[2], z=box[3] }
        local p2 = { x=box[4], y=box[5], z=box[6] }
        rotate_point(p1, facedir, view_rotation)
        rotate_point(p2, facedir, view_rotation)
        result[i] = {
            math.min(p1.x, p2.x), math.min(p1.y, p2.y), math.min(p1.z, p2.z),
            math.max(p1.x, p2.x), math.max(p1.y, p2.y), math.max(p1.z, p2.z)
        }
    end
    return result
end

local function clamp(v)
    return math.max(-0.5, math.min(0.5, v))
end

-- returns the boxes of a node definition, limited to the size of a node
-- returns nil if the node should be drawn as a full cube
function isogen.get_boxes(def)
    local box_def
    if def.drawtype == "nodebox" then
        box_def = def.node_box
    elseif def.drawtype == "mesh" and type(def.mesh) == "string" and def.mesh:find("^moreblocks_slope") then
        -- the collision box is a stepped version of the slope
        box_def = def.collision_box
    end

    if type(box_def) ~= "table" or box_def.type ~= "fixed" or type(box_def.fixed) ~= "table" then
        return
    end
    if def.paramtype2 == "wallmounted" or def.paramtype2 == "colorwallmounted" then
        -- not supported
        return
    end

    local fixed = box_def.fixed
    if type(fixed[1]) == "number" then
        -- single box
        fixed = { fixed }
    end

    local boxes = {}
    for _, box in ipairs(fixed) do
        local b = {}
        for i=1,3 do
            b[i] = clamp(math.min(box[i], box[i+3]))
            b[i+3] = clamp(math.max(box[i], box[i+3]))
        end

        if b[1] < b[4] and b[2] < b[5] and b[3] < b[6] then
            if b[4] - b[1] == 1 and b[5] - b[2] == 1 and b[6] - b[3] == 1 then
                -- full cube
                return
            end
            table.insert(boxes, b)
        end
    end

    if #boxes > 0 then
        return boxes
    end
end

-- returns the facedir (0-23) for the param2 value
function isogen.get_facedir(paramtype2, param2)
    param2 = param2 or 0
    if paramtype2 == "facedir" or paramtype2 == "colorfacedir" then
        return param2 % 32 % 24
    elseif paramtype2 == "4dir" or paramtype2 == "color4dir" then
        return param2 % 4
    end
    return 0
end

-- nodename -> { boxes, paramtype2, key } or false
local shapes = {}

-- returns the shape of the node or nil if it is a full cube
-- the "key" field is the same for all nodes with identical boxes
function isogen.get_shape(node)
    local shape = shapes[node.name]
    if shape == nil then
        shape = false
        local def = minetest.registered_nodes[node.name]
        local boxes = def and isogen.get_boxes(def)
        if boxes then
            local parts = {}
            for i, box in ipairs(boxes) do
                parts[i] = table.concat(box, ",")
            end
            shape = {
                boxes = boxes,
                paramtype2 = def.paramtype2,
                key = table.concat(parts, ";")
            }
        end
        shapes[node.name] = shape
    end
    return shape or nil
end
