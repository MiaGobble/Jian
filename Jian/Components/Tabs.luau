-- Constants
const GAP = 4

-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local ListLayout = require(script.Parent.ListLayout)
local Row = require(script.Parent.Row)
local TextButton = require(script.Parent.TextButton)

AssertStructure(Plugin, Seam)

--[=[
    @interface Tab
    .Title string | State<string> -- Text of the tab's button
    .Children {any}? -- Content of the tab's page
]=]

--[=[
    @interface TabsProperties
    .Tabs {Tab} -- Tabs from left to right. Changing the table later does nothing.
    .Value Value<number>? -- Index of the selected tab. Defaults to a new value of 1.
    .Active (boolean | State<boolean>)? -- Whether tabs can be switched. Defaults to `true`.
]=]

--[=[
    Creates a row of tab buttons with the selected tab's page below. Every page is built up front, and only the selected one is visible. Other properties go to the outer `Frame`.

    ```lua
    Scope:Tabs({
        Value = SelectedTab,

        Tabs = {
            {Title = "Color", Children = {Scope:ColorPicker({})}},
            {Title = "Size", Children = {Scope:Slider({})}},
        },
    })
    ```

    @param scope Scope
    @param properties TabsProperties
    @return Frame
]=]
return function(scope : any, properties : {[any] : any}) : Frame
    local Tabs = properties.Tabs or {}
    local Value = properties.Value or scope:Value(1)
    local Buttons = {}
    local Pages = {}

    for index, tab in Tabs do
        local IsSelected = scope:Computed(function(use)
            return use(Value) == index
        end)

        table.insert(Buttons, TextButton(scope, {
            LayoutOrder = index,
            Size = UDim2.new(1 / #Tabs, -GAP * (#Tabs - 1) / #Tabs, 1, 0),
            Text = tab.Title,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Active = properties.Active,

            [Seam.OnEvent "Activated"] = function()
                Value:Set(index)
            end,

            [Seam.Children] = {
                scope:New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 1),
                    Position = UDim2.fromScale(0.5, 1),
                    Size = UDim2.new(1, 0, 0, 2),
                    BackgroundColor3 = Styles.AccentColor,
                    BorderSizePixel = 0,
                    Visible = IsSelected,
                }),
            },
        }))

        table.insert(Pages, scope:New("Frame", {
            LayoutOrder = index + 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Visible = IsSelected,

            [Seam.Children] = {
                ListLayout(scope, {}),
                tab.Children or {},
            },
        }))
    end

    local Frame = scope:New("Frame", {
        Size = UDim2.fromScale(1, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,

        [Seam.Children] = {
            ListLayout(scope, {}),

            Row(scope, {
                LayoutOrder = 1,
                Padding = UDim.new(0, GAP),
                [Seam.Children] = Buttons,
            }),

            Pages,
        },
    })

    return Seam.New(Frame, Seam.Strip(properties, {"Tabs", "Value", "Active"}))
end