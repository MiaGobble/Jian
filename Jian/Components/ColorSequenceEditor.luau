-- Constants
const INSET = 10
const DRAG_THRESHOLD = 3
const SAME_POINT_DISTANCE = 0.008

-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local ColorPoints = require(Modules.ColorPoints)
local Drag = require(Modules.Drag)
local TimedPoints = require(Modules.TimedPoints)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil

local function EditPoint(editor : {[string] : any}, index : number?)
    if editor.OnEditPoint then
        editor.OnEditPoint(index)
    end
end

-- False once the editor is turned off, or something else changes the points mid-drag
local function CanDrag(editor : {[string] : any}) : boolean
    return editor.Grab ~= nil and Seam.GetValue(editor.IsActive) and editor.Points:Get() == editor.Grab.Points
end

local function InsertPoint(editor : {[string] : any}, time : number)
    local Points = editor.SortedPoints:Get()

    for index, point in Points do
        if math.abs(point.Time - time) < SAME_POINT_DISTANCE then
            editor.ActivePointIndex:Set(index)
            EditPoint(editor, nil)
            return
        end
    end

    if #Points >= TimedPoints.MAXIMUM_POINTS then
        return
    end

    local NewPoints, NewIndex = TimedPoints.Insert(Points, ColorPoints.Interpolate(Points, time))

    editor.Points:Set(NewPoints)
    editor.ActivePointIndex:Set(NewIndex)
    EditPoint(editor, nil)
end

local function RemovePoint(editor : {[string] : any}, index : number)
    local Points = editor.SortedPoints:Get()

    if index == 1 or index == #Points then
        return
    end

    editor.ActivePointIndex:Set(nil)
    editor.Points:Set(TimedPoints.Remove(Points, index))
    EditPoint(editor, nil)
end

local function MovePoint(editor : {[string] : any}, mouseX : number)
    if not CanDrag(editor) then
        editor.Grab = nil
        editor.Drag:Stop()
        return
    end

    local Grab = editor.Grab
    local Distance = mouseX - Grab.MouseX

    if not Grab.HasMoved then
        if math.abs(Distance) < DRAG_THRESHOLD then
            return
        end

        Grab.HasMoved = true
        EditPoint(editor, nil)
    end

    local Points = editor.SortedPoints:Get()
    local Time = Grab.Time + Distance / math.max(editor.Bar.AbsoluteSize.X, 1)

    Grab.Points = TimedPoints.Change(Points, Grab.Index, {Time = TimedPoints.ClampTime(Points, Grab.Index, Time)})
    editor.Points:Set(Grab.Points)
end

-- Letting go without dragging counts as a click, which opens the point
local function StopMoving(editor : {[string] : any})
    local Grab = editor.Grab
    local IsClick = CanDrag(editor) and not Grab.HasMoved

    editor.Grab = nil

    if IsClick then
        EditPoint(editor, Grab.Index)
    end
end

local function GrabPoint(editor : {[string] : any}, index : number, input : InputObject)
    editor.Drag:Stop()
    editor.ActivePointIndex:Set(index)

    editor.Grab = {
        Index = index,
        Time = editor.SortedPoints:Get()[index].Time,
        MouseX = Drag.GetLocalMousePosition(editor.Frame).X,
        Points = editor.Points:Get(),
        HasMoved = false,
    }

    editor.Drag:Start(input)
end

