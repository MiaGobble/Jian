local ListSection = {}

-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")

-- Imports
local Modules = script.Parent.Parent.Modules
local StripProps = require(Modules.StripProps)
local Styles = require(Modules.Styles)
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local TextButton = require(script.Parent.TextButton)
local Text = require(script.Parent.Text)
local ListLayout = require(script.Parent.ListLayout)

function ListSection:Init(Scope, Properties)
    self.IsOpen = Scope:Value(false)
end

function ListSection:Construct(Scope, Properties)
    local ParentFrame = Scope:New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 0),
        AutomaticSize = Enum.AutomaticSize.Y,

        [Seam.Children] = {
            Scope:New(ListLayout, {}),

            Scope:New(TextButton, {
                Text = Properties.Text,
                Size = UDim2.new(1, 0, 0, 40),
                LayoutOrder = 1,

                [Seam.OnEvent "Activated"] = function()
                    self.IsOpen.Value = not self.IsOpen.Value
                end,
            }),

            Scope:New("Frame", {
                LayoutOrder = 2,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Visible = self.IsOpen,

                [Seam.Children] = {
                    Scope:New(ListLayout, {}),
                    unpack(Properties[Seam.Children]),
                },
            })
        }
    })

    return Scope:New(ParentFrame, StripProps(Properties, {"Text", Seam.Children}))
end

AssertStructure(Plugin, Seam)

return Seam.Component(ListSection)