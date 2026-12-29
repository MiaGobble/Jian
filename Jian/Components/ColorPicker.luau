-- Constants
const SLIDER_WIDTH = 18
const SLIDER_GAP = 8
const LABEL_HEIGHT = 28
const HUE_SEQUENCE = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
    ColorSequenceKeypoint.new(1 / 6, Color3.fromRGB(255, 255, 0)),
    ColorSequenceKeypoint.new(2 / 6, Color3.fromRGB(0, 255, 0)),
    ColorSequenceKeypoint.new(3 / 6, Color3.fromRGB(0, 255, 255)),
    ColorSequenceKeypoint.new(4 / 6, Color3.fromRGB(0, 0, 255)),
    ColorSequenceKeypoint.new(5 / 6, Color3.fromRGB(255, 0, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
})

-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local Drag = require(Modules.Drag)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local Text = require(script.Parent.Text)

local function ToColor3(hsv : Vector3) : Color3
    return Color3.fromHSV(hsv.X, hsv.Y, hsv.Z)
end

-- A rounded button that drags. onMoved gets the mouse position from 0 to 1 on each axis.
local function CreateDragArea(scope : any, isActive : any, onMoved : (alpha : Vector2) -> (), properties : {[any] : any}) : TextButton
    local Area = scope:New("TextButton", {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Active = isActive,
        Interactable = isActive,

        [Seam.Children] = {
            scope:New("UIStroke", {
                Color = Styles.PanelStrokeColor,
                Thickness = Styles.StrokeThickness,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            }),
        },
    })

    local AreaDrag = Drag.new(scope, Area, function(localPosition : Vector2)
        onMoved((localPosition / Area.AbsoluteSize:Max(Vector2.one)):Max(Vector2.zero):Min(Vector2.one))
    end)

    Seam.New(Area, {
        [Seam.OnEvent "InputBegan"] = function(input : InputObject)
            if input.UserInputType == Enum.UserInputType.MouseButton1 and Seam.GetValue(isActive) then
                AreaDrag:Start(input)
            end
        end,
    })

    return Seam.New(Area, properties)
end

AssertStructure(Plugin, Seam)

--[=[
    @interface ColorPickerProperties
    .Value Value<Color3>? -- The color. Defaults to a new value of white.
    .Active (boolean | State<boolean>)? -- Whether the color can be changed. Defaults to `true`.
]=]

--[=[
    Creates a color picker with an area for hue and saturation, a slider for brightness, and the HSV numbers as text. Other properties go to the outer `Frame`.

    @param scope Scope
    @param properties ColorPickerProperties
    @return Frame
]=]
return function(scope : any, properties : {[any] : any}) : Frame
    local IsActive = if properties.Active == nil then true else properties.Active
    local Value = properties.Value or scope:Value(Color3.new(1, 1, 1))
    local Hsv = scope:Value(Vector3.new(Value:Get():ToHSV())) -- Kept apart from Value, because black and grays have no hue to read back

    scope:OnChanged(Hsv, function()
        Value:Set(ToColor3(Hsv:Get()))
    end)

    scope:OnChanged(Value, function()
        if Value:Get() ~= ToColor3(Hsv:Get()) then
            Hsv:Set(Vector3.new(Value:Get():ToHSV()))
        end
    end)

    local Frame = scope:New("Frame", {
        Size = UDim2.new(1, 0, 0, 198),
        BackgroundTransparency = 1,

        [Seam.Children] = {
            CreateDragArea(scope, IsActive, function(alpha : Vector2)
                Hsv:Set(Vector3.new(alpha.X, alpha.Y, Hsv:Get().Z))
            end, {
                Size = UDim2.new(1, -SLIDER_WIDTH - SLIDER_GAP, 1, -LABEL_HEIGHT),

                [Seam.Children] = {
                    scope:New("UIGradient", {
                        Color = HUE_SEQUENCE,
                    }),

                    scope:New("Frame", {
                        Size = UDim2.fromScale(1, 1),
                        BackgroundColor3 = Color3.new(1, 1, 1),
                        BorderSizePixel = 0,

                        [Seam.Children] = {
                            scope:New("UIGradient", {
                                Transparency = NumberSequence.new(0, 1),
                                Rotation = 90,
                            }),
                        },
                    }),

                    scope:New("Frame", {
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Size = UDim2.fromOffset(10, 10),
                        BackgroundColor3 = Color3.new(1, 1, 1),
                        BorderSizePixel = 0,
                        ZIndex = 2,

                        Position = scope:Computed(function(use)
                            return UDim2.fromScale(use(Hsv).X, use(Hsv).Y)
                        end),

                        [Seam.Children] = {
                            scope:New("UIStroke", {
                                Color = Color3.new(0, 0, 0),
                                Thickness = Styles.StrokeThickness,
                            }),
                        },
                    }),
                },
            }),

            CreateDragArea(scope, IsActive, function(alpha : Vector2)
                Hsv:Set(Vector3.new(Hsv:Get().X, Hsv:Get().Y, 1 - alpha.Y))
            end, {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.new(0, SLIDER_WIDTH, 1, -LABEL_HEIGHT),

                [Seam.Children] = {
                    scope:New("UIGradient", {
                        Rotation = 90,

                        Color = scope:Computed(function(use)
                            return ColorSequence.new(Color3.fromHSV(use(Hsv).X, use(Hsv).Y, 1), Color3.new(0, 0, 0))
                        end),
                    }),

                    scope:New("Frame", {
                        AnchorPoint = Vector2.new(0, 0.5),
                        Size = UDim2.new(1, 0, 0, 2),
                        BackgroundColor3 = Color3.new(1, 1, 1),
                        BorderSizePixel = 0,

                        Position = scope:Computed(function(use)
                            return UDim2.fromScale(0, 1 - use(Hsv).Z)
                        end),

                        [Seam.Children] = {
                            scope:New("UIStroke", {
                                Color = Color3.new(0, 0, 0),
                                Thickness = Styles.StrokeThickness,
                            }),
                        },
                    }),
                },
            }),

            Text(scope, {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.fromScale(0, 1),
                Size = UDim2.new(1, 0, 0, 18),
                AutomaticSize = Enum.AutomaticSize.None,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                Active = IsActive,

                Text = scope:Computed(function(use)
                    local Current = use(Hsv)

                    return ("HSV(%d, %d%%, %d%%)"):format(math.round(Current.X * 360), math.round(Current.Y * 100), math.round(Current.Z * 100))
                end),
            }),
        },
    })

    return Seam.New(Frame, Seam.Strip(properties, {"Active", "Value"}))
end