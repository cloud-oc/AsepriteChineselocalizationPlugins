local Shader = {}
--Vector math related functions
dofile("./VectorMath.lua")

function Shader:showMain(pl)
  Shader.pref = pl.preferences;

  app.events:on('fgcolorchange',onColorChangeLightDir)

  Shader.fgColorStore = app.fgColor
  Shader.bgColorStore = app.bgColor

  Shader.dlg = Dialog{
    title="法线贴图渲染着色器 (Blinn-Phong Shader)",
    onclose=function()
      Shader:StorePreferences()
      app.events:off(onColorChangeLightDir)
      app.fgColor = Shader.fgColorStore
      app.bgColor = Shader.bgColorStore
    end
  }
  --Main Dialog

  Shader.dlg
    :separator {id="sep0", text="通用 (General)"} 
    :entry { id="diffuseLayer", label="漫反射图层 (Diffuse Layer)", text=Shader.pref.diffuseLayer or "Diffuse" }
    :entry { id="normalLayer", label="法线图层 (Normal Layer)", text=Shader.pref.normalLayer or "Normal"}
    :entry {id = "outputLayer", label = "输出图层 (Output Layer)", text = Shader.pref.outputLayer or "Output"}
    :separator { id="sep4", text="光照方向 (Light Direction)"}
    :check {id="colorWheelControl", label="色轮控制 (Color Wheel Controls)", selected=Shader.pref.colorWheelControl, onclick= function() ToggleColorWheelControls() end}
    :slider{id ="lX", label="X (左右)", min=-128, max=128, value=Shader.pref.lX or 0, onchange= function() Shader:SliderLighting() end}
    :slider{id ="lY", label="Y (下上)", min=-128, max=128, value=Shader.pref.lY or 0, onchange= function() Shader:SliderLighting() end}
    :slider{id ="lZ", label="Z (前后)", min=0, max=256, value=Shader.pref.lZ or 128, onchange= function() Shader:SliderLighting() end}
    :entry{ id="diffuseI", label="漫反射强度 (Diffuse Intensity)", text=Shader.pref.diffuseI or "1.0"}
    :separator {id="sep1", text="环境光 (Ambient Lighting)"}
    :check {id="checkAmbient", label="启用 (Is Active)", selected=Shader.pref.checkAmbient or false, onclick= function() Shader:AutoUpdate() end}
    :check {id="showAmbient", label="显示环境光设置", selected=Shader.pref.showAmbient or false , onclick= function() Shader:ToggleAmbient() end}
    :color { id="ambient", label="环境光颜色 (Ambient Color)", color=Color{red=Shader.pref.ambientR or 255, green=Shader.pref.ambientG or 255, blue=Shader.pref.ambientB or 255} , visible=Shader.pref.checkAmbient or false}
    :entry{ id="ambientI", label="环境光强度 (Intensity)", text=Shader.pref.ambientI or "0.1", visible=Shader.pref.checkAmbient or false}
    :separator { id="sep3", text="高光 (Specular Highlighting)"}
    :check {id="checkSpecular", label="启用 (Is Active)", selected=Shader.pref.checkSpecular or false, onclick= function() Shader:AutoUpdate() end}
    :check {id="showSpecular", label="显示高光设置", selected=Shader.pref.showSpecular or false, onclick= function() Shader:ToggleSpecular() end}
    :slider { id="specularI", label="光泽度 (Shininess)", min=0, max=255, value=Shader.pref.specularI or 255, visible=Shader.pref.checkSpecular or false, enabled = (not Shader.pref.useSpecularMap) or true, onchange= function() Shader:AutoUpdate() end}
    :check {id="useSpecularMap", label="使用高光贴图 (Use Specular Map)", selected=Shader.pref.useSpecularMap or false, visible=Shader.pref.checkSpecular or false, onclick= function() Shader:ToggleSpecularMap() end}
    :entry { id="specularLayer", label="高光图层 (Specular Map Layer)", text=Shader.pref.specularLayer or "Specular", visible=Shader.pref.checkSpecular or false, enabled = Shader.pref.useSpecularMap or false}
    :entry { id="specularH", label="高光硬度 (Specular Hardness)", text=Shader.pref.specularH or "20", visible=Shader.pref.checkSpecular or false}
  --  :entry { id="PPM", label="PPM", text="1", onchange = function() AutoUpdate() end}
    :slider{id ="cX", label="摄像机 X", min=-128, max=128, value=Shader.pref.cX or 0, onchange= function() Shader:SliderCamera() end, visible=Shader.pref.checkSpecular or false}
    :slider{id ="cY", label="摄像机 Y", min=-128, max=128, value=Shader.pref.cY or 0, onchange= function() Shader:SliderCamera() end, visible=Shader.pref.checkSpecular or false}
    :slider{id ="cZ", label="摄像机 Z", min=0, max=256, value=Shader.pref.cZ or 128, onchange= function() Shader:SliderCamera() end, visible=Shader.pref.checkSpecular or false}
    :separator{id="calc", label ="计算 (Calculation)"}
    :button{text="计算 (Calculate)", onclick=function() shaderRoutine = Shader:Shading() end}
    :check {id="autoCalc", label="自动计算 (Auto Calc)", text="(可能会卡顿!/may cause lag!)", selected=Shader.pref.autoCalc, onclick= function() Shader:AutoUpdate() end}

