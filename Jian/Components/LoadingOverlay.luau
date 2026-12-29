-- Constants
const Z_INDEX = 900
const DEGREES_PER_SECOND = 480

-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local Text = require(script.Parent.Text)

AssertStructure(Plugin, Seam)

--[=[
    @interface LoadingOverlayProperties
    .Visible (boolean | State<boolean>)? -- Defaults to `true`
    .Text (string | State<string>)? -- Text under the icon. Defaults to `"Loading..."`.
]=]

--[=[
    Creates an overlay with a spinning icon that blocks clicks on everything behind it. Parent it to the widget instead of a list, so it covers everything. Other properties go to the `Frame`.

    ```lua
    Scope:LoadingOverlay({
        Parent = Widget,
        Visible = IsLoading,
        Text = "Uploading...",
    })
    ```

    @param scope Scope
    @param properties LoadingOverlayProperties
    @return Frame
]=]
return function(scope : any, properties : {[any] : any}) : Frame
    local IsVisible = if properties.Visible == nil then true else properties.Visible

    local Frame = scope:New("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.45,
        BorderSizePixel = 0,
        Active = true,
        Visible = IsVisible,
        ZIndex = Z_INDEX,

        [Seam.Children] = {
            scope:New("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.5, -24),
                Size = UDim2.fromOffset(48, 48),
                BackgroundTransparency = 1,
                Image = "rbxassetid://17766445911",
                ScaleType = Enum.ScaleType.Fit,

                -- Holds still while hidden, so nothing updates
                Rotation = scope:Rendered(function()
                    return if Seam.GetValue(IsVisible) then os.clock() * DEGREES_PER_SECOND % 360 else 0
                end),
            }),

            Text(scope, {
                AnchorPoint = Vector2.new(0.5, 0),
                Position = UDim2.new(0.5, 0, 0.5, 16),
                Size = UDim2.new(1, -32, 0, 0),
                Text = properties.Text or "Loading...",
                TextWrapped = true,
            }),
        },
    })

    return Seam.New(Frame, Seam.Strip(properties, {"Text", "Visible"}))
end