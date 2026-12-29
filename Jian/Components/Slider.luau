-- Constants
const TRACK_RIGHT_INSET = 96
const DISPLAY_STEP = 0.01

-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local Drag = require(Modules.Drag)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local Text = require(script.Parent.Text)
local TextBox = require(script.Parent.TextBox)

-- Ten digits hides float noise, such as 0.30000000000000004
local function FormatNumber(value : number, step : number?) : string
    local DisplayStep = step or DISPLAY_STEP

    return ("%.10g"):format(math.round(value / DisplayStep) * DisplayStep + 0)
end

local function SnapToStep(value : number, step : number?) : number
    if step == nil then
        return value
    end

    return tonumber(FormatNumber(value, step)) :: number
end

AssertStructure(Plugin, Seam)

return function(scope : any, properties : {[any] : any}) : Frame
    local IsActive = if properties.Active == nil then true else properties.Active
    local Min = properties.Min or 0
    local Max = properties.Max or 1
    local Step = properties.Step
    local Value = properties.Value or scope:Value(Min)
    local ValueText = scope:Value(FormatNumber(Value:Get(), Step))

    local Track = scope:New("TextButton", {
        Position = UDim2.fromOffset(0, 20),
        Size = UDim2.new(1, -TRACK_RIGHT_INSET, 0, 16),
        BackgroundColor3 = Styles.TrackColor,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Active = IsActive,
        Interactable = IsActive,

        [Seam.Children] = {
            scope:New("UICorner", {
                CornerRadius = UDim.new(0, Styles.CornerRadius),
            }),

            scope:New("UIStroke", {
                Color = Styles.PanelStrokeColor,
                Thickness = Styles.StrokeThickness,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            }),

            scope:New("Frame", {
                BorderSizePixel = 0,

                Size = scope:Computed(function(use)
                    return UDim2.fromScale(math.clamp((use(Value) - Min) / (Max - Min), 0, 1), 1)
                end),

                BackgroundColor3 = scope:Match(IsActive, {
                    [true] = Styles.AccentColor,
                    [false] = Styles.AccentColorInactive,
                }),

                [Seam.Children] = {
                    scope:New("UICorner", {
                        CornerRadius = UDim.new(0, Styles.CornerRadius),
                    }),
                },
            }),
        },
    })

    local TrackDrag = Drag.new(scope, Track, function(localPosition : Vector2)
        local Alpha = math.clamp(localPosition.X / math.max(Track.AbsoluteSize.X, 1), 0, 1)

        Value:Set(math.clamp(SnapToStep(Min + (Max - Min) * Alpha, Step), Min, Max))
    end)

    Seam.New(Track, {
        [Seam.OnEvent "InputBegan"] = function(input : InputObject)
            if input.UserInputType == Enum.UserInputType.MouseButton1 and Seam.GetValue(IsActive) then
                TrackDrag:Start(input)
            end
        end,
    })

    scope:OnChanged(Value, function()
        ValueText:Set(FormatNumber(Value:Get(), Step))
    end)

    local Frame = scope:New("Frame", {
        Size = UDim2.new(1, 0, 0, 58),
        BackgroundTransparency = 1,

        [Seam.Children] = {
            Track,

            Text(scope, {
                Size = UDim2.new(1, -TRACK_RIGHT_INSET, 0, 16),
                AutomaticSize = Enum.AutomaticSize.None,
                Text = properties.Title or "",
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                Active = IsActive,
            }),

            Text(scope, {
                Position = UDim2.fromOffset(0, 40),
                Size = UDim2.fromOffset(56, 14),
                AutomaticSize = Enum.AutomaticSize.None,
                Text = FormatNumber(Min, Step),
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
                Active = false,
            }),

            Text(scope, {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -TRACK_RIGHT_INSET, 0, 40),
                Size = UDim2.fromOffset(56, 14),
                AutomaticSize = Enum.AutomaticSize.None,
                Text = FormatNumber(Max, Step),
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Right,
                Active = false,
            }),

            TextBox(scope, {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, 0, 0, 13),
                Size = UDim2.fromOffset(88, 30),
                Value = ValueText,
                Active = IsActive,

                [Seam.OnEvent "FocusLost"] = function()
                    local TypedValue = tonumber(ValueText:Get())

                    -- tonumber reads "nan", which is the only number that isn't equal to itself
                    if TypedValue and TypedValue == TypedValue then
                        local SnappedValue = SnapToStep(TypedValue, Step)

                        Value:Set(if properties.AllowOutOfRangeText then SnappedValue else math.clamp(SnappedValue, Min, Max))
                    end

                    ValueText:Set(FormatNumber(Value:Get(), Step))
                end,
            }),
        },
    })

    return Seam.New(Frame, Seam.Strip(properties, {"Active", "Min", "Max", "Step", "Value", "Title", "AllowOutOfRangeText"}))
end