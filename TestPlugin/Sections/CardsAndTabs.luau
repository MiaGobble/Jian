-- Imports
local TestPlugin = script.Parent.Parent
local Seam = require(TestPlugin.Packages.Seam)
local Readout = require(TestPlugin.Readout)

return function(scope : any, isActive : any) : {any}
    local SelectedTab = scope:Value(1)

    return {
        scope:Card({
            [Seam.Children] = {
                scope:Text({
                    Text = "Two things in a card",
                }),

                scope:TextButton({
                    Text = "Button",
                    Size = UDim2.new(1, 0, 0, 30),
                    Active = isActive,
                }),
            },
        }),

        scope:Tabs({
            Value = SelectedTab,
            Active = isActive,

            Tabs = {
                {
                    Title = "Short",
                    Children = {Readout(scope, "One line")},
                },
                {
                    Title = "Tall",
                    Children = {Readout(scope, "Three"), Readout(scope, "separate"), Readout(scope, "lines")},
                },
            },
        }),

        Readout(scope, scope:Computed(function(use)
            return `Tab: {use(SelectedTab)}`
        end)),
    }
end