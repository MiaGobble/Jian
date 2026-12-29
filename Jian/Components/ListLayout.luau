-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil

AssertStructure(Plugin, Seam)

--[=[
    Creates a vertical list layout that sorts by `LayoutOrder`, with 15 pixels between items. Properties go to the `UIListLayout`.

    @param scope Scope
    @param properties {[any]: any}
    @return UIListLayout
]=]
return function(scope : any, properties : {[any] : any}) : UIListLayout
    local UIListLayout = scope:New("UIListLayout", {
        Padding = UDim.new(0, 15),
        VerticalAlignment = Enum.VerticalAlignment.Top,
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
    })

    return Seam.New(UIListLayout, properties)
end