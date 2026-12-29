-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil

AssertStructure(Plugin, Seam)

--[=[
    @interface ToolbarProperties
    .Name string? -- Name of the toolbar
]=]

--[=[
    Creates a toolbar in Studio's Plugins tab. Put buttons on it with [ToolbarButton].

    @param scope Scope
    @param properties ToolbarProperties
    @return PluginToolbar
]=]
return function(scope : any, properties : {[any] : any}) : PluginToolbar
    return scope:AddObject(Plugin:CreateToolbar(properties.Name or ""))
end