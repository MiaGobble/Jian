-- Imports
local Seam = require(script.Parent.Packages.Seam)
local Jian = require(script.Parent.Jian)
local Scope = Seam.Scope(Seam)

-- Variables
local Widget : DockWidgetPluginGui = Scope:New(Jian.Widget, {
    InitialDockState = Enum.InitialDockState.Float,
    InitialEnabled = false,
    OverridePreviousState = false,
    DefaultWidth = 300,
    DefaultHeight = 500,
    MinimumWidth = 150,
    MinimumHeight = 150,
    WidgetId = "JianTest",
    WidgetName = "Jian Test",
})

local ToggleButton : PluginToolbarButton = Scope:New(Jian.ToolbarButton, {
    Toolbar = Scope:New(Jian.Toolbar, {
        Name = "JianTest"
    }),

    Name = "Toggle Test Widget",
    ToolTip = "Hi, I'm a tooltip!",
    Image = "rbxassetid://12886904115",

    [Seam.OnEvent "Click"] = function()
        Widget.Enabled = not Widget.Enabled
    end,
})

local function Construct()
    local Background = Scope:New(Jian.Background, {
        Parent = Widget,
    })

    local ListLayout = Scope:New(Jian.ListLayout, {
        Parent = Background,
    })

    local Padding = Scope:New(Jian.Padding, {
        Parent = Background,
    })

    local ListSection = Scope:New(Jian.ListSection, {
        Text = "Test Section 1",
        Parent = Background,

        [Seam.Children] = {
            Scope:New(Jian.Text, {
                Parent = Background,
            }),

            Scope:New(Jian.Text, {
                Parent = Background,
            })
        }
    })
end

Construct()