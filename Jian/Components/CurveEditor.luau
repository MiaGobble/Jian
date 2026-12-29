-- Constants
const PADDING = 8
const GRID_STEPS = 4
const CONTROL_DISTANCE = 12
const NEW_HANDLE_LENGTH = 0.12
const DOUBLE_CLICK_TIME = 0.35
const DOUBLE_CLICK_DISTANCE = 4
const HANDLE_SIDES = {"In", "Out"}

-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local CurvePoints = require(Modules.CurvePoints)
local Drag = require(Modules.Drag)
local TimedPoints = require(Modules.TimedPoints)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local Text = require(script.Parent.Text)

-- Where a point, or the end of one of its handles, sits on the plot. X is time and Y is value, both from 0 to 1.
local function GetControlPosition(point : any, side : string?) : Vector2
    if side == nil then
        return Vector2.new(point.Time, point.Value)
    end

    return Vector2.new(math.clamp(point.Time + point[side .. "HandleX"], 0, 1), math.clamp(point.Value + point[side .. "HandleY"], 0, 1))
end

local function ToPlotPosition(control : Vector2) : UDim2
    return UDim2.fromScale(control.X, 1 - control.Y)
end

local function HasHandle(side : string, index : number, pointCount : number) : boolean
    if side == "In" then
        return index > 1
    end

    return index < pointCount
end

local function GetPathPoints(points : {any}) : {Path2DControlPoint}
    local PathPoints = {}

    for _, point in points do
        table.insert(PathPoints, Path2DControlPoint.new(
            ToPlotPosition(GetControlPosition(point)),
            UDim2.fromScale(point.InHandleX, -point.InHandleY),
            UDim2.fromScale(point.OutHandleX, -point.OutHandleY)
        ))
    end

    return PathPoints
end

