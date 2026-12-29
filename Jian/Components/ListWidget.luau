-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local Background = require(script.Parent.Background)
local Padding = require(script.Parent.Padding)
local ScrollingList = require(script.Parent.ScrollingList)
local Widget = require(script.Parent.Widget)

AssertStructure(Plugin, Seam)

return function(scope : any, properties : {[any] : any}) : (DockWidgetPluginGui, ScrollingFrame)
    local WidgetObject = Widget(scope, properties)
    WidgetObject.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    Background(scope, {
        Parent = WidgetObject,
    })

    local List = ScrollingList(scope, {
        Parent = WidgetObject,

        [Seam.Children] = {
            Padding(scope, {}),
            properties[Seam.Children],
        },
    })

    return WidgetObject, List
end