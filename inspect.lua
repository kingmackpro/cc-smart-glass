print("Checking Smart Glasses owner data...")

local ok, owner = pcall(smartglasses.getOwner)

if not ok then
    print("ERROR: " .. tostring(owner))
elseif type(owner) ~= "table" then
    print("Owner type: " .. type(owner))
    print(tostring(owner))
else
    for key, value in pairs(owner) do
        local kind = type(value)

        if kind == "table" then
            print(tostring(key) .. " = [table]")
        elseif kind == "function" then
            print(tostring(key) .. " = [function]")
        else
            print(tostring(key) .. " = " .. tostring(value))
        end
    end
end
