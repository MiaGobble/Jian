-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local Text = require(script.Parent.Text)

AssertStructure(Plugin, Seam)

--[=[
    @interface TextBoxProperties
    .Value Value<string>? -- Text in the box. Typing updates it, and setting it updates the box.
    .Title (string | State<string>)? -- Small text above the box
    .Active (boolean | State<boolean>)? -- Whether the box can be typed in. Defaults to `true`.
]=]

--[=[
    Creates a text box. Other properties go to the `TextBox`.

    The title sits above the box, outside of its bounds, so leave room for it.

    @param scope Scope
    @param properties TextBoxProperties
    @return TextBox
]=]
return function(scope : any, properties : {[any] : any}) : TextBox
    local IsActive = if properties.Active == nil then true else properties.Active
    local IsFocused = scope:Value(false)

    local Input = scope:New("TextBox", {
        Active = IsActive,
        Interactable = IsActive,
        Size = UDim2.fromOffset(120, 35),
        BorderSizePixel = 0,
        BackgroundTransparency = 0,
        FontFace = Styles.TextFont,
        TextSize = Styles.TextSize,
        Text = properties.Value or "",
        PlaceholderText = "Type here...",

        TextColor3 = scope:Match(IsActive, {
            [true] = Styles.TextColor,
            [false] = Styles.TextColorInactive,
        }),

        BackgroundColor3 = scope:Spring(scope:Match(IsActive, {
            [false] = Styles.TextBoxInactiveColor,

            [true] = scope:Match(IsFocused, {
                [true] = Styles.TextBoxFocusedColor,
                [false] = Styles.TextBoxDefaultColor,
            }),
        }), 30, 1),

        [Seam.FollowProperty "Text"] = properties.Value,

        [Seam.OnEvent "Focused"] = function()
            IsFocused:Set(true)
        end,

        [Seam.OnEvent "FocusLost"] = function()
            IsFocused:Set(false)
        end,

        [Seam.Children] = {
            scope:New("UIStroke", {
                Thickness = Styles.StrokeThickness,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,

                Color = scope:Spring(scope:Match(IsFocused, {
                    [true] = Styles.StrokePressColor,
                    [false] = Styles.StrokeDefaultColor,
                }), 30, 1),
            }),
        },
    })

    if properties.Title then
        Text(scope, {
            Size = UDim2.fromScale(1, 0) + UDim2.fromOffset(0, 12),
            Position = UDim2.fromOffset(0, -2),
            AnchorPoint = Vector2.new(0, 1),
            TextSize = Styles.TextBoxTitleTextSize,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = properties.Title,
            Parent = Input,
        })
    end

    return Seam.New(Input, Seam.Strip(properties, {"Title", "Active", "Value"}))
end