local function IsNearControl(editor : {[string] : any}, mouseControl : Vector2) : boolean
    local Points = editor.SortedPoints:Get()
    local PlotSize = editor.Plot.AbsoluteSize

    for index, point in Points do
        if ((GetControlPosition(point) - mouseControl) * PlotSize).Magnitude <= CONTROL_DISTANCE then
            return true
        end

        for _, side in HANDLE_SIDES do
            if HasHandle(side, index, #Points) and ((GetControlPosition(point, side) - mouseControl) * PlotSize).Magnitude <= CONTROL_DISTANCE then
                return true
            end
        end
    end

    return false
end

local function InsertPoint(editor : {[string] : any})
    local Alpha = Drag.GetLocalMousePosition(editor.Plot) / editor.Plot.AbsoluteSize:Max(Vector2.one)
    local MouseControl = Vector2.new(math.clamp(Alpha.X, 0, 1), math.clamp(1 - Alpha.Y, 0, 1))
    local Points = editor.SortedPoints:Get()

    if #Points >= TimedPoints.MAXIMUM_POINTS or IsNearControl(editor, MouseControl) then
        return
    end

    editor.Points:Set((TimedPoints.Insert(Points, {
        Time = MouseControl.X,
        Value = MouseControl.Y,
        InHandleX = -NEW_HANDLE_LENGTH,
        InHandleY = 0,
        OutHandleX = NEW_HANDLE_LENGTH,
        OutHandleY = 0,
    })))
end

local function RemovePoint(editor : {[string] : any}, index : number)
    local Points = editor.SortedPoints:Get()

    if index > 1 and index < #Points then
        editor.Points:Set(TimedPoints.Remove(Points, index))
    end
end

local function IsSharp(point : any, index : number, pointCount : number) : boolean
    for _, side in HANDLE_SIDES do
        if HasHandle(side, index, pointCount) and (point[side .. "HandleX"] ~= 0 or point[side .. "HandleY"] ~= 0) then
            return false
        end
    end

    return true
end

-- A third of the gap at most, so handles of close points can't cross
local function GetSmoothLength(point : any, neighbor : any?) : number
    if neighbor == nil then
        return 0
    end

    return math.min(math.abs(neighbor.Time - point.Time) / 3, NEW_HANDLE_LENGTH)
end

-- Zero-length handles sit under their point, so this is how a sharp point gets handles to grab
local function ToggleSmooth(editor : {[string] : any}, index : number)
    local Points = editor.SortedPoints:Get()
    local Point = Points[index]
    local IsSmoothing = IsSharp(Point, index, #Points)

    editor.Points:Set(TimedPoints.Change(Points, index, {
        InHandleX = if IsSmoothing then -GetSmoothLength(Point, Points[index - 1]) else 0,
        InHandleY = 0,
        OutHandleX = if IsSmoothing then GetSmoothLength(Point, Points[index + 1]) else 0,
        OutHandleY = 0,
    }))
end

local function MoveControl(editor : {[string] : any}, mousePosition : Vector2)
    local Grab = editor.Grab

    -- Stops if the editor is turned off, or something else changes the points mid-drag
    if not Seam.GetValue(editor.IsActive) or editor.Points:Get() ~= Grab.Points then
        editor.Drag:Stop()
        return
    end

    local Points = editor.SortedPoints:Get()
    local Point = Points[Grab.Index]
    local Side = Grab.Side
    local Distance = (mousePosition - Grab.MousePosition) / editor.Plot.AbsoluteSize:Max(Vector2.one)
    local Time = math.clamp(Grab.Control.X + Distance.X, 0, 1)
    local Value = math.clamp(Grab.Control.Y - Distance.Y, 0, 1)

    Grab.Points = TimedPoints.Change(Points, Grab.Index, if Side then {
        [Side .. "HandleX"] = Time - Point.Time,
        [Side .. "HandleY"] = Value - Point.Value,
    } else {
        Time = TimedPoints.ClampTime(Points, Grab.Index, Time),
        Value = Value,
    })

    editor.Points:Set(Grab.Points)
end

local function GrabControl(editor : {[string] : any}, index : number, side : string?, input : InputObject)
    editor.Grab = {
        Index = index,
        Side = side,
        Control = GetControlPosition(editor.SortedPoints:Get()[index], side),
        MousePosition = Drag.GetLocalMousePosition(editor.Frame),
        Points = editor.Points:Get(),
    }

    editor.Drag:Start(input)
end

local function PressPoint(editor : {[string] : any}, index : number, input : InputObject)
    local LastPress = editor.LastPress
    local MousePosition = Drag.GetLocalMousePosition(editor.Frame)

    if LastPress and LastPress.Index == index and os.clock() - LastPress.Time <= DOUBLE_CLICK_TIME and (MousePosition - LastPress.MousePosition).Magnitude <= DOUBLE_CLICK_DISTANCE then
        editor.LastPress = nil
        editor.Drag:Stop()
        ToggleSmooth(editor, index)
        return
    end

    editor.LastPress = {
        Index = index,
        Time = os.clock(),
        MousePosition = MousePosition,
    }

    GrabControl(editor, index, nil, input)
end

-- An invisible button with a smaller dot in the middle, so the dots are easy to hit
local function CreateDot(scope : any, editor : {[string] : any}, dotSize : number, color : Color3, properties : {[any] : any}) : TextButton
    local Dot = scope:New("TextButton", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(16, 16),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        Active = editor.IsActive,

        [Seam.Children] = {
            scope:New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(dotSize, dotSize),
                BackgroundColor3 = color,
                BorderSizePixel = 0,
                ZIndex = properties.ZIndex,
            }),
        },
    })

    return Seam.New(Dot, properties)
end

