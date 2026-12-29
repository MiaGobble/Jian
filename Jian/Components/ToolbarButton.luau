-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil

AssertStructure(Plugin, Seam)

--[=[
    @interface ToolbarButtonProperties
    .Toolbar PluginToolbar -- Toolbar the button goes on
    .Name string -- Id of the button, which is also its label
    .ToolTip string -- Text shown when the button is hovered
    .Image string -- Icon of the button
    .Active (boolean | State<boolean>)? -- Whether the button looks pressed in
]=]

--[=[
    Creates a button on a [Toolbar]. Other properties go to the `PluginToolbarButton`.

    ```lua
    Scope:ToolbarButton({
        Toolbar = Scope:Toolbar({Name = "My Plugin"}),
        Name = "Open",
        ToolTip = "Show or hide the plugin",
        Image = "rbxassetid://12886904115",
        Active = IsWidgetOpen,

        [Seam.OnEvent "Click"] = function()
            Widget.Enabled = not Widget.Enabled
        end,
    })
    ```

    @param scope Scope
    @param properties ToolbarButtonProperties
    @return PluginToolbarButton
]=]
return function(scope : any, properties : {[any] : any}) : PluginToolbarButton
    local Button : PluginToolbarButton = properties.Toolbar:CreateButton(properties.Name, properties.ToolTip, properties.Image)

    if properties.Active ~= nil then
        scope:Effect(function(use)
            Button:SetActive(use(properties.Active))
        end)
    end

    return scope:New(Button, Seam.Strip(properties, {"Toolbar", "Name", "ToolTip", "Image", "Active"}))
end