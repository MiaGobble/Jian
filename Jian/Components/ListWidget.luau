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

--[=[
    Creates a [Widget] with a [Background] and a padded [ScrollingList] inside. It takes the same properties as [Widget], and `[Seam.Children]` go in the list.

    Returns the widget and the list. Parent more content to the list, and parent overlays such as [ConfirmDialog] to the widget.

    ```lua
    local Widget, List = Scope:ListWidget({
        WidgetId = "MyPlugin",
        Title = "My Plugin",

        [Seam.Children] = {
            Scope:Text({Text = "Hello"}),
        },
    })
    ```

    @param scope Scope
    @param properties WidgetProperties
    @return DockWidgetPluginGui
    @return ScrollingFrame
]=]
return function(scope : any, properties : {[any] : any}) : (DockWidgetPluginGui, ScrollingFrame)
    local WidgetObject = Widget(scope, properties)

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