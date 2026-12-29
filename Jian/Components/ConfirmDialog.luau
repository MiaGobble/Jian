-- Constants
const Z_INDEX = 950
const MAX_WIDTH = 320

-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local Card = require(script.Parent.Card)
local Row = require(script.Parent.Row)
local Text = require(script.Parent.Text)
local TextButton = require(script.Parent.TextButton)

local function Close(isOpen : any, callback : (() -> ())?)
    isOpen:Set(false)

    if callback then
        callback()
    end
end

AssertStructure(Plugin, Seam)

--[=[
    @interface ConfirmDialogProperties
    .IsOpen Value<boolean>? -- Whether the dialog is shown. Defaults to a new value of `false`.
    .Title (string | State<string>)? -- Defaults to `"Are you sure?"`
    .Text (string | State<string>)? -- Smaller text under the title
    .ConfirmText (string | State<string>)? -- Defaults to `"Confirm"`
    .CancelText (string | State<string>)? -- Defaults to `"Cancel"`
    .OnConfirm (() -> ())? -- Called after the dialog closes from the confirm button
    .OnCancel (() -> ())? -- Called after the dialog closes from the cancel button or a click outside
]=]

--[=[
    Creates a dialog with a confirm and a cancel button. Parent it to the widget instead of a list, so it covers everything. Other properties go to the backdrop, which is a `TextButton`.

    Set `IsOpen` to `true` to show the dialog. Either button closes it, and clicking outside of the dialog cancels.

    ```lua
    local IsConfirming = Scope:Value(false)

    Scope:ConfirmDialog({
        Parent = Widget,
        IsOpen = IsConfirming,
        Title = "Delete this preset?",
        Text = "You can't undo this.",
        ConfirmText = "Delete",
        OnConfirm = DeletePreset,
    })
    ```

    @param scope Scope
    @param properties ConfirmDialogProperties
    @return TextButton
]=]
return function(scope : any, properties : {[any] : any}) : TextButton
    local IsOpen = properties.IsOpen or scope:Value(false)

    local Backdrop = scope:New("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.45,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Visible = IsOpen,
        ZIndex = Z_INDEX,

        [Seam.OnEvent "Activated"] = function()
            Close(IsOpen, properties.OnCancel)
        end,

        [Seam.Children] = {
            Card(scope, {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.new(1, -32, 0, 0),
                Active = true, -- Keeps clicks on the card from reaching the backdrop

                [Seam.Children] = {
                    scope:New("UISizeConstraint", {
                        MaxSize = Vector2.new(MAX_WIDTH, math.huge),
                    }),

                    Text(scope, {
                        LayoutOrder = 1,
                        Text = properties.Title or "Are you sure?",
                        TextSize = 16,
                        TextWrapped = true,
                        TextXAlignment = Enum.TextXAlignment.Left,
                    }),

                    Text(scope, {
                        LayoutOrder = 2,
                        Text = properties.Text or "",
                        TextColor3 = Styles.TextColorMuted,
                        TextWrapped = true,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Visible = properties.Text ~= nil,
                    }),

                    Row(scope, {
                        LayoutOrder = 3,

                        [Seam.Children] = {
                            TextButton(scope, {
                                LayoutOrder = 1,
                                Size = UDim2.new(0.5, -4, 1, 0),
                                Text = properties.CancelText or "Cancel",

                                [Seam.OnEvent "Activated"] = function()
                                    Close(IsOpen, properties.OnCancel)
                                end,
                            }),

                            TextButton(scope, {
                                LayoutOrder = 2,
                                Size = UDim2.new(0.5, -4, 1, 0),
                                Text = properties.ConfirmText or "Confirm",

                                [Seam.OnEvent "Activated"] = function()
                                    Close(IsOpen, properties.OnConfirm)
                                end,
                            }),
                        },
                    }),
                },
            }),
        },
    })

    return Seam.New(Backdrop, Seam.Strip(properties, {"IsOpen", "Title", "Text", "ConfirmText", "CancelText", "OnConfirm", "OnCancel"}))
end