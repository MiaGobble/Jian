-- Imports
local TestPlugin = script.Parent.Parent
local Seam = require(TestPlugin.Packages.Seam)
local Readout = require(TestPlugin.Readout)

return function(scope : any, isActive : any) : {any}
    local Value = scope:Value(Color3.fromRGB(13, 153, 255))

    return {
        scope:ColorPicker({
            Value = Value,
            Active = isActive,
        }),

        scope:New("Frame", {
            Size = UDim2.new(1, 0, 0, 24),
            BackgroundColor3 = Value,
            BorderSizePixel = 0,
        }),

        scope:TextButton({
            Text = "Set to green from code",
            Size = UDim2.new(1, 0, 0, 30),
            Active = isActive,

            [Seam.OnEvent "Activated"] = function()
                Value:Set(Color3.new(0, 1, 0))
            end,
        }),

        Readout(scope, scope:Computed(function(use)
            return `Value: #{use(Value):ToHex()}`
        end)),
    }
end