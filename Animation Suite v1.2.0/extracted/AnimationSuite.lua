ActiveElementsCache = dofile("./shared/ActiveElementsCache.lua")
ImportAnimationDialog = dofile("./import-animation/ImportAnimationDialog.lua")
LoopDialog = dofile("./loop/LoopDialog.lua")

function init(plugin)
    plugin:newCommand{
        id = "import-animation",
        title = "导入动画",
        group = "edit_insert",
        onenabled = function()
            return app.activeSprite ~= nil and #app.sprites > 1
        end,
        onclick = function()
            -- Check is UI available
            if not app.isUIAvailable then return end

            ActiveElementsCache:Clear()

            ImportAnimationDialog:Create{
                title = "导入动画",
                targetSprite = app.activeSprite,
                targetLayer = app.activeLayer,
                targetFrameNumber = app.activeFrame.frameNumber,
                bounds = plugin.preferences.bounds and
                    {
                        x = plugin.preferences.bounds.x,
                        y = plugin.preferences.bounds.y
                    } or nil,
                onclose = function(bounds)
                    plugin.preferences.bounds = bounds or
                                                    plugin.preferences.bounds
                end
            }
            ImportAnimationDialog:Show()
        end
    }

    plugin:newCommand{
        id = "loop-animation",
        title = "循环动画",
        group = "edit_insert",
        onenabled = function() return app.activeSprite ~= nil end,
        onclick = function()
            -- Check is UI available
            if not app.isUIAvailable then return end

            LoopDialog:Create("循环动画")
            LoopDialog:Show()
        end
    }
end

function exit(plugin) end
