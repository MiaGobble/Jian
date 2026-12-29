-- Constants
const SHARP_SEQUENCE = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0),
    NumberSequenceKeypoint.new(0.3, 10),
    NumberSequenceKeypoint.new(0.6, 4),
    NumberSequenceKeypoint.new(1, 0),
})

-- Imports
local TestPlugin = script.Parent.Parent
local Seam = require(TestPlugin.Packages.Seam)
local CurvePoints = require(TestPlugin.Jian).CurvePoints
local Readout = require(TestPlugin.Readout)

return function(scope : any, isActive : any) : {any}
    local Points = scope:Value({
        {Time = 0, Value = 0},
        {Time = 1, Value = 1},
    })

    return {
        scope:CurveEditor({
            Points = Points,
            Active = isActive,
        }),

        scope:TextButton({
            Text = "Load a NumberSequence",
            Size = UDim2.new(1, 0, 0, 30),
            Active = isActive,

            [Seam.OnEvent "Activated"] = function()
                Points:Set((CurvePoints.FromNumberSequence(SHARP_SEQUENCE)))
            end,
        }),

        Readout(scope, "Click to add a point. Drag points and handles, double-click a point for sharp or smooth, right-click to remove."),

        Readout(scope, scope:Computed(function(use)
            return ("Points: %d, keypoints: %d"):format(#use(Points), #CurvePoints.ToNumberSequence(use(Points), 0, 1).Keypoints)
        end)),
    }
end