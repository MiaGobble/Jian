-- Constants
const DEFAULT_TITLE_SCALE = 0.35
const TITLE_GAP = 8

-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local Row = require(script.Parent.Row)
local Text = require(script.Parent.Text)

AssertStructure(Plugin, Seam)

--[=[
    @interface PropertyRowProperties
    .Title (string | State<string>)? -- Text on the left
    .TitleScale number? -- Part of the width the title takes, from 0 to 1. Defaults to 0.35.
    .Active (boolean | State<boolean>)? -- The title is gray while this is `false`. Children have their own `Active`. Defaults to `true`.
]=]

--[=[
    Creates a row with a title on the left and `[Seam.Children]` on the right, like in the Properties window. Other properties go to the outer `Frame`.

    ```lua
    Scope:PropertyRow({
        Title = "Position",

        [Seam.Children] = {
            Scope:VectorInput({
                Size = UDim2.fromScale(1, 1),
                Value = Position,
            }),
        },
    })
    ```

    @param scope Scope
    @param properties PropertyRowProperties
    @return Frame
]=]
return function(scope : any, properties : {[any] : any}) : Frame
    local TitleScale = properties.TitleScale or DEFAULT_TITLE_SCALE

    local Frame = scope:New("Frame", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundTransparency = 1,

        [Seam.Children] = {
            Text(scope, {
                Size = UDim2.new(TitleScale, -TITLE_GAP, 1, 0),
                AutomaticSize = Enum.AutomaticSize.None,
                Text = properties.Title or "",
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                Active = properties.Active,
            }),

            Row(scope, {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.fromScale(1 - TitleScale, 1),
                HorizontalAlignment = Enum.HorizontalAlignment.Left,
                Padding = UDim.new(0, 4),
                [Seam.Children] = properties[Seam.Children] or {},
            }),
        },
    })

    return Seam.New(Frame, Seam.Strip(properties, {"Title", "TitleScale", "Active", Seam.Children}))
end