Shader.dlg:show{ wait=false, bounds=ColorShadingWindowBounds }
end

-- Called when the color Wheel is used
function ToggleColorWheelControls()
  if Shader.dlg.data.colorWheelControl then
    Shader.fgColorStore = app.fgColor
    Shader.bgColorStore = app.bgColor
  else
    app.fgColor = Shader.fgColorStore
    app.bgColor = Shader.bgColorStore
  end
end


-- Event attached to onColorChanged
function onColorChangeLightDir() 
  if Shader.dlg.data.colorWheelControl then
    Shader:AutoUpdate()
  end
end

function Shader:SliderLighting()
  if Shader.dlg.data.colorWheelControl == false then
    Shader:AutoUpdate()
  end
end

function Shader:SliderCamera()
  if Shader.dlg.data.checkSpecular then
    Shader:AutoUpdate()
  end
end

-- Auto Update Lighting if AutoCalc is enabled
function Shader:AutoUpdate()
  if Shader.dlg.data.autoCalc then
    Shader:Shading()
    -- TODO: https://stackoverflow.com/questions/44525457/how-can-i-stop-a-lua-coroutine-from-outside-the-function
  end
end

-- Shading
function Shader:Shading()
  -- Assign variables & layers
  Shader.sprite = app.activeSprite
  local lightDirection 
  if Shader.dlg.data.colorWheelControl then
    Shader.light = Vec3:new(app.fgColor.red, app.fgColor.green, app.fgColor.blue - 128)
    lightDirection = Normalize(Shader.light)
    lightDirection = Vec3:new(lightDirection.x *2 -1, lightDirection.y *2 -1, lightDirection.z*2)

  else
    Shader.light = Vec3:new(Shader.dlg.data.lX, Shader.dlg.data.lY, Shader.dlg.data.lZ)
    lightDirection = Normalize(Shader.light)
  end
  --camera = Vec3:new(dlg.data.cX, dlg.data.cY, dlg.data.cZ)

  local normalLayer = Shader:FindLayer(Shader.dlg.data.normalLayer)
  if normalLayer == nil then
    app.alert("未找到法线图层 (Normal Layer not found)")
  return
  end
  local diffuseLayer = Shader:FindLayer(Shader.dlg.data.diffuseLayer)
  if diffuseLayer == nil then
    app.alert("未找到漫反射图层 (Diffuse Layer not found)")
  return
  end

  local specularLayer = Shader:FindLayer(Shader.dlg.data.specularLayer)
  if specularLayer == nil and Shader.dlg.data.useSpecularMap then
    app.alert("未找到高光图层 (Specular Layer not found)")
  return
  end

  local outLayer = Shader:FindLayer(Shader.dlg.data.outputLayer)
  if outLayer == nil then
    --app.alert("Output Layer not found")
    --return
    outLayer = app.activeSprite:newLayer()
    outLayer.name = Shader.dlg.data.outputLayer
  end  

  local ambient = Vec3:new(Shader.dlg.data.ambient.red, Shader.dlg.data.ambient.green, Shader.dlg.data.ambient.blue)
  local specularPixel = Color(Shader.dlg.data.specularI, Shader.dlg.data.specularI, Shader.dlg.data.specularI)

 

  Shader.camera = Vec3:new(Shader.sprite.width / 2 + Shader.dlg.data.cX, Shader.sprite.height / 2+ Shader.dlg.data.cY, Shader.dlg.data.cZ)
  
  for i = 1, #Shader.sprite.frames do
    local success0, diffuseImage = pcall(function() return diffuseLayer:cel(i).image end)
    local success1, normalImage = pcall(function() return normalLayer:cel(i).image end)
    local success2 = true

    Shader.diffuseMap = diffuseImage
    Shader.normalMap = normalImage
    if Shader.dlg.data.useSpecularMap then
      local specularImage
      success2, specularImage = pcall(function() return specularLayer:cel(i).image end)
      Shader.specularMap = specularImage
    end

    if not success0 or not success1 or not success2 then
      -- Skip this iteration if there is an error or if the image is nil
      goto continue
    end

    local outputImg = Shader.diffuseMap:clone()

    -- Per Pixel Shading Loop
    for it in Shader.diffuseMap:pixels() do
      local pixel = Color(it())
      local globalPixelPos = Vec3:new(it.x + diffuseLayer:cel(i).position.x, it.y + diffuseLayer:cel(i).position.y, 0)

      local normalPixel = Color(Shader.normalMap:getPixel(globalPixelPos.x -normalLayer:cel(i).position.x, globalPixelPos.y -normalLayer:cel(i).position.y))

      -- essentially the reflectiveness value at the pixel
      if Shader.dlg.data.useSpecularMap then
        specularPixel = Color(Shader.specularMap:getPixel(globalPixelPos.x -specularLayer:cel(i).position.x, globalPixelPos.y -specularLayer:cel(i).position.y))
      end


      local viewDir = Normalize(Vec3:new(Shader.camera.x - globalPixelPos.x, Shader.camera.y - globalPixelPos.y  ,Shader.camera.z - 0))
      local outColor = Shader:BlinnPhong(pixel, normalPixel, ambient, viewDir, lightDirection, specularPixel)
      outputImg:drawPixel(it.x, it.y, outColor)
    end

    local celPos = diffuseLayer:cel(i).position --the cel doesn't need to be the same size as the image
    Shader.sprite:newCel(outLayer, i, outputImg, celPos)  
    ::continue::
  end
  app.refresh()
