-- Constants
const FRUITS = {"Apple", "Apricot", "Banana", "Blueberry", "Cherry", "Grape", "Lemon", "Mango", "Orange", "Peach"}

-- Imports
local TestPlugin = script.Parent.Parent
local Readout = require(TestPlugin.Readout)

local function GetMatches(query : string) : string
    local Matches = {}

    for _, fruit in FRUITS do
        if fruit:lower():find(query:lower(), 1, true) then
            table.insert(Matches, fruit)
        end
    end

    return if #Matches > 0 then table.concat(Matches, ", ") else "No matches"
end

return function(scope : any, isActive : any) : {any}
    local Query = scope:Value("")

    return {
        scope:SearchBox({
            Value = Query,
            PlaceholderText = "Search fruits",
            Active = isActive,
        }),

        Readout(scope, scope:Computed(function(use)
            return GetMatches(use(Query))
        end)),
    }
end