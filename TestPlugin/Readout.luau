-- Imports
local Jian = require(script.Parent.Jian)

-- Muted text that shows what a component is set to
return function(scope : any, text : any) : TextLabel
    return scope:Text({
        Text = text,
        TextColor3 = Jian.Styles.TextColorMuted,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
end