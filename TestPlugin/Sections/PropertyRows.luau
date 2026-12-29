-- Constants
const FILL = UDim2.fromScale(1, 1)

-- Imports
local TestPlugin = script.Parent.Parent
local Seam = require(TestPlugin.Packages.Seam)
local Readout = require(TestPlugin.Readout)

return function(scope : any, isActive : any) : {any}
    local Number = scope:Value(1)
    local Position = scope:Value(Vector3.new(0, 5, 0))
    local Range = scope:Value(NumberRange.new(1, 2))
    local Part = scope:Value(nil)

    return {
        scope:PropertyRow({
            Title = "Number",
            Active = isActive,

            [Seam.Children] = {
                scope:NumberInput({
                    Size = FILL,
                    Title = "Drag me",
                    Min = 0,
                    Max = 10,
                    Step = 0.1,
                    Value = Number,
                    Active = isActive,
                }),
            },
        }),

        scope:PropertyRow({
            Title = "Vector3",
            Active = isActive,

            [Seam.Children] = {
                scope:VectorInput({
                    Size = FILL,
                    Value = Position,
                    Active = isActive,
                }),
            },
        }),

        scope:PropertyRow({
            Title = "NumberRange",
            Active = isActive,

            [Seam.Children] = {
                scope:VectorInput({
                    Size = FILL,
                    Value = Range,
                    Active = isActive,
                }),
            },
        }),

        scope:PropertyRow({
            Title = "BasePart",
            Active = isActive,

            [Seam.Children] = {
                scope:InstancePicker({
                    Size = FILL,
                    ClassName = "BasePart",
                    PlaceholderText = "Pick a part",
                    Value = Part,
                    Active = isActive,
                }),
            },
        }),

        scope:PropertyRow({
            Title = "ColorSequence",
            Active = isActive,

            [Seam.Children] = {
                scope:SequencePreview({
                    Size = FILL,
                    Value = ColorSequence.new(Color3.new(1, 0, 0), Color3.new(0, 0, 1)),
                    Active = isActive,
                }),
            },
        }),

        scope:PropertyRow({
            Title = "NumberSequence",
            Active = isActive,

            [Seam.Children] = {
                scope:SequencePreview({
                    Size = FILL,
                    Value = NumberSequence.new(0, 1),
                    Active = isActive,
                }),
            },
        }),

        Readout(scope, scope:Computed(function(use)
            return ("Values: %.1f, (%s), %s"):format(use(Number), tostring(use(Position)), tostring(use(Range)))
        end)),
    }
end