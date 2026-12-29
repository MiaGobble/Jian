-- Constants
const BUTTON_HEIGHT = 25

-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local TextButton = require(script.Parent.TextButton)
local ListLayout = require(script.Parent.ListLayout)

AssertStructure(Plugin, Seam)

--[=[
    @interface ListSectionProperties
    .Text string | State<string> -- Text of the header
    .DefaultOpen boolean? -- Whether the section starts open. Defaults to `false`.
    .Active (boolean | State<boolean>)? -- Turning this off closes the section and locks it. Defaults to `true`.
]=]

--[=[
    Creates a section that opens and closes when its header is clicked. `[Seam.Children]` are listed under the header, and the section's height follows them. Other properties go to the outer `Frame`.

    ```lua
    Scope:ListSection({
        Text = "Settings",
        DefaultOpen = true,

        [Seam.Children] = {
            Scope:Checkbox({Title = "Snap to grid"}),
        },
    })
    ```

    @param scope Scope
    @param properties ListSectionProperties
    @return Frame
]=]
return function(scope : any, properties : {[any] : any}) : Frame
    local IsActive = if properties.Active == nil then true else properties.Active
    local IsOpen = scope:Value(properties.DefaultOpen == true)
    local ContentSize = scope:Value(Vector2.zero)

    local ChildrenFrame = scope:New("Frame", {
        LayoutOrder = 2,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 0),
        AutomaticSize = Enum.AutomaticSize.Y,

        [Seam.FollowProperty "AbsoluteSize"] = ContentSize,

        [Seam.Children] = {
            ListLayout(scope, {}),
            properties[Seam.Children],
        },
    })

    ContentSize:Set(ChildrenFrame.AbsoluteSize)

    local Button = TextButton(scope, {
        Text = properties.Text,
        Size = UDim2.new(1, 0, 0, BUTTON_HEIGHT),
        LayoutOrder = 1,
        Active = IsActive,
        DimFactor = 0.3,

        [Seam.OnEvent "Activated"] = function()
            IsOpen:Set(not IsOpen:Get())
        end,

        [Seam.Children] = {
            scope:New("ImageLabel", {
                Image = "rbxassetid://103256317191387",
                Size = UDim2.fromScale(0.1, 0.65),
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.9, 0.5),

                ImageColor3 = scope:Match(IsActive, {
                    [true] = Styles.TextColor,
                    [false] = Styles.TextColorInactive,
                }),

                Rotation = scope:Spring(scope:Match(IsOpen, {
                    [true] = 0,
                    [false] = -90,
                }), 30, 1),

                [Seam.Children] = {
                    scope:New("UIAspectRatioConstraint", {}),
                },
            }),
        },
    })

    local Layout = ListLayout(scope, {})

    local ParentFrame = scope:New("Frame", {
        BackgroundTransparency = 1,
        ClipsDescendants = true,

        Size = scope:Spring(scope:Computed(function(use)
            if use(IsOpen) then
                return UDim2.new(1, 0, 0, BUTTON_HEIGHT + Layout.Padding.Offset + use(ContentSize).Y)
            else
                return UDim2.new(1, 0, 0, BUTTON_HEIGHT)
            end
        end), 30, 1),

        [Seam.Children] = {
            Layout,
            Button,
            ChildrenFrame,
        },
    })

    if Seam.IsState(IsActive) then
        scope:OnChanged(IsActive, function()
            if not IsActive:Get() then
                IsOpen:Set(false)
            end
        end)
    end

    return Seam.New(ParentFrame, Seam.Strip(properties, {"Text", "Active", "DefaultOpen", Seam.Children}))
end