local function CreateMarker(scope : any, editor : {[string] : any}, index : number, firstPoint : any) : TextButton
    local Point = scope:Computed(function(use)
        return use(editor.SortedPoints)[index] or firstPoint
    end)

    local IsSelected = scope:Computed(function(use)
        return use(editor.ActivePointIndex) == index
    end)

    return scope:New("TextButton", {
        AnchorPoint = Vector2.new(0.5, 0),
        Size = UDim2.fromOffset(16, 16),
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Active = editor.IsActive,

        Position = scope:Computed(function(use)
            return UDim2.new(use(Point).Time, 0, 0, 46)
        end),

        BackgroundColor3 = scope:Computed(function(use)
            return ColorPoints.ToColor3(use(Point))
        end),

        [Seam.OnEvent "InputBegan"] = function(input : InputObject)
            if not Seam.GetValue(editor.IsActive) then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                GrabPoint(editor, index, input)
            elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
                RemovePoint(editor, index)
            end
        end,

        [Seam.Children] = {
            scope:New("UICorner", {
                CornerRadius = UDim.new(0, 3),
            }),

            scope:New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,

                Color = scope:Match(IsSelected, {
                    [true] = Styles.AccentColor,
                    [false] = Styles.TextColor,
                }),

                Thickness = scope:Match(IsSelected, {
                    [true] = 2,
                    [false] = 1,
                }),
            }),
        },
    })
end

AssertStructure(Plugin, Seam)

return function(scope : any, properties : {[any] : any}) : Frame
    local IsActive = if properties.Active == nil then true else properties.Active

    local Points = properties.Points or scope:Value({
        ColorPoints.FromColor3(Color3.new(1, 1, 1), 0),
        ColorPoints.FromColor3(Color3.new(1, 1, 1), 1),
    })

    local SortedPoints = scope:Computed(function(use)
        return TimedPoints.Sort(use(Points))
    end)

    local Bar = scope:New("TextButton", {
        Position = UDim2.fromOffset(INSET, INSET),
        Size = UDim2.new(1, -INSET * 2, 0, 30),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Active = IsActive,

        [Seam.Children] = {
            scope:New("UICorner", {
                CornerRadius = UDim.new(0, 4),
            }),

            scope:New("UIStroke", {
                Color = Styles.PanelStrokeColor,
                Thickness = Styles.StrokeThickness,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            }),

            scope:New("UIGradient", {
                Color = scope:Computed(function(use)
                    return ColorPoints.ToColorSequence(use(SortedPoints))
                end),
            }),
        },
    })

    local Editor : {[string] : any} = {
        IsActive = IsActive,
        Points = Points,
        SortedPoints = SortedPoints,
        ActivePointIndex = properties.ActivePointIndex or scope:Value(nil),
        OnEditPoint = properties.OnEditPoint,
        Bar = Bar,
        Grab = nil,
    }

    local Frame = scope:New("Frame", {
        Size = UDim2.new(1, 0, 0, 76),
        BackgroundColor3 = Styles.GraphBackgroundColor,
        BorderSizePixel = 0,
        Active = true,

        [Seam.Children] = {
            scope:New("UICorner", {
                CornerRadius = UDim.new(0, Styles.CornerRadius),
            }),

            scope:New("UIStroke", {
                Color = Styles.PanelStrokeColor,
                Thickness = Styles.StrokeThickness,
            }),

            Bar,

            scope:New("Frame", {
                Position = UDim2.fromOffset(INSET, 0),
                Size = UDim2.new(1, -INSET * 2, 1, 0),
                BackgroundTransparency = 1,
                ZIndex = 2,

                -- Markers are kept by index, so the one being dragged is never rebuilt
                [Seam.Children] = scope:ForPairs(SortedPoints, function(_, index : number, point : any, markerScope : any)
                    return CreateMarker(markerScope, Editor, index, point)
                end, function()
                    return true
                end),
            }),
        },
    })

    Editor.Frame = Frame

    Editor.Drag = Drag.new(scope, Frame, function(localPosition : Vector2)
        MovePoint(Editor, localPosition.X)
    end, function()
        StopMoving(Editor)
    end)

    Seam.New(Bar, {
        [Seam.OnEvent "InputBegan"] = function(input : InputObject)
            if input.UserInputType == Enum.UserInputType.MouseButton1 and Seam.GetValue(IsActive) then
                InsertPoint(Editor, math.clamp(Drag.GetLocalMousePosition(Bar).X / math.max(Bar.AbsoluteSize.X, 1), 0, 1))
            end
        end,
    })

    return Seam.New(Frame, Seam.Strip(properties, {"Active", "Points", "ActivePointIndex", "OnEditPoint"}))
end