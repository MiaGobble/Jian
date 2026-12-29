local Drag = {}
Drag.__index = Drag

-- Types
export type Drag = typeof(setmetatable({} :: {
    Scope : any,
    GuiObject : GuiObject,
    OnMoved : (localPosition : Vector2) -> (),
    OnStopped : (() -> ())?,
    ActiveScope : any,
}, Drag))

-- Services
const GuiService = game:GetService("GuiService")
const UserInputService = game:GetService("UserInputService")

function Drag.new(scope : any, guiObject : GuiObject, onMoved : (localPosition : Vector2) -> (), onStopped : (() -> ())?) : Drag
    local self = setmetatable({}, Drag) :: Drag

    self.Scope = scope
    self.GuiObject = guiObject
    self.OnMoved = onMoved
    self.OnStopped = onStopped
    self.ActiveScope = nil

    return self
end

-- Mouse position from the top left of guiObject. UserInputService can't see the mouse over a plugin widget.
function Drag.GetLocalMousePosition(guiObject : GuiObject) : Vector2
    local PluginGui = guiObject:FindFirstAncestorWhichIsA("PluginGui") :: PluginGui?

    if PluginGui then
        return PluginGui:GetRelativeMousePosition() - guiObject.AbsolutePosition
    end

    return UserInputService:GetMouseLocation() - GuiService:GetGuiInset() - guiObject.AbsolutePosition
end

function Drag.Move(self : Drag)
    self.OnMoved(Drag.GetLocalMousePosition(self.GuiObject))
end

-- Call from InputBegan with its input. Listens on the input, the object and UserInputService, because none of them reports every move and release in a widget.
function Drag.Start(self : Drag, input : InputObject)
    self:Stop()

    local ActiveScope = self.Scope:InnerScope()
    self.ActiveScope = ActiveScope

    ActiveScope:AddObject(input:GetPropertyChangedSignal("UserInputState"):Connect(function()
        if input.UserInputState == Enum.UserInputState.End or input.UserInputState == Enum.UserInputState.Cancel then
            self:Stop()
        end
    end))

    ActiveScope:AddObject(self.GuiObject.MouseMoved:Connect(function()
        self:Move()
    end))

    for _, inputSource in {self.GuiObject, UserInputService} :: {any} do
        ActiveScope:AddObject(inputSource.InputEnded:Connect(function(endedInput : InputObject)
            if endedInput.UserInputType == Enum.UserInputType.MouseButton1 then
                self:Stop()
            end
        end))
    end

    ActiveScope:AddObject(UserInputService.InputChanged:Connect(function(changedInput : InputObject)
        if changedInput.UserInputType == Enum.UserInputType.MouseMovement then
            self:Move()
        end
    end))

    self:Move()
end

function Drag.Stop(self : Drag)
    local ActiveScope = self.ActiveScope

    if ActiveScope == nil then
        return
    end

    self.ActiveScope = nil
    ActiveScope:Destroy()

    if self.OnStopped then
        self.OnStopped()
    end
end

return Drag