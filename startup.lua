-- MACK Smart Glasses HUD
-- Advanced Peripherals 0.8.x / CC:Tweaked
-- High-contrast compact layout. Position and rotation fields verified
-- against the live getOwner() dump: x/y/z and yaw/pitch.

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
        error("smartglasses API unavailable.")
    end

    local ok, equipped = safeCall(smartglasses.isEquipped)
    if not ok or not equipped then
        error("Smart Glasses are not equipped.")
    end

    local overlay = smartglasses.modules
        and smartglasses.modules["advancedperipherals:overlay"]

    if not overlay then
        error("Overlay module missing from Smart Glasses.")
    end

    return overlay
end

local overlay = requireGlasses()
log("Starting MACK HUD")

local function rectangle(x, y, width, height, color, opacity)
    return overlay.createRectangle({
        gui = true,
        x = x,
        y = y,
        sizeX = width,
        sizeY = height,
        color = color,
        opacity = opacity
    })
end

local function text(x, y, value, color, size)
    return overlay.createText({
        gui = true,
        x = x,
        y = y,
        content = value,
        color = color,
        fontSize = size or 1,
        shadow = true
    })
end

-- Dark, nearly opaque panel for readability in daylight and at night.
rectangle(8, 8, 158, 88, 0x050A12, 0.98)
rectangle(8, 8, 2, 88, 0x18DDF2, 1)
rectangle(15, 25, 144, 1, 0x244052, 1)
rectangle(15, 43, 144, 1, 0x244052, 1)

text(16, 13, "MACK // SMART HUD", 0x42E8F5, 1.05)
local status = text(16, 30, "● ONLINE", 0x72F1A3)
local health = text(16, 49, "HEALTH  -- / --", 0xFF7777)
local coords = text(16, 62, "POS  --, --, --", 0xF2F6FA)
local dimension = text(16, 75, "WORLD  loading...", 0xB7C9D8)
local facing = text(16, 88, "LOOK  -- / --", 0xB7C9D8)

local function number(value, decimals)
    if type(value) ~= "number" then
        return "--"
    end
    return string.format("%." .. (decimals or 1) .. "f", value)
end

local function update()
    local ok, owner = safeCall(smartglasses.getOwner)
    if not ok or type(owner) ~= "table" then
        status.setContent("● NO PLAYER DATA")
        status.setColor(0xFF7777)
        return
    end

    health.setContent("HEALTH  " ..
        number(owner.health, 1) .. " / " ..
        number(owner.maxHealth, 1))

    coords.setContent("POS  " ..
        number(owner.x, 1) .. ", " ..
        number(owner.y, 1) .. ", " ..
        number(owner.z, 1))

    dimension.setContent("WORLD  " .. tostring(owner.dimension or "unknown"))

    facing.setContent("LOOK  " ..
        number(owner.yaw, 1) .. " / " ..
        number(owner.pitch, 1))

    status.setContent("● ONLINE")
    status.setColor(0x72F1A3)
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

status.setContent("● GLASSES OFF")
log("HUD stopped: glasses unequipped")
