--[=[
    A UI kit for Roblox Studio plugins, made with Seam.

    Every component is a function that takes a Seam scope and a table of properties. Add Jian to a scope to call components as methods:

    ```lua
    local Scope = Seam.Scope(Seam):InnerScope(Jian)
    local IsEnabled = Scope:Value(true)

    local Widget, List = Scope:ListWidget({
        WidgetId = "MyPlugin",
        Title = "My Plugin",
    })

    Scope:Checkbox({
        Parent = List,
        Title = "Enabled",
        Value = IsEnabled,
    })
    ```

    You can also pass the scope yourself, as in `Jian.Checkbox(Scope, {...})`.

    In the property types, `Value<T>` is a Seam value that the component both reads and sets, made with `Scope:Value()`. `State<T>` is any Seam state, such as a value or a computed, and is only read.

    @class Jian
]=]

local Jian = {}

-- Imports
local Components = script.Components
local Modules = script.Modules

Jian.Toolbar = require(Components.Toolbar)
Jian.ToolbarButton = require(Components.ToolbarButton)
Jian.Widget = require(Components.Widget)
Jian.Background = require(Components.Background)
Jian.Text = require(Components.Text)
Jian.ListLayout = require(Components.ListLayout)
Jian.TextButton = require(Components.TextButton)
Jian.ListSection = require(Components.ListSection)
Jian.Padding = require(Components.Padding)
Jian.TextBox = require(Components.TextBox)
Jian.ImageButton = require(Components.ImageButton)
Jian.Checkbox = require(Components.Checkbox)
Jian.ScrollingList = require(Components.ScrollingList)
Jian.Row = require(Components.Row)
Jian.ListWidget = require(Components.ListWidget)
Jian.Slider = require(Components.Slider)
Jian.Dropdown = require(Components.Dropdown)
Jian.ColorPicker = require(Components.ColorPicker)
Jian.ColorSequenceEditor = require(Components.ColorSequenceEditor)
Jian.CurveEditor = require(Components.CurveEditor)
Jian.Card = require(Components.Card)
Jian.PropertyRow = require(Components.PropertyRow)
Jian.NumberInput = require(Components.NumberInput)
Jian.VectorInput = require(Components.VectorInput)
Jian.IconButton = require(Components.IconButton)
Jian.TextArea = require(Components.TextArea)
Jian.SettingRow = require(Components.SettingRow)
Jian.SequencePreview = require(Components.SequencePreview)
Jian.InstancePicker = require(Components.InstancePicker)
Jian.ProgressBar = require(Components.ProgressBar)
Jian.LoadingOverlay = require(Components.LoadingOverlay)
Jian.Tooltip = require(Components.Tooltip)
Jian.SearchBox = require(Components.SearchBox)
Jian.Tabs = require(Components.Tabs)
Jian.ConfirmDialog = require(Components.ConfirmDialog)
--- @ignore
Jian.ColorPoints = require(Modules.ColorPoints)
--- @ignore
Jian.CurvePoints = require(Modules.CurvePoints)
--- @ignore
Jian.Drag = require(Modules.Drag)
--- @ignore
Jian.Styles = require(Modules.Styles)

return Jian