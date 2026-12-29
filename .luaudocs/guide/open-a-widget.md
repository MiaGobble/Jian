---
title: Open a Widget
sidebar_position: 2
---

# Open a Widget

Create `src/Main.client.luau`. We start with a scope, which keeps track of everything we make so it can all be removed at once. Passing `Jian` to `InnerScope` lets us call components as methods of the scope:

```lua
local Packages = script.Parent.Packages
local Seam = require(Packages.Seam)
local Jian = require(Packages.Jian)

local Scope = Seam.Scope(Seam):InnerScope(Jian)

local Widget, List = Scope:ListWidget({
    WidgetId = "PartFader",
    Title = "Part Fader",
})

local IsOpen = Scope:Value(Widget.Enabled)

Seam.New(Widget, {
    [Seam.FollowProperty "Enabled"] = IsOpen,
})

Scope:ToolbarButton({
    Toolbar = Scope:Toolbar({Name = "Part Fader"}),
    Name = "Part Fader",
    ToolTip = "Show or hide Part Fader",
    Image = "",
    Active = IsOpen,

    [Seam.OnEvent "Click"] = function()
        Widget.Enabled = not Widget.Enabled
    end,
})

plugin.Unloading:Connect(function()
    Scope:Destroy()
end)
```

[`ListWidget`](/api/ListWidget) returns the widget and a scrolling list inside of it. The list is where our components go. `IsOpen` follows the widget's `Enabled` property, so the toolbar button also stops looking pressed when you close the widget with its X.

Build the plugin into your plugins folder:

```sh
rojo build default.project.json --plugin PartFader.rbxm --watch
```

In Studio, you'll see a Part Fader button in the Plugins tab that opens an empty widget. Rojo rebuilds the plugin whenever you save.
