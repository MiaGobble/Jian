-- Constants
const TRACK_RIGHT_INSET = 96

-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local Drag = require(Modules.Drag)
local Numbers = require(Modules.Numbers)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local NumberInput = require(script.Parent.NumberInput)
local Text = require(script.Parent.Text)

AssertStructure(Plugin, Seam)

--[=[
    @interface SliderProperties
    .Value Value<number>? -- The number. Defaults to a new value of `Min`.
    .Min number? -- Left end of the slider. Defaults to 0.
    .Max number? -- Right end of the slider. Defaults to 1.
    .Step number? -- Rounds input to a multiple of this
    .Title (string | State<string>)? -- Text above the slider
    .AllowOutOfRangeText boolean? -- Lets typed numbers go past `Min` and `Max`. Defaults to `false`.
    .Active (boolean | State<boolean>)? -- Whether the slider can be changed. Defaults to `true`.
]=]

--[=[
    Creates a slider with a title, its range, and a [NumberInput] for typing an exact number. Other properties go to the outer `Frame`.

    ```lua
    local Speed = Scope:Value(16)

    Scope:Slider({
        Title = "Speed",
        Value = Speed,
        Min = 0,
        Max = 100,
        Step = 1,
    })
    ```

    @param scope Scope
    @param properties SliderProperties
    @return Frame
]=]
return function(scope : any, properties : {[any] : any}) : Frame
    local IsActive = if properties.Active == nil then true else properties.Active
    local Min = properties.Min or 0
    local Max = properties.Max or 1
    local Step = properties.Step
    local Value = properties.Value or scope:Value(Min)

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
            }),
        },
    })

    local TrackDrag = Drag.new(scope, Track, function(localPosition : Vector2)
        local Alpha = math.clamp(localPosition.X / math.max(Track.AbsoluteSize.X, 1), 0, 1)

        Value:Set(Numbers.Fit(Min + (Max - Min) * Alpha, Min, Max, Step))
    end)

    Seam.New(Track, {
        [Seam.OnEvent "InputBegan"] = function(input : InputObject)
            if input.UserInputType == Enum.UserInputType.MouseButton1 and Seam.GetValue(IsActive) then
                TrackDrag:Start(input)
            end
        end,
    })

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
                Text = Numbers.Format(Min, Step),
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
                Active = false,
            }),

            Text(scope, {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -TRACK_RIGHT_INSET, 0, 40),
                Size = UDim2.fromOffset(56, 14),
                AutomaticSize = Enum.AutomaticSize.None,
                Text = Numbers.Format(Max, Step),
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Right,
                Active = false,
            }),

            NumberInput(scope, {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, 0, 0, 13),
                Size = UDim2.fromOffset(88, 30),
                Value = Value,
                Min = if properties.AllowOutOfRangeText then nil else Min,
                Max = if properties.AllowOutOfRangeText then nil else Max,
                Step = Step,
                Active = IsActive,
            }),
        },
    })

    return Seam.New(Frame, Seam.Strip(properties, {"Active", "Min", "Max", "Step", "Value", "Title", "AllowOutOfRangeText"}))
end