end

-- Find a layer based on name
function Shader:FindLayer(layerName)
  for i = 1,#Shader.sprite.layers do    
    if Shader.sprite.layers[i].name == layerName then
      return Shader.sprite.layers[i]
    end
  end
  return nil
end

-- Per Pixel Blinn Phong equation
function Shader:BlinnPhong(colorDiffuse, colorNormal, ambient, viewDirection, lightDirection, pixelShininess)
  -- Normal
  local normal = Vec3:new(colorNormal.red, colorNormal.green, colorNormal.blue)
  normal = Normalize(normal);
  normal = Vec3:new(normal.x * 2 -1, normal.y * 2 -1, normal.z*2 -1)
  normal = Normalize(normal)

  -- Diffuse Lighting
  local diffuse = Vec3:new(colorDiffuse.red, colorDiffuse.green, colorDiffuse.blue);  
  local angle = Dot(lightDirection, normal)
  local angle = math.max(angle,0)  
  diffuse = Vec3:new(diffuse.x * angle, diffuse.y * angle, diffuse.z * angle)
  diffuse = diffuse:Mul(tonumber(Shader.dlg.data.diffuseI))
  
  local outVec = diffuse

  -- Ambient Lighting
  if(Shader.dlg.data.checkAmbient) then
    local ambientWithI = ambient:Mul(tonumber(Shader.dlg.data.ambientI))
    outVec = outVec:Add(ambientWithI)
  end

  -- Specular Lighting
  if(Shader.dlg.data.checkSpecular) then
    local hVec = Normalize(viewDirection:Add(lightDirection))
    --local specular = Vec3:new(255,255,255);
    
    local specular = Vec3:new(pixelShininess.red,pixelShininess.red,pixelShininess.red); -- can come from a specular map, is 255 by default
    if(Shader.dlg.data.checkAmbient) then
     specular = ambient:Mul(pixelShininess.red/255)
    end
    --specMapFactor = Normalize(specMapFactor)
    specular = specular:Mul(math.max(0,(Dot(normal, hVec) ^tonumber(Shader.dlg.data.specularH))))
    --specular = specular:Mul(tonumber(Shader.dlg.data.specularI))
    --specular = specular:Mul(specMapFactor.x)
    outVec = outVec:Add(specular)
  end

  outVec = outVec:Clamp(0,255) --anything higher than 255 will otherwise start at 0 again -> wrong color
  return Color{red=outVec.x, green=outVec.y, blue=outVec.z, alpha=colorDiffuse.alpha}
