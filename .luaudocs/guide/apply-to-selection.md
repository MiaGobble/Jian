---
title: Apply It to the Selection
sidebar_position: 4
---

# Apply It to the Selection

Now we need a button that sets the transparency of every selected part. It goes below the slider:

```lua
local ChangeHistoryService = game:GetService("ChangeHistoryService")
local SelectionService = game:GetService("Selection")

local function FadeSelection()
    local Recording = ChangeHistoryService:TryBeginRecording("Fade parts")

    if Recording == nil then
        return
    end

    for _, instance in SelectionService:Get() do
        if instance:IsA("BasePart") then
            instance.Transparency = Transparency:Get()
        end
    end

    ChangeHistoryService:FinishRecording(Recording, Enum.FinishRecordingOperation.Commit)
end

Scope:TextButton({
    Parent = List,
    LayoutOrder = 2,
    Size = UDim2.new(1, 0, 0, 30),
    Text = "Fade selected parts",

    [Seam.OnEvent "Activated"] = FadeSelection,
})
```

Select a few parts, drag the slider and press the button. The recording groups the changes, so one Ctrl+Z undoes all of them.
