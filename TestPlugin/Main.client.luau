-- Imports
local Seam = require(script.Parent.Packages.Seam)
local Jian = require(script.Parent.Jian)
local Scope = Seam.Scope(Seam):InnerScope(Jian)

-- Variables
local Widget : DockWidgetPluginGui = Scope:Widget({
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

Scope:ToolbarButton({
    Toolbar = Scope:Toolbar({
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
    Scope:Background({
        Parent = Widget,
    })

    local ListSection = Scope:ScrollingList({
        Parent = Widget,

        [Seam.Children] = {
            Scope:Padding({}),
        }
    })

    for Index = 1, 5 do -- Multiple sections for testing
        Scope:ListSection({
            Text = "Test Section " .. tostring(Index),
            Parent = ListSection,

            [Seam.Children] = {
                Scope:Text({
                    Text = "Example Text Label",
                }),

                Scope:TextBox({
                    Title = "Test Input",
                }),

                Scope:TextButton({
                    
                }),

                Scope:Checkbox({
                    Title = "Test Checkbox"
                }),
            }
        })
    end
end

Construct()