-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil

AssertStructure(Plugin, Seam)

return function(scope : any, properties : {[any] : any}) : DockWidgetPluginGui
    local WidgetInfo = DockWidgetPluginGuiInfo.new(
        properties.InitialDockState or Enum.InitialDockState.Float,
        properties.InitialEnabled == true,
        properties.OverridePreviousState == false,
        properties.DefaultWidth or 200,
        properties.DefaultHeight or 300,
        properties.MinimumWidth or 150,
        properties.MinimumHeight or 150
    )

    local Widget = scope:AddObject(Plugin:CreateDockWidgetPluginGuiAsync(properties.WidgetId or "", WidgetInfo))
    Widget.Title = properties.Title or properties.WidgetId or ""
    Widget.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    return Widget
end