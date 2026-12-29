---
title: Add a Slider
sidebar_position: 3
---

# Add a Slider

The widget is empty, so let's add a slider for the transparency. In `src/Main.client.luau`, add this above `plugin.Unloading`:

```lua
local Transparency = Scope:Value(0.5)

Scope:Slider({
    Parent = List,
    LayoutOrder = 1,
    Title = "Transparency",
    Value = Transparency,
    Step = 0.05,
})
```

Dragging the slider sets `Transparency`, and calling `Transparency:Set(1)` moves the slider. Every component that holds a value works this way, so you never read a number out of the UI yourself.

`Parent` and `LayoutOrder` aren't slider properties. Jiǎn passes the properties it doesn't know to the instance it creates, which is a `Frame` here. Each page in the [API reference](/api/) says which instance that is.
