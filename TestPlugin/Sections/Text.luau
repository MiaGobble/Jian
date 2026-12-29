return function(scope : any, isActive : any) : {any}
    return {
        scope:Text({
            Text = "Default text",
            Active = isActive,
        }),

        scope:Text({
            Text = "Left aligned text that is long enough to wrap onto a second line in a narrow widget",
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Active = isActive,
        }),
    }
end