local function CreateHandle(scope : any, editor : {[string] : any}, side : string, index : number, point : any) : {Instance}
    local IsVisible = scope:Computed(function(use)
        return HasHandle(side, index, #use(editor.SortedPoints))
    end)

    local Line = scope:New("Path2D", {
        Color3 = Styles.TextColorInactive,
        Thickness = 1,
        Visible = IsVisible,
        ZIndex = 2,
    })

    scope:Effect(function(use)
        Line:SetControlPoints({
            Path2DControlPoint.new(ToPlotPosition(GetControlPosition(use(point)))),
            Path2DControlPoint.new(ToPlotPosition(GetControlPosition(use(point), side))),
        })
    end)

    return {
        Line,

        CreateDot(scope, editor, 7, Styles.TextColorInactive, {
            Visible = IsVisible,
            ZIndex = 4,

            Position = scope:Computed(function(use)
                return ToPlotPosition(GetControlPosition(use(point), side))
            end),

            [Seam.OnEvent "InputBegan"] = function(input : InputObject)
                if input.UserInputType == Enum.UserInputType.MouseButton1 and Seam.GetValue(editor.IsActive) then
                    GrabControl(editor, index, side, input)
                end
            end,
        }),
    }
end

local function CreatePoint(scope : any, editor : {[string] : any}, index : number, firstPoint : any) : {any}
    local Point = scope:Computed(function(use)
        return use(editor.SortedPoints)[index] or firstPoint
    end)

    return {
        CreateHandle(scope, editor, "In", index, Point),
        CreateHandle(scope, editor, "Out", index, Point),

        CreateDot(scope, editor, 10, Styles.TextColor, {
            ZIndex = 5,

            Position = scope:Computed(function(use)
                return ToPlotPosition(GetControlPosition(use(Point)))
            end),

            [Seam.OnEvent "InputBegan"] = function(input : InputObject)
                if not Seam.GetValue(editor.IsActive) then
                    return
                end

                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    PressPoint(editor, index, input)
                elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
                    RemovePoint(editor, index)
                end
            end,
        }),
    }
end

local function CreateGridLabel(scope : any, alpha : number, anchorPoint : Vector2, alignment : Enum.TextXAlignment) : TextLabel
    return Text(scope, {
        AnchorPoint = anchorPoint,
        Position = UDim2.fromScale(anchorPoint.X, anchorPoint.Y),
        Size = UDim2.fromOffset(28, 14),
        AutomaticSize = Enum.AutomaticSize.None,
        Text = ("%.2f"):format(alpha),
        TextSize = 10,
        TextXAlignment = alignment,
        Active = false,
    })
end

local function CreateGrid(scope : any) : {Instance}
    local Grid = {}

    for step = 0, GRID_STEPS do
        local Alpha = step / GRID_STEPS

        table.insert(Grid, scope:New("Frame", {
            Position = UDim2.fromScale(Alpha, 0),
            Size = UDim2.new(0, 1, 1, 0),
            BackgroundColor3 = Styles.GraphGridColor,
            BorderSizePixel = 0,
        }))

        table.insert(Grid, scope:New("Frame", {
            Position = UDim2.fromScale(0, Alpha),
            Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = Styles.GraphGridColor,
            BorderSizePixel = 0,
        }))

        table.insert(Grid, CreateGridLabel(scope, Alpha, Vector2.new(0, 1 - Alpha), Enum.TextXAlignment.Left))

        -- The value label already shows the 0 in this corner
        if step > 0 then
            table.insert(Grid, CreateGridLabel(scope, Alpha, Vector2.new(Alpha, 1), if step == GRID_STEPS then Enum.TextXAlignment.Right else Enum.TextXAlignment.Center))
        end
    end

    return Grid
end

AssertStructure(Plugin, Seam)

--[=[
    @interface CurvePoint
    .Time number -- Horizontal position, from 0 to 1
    .Value number -- Vertical position, from 0 to 1
    .InHandleX number -- Time of the left handle, relative to the point
    .InHandleY number -- Value of the left handle, relative to the point
    .OutHandleX number -- Time of the right handle, relative to the point
    .OutHandleY number -- Value of the right handle, relative to the point
]=]

--[=[
    @interface CurveEditorProperties
    .Points Value<{CurvePoint}>? -- Points of the curve. Defaults to a new value that eases from 0 to 1.
    .Active (boolean | State<boolean>)? -- Whether points can be changed. Defaults to `true`.
]=]

--[=[
    Creates a graph for editing a curve with Bezier handles. Other properties go to the outer `Frame`.

    - Click an empty spot to add a point, up to 20
    - Drag a point or the end of a handle to move it
    - Double-click a point to switch it between sharp and smooth
    - Right-click a point to remove it

    The first and last points stay at the ends and can't be removed, but their values can change.

    Convert points with `Jian.CurvePoints.FromNumberSequence` and `Jian.CurvePoints.ToNumberSequence`. To change points from code, set `Points` to a new table instead of editing the current one.

    ```lua
    local CurvePoints, Min, Max = Jian.CurvePoints.FromNumberSequence(Emitter.Size)
    local Points = Scope:Value(CurvePoints)

    Scope:CurveEditor({
        Points = Points,
    })

    Scope:OnChanged(Points, function()
        Emitter.Size = Jian.CurvePoints.ToNumberSequence(Points:Get(), Min, Max)
    end)
    ```

    @param scope Scope
    @param properties CurveEditorProperties
    @return Frame
]=]
return function(scope : any, properties : {[any] : any}) : Frame
    local IsActive = if properties.Active == nil then true else properties.Active

    local Points = properties.Points or scope:Value({
        {Time = 0, Value = 0, InHandleX = 0, InHandleY = 0, OutHandleX = 0.2, OutHandleY = 0},
        {Time = 1, Value = 1, InHandleX = -0.2, InHandleY = 0, OutHandleX = 0, OutHandleY = 0},
    })

    local SortedPoints = scope:Computed(function(use)
        return CurvePoints.Normalize(use(Points))
    end)

    local Editor : {[string] : any} = {
        IsActive = IsActive,
        Points = Points,
        SortedPoints = SortedPoints,
        Grab = nil,
        LastPress = nil,
    }

    local Curve = scope:New("Path2D", {
        Thickness = 2,
        ZIndex = 3,

        Color3 = scope:Match(IsActive, {
            [true] = Styles.AccentColor,
            [false] = Styles.AccentColorInactive,
        }),
    })

    scope:Effect(function(use)
        Curve:SetControlPoints(GetPathPoints(use(SortedPoints)))
    end)

    Editor.Plot = scope:New("Frame", {
        Position = UDim2.fromOffset(PADDING, PADDING),
        Size = UDim2.new(1, -PADDING * 2, 1, -PADDING * 2),
        BackgroundTransparency = 1,

        [Seam.Children] = {
            CreateGrid(scope),
            Curve,

            -- Points are kept by index, so the one being dragged is never rebuilt
            scope:ForPairs(SortedPoints, function(_, index : number, point : any, pointScope : any)
                return CreatePoint(pointScope, Editor, index, point)
            end, function()
                return true
            end),
        },
    })

    Editor.Frame = scope:New("Frame", {
        Size = UDim2.new(1, 0, 0, 200),
        BackgroundColor3 = Styles.GraphBackgroundColor,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Active = true,

        [Seam.Children] = {
            scope:New("UIStroke", {
                Color = Styles.PanelStrokeColor,
                Thickness = Styles.StrokeThickness,
            }),

            scope:New("TextButton", {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                Active = IsActive,
                ZIndex = 0,

                [Seam.OnEvent "InputBegan"] = function(input : InputObject)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 and Seam.GetValue(IsActive) then
                        InsertPoint(Editor)
                    end
                end,
            }),

            Editor.Plot,
        },
    })

    Editor.Drag = Drag.new(scope, Editor.Frame, function(localPosition : Vector2)
        MoveControl(Editor, localPosition)
    end)

    return Seam.New(Editor.Frame, Seam.Strip(properties, {"Active", "Points"}))
end