end


-- Store the current settings in the preferences
function Shader:StorePreferences()
  Shader.pref.normalLayer = Shader.dlg.data.normalLayer
  Shader.pref.diffuseLayer = Shader.dlg.data.diffuseLayer
  Shader.pref.outputLayer = Shader.dlg.data.outputLayer
  Shader.pref.colorWheelControl = Shader.dlg.data.colorWheelControl
  Shader.pref.lX = Shader.dlg.data.lX
  Shader.pref.lY = Shader.dlg.data.lY
  Shader.pref.lZ = Shader.dlg.data.lZ
  Shader.pref.diffuseI = Shader.dlg.data.diffuseI
  Shader.pref.checkAmbient = Shader.dlg.data.checkAmbient
  Shader.pref.showAmbient = Shader.dlg.data.showAmbient
  Shader.pref.ambientR = Shader.dlg.data.ambient.red
  Shader.pref.ambientG = Shader.dlg.data.ambient.green
  Shader.pref.ambientB = Shader.dlg.data.ambient.blue
  Shader.pref.ambientI = Shader.dlg.data.ambientI
  Shader.pref.checkSpecular = Shader.dlg.data.checkSpecular
  Shader.pref.showSpecular = Shader.dlg.data.showSpecular
  Shader.pref.useSpecularMap = Shader.dlg.data.useSpecularMap
  Shader.pref.specularLayer = Shader.dlg.data.specularLayer
  Shader.pref.specularI = Shader.dlg.data.specularI
  Shader.pref.specularH = Shader.dlg.data.specularH
  Shader.pref.cX = Shader.dlg.data.cX
  Shader.pref.cY = Shader.dlg.data.cY
  Shader.pref.cZ = Shader.dlg.data.cZ
  Shader.pref.autoCalc = Shader.dlg.data.autoCalc
end


function Shader:ToggleAmbient()
  Shader.dlg:modify {
    id="ambient",
    visible=Shader.dlg.data.showAmbient
  }
  Shader.dlg:modify {
    id="ambientI",
    visible=Shader.dlg.data.showAmbient
  }

  Shader.dlg:repaint()
end

function Shader:ToggleSpecular()
  Shader.dlg:modify {
    id="specularLayer",
    visible=Shader.dlg.data.showSpecular
  }
  Shader.dlg:modify {
    id="specularI",
    visible=Shader.dlg.data.showSpecular
  }
  Shader.dlg:modify {
    id="specularH",
    visible=Shader.dlg.data.showSpecular
  }
  Shader.dlg:modify {
    id="useSpecularMap",
    visible=Shader.dlg.data.showSpecular
  }
  Shader.dlg:modify {
    id="cX",
    visible=Shader.dlg.data.showSpecular
  }
  Shader.dlg:modify {
    id="cY",
    visible=Shader.dlg.data.showSpecular
  }
  Shader.dlg:modify {
    id="cZ",
    visible=Shader.dlg.data.showSpecular
  }

  Shader.dlg:repaint()
end

function Shader:ToggleSpecularMap()
  Shader.dlg:modify {
    id="specularLayer",
    enabled=Shader.dlg.data.useSpecularMap
  }
  Shader.dlg:modify {
    id="specularI",
    enabled=not Shader.dlg.data.useSpecularMap
  }
  Shader.dlg:repaint()
  Shader:AutoUpdate()
end

return Shader
--do
--  showMain()
--end
