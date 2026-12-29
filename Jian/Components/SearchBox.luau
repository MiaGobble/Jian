-- Constants
const CLEAR_WIDTH = 28

-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local TextBox = require(script.Parent.TextBox)

AssertStructure(Plugin, Seam)

--[=[
    @interface SearchBoxProperties
    .Value Value<string>? -- Text in the box. Defaults to a new value of `""`.
    .Active (boolean | State<boolean>)? -- Whether the box can be typed in. Defaults to `true`.
]=]

--[=[
    Creates a text box for searching, with a button that clears it. Filter your content from `Value`. Other properties go to the `TextBox`.

    @param scope Scope
    @param properties SearchBoxProperties
    @return TextBox
]=]
return function(scope : any, properties : {[any] : any}) : TextBox
    local IsActive = if properties.Active == nil then true else properties.Active
    local Value = properties.Value or scope:Value("")
    local IsHovered = scope:Value(false)

    local Input = TextBox(scope, {
        Value = Value,
        Active = IsActive,
        Size = UDim2.new(1, 0, 0, 30),
        PlaceholderText = "Search",
        ClearTextOnFocus = false,
        ClipsDescendants = true,
        TextXAlignment = Enum.TextXAlignment.Left,

        [Seam.Children] = {
            scope:New("UIPadding", {
                PaddingLeft = UDim.new(0, 10),
                PaddingRight = UDim.new(0, CLEAR_WIDTH),
            }),

            scope:New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, CLEAR_WIDTH, 0, 0),
                Size = UDim2.new(0, CLEAR_WIDTH, 1, 0),
                BackgroundTransparency = 1,
                FontFace = Styles.TextFont,
                TextSize = 18,
                Text = "×",
                AutoButtonColor = false,

                Visible = scope:Computed(function(use)
                    return use(IsActive) and use(Value) ~= ""
                end),

                TextColor3 = scope:Match(IsHovered, {
                    [true] = Styles.TextColor,
                    [false] = Styles.TextColorInactive,
                }),

                [Seam.OnEvent "MouseEnter"] = function()
                    IsHovered:Set(true)
                end,

                [Seam.OnEvent "MouseLeave"] = function()
                    IsHovered:Set(false)
                end,

                [Seam.OnEvent "Activated"] = function()
                    Value:Set("")
                end,
            }),
        },
    })

    return Seam.New(Input, Seam.Strip(properties, {"Active", "Value"}))
end