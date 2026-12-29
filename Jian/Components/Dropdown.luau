-- Constants
const MENU_GAP = 5
const MENU_PADDING = 4
const MAX_MENU_HEIGHT = 220
const OPTION_HEIGHT = 30
const BACKDROP_Z_INDEX = 1000

-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local ListLayout = require(script.Parent.ListLayout)
local TextButton = require(script.Parent.TextButton)

-- Opens below the button, or above it when only that side has more room
local function GetMenuRect(buttonPosition : Vector2, buttonSize : Vector2, hostHeight : number, optionCount : number) : (UDim2, UDim2)
    local FullHeight = optionCount * (OPTION_HEIGHT + MENU_PADDING) + MENU_PADDING
    local WantedHeight = math.min(FullHeight, MAX_MENU_HEIGHT)
    local BelowY = buttonPosition.Y + buttonSize.Y + MENU_GAP
    local RoomBelow = hostHeight - BelowY - MENU_GAP
    local RoomAbove = buttonPosition.Y - MENU_GAP * 2
    local IsBelow = RoomBelow >= WantedHeight or RoomBelow >= RoomAbove
    local Height = math.max(math.min(WantedHeight, if IsBelow then RoomBelow else RoomAbove), OPTION_HEIGHT)
    local PositionY = if IsBelow then BelowY else buttonPosition.Y - MENU_GAP - Height

    return UDim2.fromOffset(buttonPosition.X, PositionY), UDim2.fromOffset(buttonSize.X, Height)
end

