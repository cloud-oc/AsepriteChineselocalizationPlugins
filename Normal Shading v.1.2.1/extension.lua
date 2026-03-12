local Shader = dofile("./Shading.lua")

function init(plugin)
    plugin:newCommand{
        id = "BlinnPhongFX",
        title = "法线贴图着色 (Normal Mapping)",
        group = "edit_fx",
        --onenabled = function()
        --    return app.activeSprite ~= nil and #app.range.cels > 0
        --end,
        onclick = function()        
            Shader:showMain(plugin)          
        end
    }
end