-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local Styles = require(Modules.Styles)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil

AssertStructure(Plugin, Seam)

--[=[
    @interface ProgressBarProperties
    .Value (number | State<number>)? -- Progress from 0 to 1. Defaults to 0.
]=]

--[=[
    Creates a thin bar that fills from left to right and animates when its value changes. Other properties go to the outer `Frame`.

    @param scope Scope
    @param properties ProgressBarProperties
    @return Frame
]=]
return function(scope : any, properties : {[any] : any}) : Frame
    local Value = properties.Value or 0

    local Frame = scope:New("Frame", {
        Size = UDim2.new(1, 0, 0, 6),
        BackgroundColor3 = Styles.TrackColor,
        BorderSizePixel = 0,

        [Seam.Children] = {
            scope:New("UIStroke", {
                Color = Styles.PanelStrokeColor,
                Thickness = Styles.StrokeThickness,
            }),

            scope:New("Frame", {
                BackgroundColor3 = Styles.AccentColor,
                BorderSizePixel = 0,

                Size = scope:Spring(scope:Computed(function(use)
                    return UDim2.fromScale(math.clamp(use(Value), 0, 1), 1)
                end), 30, 1),
            }),
        },
    })

    return Seam.New(Frame, Seam.Strip(properties, {"Value"}))
end