-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil

AssertStructure(Plugin, Seam)

--[=[
    @interface TextProperties
    .Active (boolean | State<boolean>)? -- Text is gray while this is `false`. Defaults to `true`.
]=]

--[=[
    Creates a text label that grows taller to fit its text. Other properties go to the `TextLabel`.

    @param scope Scope
    @param properties TextProperties
    @return TextLabel
]=]
return function(scope : any, properties : {[any] : any}) : TextLabel
    local IsActive = if properties.Active == nil then true else properties.Active

    local TextLabel = scope:New("TextLabel", {
        Text = "Label",
        Size = UDim2.fromScale(1, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        FontFace = Styles.TextFont,
        TextSize = Styles.TextSize,

        TextColor3 = scope:Match(IsActive, {
            [true] = Styles.TextColor,
            [false] = Styles.TextColorInactive,
        }),
    })

    return Seam.New(TextLabel, Seam.Strip(properties, {"Active"}))
end