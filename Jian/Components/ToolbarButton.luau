-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil

AssertStructure(Plugin, Seam)

return function(scope : any, properties : {[any] : any}) : PluginToolbarButton
    local Button : PluginToolbarButton = properties.Toolbar:CreateButton(properties.Name, properties.ToolTip, properties.Image)

    if properties.Active ~= nil then
        scope:Effect(function(use)
            Button:SetActive(use(properties.Active))
        end)
    end

    return scope:New(Button, Seam.Strip(properties, {"Toolbar", "Name", "ToolTip", "Image", "Active"}))
end