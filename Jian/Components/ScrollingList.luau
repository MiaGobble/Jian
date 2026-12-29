-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local ListLayout = require(script.Parent.ListLayout)

AssertStructure(Plugin, Seam)

--[=[
    Creates a scrolling frame that fills its parent and lists its `[Seam.Children]` vertically. The canvas grows with its content. Properties go to the `ScrollingFrame`.

    @param scope Scope
    @param properties {[any]: any}
    @return ScrollingFrame
]=]
return function(scope : any, properties : {[any] : any}) : ScrollingFrame
    local Frame = scope:New("ScrollingFrame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.fromScale(0, 0),
        BorderSizePixel = 0,
        ScrollBarThickness = 5,
        ScrollBarImageColor3 = Styles.ScrollBarColor,

        [Seam.Children] = {
            ListLayout(scope, {}),
        },
    })

    return Seam.New(Frame, properties)
end