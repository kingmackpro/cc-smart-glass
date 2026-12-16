local output = {}
local seen = {}
local maxDepth = 5
local maxEntries = 200

local function add(line)
    output[#output + 1] = line
end

local function dump(value, path, depth)
    local kind = type(value)

    if kind ~= "table" then
        add(path .. " = " .. tostring(value) .. " [" .. kind .. "]")
        return
    end

    if seen[value] then
        add(path .. " = <already shown at " .. seen[value] .. ">")
        return
    end

    seen[value] = path
    add(path .. " = {")
    
    if depth >= maxDepth then
        add("  <maximum depth reached>")
        add("}")
        return
    end

    local count = 0
    for key, child in pairs(value) do
        count = count + 1
        if count > maxEntries then
            add("  <entry limit reached>")
            break
        end

        local keyText = tostring(key)
        local childPath = path .. "." .. keyText
        if type(child) == "table" then
            dump(child, childPath, depth + 1)
        else
            add("  " .. childPath .. " = " .. tostring(child) .. " [" .. type(child) .. "]")
        end
    end

    add("}")
end

add("MACK SMART GLASSES DIAGNOSTIC")
add("Time: " .. os.date("%Y-%m-%d %H:%M:%S"))
add("")

if not smartglasses then
    add("ERROR: smartglasses API is unavailable")
else
    local ok, owner = pcall(smartglasses.getOwner)

    if not ok then
        add("getOwner ERROR: " .. tostring(owner))
    elseif type(owner) ~= "table" then
        add("Owner type: " .. type(owner))
        add("Owner value: " .. tostring(owner))
    else
        dump(owner, "owner", 0)
    end
end

local file = fs.open("owner_dump.txt", "w")
if not file then
    print("ERROR: Could not create owner_dump.txt")
else
    file.write(table.concat(output, "\n"))
    file.close()
    print("Saved diagnostic to owner_dump.txt")
    print("Lines: " .. #output)
    print("Run: edit owner_dump.txt")
end
