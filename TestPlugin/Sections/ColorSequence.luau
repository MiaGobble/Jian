-- Imports
local TestPlugin = script.Parent.Parent
local ColorPoints = require(TestPlugin.Jian).ColorPoints
local Readout = require(TestPlugin.Readout)

return function(scope : any, isActive : any) : {any}
    local ActivePointIndex = scope:Value(1)
    local PickerColor = scope:Value(Color3.new(1, 0, 0))

    local Points = scope:Value({
        ColorPoints.FromColor3(Color3.new(1, 0, 0), 0),
        ColorPoints.FromColor3(Color3.new(0, 0, 1), 1),
    })

    scope:OnChanged(PickerColor, function()
        local Index = ActivePointIndex:Get()
        local Point = Index and Points:Get()[Index]

        if Point == nil or ColorPoints.ToColor3(Point) == PickerColor:Get() then
            return
        end

        local NewPoints = table.clone(Points:Get())
        NewPoints[Index] = ColorPoints.FromColor3(PickerColor:Get(), Point.Time)
        Points:Set(NewPoints)
    end)

    return {
        scope:ColorSequenceEditor({
            Points = Points,
            ActivePointIndex = ActivePointIndex,
            Active = isActive,

            OnEditPoint = function()
                local Index = ActivePointIndex:Get()

                if Index then
                    PickerColor:Set(ColorPoints.ToColor3(Points:Get()[Index]))
                end
            end,
        }),

        scope:ColorPicker({
            Value = PickerColor,

            Active = scope:Computed(function(use)
                return use(isActive) and use(ActivePointIndex) ~= nil
            end),
        }),

        Readout(scope, "Click the bar to add a point. Drag to move, right-click to remove."),

        Readout(scope, scope:Computed(function(use)
            return ("Points: %d, selected: %s, keypoints: %d"):format(#use(Points), tostring(use(ActivePointIndex) or "none"), #ColorPoints.ToColorSequence(use(Points)).Keypoints)
        end)),
    }
end