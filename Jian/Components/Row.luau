-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local ListLayout = require(script.Parent.ListLayout)

AssertStructure(Plugin, Seam)

return function(scope : any, properties : {[any] : any}) : Frame
    local Frame = scope:New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 30),

        [Seam.Children] = {
            ListLayout(scope, {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = properties.HorizontalAlignment or Enum.HorizontalAlignment.Center,
                VerticalAlignment = properties.VerticalAlignment or Enum.VerticalAlignment.Center,
                Padding = properties.Padding or UDim.new(0, 8),
            }),
        },
    })

    return Seam.New(Frame, Seam.Strip(properties, {"HorizontalAlignment", "VerticalAlignment", "Padding"}))
end