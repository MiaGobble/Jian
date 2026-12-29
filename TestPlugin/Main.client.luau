-- Imports
local Seam = require(script.Parent.Packages.Seam)
local Jian = require(script.Parent.Jian)
local Scope = Seam.Scope(Seam):InnerScope(Jian)

-- Variables
local Widget : DockWidgetPluginGui, List : ScrollingFrame = Scope:ListWidget({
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
    local InputText = Scope:Value("Shared text")
    local SliderValue = Scope:Value(1)
    local Material = Scope:Value("")

    local PickerColor = Scope:Value(Color3.new(1, 0, 0))
    local ActivePointIndex = Scope:Value(1)

    local ColorSequencePoints = Scope:Value({
        Jian.ColorPoints.FromColor3(Color3.new(1, 0, 0), 0),
        Jian.ColorPoints.FromColor3(Color3.new(0, 0, 1), 1),
    })

    Scope:OnChanged(PickerColor, function()
        local Index = ActivePointIndex:Get()
        local Points = table.clone(ColorSequencePoints:Get())

        if Index == nil or Jian.ColorPoints.ToColor3(Points[Index]) == PickerColor:Get() then
            return
        end

        Points[Index] = Jian.ColorPoints.FromColor3(PickerColor:Get(), Points[Index].Time)
        ColorSequencePoints:Set(Points)
    end)

    Scope:ListSection({
        Text = "Editors",
        Parent = List,
        DefaultOpen = true,

        [Seam.Children] = {
            Scope:ColorSequenceEditor({
                Points = ColorSequencePoints,
                ActivePointIndex = ActivePointIndex,

                OnEditPoint = function(index : number?)
                    if index then
                        PickerColor:Set(Jian.ColorPoints.ToColor3(ColorSequencePoints:Get()[index]))
                    end
                end,
            }),

            Scope:ColorPicker({
                Value = PickerColor,
            }),

            Scope:CurveEditor({}),
        },
    })

    for Index = 1, 5 do -- Multiple sections for testing
        Scope:ListSection({
            Text = "Test Section " .. tostring(Index),
            Parent = List,
            DefaultOpen = Index == 1,

            [Seam.Children] = {
                Scope:Text({
                    Text = "Example Text Label",
                }),

                Scope:TextBox({
                    Title = "Test Input",
                    Value = InputText,
                }),

                Scope:Text({
                    Text = InputText,
                    TextWrapped = true,
                    TextColor3 = Jian.Styles.TextColorMuted,
                }),

                Scope:Row({
                    [Seam.Children] = {
                        Scope:TextButton({
                            Text = "Left",
                            Size = UDim2.new(0.5, -4, 1, 0),
                        }),

                        Scope:TextButton({
                            Text = "Right",
                            Size = UDim2.new(0.5, -4, 1, 0),
                        }),
                    },
                }),

                Scope:Slider({
                    Title = "Test Slider",
                    Min = 0.5,
                    Max = 2,
                    Step = 0.1,
                    Value = SliderValue,
                }),

                Scope:Dropdown({
                    Value = Material,
                    Options = {"Brick", "Fabric", "Glass", "Grass", "Ice", "Marble", "Metal", "Neon", "Sand", "Wood"},
                    PlaceholderText = "Pick a material",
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