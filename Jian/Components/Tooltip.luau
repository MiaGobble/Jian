-- Constants
const SHOW_DELAY = 0.4
const MAX_WIDTH = 220
const GAP = 4
const Z_INDEX = 1100

-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local Text = require(script.Parent.Text)

-- Centered below the target, or above it when it doesn't fit there
local function GetPosition(target : GuiObject, host : any, size : Vector2) : UDim2
    local TargetPosition = target.AbsolutePosition - host.AbsolutePosition
    local PositionX = TargetPosition.X + (target.AbsoluteSize.X - size.X) / 2
    local BelowY = TargetPosition.Y + target.AbsoluteSize.Y + GAP
    local IsBelow = BelowY + size.Y <= host.AbsoluteSize.Y

    return UDim2.fromOffset(
        math.clamp(PositionX, GAP, math.max(host.AbsoluteSize.X - size.X - GAP, GAP)),
        if IsBelow then BelowY else TargetPosition.Y - size.Y - GAP
    )
end

-- Goes in the widget itself, so sections and scrolling lists don't clip it
local function Show(scope : any, target : GuiObject, properties : {[any] : any})
    local Host = target:FindFirstAncestorWhichIsA("LayerCollector")
    local LabelSize = scope:Value(Vector2.zero)

    if Host == nil then
        return
    end

    local Label = Text(scope, {
        Name = "Tooltip",
        Size = UDim2.fromOffset(0, 0),
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = Styles.TextBoxDefaultColor,
        BackgroundTransparency = 0,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = Z_INDEX,

        Position = scope:Computed(function(use)
            return GetPosition(target, Host, use(LabelSize))
        end),

        [Seam.FollowProperty "AbsoluteSize"] = LabelSize,

        [Seam.Children] = {
            scope:New("UIStroke", {
                Color = Styles.StrokeHoverColor,
                Thickness = Styles.StrokeThickness,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            }),

            scope:New("UISizeConstraint", {
                MaxSize = Vector2.new(MAX_WIDTH, math.huge),
            }),

            scope:New("UIPadding", {
                PaddingTop = UDim.new(0, 4),
                PaddingBottom = UDim.new(0, 4),
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
            }),
        },
    })

    Seam.New(Label, Seam.Strip(properties, {"Target"}))
    Label.Parent = Host
    LabelSize:Set(Label.AbsoluteSize)
end

AssertStructure(Plugin, Seam)

--[=[
    @interface TooltipProperties
    .Target GuiObject -- Object to hover
    .Text string | State<string> -- Text of the label
]=]

--[=[
    Shows a label near `Target` after it has been hovered for 0.4 seconds. Other properties, such as `Text`, go to the label's [Text].

    It returns nothing, because the label only exists while the target is hovered. [IconButton] has a `Tooltip` property that does this for you.

    ```lua
    Scope:Tooltip({
        Target = Button,
        Text = "Saves the preset",
    })
    ```

    @param scope Scope
    @param properties TooltipProperties
]=]
return function(scope : any, properties : {[any] : any})
    local Target = properties.Target
    local HoverScope = nil

    scope:AddObject(Target.MouseEnter:Connect(function()
        if HoverScope then
            HoverScope:Destroy()
        end

        local NewScope = scope:InnerScope()
        HoverScope = NewScope

        NewScope:AddObject(task.delay(SHOW_DELAY, function()
            Show(NewScope, Target, properties)
        end))
    end))

    for _, event in {Target.MouseLeave, Target.MouseButton1Down} do
        scope:AddObject(event:Connect(function()
            if HoverScope then
                HoverScope:Destroy()
                HoverScope = nil
            end
        end))
    end
end