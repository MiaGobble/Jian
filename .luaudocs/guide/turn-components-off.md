---
title: Turn Components Off
sidebar_position: 5
---

# Turn Components Off

Pressing "Fade selected parts" with nothing selected does nothing, so let's gray it out until there's a selection. First, keep the state in a value, above the button:

```lua
local HasSelection = Scope:Value(#SelectionService:Get() > 0)

Scope:AddObject(SelectionService.SelectionChanged:Connect(function()
    HasSelection:Set(#SelectionService:Get() > 0)
end))
```

Then pass it to the button as `Active`:

```lua
Scope:TextButton({
    Active = HasSelection,
    -- The rest stays the same
})
```

Most components take `Active`, either as a plain boolean or as a Seam state like this one. `AddObject` disconnects the event when the scope is destroyed.
