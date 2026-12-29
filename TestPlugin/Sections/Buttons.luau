-- Imports
local TestPlugin = script.Parent.Parent
local Seam = require(TestPlugin.Packages.Seam)
local Readout = require(TestPlugin.Readout)

return function(scope : any, isActive : any) : {any}
    local ClickCount = scope:Value(0)
    local IsChecked = scope:Value(false)

    return {
        scope:Row({
            [Seam.Children] = {
                scope:TextButton({
                    Text = "Add",
                    Size = UDim2.new(0.5, -4, 1, 0),
                    Active = isActive,

                    [Seam.OnEvent "Activated"] = function()
                        ClickCount:Set(ClickCount:Get() + 1)
                    end,
                }),

                scope:TextButton({
                    Text = "Reset",
                    Size = UDim2.new(0.5, -4, 1, 0),
                    Active = isActive,

                    [Seam.OnEvent "Activated"] = function()
                        ClickCount:Set(0)
                    end,
                }),
            },
        }),

        scope:ImageButton({
            Image = "rbxassetid://12886904115",
            Size = UDim2.fromOffset(40, 40),
            Active = isActive,

            [Seam.OnEvent "Activated"] = function()
                ClickCount:Set(ClickCount:Get() + 1)
            end,
        }),

        scope:IconButton({
            Image = "rbxassetid://12886904115",
            Tooltip = "An icon button. This tooltip is long enough to wrap onto a second line.",
            Active = isActive,

            [Seam.OnEvent "Activated"] = function()
                ClickCount:Set(ClickCount:Get() + 1)
            end,
        }),

        scope:Checkbox({
            Title = "Checkbox",
            Value = IsChecked,
            Active = isActive,
        }),

        Readout(scope, scope:Computed(function(use)
            return ("Clicks: %d, checked: %s"):format(use(ClickCount), tostring(use(IsChecked)))
        end)),
    }
end