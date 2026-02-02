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

    local ListSection = Scope:New(Jian.ScrollingList, {
        Parent = Widget,

        [Seam.Children] = {
            Scope:New(Jian.Padding, {}),
        }
    })

    for Index = 1, 5 do -- Multiple sections for testing
        Scope:New(Jian.ListSection, {
            Text = "Test Section " .. tostring(Index),
            Parent = ListSection,

            [Seam.Children] = {
                Scope:New(Jian.Text, {
                    Text = "Example Text Label",
                }),

                Scope:New(Jian.TextBox, {
                    Title = "Test Input",
                }),

                Scope:New(Jian.TextButton, {
                    
                }),

                Scope:New(Jian.Checkbox, {
                    Title = "Test Checkbox"
                }),
            }
        })
    end
end

Construct()