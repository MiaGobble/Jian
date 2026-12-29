-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil

AssertStructure(Plugin, Seam)

--[=[
    @interface ImageButtonProperties
    .Active (boolean | State<boolean>)? -- Whether the button can be clicked. Defaults to `true`.
]=]

--[=[
    Creates a button with an image on the same background as [TextButton]. For an icon without a background, use [IconButton]. Other properties go to the `ImageButton`.

    @param scope Scope
    @param properties ImageButtonProperties
    @return ImageButton
]=]
return function(scope : any, properties : {[any] : any}) : ImageButton
    local IsActive = if properties.Active == nil then true else properties.Active
    local State = scope:Value("Idle")

    local Button = scope:New("ImageButton", {
        Active = IsActive,
        Interactable = IsActive,
        Size = UDim2.fromOffset(120, 35),
        BorderSizePixel = 0,
        BackgroundTransparency = 0,
        AutoButtonColor = false,

        ImageColor3 = scope:Match(IsActive, {
            [true] = Styles.TextColor,
            [false] = Styles.TextColorInactive,
        }),

        BackgroundColor3 = scope:Spring(scope:Match(IsActive, {
            [false] = Styles.ButtonInactiveColor,

            [true] = scope:Match(State, {
                Idle = Styles.ButtonDefaultColor,
                Hover = Styles.ButtonHoverColor,
                Press = Styles.ButtonPressColor,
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

    return Seam.New(Button, Seam.Strip(properties, {"Active"}))
end