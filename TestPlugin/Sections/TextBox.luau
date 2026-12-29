-- Imports
local TestPlugin = script.Parent.Parent
local Seam = require(TestPlugin.Packages.Seam)
local Readout = require(TestPlugin.Readout)

return function(scope : any, isActive : any) : {any}
    local Value = scope:Value("Shared text")

    return {
        scope:TextBox({
            Title = "First box",
            Value = Value,
            Size = UDim2.new(1, 0, 0, 35),
            Active = isActive,
        }),

        scope:TextBox({
            Title = "Second box, same value",
            Value = Value,
            Size = UDim2.new(1, 0, 0, 35),
            Active = isActive,
        }),

        scope:TextArea({
            Title = "Text area, same value",
            Value = Value,
            Active = isActive,
        }),

        scope:TextButton({
            Text = "Clear from code",
            Size = UDim2.new(1, 0, 0, 30),
            Active = isActive,

            [Seam.OnEvent "Activated"] = function()
                Value:Set("")
            end,
        }),

        Readout(scope, scope:Computed(function(use)
            return ("Value: %q"):format(use(Value))
        end)),
    }
end