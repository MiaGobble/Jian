-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil

AssertStructure(Plugin, Seam)

--[=[
    @interface WidgetProperties
    .WidgetId string -- Unique id that Studio uses to remember the widget's position and size
    .Title string? -- Defaults to `WidgetId`
    .InitialDockState Enum.InitialDockState? -- Defaults to `Float`
    .InitialEnabled boolean? -- Whether the widget starts open. Defaults to `false`.
    .OverridePreviousState boolean? -- Set to `false` to use `InitialEnabled` every time, instead of the open state Studio saved
    .DefaultWidth number? -- Defaults to 200
    .DefaultHeight number? -- Defaults to 300
    .MinimumWidth number? -- Defaults to 150
    .MinimumHeight number? -- Defaults to 150
]=]

--[=[
    Creates an empty dock widget. It only reads the properties listed here, so parent your UI to the widget it returns. [ListWidget] also adds a background and a scrolling list.

    @param scope Scope
    @param properties WidgetProperties
    @return DockWidgetPluginGui
]=]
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