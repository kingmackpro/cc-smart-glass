# CC Smart Glass HUD

A simple Advanced Peripherals Smart Glasses HUD for CC:Tweaked.

## Requirements

- CC:Tweaked and Advanced Peripherals 0.8.x
- Smart Glasses equipped in the head slot (or Curios head slot)
- Smart Glasses Interface opened
- Overlay module installed: `advancedperipherals:overlay`

## Install

Copy `startup.lua` to the Smart Glasses computer. It will launch automatically when that computer starts.

## Display

- Health and maximum health
- Player coordinates
- Current dimension
- Yaw and pitch

The HUD uses fixed GUI coordinates instead of depending on `getGuiSize()`, because earlier diagnostics returned 0x0. Runtime errors are appended to `mack_hud.log`.

The script deliberately does not call `overlay.clear()`, so it will not delete overlays created by other programs.

## Troubleshooting

Confirm that the glasses are equipped, the interface is open, and the Overlay module is installed. Run the script on the glasses computer.

API documentation: https://docs.advanced-peripherals.de/0.8/items/smart_glasses/
