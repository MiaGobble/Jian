-- Constants
const PADDING = 10

-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local ListLayout = require(script.Parent.ListLayout)
local Padding = require(script.Parent.Padding)

AssertStructure(Plugin, Seam)

--[=[
    Creates a panel with an outline, padding and a vertical list layout. It grows to fit its `[Seam.Children]`. Properties go to the `Frame`.

    ```lua
    Scope:Card({
        [Seam.Children] = {
            Scope:Text({Text = "Title"}),
            Scope:TextButton({Text = "Button"}),
        },
    })
    ```

    @param scope Scope
    @param properties {[any]: any}
    @return Frame
]=]
return function(scope : any, properties : {[any] : any}) : Frame
    local Frame = scope:New("Frame", {
        Size = UDim2.fromScale(1, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Styles.CardColor,
        BorderSizePixel = 0,

        [Seam.Children] = {
            scope:New("UIStroke", {
                Color = Styles.PanelStrokeColor,
                Thickness = Styles.StrokeThickness,
            }),

            Padding(scope, {
                PaddingTop = UDim.new(0, PADDING),
                PaddingBottom = UDim.new(0, PADDING),
                PaddingLeft = UDim.new(0, PADDING),
                PaddingRight = UDim.new(0, PADDING),
            }),

            ListLayout(scope, {
                Padding = UDim.new(0, 8),
            }),
        },
    })

    return Seam.New(Frame, properties)
end