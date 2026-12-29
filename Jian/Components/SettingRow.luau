-- Constants
const DESCRIPTION_INDENT = 28

-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local Checkbox = require(script.Parent.Checkbox)
local ListLayout = require(script.Parent.ListLayout)
local Text = require(script.Parent.Text)

AssertStructure(Plugin, Seam)

return function(scope : any, properties : {[any] : any}) : Frame
    local Frame = scope:New("Frame", {
        Size = UDim2.fromScale(1, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,

        [Seam.Children] = {
            ListLayout(scope, {
                Padding = UDim.new(0, 2),
            }),

            Checkbox(scope, {
                LayoutOrder = 1,
                Size = UDim2.new(1, 0, 0, 20),
                Title = properties.Title,
                Value = properties.Value,
                Active = properties.Active,
            }),

            Text(scope, {
                LayoutOrder = 2,
                Text = properties.Description or "",
                TextColor3 = Styles.TextColorMuted,
                TextSize = 12,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,

                [Seam.Children] = {
                    scope:New("UIPadding", {
                        PaddingLeft = UDim.new(0, DESCRIPTION_INDENT),
                    }),
                },
            }),
        },
    })

    return Seam.New(Frame, Seam.Strip(properties, {"Title", "Description", "Value", "Active"}))
end