Looper = dofile("./Looper.lua");

local LoopDialog = {
    title = nil,
    dialog = nil,
    bounds = nil,
    layers = {},
    layersToLoop = {},
    maxNumberOfFrames = 1024
}

function LoopDialog:GetAvailableLayers()
    local layers = {}

    for _, layer in ipairs(app.activeSprite.layers) do
        -- TODO: Handle background layersF
        if layer.isBackground then goto skip end

        table.insert(layers, layer.name)

        ::skip::
    end

    return layers
end

function LoopDialog:_LayerSelected(layer)
    for _, layerToLoop in ipairs(self.layersToLoop) do
        if layerToLoop == layer then return true end
    end

    return false
end

function LoopDialog:Create(title)
    self.title = title or self.title
    self.layersToLoop = {}
    self.layers = self:GetAvailableLayers()
end

function LoopDialog:Show()
    self.dialog = Dialog(self.title)

    self.dialog --
    :separator{text = "选择要循环的图层："} --

    -- Get all layers
    for _, layer in ipairs(self.layers) do
        local isSelected = self:_LayerSelected(layer)

        self.dialog:button{
            label = layer,
            text = isSelected and "-" or "+",
            onclick = function()
                if isSelected then
                    for i = 1, #self.layersToLoop do
                        if self.layersToLoop[i] == layer then
                            table.remove(self.layersToLoop, i)
                            break
                        end
                    end
                else
                    table.insert(self.layersToLoop, layer)
                end

                self:Refresh()
            end
        }
    end

    self.dialog:separator{
        text = "已选择 " .. tostring(#self.layersToLoop) .. " 个图层用于循环"
    }:number{
        id = "maxNumberOfFrames",
        label = "最大帧数",
        text = tostring(self.maxNumberOfFrames),
        decimals = 0,
        onchange = function()
            self.maxNumberOfFrames = self.dialog.data["maxNumberOfFrames"]
        end
    }:button{
        text = "循环动画",
        enabled = #self.layersToLoop > 1,
        onclick = function()
            app.transaction(function()
                Looper:Loop(app.activeSprite, self.layersToLoop,
                            self.maxNumberOfFrames)
            end)
            self.dialog:close()
        end
    } --
    :button{text = "取消"}

    -- Reset bounds
    if self.bounds ~= nil then
        local newBounds = self.dialog.bounds
        newBounds.x = self.bounds.x
        newBounds.y = self.bounds.y
        self.dialog.bounds = newBounds
    end

    self.dialog:show()
end

function LoopDialog:Refresh()
    self.bounds = self.dialog.bounds
    self.dialog:close()
    self:Show()
end

return LoopDialog
