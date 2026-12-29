-- Imports
local TestPlugin = script.Parent.Parent
local Seam = require(TestPlugin.Packages.Seam)
local Readout = require(TestPlugin.Readout)

return function(scope : any, isActive : any) : {any}
    return {
        Readout(scope, "This section closes and locks when Enabled is off."),

        scope:ListSection({
            Text = "Inner section",
            DefaultOpen = true,
            Active = isActive,

            [Seam.Children] = {
                scope:Text({
                    Text = "Opening and closing this resizes the section around it",
                    TextWrapped = true,
                }),
            },
        }),
    }
end