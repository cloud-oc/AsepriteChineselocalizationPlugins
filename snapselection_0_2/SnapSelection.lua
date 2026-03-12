--------------------------------------------------------------------------------
-- SnapSelection 0.2 by kidmarsc.at // from kidmarscat.itch.io                --
--------------------------------------------------------------------------------

local function show_error()
  return app.alert("错误：没有可供脚本对齐的选区 (Error: No selection available).")
end

local sprite = app.sprite

if not sprite then return show_error() end

local grid, selection = sprite.gridBounds, sprite.selection

if selection.isEmpty then return show_error() end

local sel_x, sel_y = selection.origin.x, selection.origin.y
local sel_w, sel_h = selection.bounds.width, selection.bounds.height
local sel_r, sel_b = sel_x + sel_w, sel_y + sel_h
local grid_w, grid_h = grid.width, grid.height

local newsel_x, newsel_y = (sel_x//grid_w) * grid_w, (sel_y // grid_h) * grid_h

local newsel_w = ( math.ceil(sel_r / grid_w) * grid_w ) - newsel_x
local newsel_h = ( math.ceil(sel_b / grid_h) * grid_h ) - newsel_y

local newsel = Rectangle(newsel_x,newsel_y,newsel_w,newsel_h)
selection:select(newsel)