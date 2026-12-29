-- Constants
const DEFAULT_DRAG_SPEED = 0.05

-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local Drag = require(Modules.Drag)
local Numbers = require(Modules.Numbers)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local ListLayout = require(script.Parent.ListLayout)
local TextBox = require(script.Parent.TextBox)

AssertStructure(Plugin, Seam)

--[=[
    @interface NumberInputProperties
    .Value Value<number>? -- The number. Defaults to a new value of 0, or the closest number in range.
    .Min number? -- Lowest number allowed. No limit by default.
    .Max number? -- Highest number allowed. No limit by default.
    .Step number? -- Rounds input to a multiple of this. Input isn't rounded by default, but the box shows at most three decimals.
    .DragSpeed number? -- Change per pixel dragged. Defaults to `Step`, or 0.05 without one.
    .Title (string | State<string>)? -- Text left of the box. Without it, there is nothing to drag.
    .Active (boolean | State<boolean>)? -- Whether the number can be changed. Defaults to `true`.
]=]

--[=[
    Creates a text box that only accepts numbers. Dragging its title left or right also changes the number. Other properties go to the outer `Frame`.

    Typed numbers apply when the box loses focus. Text that isn't a number changes back to the current value.

    @param scope Scope
    @param properties NumberInputProperties
    @return Frame
]=]
return function(scope : any, properties : {[any] : any}) : Frame
    local IsActive = if properties.Active == nil then true else properties.Active
    local Min = properties.Min or -math.huge
    local Max = properties.Max or math.huge
    local Step = properties.Step
    local DragSpeed = properties.DragSpeed or Step or DEFAULT_DRAG_SPEED
    local Value = properties.Value or scope:Value(math.clamp(0, Min, Max))
    local ValueText = scope:Value(Numbers.Format(Value:Get(), Step))
    local IsHovered = scope:Value(false)
    local GrabX = 0
    local GrabValue = 0

    local Title = scope:New("TextButton", {
        LayoutOrder = 1,
        Size = UDim2.fromScale(0, 1),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        FontFace = Styles.TextFont,
        TextSize = Styles.TextSize,
        Text = properties.Title or "",
        Visible = properties.Title ~= nil,
        AutoButtonColor = false,
        Active = IsActive,
        Interactable = IsActive,

        TextColor3 = scope:Match(scope:And(IsActive, IsHovered), {
            [true] = Styles.TextColor,
            [false] = Styles.TextColorInactive,
        }),

        [Seam.OnEvent "MouseEnter"] = function()
            IsHovered:Set(true)
        end,

        [Seam.OnEvent "MouseLeave"] = function()
            IsHovered:Set(false)
        end,
    })

    local TitleDrag = Drag.new(scope, Title, function(localPosition : Vector2)
        if localPosition.X ~= GrabX or Value:Get() ~= GrabValue then
            Value:Set(Numbers.Fit(GrabValue + (localPosition.X - GrabX) * DragSpeed, Min, Max, Step))
        end
    end)

    Seam.New(Title, {
        [Seam.OnEvent "InputBegan"] = function(input : InputObject)
            if input.UserInputType == Enum.UserInputType.MouseButton1 and Seam.GetValue(IsActive) then
                GrabX = Drag.GetLocalMousePosition(Title).X
                GrabValue = Value:Get()
                TitleDrag:Start(input)
            end
        end,
    })

    scope:OnChanged(Value, function()
        ValueText:Set(Numbers.Format(Value:Get(), Step))
    end)

    local Frame = scope:New("Frame", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundTransparency = 1,

        [Seam.Children] = {
            ListLayout(scope, {
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 6),
            }),

            Title,

            TextBox(scope, {
                LayoutOrder = 2,
                Size = UDim2.fromScale(0, 1),
                ClipsDescendants = true,
                Value = ValueText,
                PlaceholderText = "",
                Active = IsActive,

                [Seam.OnEvent "FocusLost"] = function()
                    local TypedValue = Numbers.Parse(ValueText:Get())

                    -- The text is rounded, so only text that was edited counts
                    if TypedValue and ValueText:Get() ~= Numbers.Format(Value:Get(), Step) then
                        Value:Set(Numbers.Fit(TypedValue, Min, Max, Step))
                    end

                    ValueText:Set(Numbers.Format(Value:Get(), Step))
                end,

                [Seam.Children] = {
                    scope:New("UIFlexItem", {
                        FlexMode = Enum.UIFlexMode.Fill,
                    }),
                },
            }),
        },
    })

    return Seam.New(Frame, Seam.Strip(properties, {"Active", "Value", "Min", "Max", "Step", "DragSpeed", "Title"}))
end