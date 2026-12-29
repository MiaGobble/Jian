-- Constants
const INSET = 5

-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local CurvePoints = require(Modules.CurvePoints)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local TextButton = require(script.Parent.TextButton)

local function GetPathPoints(sequence : NumberSequence) : {Path2DControlPoint}
    local PathPoints = {}

    for _, point in CurvePoints.FromNumberSequence(sequence) do
        table.insert(PathPoints, Path2DControlPoint.new(UDim2.fromScale(point.Time, 1 - point.Value)))
    end

    return PathPoints
end

local function CreateCurve(scope : any, value : any) : Path2D
    local Curve = scope:New("Path2D", {
        Color3 = Styles.AccentColor,
        Thickness = 2,
    })

    scope:Effect(function(use)
        Curve:SetControlPoints(GetPathPoints(use(value)))
    end)

    return Curve
end

AssertStructure(Plugin, Seam)

--[=[
    @interface SequencePreviewProperties
    .Value ColorSequence | NumberSequence | State<ColorSequence> | State<NumberSequence> -- Sequence to show
    .Active (boolean | State<boolean>)? -- Whether the button can be clicked. Defaults to `true`.
]=]

--[=[
    Creates a button that shows a `ColorSequence` as a gradient or a `NumberSequence` as a line. Use its `Activated` event to open an editor. Other properties go to the `TextButton`.

    The kind of preview comes from the type that `Value` holds when the component is created, so don't switch types later.

    @param scope Scope
    @param properties SequencePreviewProperties
    @return TextButton
]=]
return function(scope : any, properties : {[any] : any}) : TextButton
    local Value = properties.Value
    local IsColor = typeof(Seam.GetValue(Value)) == "ColorSequence"

    local Button = TextButton(scope, {
        Size = UDim2.new(1, 0, 0, 30),
        Text = "",
        Active = properties.Active,

        [Seam.Children] = {
            scope:New("Frame", {
                Position = UDim2.fromOffset(INSET, INSET),
                Size = UDim2.new(1, -INSET * 2, 1, -INSET * 2),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BackgroundTransparency = if IsColor then 0 else 1,
                BorderSizePixel = 0,

                [Seam.Children] = if IsColor then {
                    scope:New("UIGradient", {
                        Color = Value,
                    }),
                } else {
                    CreateCurve(scope, Value),
                },
            }),
        },
    })

    return Seam.New(Button, Seam.Strip(properties, {"Active", "Value"}))
end