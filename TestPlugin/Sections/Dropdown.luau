-- Constants
const MATERIALS = {"Brick", "Fabric", "Glass", "Grass", "Ice", "Marble", "Metal", "Neon", "Sand", "Wood"}

-- Imports
local TestPlugin = script.Parent.Parent
local Readout = require(TestPlugin.Readout)

return function(scope : any, isActive : any) : {any}
    local Material = scope:Value("")

    return {
        scope:Dropdown({
            Value = Material,
            Options = MATERIALS,
            PlaceholderText = "Pick a material",
            Active = isActive,
        }),

        scope:Dropdown({
            Options = {},
            PlaceholderText = "No options, so it can't open",
            Active = isActive,
        }),

        Readout(scope, scope:Computed(function(use)
            return ("Value: %q"):format(use(Material))
        end)),
    }
end