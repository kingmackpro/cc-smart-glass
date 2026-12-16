-- MACK Smart Glasses HUD
-- Advanced Peripherals 0.8.x / CC:Tweaked
--
-- Install as startup.lua on the Smart Glasses computer.
-- Requires Smart Glasses to be equipped and the Overlay module installed.
--
-- This script intentionally does NOT call overlay.clear(), because that would
-- erase overlays belonging to other programs.

local function safeCall(fn, ...)
    if type(fn) ~= "function" then
        return false, "API function unavailable"
    end
    return pcall(fn, ...)
end

local function log(message)
    local file = fs.open("mack_hud.log", "a")
    if file then
        file.writeLine(os.date("%H:%M:%S") .. " " .. tostring(message))
        file.close()
    end
end

local function requireGlasses()
    if not smartglasses then
        error("smartglasses API unavailable. Open the glasses interface and run this on the glasses computer.")
    end

    local ok, equipped = safeCall(smartglasses.isEquipped)
    if not ok or not equipped then
        error("Smart Glasses are not equipped.")
    end

    local modules = smartglasses.modules
    local overlay = modules and modules["advancedperipherals:overlay"]
    if not overlay then
        error("Overlay module missing. Install advancedperipherals:overlay in the glasses.")
    end

    return overlay
end

local overlay = requireGlasses()
log("Starting HUD")

local function makeText(x, y, text, color, size)
    return overlay.createText({
        gui = true,
        x = x,
        y = y,
        content = text,
        color = color,
        fontSize = size or 1,
        shadow = true
    })
end

-- Fixed GUI pixel coordinates: getGuiSize() returned 0x0 in earlier tests.
local panel = overlay.createRectangle({
    gui = true,
    x = 8,
    y = 8,
    sizeX = 158,
    sizeY = 82,
    color = 0x101820,
    opacity = 0.78
})

local accent = overlay.createRectangle({
    gui = true,
    x = 8,
    y = 8,
    sizeX = 2,
    sizeY = 82,
    color = 0x20D9E8,
    opacity = 1
})

local title = makeText(16, 13, "MACK // SMART HUD", 0x20D9E8, 1.1)
local status = makeText(16, 27, "SYSTEM  ONLINE", 0x80FFB0)
local health = makeText(16, 41, "HP   -- / --", 0xFF7777)
local coords = makeText(16, 54, "XYZ  --, --, --", 0xFFFFFF)
local dimension = makeText(16, 67, "DIM  loading...", 0xB6C8D8)
local facing = makeText(16, 80, "ROT  -- / --", 0xB6C8D8)

local function number(value, decimals)
    if type(value) ~= "number" then
        return "--"
    end
    return string.format("%." .. (decimals or 1) .. "f", value)
end

local function update()
    local ok, owner = safeCall(smartglasses.getOwner)
    if not ok or type(owner) ~= "table" then
        status.setContent("SYSTEM  NO PLAYER DATA")
        return
    end

    health.setContent("HP   " ..
        number(owner.health, 1) .. " / " ..
        number(owner.maxHealth, 1))

    -- Confirmed by the user's owner_dump.txt diagnostic:
    -- position = x/y/z, rotation = yaw/pitch.
    coords.setContent("XYZ  " ..
        number(owner.x, 1) .. ", " ..
        number(owner.y, 1) .. ", " ..
        number(owner.z, 1))

    dimension.setContent("DIM  " .. tostring(owner.dimension or "unknown"))

    facing.setContent("ROT  " ..
        number(owner.yaw, 1) .. " / " ..
        number(owner.pitch, 1))

    status.setContent("SYSTEM  ONLINE")
end

local ok, err = pcall(function()
    update()
    while smartglasses.isEquipped() do
        sleep(0.5)
        update()
    end
end)

if not ok then
    log("Runtime error: " .. tostring(err))
    error(err)
end

status.setContent("SYSTEM  GLASSES OFF")
log("HUD stopped: glasses unequipped")
