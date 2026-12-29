-- Constants
const LOADING_SECONDS = 2

-- Imports
local TestPlugin = script.Parent.Parent
local Seam = require(TestPlugin.Packages.Seam)
local Readout = require(TestPlugin.Readout)

return function(scope : any, isActive : any, widget : DockWidgetPluginGui) : {any}
    local Progress = scope:Value(0.25)
    local IsLoading = scope:Value(false)
    local IsConfirming = scope:Value(false)
    local Answer = scope:Value("none")

    scope:LoadingOverlay({
        Parent = widget,
        Visible = IsLoading,
        Text = "Pretending to work...",
    })

    scope:ConfirmDialog({
        Parent = widget,
        IsOpen = IsConfirming,
        Title = "Delete everything?",
        Text = "Nothing gets deleted. This only tests the dialog.",
        ConfirmText = "Delete",

        OnConfirm = function()
            Answer:Set("confirmed")
        end,

        OnCancel = function()
            Answer:Set("canceled")
        end,
    })

    return {
        scope:ProgressBar({
            Value = Progress,
        }),

        scope:TextButton({
            Text = "Add progress",
            Size = UDim2.new(1, 0, 0, 30),
            Active = isActive,

            [Seam.OnEvent "Activated"] = function()
                Progress:Set(if Progress:Get() >= 1 then 0 else Progress:Get() + 0.25)
            end,
        }),

        scope:TextButton({
            Text = "Show loading",
            Size = UDim2.new(1, 0, 0, 30),
            Active = isActive,

            [Seam.OnEvent "Activated"] = function()
                IsLoading:Set(true)

                scope:AddObject(task.delay(LOADING_SECONDS, function()
                    IsLoading:Set(false)
                end))
            end,
        }),

        scope:TextButton({
            Text = "Ask to confirm",
            Size = UDim2.new(1, 0, 0, 30),
            Active = isActive,

            [Seam.OnEvent "Activated"] = function()
                IsConfirming:Set(true)
            end,
        }),

        Readout(scope, scope:Computed(function(use)
            return `Answer: {use(Answer)}`
        end)),
    }
end