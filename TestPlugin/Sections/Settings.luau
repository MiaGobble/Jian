-- Imports
local TestPlugin = script.Parent.Parent
local Readout = require(TestPlugin.Readout)

return function(scope : any, isActive : any) : {any}
    local IsOn = scope:Value(true)

    return {
        scope:SettingRow({
            Title = "Keep names",
            Description = "A description that is long enough to wrap onto a second line in a narrow widget",
            Value = IsOn,
            Active = isActive,
        }),

        Readout(scope, scope:Computed(function(use)
            return `Value: {use(IsOn)}`
        end)),
    }
end