-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil

AssertStructure(Plugin, Seam)

--[=[
    Creates a frame that fills its parent with the background color. Properties go to the `Frame`.

    @param scope Scope
    @param properties {[any]: any}
    @return Frame
]=]
return function(scope : any, properties : {[any] : any}) : Frame
    local Frame = scope:New("Frame", {
        BackgroundColor3 = Styles.BackgroundColor,
        Size = UDim2.fromScale(1, 1),
        BorderSizePixel = 0,
        ZIndex = 0,
    })

    return Seam.New(Frame, properties)
end