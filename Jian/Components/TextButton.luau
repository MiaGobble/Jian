-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil

AssertStructure(Plugin, Seam)

--[=[
    @interface TextButtonProperties
    .Active (boolean | State<boolean>)? -- Whether the button can be clicked. Defaults to `true`.
    .DimFactor number? -- How much darker the background is, from 0 to 1. Defaults to 0.
]=]

--[=[
    Creates a button with text. Other properties go to the `TextButton`.

    ```lua
    Scope:TextButton({
        Text = "Save",

        [Seam.OnEvent "Activated"] = function()
            print("Saved")
        end,
    })
    ```

    @param scope Scope
    @param properties TextButtonProperties
    @return TextButton
]=]
return function(scope : any, properties : {[any] : any}) : TextButton
    local IsActive = if properties.Active == nil then true else properties.Active
    local DimFactor = properties.DimFactor or 0
    local State = scope:Value("Idle")

    local Button = scope:New("TextButton", {
        Active = IsActive,
        Interactable = IsActive,
        Size = UDim2.fromOffset(120, 35),
        BorderSizePixel = 0,
        BackgroundTransparency = 0,
        Text = "Button",
        AutoButtonColor = false,
        FontFace = Styles.TextFont,
        TextSize = Styles.TextSize,

        TextColor3 = scope:Match(IsActive, {
            [true] = Styles.TextColor,
            [false] = Styles.TextColorInactive,
        }),

        BackgroundColor3 = scope:Spring(scope:Match(IsActive, {
            [false] = Styles.ButtonInactiveColor,

            [true] = scope:Match(State, {
                Idle = Styles.ButtonDefaultColor:Lerp(Color3.new(), DimFactor),
                Hover = Styles.ButtonHoverColor:Lerp(Color3.new(), DimFactor),
                Press = Styles.ButtonPressColor:Lerp(Color3.new(), DimFactor),
            }),
        }), 30, 1),

        [Seam.OnEvent "MouseEnter"] = function()
            State:Set("Hover")
        end,

        [Seam.OnEvent "MouseLeave"] = function()
            State:Set("Idle")
        end,

        [Seam.OnEvent "MouseButton1Down"] = function()
            State:Set("Press")
        end,

        [Seam.OnEvent "MouseButton1Up"] = function()
            State:Set("Idle")
        end,

        [Seam.Children] = {
            scope:New("UIStroke", {
                Thickness = Styles.StrokeThickness,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,

                Color = scope:Spring(scope:Match(State, {
                    Idle = Styles.StrokeDefaultColor,
                    Hover = Styles.StrokeHoverColor,
                    Press = Styles.StrokePressColor,
                }), 30, 1),
            }),
        },
    })

    return Seam.New(Button, Seam.Strip(properties, {"Active", "DimFactor"}))
end