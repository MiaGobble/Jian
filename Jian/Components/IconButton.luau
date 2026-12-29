-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local Tooltip = require(script.Parent.Tooltip)

AssertStructure(Plugin, Seam)

--[=[
    @interface IconButtonProperties
    .Active (boolean | State<boolean>)? -- Whether the button can be clicked. Defaults to `true`.
    .Tooltip (string | State<string>)? -- Text of a [Tooltip] for the button
]=]

--[=[
    Creates a small icon button without a background. The icon brightens and grows when hovered. Other properties go to the `ImageButton`.

    ```lua
    Scope:IconButton({
        Image = "rbxassetid://12886904115",
        Tooltip = "Refresh",

        [Seam.OnEvent "Activated"] = Refresh,
    })
    ```

    @param scope Scope
    @param properties IconButtonProperties
    @return ImageButton
]=]
return function(scope : any, properties : {[any] : any}) : ImageButton
    local IsActive = if properties.Active == nil then true else properties.Active
    local State = scope:Value("Idle")

    local Button = scope:New("ImageButton", {
        Active = IsActive,
        Interactable = IsActive,
        Size = UDim2.fromOffset(24, 24),
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        ScaleType = Enum.ScaleType.Fit,

        ImageColor3 = scope:Spring(scope:Match(IsActive, {
            [false] = Styles.AccentColorInactive,

            [true] = scope:Match(State, {
                Idle = Styles.TextColorMuted,
                Hover = Styles.TextColor,
                Press = Styles.TextColorInactive,
            }),
        }), 30, 1),

        [Seam.OnEvent "MouseEnter"] = function()
            State:Set("Hover")
        end,

        [Seam.OnEvent "MouseLeave"] = function()
            State:Set("Idle")
        end,

        [Seam.OnEvent "MouseButton1Down"] = function()
            State:Set("Press")
        end,

        [Seam.OnEvent "MouseButton1Up"] = function()
            State:Set("Hover")
        end,

        [Seam.Children] = {
            scope:New("UIScale", {
                Scale = scope:Spring(scope:Match(State, {
                    Idle = 1,
                    Hover = 1.12,
                    Press = 0.88,
                }), 30, 1),
            }),
        },
    })

    if properties.Tooltip then
        Tooltip(scope, {
            Target = Button,
            Text = properties.Tooltip,
        })
    end

    return Seam.New(Button, Seam.Strip(properties, {"Active", "Tooltip"}))
end