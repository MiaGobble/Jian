local Numbers = {}

-- Constants
const DISPLAY_STEP = 0.001

-- Ten digits hides float noise, such as 0.30000000000000004
function Numbers.Format(value : number, step : number?) : string
    local DisplayStep = step or DISPLAY_STEP

    return ("%.10g"):format(math.round(value / DisplayStep) * DisplayStep + 0)
end

-- Nil for anything that isn't a usable number. tonumber also reads "nan", which isn't equal to itself, and "inf".
function Numbers.Parse(text : string) : number?
    local Number = tonumber(text)

    if Number == nil or Number ~= Number or math.abs(Number) == math.huge then
        return nil
    end

    return Number
end

function Numbers.Fit(value : number, min : number, max : number, step : number?) : number
    local SnappedValue = if step then tonumber(Numbers.Format(value, step)) :: number else value

    return math.clamp(SnappedValue, min, max)
end

return Numbers