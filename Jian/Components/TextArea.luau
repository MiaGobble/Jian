-- Constants
const PADDING = 8

-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local Padding = require(script.Parent.Padding)
local Text = require(script.Parent.Text)
local TextBox = require(script.Parent.TextBox)

AssertStructure(Plugin, Seam)

--[=[
    @interface TextAreaProperties
    .Value Value<string>? -- Text in the box. Typing updates it, and setting it updates the box.
    .Title (string | State<string>)? -- Small text above the box
    .Active (boolean | State<boolean>)? -- Whether the box can be typed in. Defaults to `true`.
]=]

--[=[
    Creates a [TextBox] for text with multiple lines. It is 100 pixels tall unless you set `Size`. Other properties go to the `TextBox`.

    The title sits above the box, outside of its bounds, so leave room for it.

    @param scope Scope
    @param properties TextAreaProperties
    @return TextBox
]=]
return function(scope : any, properties : {[any] : any}) : TextBox
    local Input = TextBox(scope, {
        Value = properties.Value,
        Active = properties.Active,
        Size = UDim2.new(1, 0, 0, 100),
        MultiLine = true,
        ClearTextOnFocus = false,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,

        [Seam.Children] = {
            Padding(scope, {
                PaddingTop = UDim.new(0, PADDING),
                PaddingBottom = UDim.new(0, PADDING),
                PaddingLeft = UDim.new(0, PADDING),
                PaddingRight = UDim.new(0, PADDING),
            }),
        },
    })

    -- Offset by the padding, so it lines up with the titles of other text boxes
    if properties.Title then
        Text(scope, {
            Parent = Input,
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.fromOffset(-PADDING, -PADDING - 2),
            Size = UDim2.new(1, PADDING * 2, 0, 12),
            Text = properties.Title,
            TextSize = Styles.TextBoxTitleTextSize,
            TextXAlignment = Enum.TextXAlignment.Left,
        })
    end

    return Seam.New(Input, Seam.Strip(properties, {"Title", "Active", "Value"}))
end