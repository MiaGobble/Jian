---
title: Group Components
sidebar_position: 6
---

# Group Components

Once a widget has more than a few components, put them in a [`ListSection`](/api/ListSection) that opens and closes, or a [`Card`](/api/Card) that stays open. Children go in `[Seam.Children]` instead of having a `Parent`:

```lua
Scope:ListSection({
    Parent = List,
    LayoutOrder = 3,
    Text = "More settings",

    [Seam.Children] = {
        Scope:Checkbox({Title = "Include descendants"}),
        Scope:Checkbox({Title = "Skip locked parts"}),
    },
})
```

[`ConfirmDialog`](/api/ConfirmDialog) and [`LoadingOverlay`](/api/LoadingOverlay) are the exceptions. They cover the whole widget, so their `Parent` is `Widget` and not `List`.

To see every component running, build the test plugin from the [Jiǎn repository](https://github.com/MiaGobble/Jian). The code for each one is in `TestPlugin/Sections`.
