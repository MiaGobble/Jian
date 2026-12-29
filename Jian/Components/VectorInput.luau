-- Constants
const GAP = 8
const FIELDS = {
    Vector2 = {"X", "Y"},
    Vector3 = {"X", "Y", "Z"},
    NumberRange = {"Min", "Max"},
}

-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local NumberInput = require(script.Parent.NumberInput)
local Row = require(script.Parent.Row)

-- Editing one end of a range past the other brings the other along
local function WithField(value : any, field : string, number : number) : any
    if typeof(value) == "NumberRange" then
        if field == "Min" then
            return NumberRange.new(number, math.max(number, value.Max))
        end

        return NumberRange.new(math.min(number, value.Min), number)
    end

    local Numbers = {}

    for index, otherField in FIELDS[typeof(value)] do
        Numbers[index] = if otherField == field then number else value[otherField]
    end

    return if typeof(value) == "Vector2" then Vector2.new(Numbers[1], Numbers[2]) else Vector3.new(Numbers[1], Numbers[2], Numbers[3])
end

AssertStructure(Plugin, Seam)

--[=[
    @interface VectorInputProperties
    .Value Value<Vector2 | Vector3 | NumberRange>? -- Defaults to a new value of `Vector3.zero`
    .Min number? -- Lowest number allowed in each field
    .Max number? -- Highest number allowed in each field
    .Step number? -- Rounds each field to a multiple of this
    .DragSpeed number? -- Change per pixel when a field's title is dragged. Defaults to `Step`, or 0.05 without one.
    .Active (boolean | State<boolean>)? -- Whether the fields can be changed. Defaults to `true`.
]=]

--[=[
    Creates a row with a [NumberInput] for each part of a `Vector2`, `Vector3` or `NumberRange`. Other properties go to the outer `Frame`.

    The fields come from the type that `Value` holds when the component is created, so don't switch types later. In a `NumberRange`, moving one end past the other brings the other along.

    @param scope Scope
    @param properties VectorInputProperties
    @return Frame
    @error "VectorInput needs a Vector2, Vector3 or NumberRange" -- `Value` holds any other type
]=]
return function(scope : any, properties : {[any] : any}) : Frame
    local Value = properties.Value or scope:Value(Vector3.zero)
    local Fields = FIELDS[typeof(Value:Get())]
    local Inputs = {}

    if Fields == nil then
        error(`VectorInput needs a Vector2, Vector3 or NumberRange, got {typeof(Value:Get())}`)
    end

    for index, field in Fields do
        local FieldValue = scope:Value(Value:Get()[field])

        scope:OnChanged(Value, function()
            FieldValue:Set(Value:Get()[field])
        end)

        scope:OnChanged(FieldValue, function()
            if FieldValue:Get() ~= Value:Get()[field] then
                Value:Set(WithField(Value:Get(), field, FieldValue:Get()))
            end
        end)

        table.insert(Inputs, NumberInput(scope, {
            LayoutOrder = index,
            Size = UDim2.new(1 / #Fields, -GAP * (#Fields - 1) / #Fields, 1, 0),
            Title = field,
            Value = FieldValue,
            Min = properties.Min,
            Max = properties.Max,
            Step = properties.Step,
            DragSpeed = properties.DragSpeed,
            Active = properties.Active,
        }))
    end

    local Frame = Row(scope, {
        Padding = UDim.new(0, GAP),
        [Seam.Children] = Inputs,
    })

    return Seam.New(Frame, Seam.Strip(properties, {"Active", "Value", "Min", "Max", "Step", "DragSpeed"}))
end