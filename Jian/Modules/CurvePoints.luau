local CurvePoints = {}

-- Types
export type CurvePoint = {
    Time : number,
    Value : number,
    InHandleX : number,
    InHandleY : number,
    OutHandleX : number,
    OutHandleY : number,
}

-- Constants
const MAXIMUM_KEYPOINTS = 20
const DEFAULT_HANDLE_LENGTH = 0.2

-- Imports
local TimedPoints = require(script.Parent.TimedPoints)

local function GetCubic(start : number, startHandle : number, finishHandle : number, finish : number, alpha : number) : number
    local Remaining = 1 - alpha

    return start * Remaining ^ 3 + 3 * startHandle * Remaining ^ 2 * alpha + 3 * finishHandle * Remaining * alpha ^ 2 + finish * alpha ^ 3
end

local function SampleSegment(start : CurvePoint, finish : CurvePoint, alpha : number) : {Time : number, Value : number}
    return {
        Time = GetCubic(start.Time, start.Time + start.OutHandleX, finish.Time + finish.InHandleX, finish.Time, alpha),
        Value = GetCubic(start.Value, start.Value + start.OutHandleY, finish.Value + finish.InHandleY, finish.Value, alpha),
    }
end

-- Splits the keypoints evenly between segments, so every point lands exactly on one
local function SampleCurve(points : {CurvePoint}) : {any}
    local SegmentCount = #points - 1
    local Steps = (MAXIMUM_KEYPOINTS - 1) // SegmentCount
    local ExtraSteps = (MAXIMUM_KEYPOINTS - 1) % SegmentCount
    local Samples = {}

    for index = 1, SegmentCount do
        local SegmentSteps = math.max(Steps + (if index <= ExtraSteps then 1 else 0), 1)

        for step = 0, SegmentSteps - 1 do
            table.insert(Samples, SampleSegment(points[index], points[index + 1], step / SegmentSteps))
        end
    end

    return TimedPoints.Sort(Samples)
end

-- Sorted copies with every handle filled in. InHandle and OutHandle are the fields older curves used.
function CurvePoints.Normalize(points : {any}) : {CurvePoint}
    local Normalized = {}

    for _, point in points do
        table.insert(Normalized, {
            Time = math.clamp(point.Time, 0, 1),
            Value = math.clamp(point.Value, 0, 1),
            InHandleX = point.InHandleX or point.InHandle or -DEFAULT_HANDLE_LENGTH,
            InHandleY = point.InHandleY or 0,
            OutHandleX = point.OutHandleX or point.OutHandle or DEFAULT_HANDLE_LENGTH,
            OutHandleY = point.OutHandleY or 0,
        })
    end

    return TimedPoints.Sort(Normalized)
end

-- Returns points with values from 0 to 1, and the min and max they were scaled from. Handles are zero, which keeps the lines straight.
function CurvePoints.FromNumberSequence(sequence : NumberSequence) : ({CurvePoint}, number, number)
    local Min = math.huge
    local Max = -math.huge

    for _, keypoint in sequence.Keypoints do
        Min = math.min(Min, keypoint.Value)
        Max = math.max(Max, keypoint.Value)
    end

    if Max <= Min then
        Max = Min + 1
    end

    local Points = {}

    for _, keypoint in sequence.Keypoints do
        table.insert(Points, {
            Time = keypoint.Time,
            Value = (keypoint.Value - Min) / (Max - Min),
            InHandleX = 0,
            InHandleY = 0,
            OutHandleX = 0,
            OutHandleY = 0,
        })
    end

    return Points, Min, Max
end

function CurvePoints.ToNumberSequence(points : {any}, min : number, max : number) : NumberSequence
    if #points < 2 then
        return NumberSequence.new(min + (max - min) * (if points[1] then points[1].Value else 0))
    end

    local Normalized = CurvePoints.Normalize(points)
    local Samples = {{Time = 0, Value = Normalized[1].Value}}

    -- Handles can push samples past the ends or on top of each other
    for _, sample in SampleCurve(Normalized) do
        if sample.Time > Samples[#Samples].Time and sample.Time < 1 then
            table.insert(Samples, sample)
        end
    end

    table.insert(Samples, {Time = 1, Value = Normalized[#Normalized].Value})

    local KeypointCount = math.min(#Samples, MAXIMUM_KEYPOINTS)
    local Keypoints = {}

    for index = 0, KeypointCount - 1 do
        local Sample = Samples[index * (#Samples - 1) // (KeypointCount - 1) + 1]

        table.insert(Keypoints, NumberSequenceKeypoint.new(Sample.Time, min + (max - min) * math.clamp(Sample.Value, 0, 1)))
    end

    return NumberSequence.new(Keypoints)
end

return CurvePoints