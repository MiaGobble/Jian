-- Imports
local TestPlugin = script.Parent
local Sections = TestPlugin.Sections
local Seam = require(TestPlugin.Packages.Seam)
local Jian = require(TestPlugin.Jian)

-- Constants extended
const SECTIONS = {
    {Title = "Text", Build = require(Sections.Text)},
    {Title = "Buttons", Build = require(Sections.Buttons)},
    {Title = "Text box", Build = require(Sections.TextBox)},
    {Title = "Search", Build = require(Sections.Search)},
    {Title = "Slider", Build = require(Sections.Slider)},
    {Title = "Dropdown", Build = require(Sections.Dropdown)},
    {Title = "Property rows", Build = require(Sections.PropertyRows)},
    {Title = "Settings", Build = require(Sections.Settings)},
    {Title = "Color picker", Build = require(Sections.ColorPicker)},
    {Title = "Color sequence", Build = require(Sections.ColorSequence)},
    {Title = "Curve", Build = require(Sections.Curve)},
    {Title = "Cards and tabs", Build = require(Sections.CardsAndTabs)},
    {Title = "Overlays", Build = require(Sections.Overlays)},
    {Title = "Nested sections", Build = require(Sections.NestedSections)},
}

-- Variables
local Scope = Seam.Scope(Seam):InnerScope(Jian)
local IsActive = Scope:Value(true)
local SectionsScope = nil

local Widget : DockWidgetPluginGui, List : ScrollingFrame = Scope:ListWidget({
    WidgetId = "JianTestPlugin",
    Title = "Jian Test Plugin",
    DefaultWidth = 340,
    DefaultHeight = 640,
    MinimumWidth = 240,
    MinimumHeight = 200,
})

local IsWidgetOpen = Scope:Value(Widget.Enabled)

-- Also shows that destroying a scope cleans up everything made in it
local function BuildSections()
    if SectionsScope then
        SectionsScope:Destroy()
    end

    SectionsScope = Scope:InnerScope()

    for index, section in SECTIONS do
        SectionsScope:ListSection({
            Parent = List,
            LayoutOrder = index,
            Text = section.Title,
            DefaultOpen = index == 1,
            [Seam.Children] = section.Build(SectionsScope, IsActive, Widget),
        })
    end
end

Seam.New(Widget, {
    [Seam.FollowProperty "Enabled"] = IsWidgetOpen,
})

Scope:ToolbarButton({
    Toolbar = Scope:Toolbar({
        Name = "Jian",
    }),

    Name = "Test Plugin",
    ToolTip = "Show or hide the Jian test plugin",
    Image = "rbxassetid://12886904115",
    Active = IsWidgetOpen,
    ClickableWhenViewportHidden = true,

    [Seam.OnEvent "Click"] = function()
        Widget.Enabled = not Widget.Enabled
    end,
})

Scope:Row({
    Parent = List,
    LayoutOrder = 0,
    HorizontalAlignment = Enum.HorizontalAlignment.Left,

    [Seam.Children] = {
        Scope:Checkbox({
            Title = "Enabled",
            Value = IsActive,
        }),

        Scope:TextButton({
            Text = "Rebuild",
            Size = UDim2.fromOffset(90, 30),
            [Seam.OnEvent "Activated"] = BuildSections,
        }),
    },
})

BuildSections()

plugin.Unloading:Connect(function()
    Scope:Destroy()
end)