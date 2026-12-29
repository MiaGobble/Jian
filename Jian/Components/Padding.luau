-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil

AssertStructure(Plugin, Seam)

return function(scope : any, properties : {[any] : any}) : UIPadding
    local UIPadding = scope:New("UIPadding", {
        PaddingBottom = UDim.new(0, Styles.Padding),
        PaddingTop = UDim.new(0, Styles.Padding),
        PaddingLeft = UDim.new(0, Styles.Padding),
        PaddingRight = UDim.new(0, Styles.Padding),
    })

    return Seam.New(UIPadding, properties)
end