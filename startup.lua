-- MACK Smart Glasses HUD
-- Advanced Peripherals 0.8.x / CC:Tweaked
-- Uses verified owner fields: x/y/z and yaw/pitch.

local function log(message)
    local file = fs.open("mack_hud.log", "a")
    if file then
        file.writeLine(os.date("%H:%M:%S") .. " " .. tostring(message))
        file.close()
    end
end

if not smartglasses then error("smartglasses API unavailable") end
if not smartglasses.isEquipped() then error("Smart Glasses are not equipped") end

local overlay = smartglasses.modules
    and smartglasses.modules["advancedperipherals:overlay"]
if not overlay then error("Overlay module missing") end

-- IMPORTANT: remove objects left behind by previous versions of this HUD.
-- This clears ALL objects in the Overlay module, not just this HUD.
overlay.clear()

local function rect(x, y, w, h, color, opacity)
    return overlay.createRectangle({
        gui = true, x = x, y = y,
        sizeX = w, sizeY = h,
        color = color, opacity = opacity
    })
end

local function txt(x, y, value, color, size)
    return overlay.createText({
        gui = true, x = x, y = y,
        content = value, color = color,
        fontSize = size or 1, shadow = true
    })
end

-- One clean panel; no separator rectangles (they were stretching across the view).
rect(8, 8, 210, 108, 0x07111D, 0.96)
rect(8, 8, 3, 108, 0x19DDF2, 1)

txt(18, 14, "MACK // SMART HUD", 0x35E6F2, 1.15)
local status = txt(18, 34, "ONLINE", 0x72F1A3, 1.05)
local health = txt(18, 53, "HEALTH  -- / --", 0xFF7777, 1.0)
local coords = txt(18, 69, "POS  --, --, --", 0xFFFFFF, 1.0)
local dimension = txt(18, 85, "WORLD  loading...", 0xC5D4E2, 1.0)
local facing = txt(18, 101, "LOOK  -- / --", 0xC5D4E2, 1.0)

local function fmt(value)
    if type(value) ~= "number" then return "--" end
    return string.format("%.1f", value)
end

local function update()
    local ok, owner = pcall(smartglasses.getOwner)
    if not ok or type(owner) ~= "table" then
        status.setContent("NO PLAYER DATA")
        status.setColor(0xFF7777)
        return
    end

    health.setContent("HEALTH  " .. fmt(owner.health) .. " / " .. fmt(owner.maxHealth))
    coords.setContent("POS  " .. fmt(owner.x) .. ", " .. fmt(owner.y) .. ", " .. fmt(owner.z))
    dimension.setContent("WORLD  " .. tostring(owner.dimension or "unknown"))
    facing.setContent("LOOK  " .. fmt(owner.yaw) .. " / " .. fmt(owner.pitch))
    status.setContent("ONLINE")
    status.setColor(0x72F1A3)
end

log("MACK HUD started")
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

log("MACK HUD stopped")
