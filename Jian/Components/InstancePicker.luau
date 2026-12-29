-- Services
local Plugin = script:FindFirstAncestorOfClass("Plugin")
const SelectionService = game:GetService("Selection")

-- Imports
local Modules = script.Parent.Parent.Modules
local AssertStructure = require(Modules.AssertStructure)
local Seam = if Plugin and Plugin:FindFirstChild("Seam", true) then require(Plugin:FindFirstChild("Seam", true)) else nil
local TextButton = require(script.Parent.TextButton)

-- Variables
local ActivePick : {[string] : any}? = nil

-- Only one picker listens at a time. The selection from before is put back afterwards.
local function StopPicking()
    local Pick = ActivePick

    if Pick == nil then
        return
    end

    ActivePick = nil
    Pick.Connection:Disconnect()
    SelectionService:Set(Pick.OriginalSelection)
    Pick.IsPicking:Set(false)
end

local function StartPicking(value : any, isPicking : any, className : string)
    StopPicking()

    ActivePick = {
        IsPicking = isPicking,
        OriginalSelection = SelectionService:Get(),

        Connection = SelectionService.SelectionChanged:Connect(function()
            local Selected = SelectionService:Get()

            if #Selected ~= 1 or not Selected[1]:IsA(className) then
                return
            end

            StopPicking()
            value:Set(Selected[1])
        end),
    }

    isPicking:Set(true)
end

AssertStructure(Plugin, Seam)

return function(scope : any, properties : {[any] : any}) : TextButton
    local IsActive = if properties.Active == nil then true else properties.Active
    local Value = properties.Value or scope:Value(nil)
    local IsPicking = properties.IsPicking or scope:Value(false)
    local ClassName = properties.ClassName or "Instance"

    -- Runs when the scope is destroyed
    scope:AddObject(function()
        if ActivePick and ActivePick.IsPicking == IsPicking then
            StopPicking()
        end
    end)

    if Seam.IsState(IsActive) then
        scope:OnChanged(IsActive, function()
            if not IsActive:Get() and IsPicking:Get() then
                StopPicking()
            end
        end)
    end

    local Button = TextButton(scope, {
        Size = UDim2.new(1, 0, 0, 30),
        TextTruncate = Enum.TextTruncate.AtEnd,
        Active = IsActive,

        Text = scope:Computed(function(use)
            if use(IsPicking) then
                return "Select in the Explorer..."
            end

            local Picked = use(Value)

            return if Picked then Picked.Name else use(properties.PlaceholderText) or "None"
        end),

        [Seam.OnEvent "Activated"] = function()
            if IsPicking:Get() then
                StopPicking()
            else
                StartPicking(Value, IsPicking, ClassName)
            end
        end,
    })

    return Seam.New(Button, Seam.Strip(properties, {"Active", "Value", "IsPicking", "ClassName", "PlaceholderText"}))
end