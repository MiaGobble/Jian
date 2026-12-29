local ColorPoints = {}

-- Types
export type ColorPoint = {
    Time : number,
    L : number,
    A : number,
    B : number,
}

-- Constants
const MAXIMUM_KEYPOINTS = 20
const SAME_TIME_DISTANCE = 0.000001

-- Imports
local Oklab = require(script.Parent.Oklab)
local TimedPoints = require(script.Parent.TimedPoints)

local function ToVector(point : ColorPoint) : Vector3
    return Vector3.new(point.L, point.A, point.B)
end

local function AddTime(times : {number}, time : number)
    local ClampedTime = math.clamp(time, 0, 1)

    for _, existingTime in times do
        if math.abs(existingTime - ClampedTime) < SAME_TIME_DISTANCE then
            return
        end
    end

    table.insert(times, ClampedTime)
end

local function GetLargestGapMiddle(sortedTimes : {number}) : number
    local LargestGap = 0
    local Middle = 0

    for index = 1, #sortedTimes - 1 do
        local Gap = sortedTimes[index + 1] - sortedTimes[index]

        if Gap > LargestGap then
            LargestGap = Gap
            Middle = sortedTimes[index] + Gap / 2
        end
    end

    return Middle
end

function ColorPoints.FromColor3(color : Color3, time : number) : ColorPoint
    local Value = Oklab.ToOklab(color)

    return {
        Time = math.clamp(time, 0, 1),
        L = Value.X,
        A = Value.Y,
        B = Value.Z,
    }
end

function ColorPoints.ToColor3(point : ColorPoint) : Color3
    return Oklab.FromOklab(ToVector(point))
end

function ColorPoints.FromColorSequence(sequence : ColorSequence) : {ColorPoint}
    local Points = {}

    for _, keypoint in sequence.Keypoints do
        table.insert(Points, ColorPoints.FromColor3(keypoint.Value, keypoint.Time))
    end

    return Points
end

-- The Oklab value at a time, as a new point. Points must be sorted.
function ColorPoints.Interpolate(points : {ColorPoint}, time : number) : ColorPoint
    local Value = ToVector(if time <= points[1].Time then points[1] else points[#points])

    for index = 1, #points - 1 do
        local Start = points[index]
        local Finish = points[index + 1]

        if time > Start.Time and time <= Finish.Time then
            Value = ToVector(Start):Lerp(ToVector(Finish), (time - Start.Time) / (Finish.Time - Start.Time))
            break
        end
    end

    return {
        Time = time,
        L = Value.X,
        A = Value.Y,
        B = Value.Z,
    }
end

-- Keeps every point, then spends the keypoints left on the widest gaps so Roblox's RGB blending stays close to Oklab
function ColorPoints.ToColorSequence(points : {ColorPoint}) : ColorSequence
    if #points == 0 then
        return ColorSequence.new(Color3.new(1, 1, 1))
    end

    local Sorted = TimedPoints.Sort(points)
    local Times = {}

    for _, point in Sorted do
        AddTime(Times, point.Time)
    end

    AddTime(Times, 0)
    AddTime(Times, 1)
    table.sort(Times)

    while #Times < MAXIMUM_KEYPOINTS do
        table.insert(Times, GetLargestGapMiddle(Times))
        table.sort(Times)
    end

    local Keypoints = {}

    for _, time in Times do
        table.insert(Keypoints, ColorSequenceKeypoint.new(time, ColorPoints.ToColor3(ColorPoints.Interpolate(Sorted, time))))
    end

    return ColorSequence.new(Keypoints)
end

return ColorPoints