-- The menu goes in the widget itself, so sections and scrolling lists don't clip it
local function CreateMenu(scope : any, host : any, menu : {[string] : any})
    local MenuRect = scope:Computed(function(use)
        local MenuPosition, MenuSize = GetMenuRect(use(menu.ButtonPosition) - host.AbsolutePosition, use(menu.ButtonSize), host.AbsoluteSize.Y, #use(menu.Options))

        return {Position = MenuPosition, Size = MenuSize}
    end)

    scope:New("TextButton", {
        Name = "DropdownBackdrop",
        Parent = host,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = BACKDROP_Z_INDEX,

        [Seam.OnEvent "MouseButton1Down"] = function()
            menu.IsOpen:Set(false)
        end,
    })

    scope:New("ScrollingFrame", {
        Name = "DropdownMenu",
        Parent = host,
        Active = true,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.fromScale(0, 0),
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollBarThickness = 5,
        ScrollBarImageColor3 = Styles.ScrollBarColor,
        VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
        BackgroundColor3 = Styles.TextBoxDefaultColor,
        BorderSizePixel = 0,
        ZIndex = BACKDROP_Z_INDEX + 1,

        Position = scope:Computed(function(use)
            return use(MenuRect).Position
        end),

        Size = scope:Computed(function(use)
            return use(MenuRect).Size
        end),

        [Seam.Children] = {
            scope:New("UIStroke", {
                Color = Styles.StrokeHoverColor,
                Thickness = Styles.StrokeThickness,
            }),

            scope:New("UIPadding", {
                PaddingTop = UDim.new(0, MENU_PADDING),
                PaddingBottom = UDim.new(0, MENU_PADDING),
                PaddingLeft = UDim.new(0, MENU_PADDING),
                PaddingRight = UDim.new(0, MENU_PADDING),
            }),

            ListLayout(scope, {
                Padding = UDim.new(0, MENU_PADDING),
            }),

            scope:ForPairs(menu.Options, function(_, index : number, option : any, optionScope : any)
                return TextButton(optionScope, {
                    LayoutOrder = index,
                    Size = UDim2.new(1, 0, 0, OPTION_HEIGHT),
                    Text = tostring(option),
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = BACKDROP_Z_INDEX + 2,

                    [Seam.OnEvent "Activated"] = function()
                        menu.Value:Set(option)
                        menu.IsOpen:Set(false)
                    end,

                    [Seam.Children] = {
                        optionScope:New("UIPadding", {
                            PaddingLeft = UDim.new(0, 10),
                            PaddingRight = UDim.new(0, 10),
                        }),
                    },
                })
            end),
        },
    })
end

AssertStructure(Plugin, Seam)

--[=[
    @interface DropdownProperties
    .Options {any} | State<{any}> -- Options from top to bottom, shown with `tostring`. The button is turned off while this is empty.
    .Value Value<any>? -- The selected option. Defaults to a new value of `nil`.
    .PlaceholderText (string | State<string>)? -- Shown while nothing is selected. Defaults to `"Select"`.
    .Active (boolean | State<boolean>)? -- Whether the menu can be opened. Turning this off closes it. Defaults to `true`.
]=]

--[=[
    Creates a button that opens a menu of options. Other properties go to the `TextButton`.

    The menu is parented to the widget, so scrolling lists and sections don't clip it. It opens above the button when there isn't enough room below.

    ```lua
    local Material = Scope:Value("Wood")

    Scope:Dropdown({
        Value = Material,
        Options = {"Wood", "Metal", "Glass"},
    })
    ```

    @param scope Scope
    @param properties DropdownProperties
    @return TextButton
]=]
return function(scope : any, properties : {[any] : any}) : TextButton
    local IsActive = if properties.Active == nil then true else properties.Active
    local Value = properties.Value or scope:Value(nil)
    local Options = if Seam.IsState(properties.Options) then properties.Options else scope:Value(properties.Options or {})
    local IsOpen = scope:Value(false)
    local ButtonPosition = scope:Value(Vector2.zero)
    local ButtonSize = scope:Value(Vector2.zero)
    local MenuScope = nil

    local IsEnabled = scope:Computed(function(use)
        return use(IsActive) and #use(Options) > 0
    end)

    local Button = TextButton(scope, {
        Size = UDim2.new(1, 0, 0, 36),
        Active = IsEnabled,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,

        Text = scope:Computed(function(use)
            local Selected = use(Value)

            return if Selected == nil or Selected == "" then use(properties.PlaceholderText) or "Select" else tostring(Selected)
        end),

        [Seam.FollowProperty "AbsolutePosition"] = ButtonPosition,
        [Seam.FollowProperty "AbsoluteSize"] = ButtonSize,

        [Seam.OnEvent "Activated"] = function()
            IsOpen:Set(not IsOpen:Get())
        end,

        [Seam.Children] = {
            scope:New("UIPadding", {
                PaddingLeft = UDim.new(0, 10),
                PaddingRight = UDim.new(0, 30),
            }),

            scope:New("ImageLabel", {
                Image = "rbxassetid://103256317191387",
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 20, 0.5, 0),
                Size = UDim2.fromOffset(12, 12),
                BackgroundTransparency = 1,

                ImageColor3 = scope:Match(IsEnabled, {
                    [true] = Styles.TextColor,
                    [false] = Styles.TextColorInactive,
                }),

                Rotation = scope:Spring(scope:Match(IsOpen, {
                    [true] = 0,
                    [false] = -90,
                }), 30, 1),
            }),
        },
    })

    scope:OnChanged(IsOpen, function()
        if not IsOpen:Get() then
            if MenuScope then
                MenuScope:Destroy()
                MenuScope = nil
            end

            return
        end

        local Host = Button:FindFirstAncestorWhichIsA("LayerCollector")

        if Host == nil then
            return
        end

        ButtonPosition:Set(Button.AbsolutePosition)
        ButtonSize:Set(Button.AbsoluteSize)
        MenuScope = scope:InnerScope()

        CreateMenu(MenuScope, Host, {
            Value = Value,
            Options = Options,
            IsOpen = IsOpen,
            ButtonPosition = ButtonPosition,
            ButtonSize = ButtonSize,
        })
    end)

    scope:OnChanged(IsEnabled, function()
        if not IsEnabled:Get() then
            IsOpen:Set(false)
        end
    end)

    return Seam.New(Button, Seam.Strip(properties, {"Active", "Value", "Options", "PlaceholderText"}))
end