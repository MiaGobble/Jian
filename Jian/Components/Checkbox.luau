-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local ImageButton = require(script.Parent.ImageButton)
local ListLayout = require(script.Parent.ListLayout)
local Text = require(script.Parent.Text)

AssertStructure(Plugin, Seam)

--[=[
    @interface CheckboxProperties
    .Value Value<boolean>? -- Whether the box is checked. Defaults to a new value of `false`.
    .Title (string | State<string>)? -- Text next to the box
    .Active (boolean | State<boolean>)? -- Whether the box can be clicked. Defaults to `true`.
]=]

--[=[
    Creates a checkbox with a title to its right. Other properties go to the outer `Frame`.

    @param scope Scope
    @param properties CheckboxProperties
    @return Frame
]=]
return function(scope : any, properties : {[any] : any}) : Frame
    local IsChecked = properties.Value or scope:Value(false)

    local Frame = scope:New("Frame", {
        Size = UDim2.fromOffset(120, 20),
        BackgroundTransparency = 1,

        [Seam.Children] = {
            ListLayout(scope, {
                FillDirection = Enum.FillDirection.Horizontal,
                Padding = UDim.new(0, 8),
            }),

            ImageButton(scope, {
                Active = properties.Active,
                Size = UDim2.fromScale(0.2, 1),

                Image = scope:Match(IsChecked, {
                    [true] = "rbxassetid://138861967300749",
                    [false] = "",
                }),

                [Seam.OnEvent "Activated"] = function()
                    IsChecked:Set(not IsChecked:Get())
                end,

                [Seam.Children] = {
                    scope:New("UIAspectRatioConstraint", {}),
                },
            }),

            Text(scope, {
                Size = UDim2.fromScale(0.8, 1),
                Text = properties.Title or "",
                TextXAlignment = Enum.TextXAlignment.Left,
            }),
        },
    })

    return Seam.New(Frame, Seam.Strip(properties, {"Active", "Title", "Value"}))
end