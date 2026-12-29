-- Imports
local TestPlugin = script.Parent.Parent
local Readout = require(TestPlugin.Readout)

return function(scope : any, isActive : any) : {any}
    local Smooth = scope:Value(0.5)
    local Stepped = scope:Value(1)
    local Unlimited = scope:Value(50)

    return {
        scope:Slider({
            Title = "Smooth, 0 to 1",
            Value = Smooth,
            Active = isActive,
        }),

        scope:Slider({
            Title = "Steps of 0.1, 0.5 to 2",
            Min = 0.5,
            Max = 2,
            Step = 0.1,
            Value = Stepped,
            Active = isActive,
        }),

        scope:Slider({
            Title = "Typing can go past the ends",
            Min = 0,
            Max = 100,
            Step = 1,
            Value = Unlimited,
            AllowOutOfRangeText = true,
            Active = isActive,
        }),

        Readout(scope, scope:Computed(function(use)
            return ("Values: %.3f, %.3f, %.3f"):format(use(Smooth), use(Stepped), use(Unlimited))
        end)),
    }
end