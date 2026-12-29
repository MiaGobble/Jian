-- Shared by the color and curve points. Points are never edited in place, so a state always sees a new table.

local TimedPoints = {}

-- Types
export type TimedPoint = {
    Time : number,
    [string] : any,
}

-- Constants
const TIME_GAP = 0.001

TimedPoints.MAXIMUM_POINTS = 20

local function IsEarlier(left : TimedPoint, right : TimedPoint) : boolean
    return left.Time < right.Time
end

function TimedPoints.Sort(points : {any}) : {any}
    local Sorted = table.clone(points)
    table.sort(Sorted, IsEarlier)

    return Sorted
end

function TimedPoints.Insert(points : {any}, point : TimedPoint) : ({any}, number)
    local NewPoint = table.clone(point)
    NewPoint.Time = math.clamp(point.Time, TIME_GAP, 1 - TIME_GAP)

    local NewPoints = table.clone(points)
    table.insert(NewPoints, NewPoint)
    table.sort(NewPoints, IsEarlier)

    return NewPoints, table.find(NewPoints, NewPoint) :: number
end

function TimedPoints.Remove(points : {any}, index : number) : {any}
    local NewPoints = table.clone(points)
    table.remove(NewPoints, index)

    return NewPoints
end

function TimedPoints.Change(points : {any}, index : number, changes : {[string] : any}) : {any}
    local NewPoint = table.clone(points[index])

    for key, value in changes do
        NewPoint[key] = value
    end

    local NewPoints = table.clone(points)
    NewPoints[index] = NewPoint

    return NewPoints
end

-- The first and last points stay at 0 and 1, and the rest can't pass their neighbors
function TimedPoints.ClampTime(points : {any}, index : number, time : number) : number
    if index == 1 then
        return 0
    elseif index == #points then
        return 1
    end

    local Earliest = points[index - 1].Time + TIME_GAP
    local Latest = points[index + 1].Time - TIME_GAP

    if Earliest > Latest then
        return points[index].Time
    end

    return math.clamp(time, Earliest, Latest)
end

return TimedPoints