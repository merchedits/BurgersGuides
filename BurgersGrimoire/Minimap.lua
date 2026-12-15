local _,G=...
local button

local function position()
    if button:GetParent()~=Minimap then return end
    local angle=tonumber(G.db.mapAngle) or math.rad(210)
    local x,y=math.cos(angle),math.sin(angle)
    if GetMinimapShape and GetMinimapShape()=="SQUARE" then
        local m=math.max(math.abs(x),math.abs(y))
        x,y=x/m,y/m
    end
    button:ClearAllPoints()
    button:SetPoint("CENTER",Minimap,"CENTER",x*(Minimap:GetWidth()/2+5),y*(Minimap:GetHeight()/2+5))
end
local function leave(self)
    if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
end
local function stop(self)
    self:SetScript("OnUpdate",nil)
    leave(self)
end
local function drag()
    if button:GetParent()~=Minimap then stop(button) return end
    local x,y=GetCursorPosition()
    local cx,cy=Minimap:GetCenter()
    if not cx then return end
    local scale=Minimap:GetEffectiveScale()
    x,y=x/scale-cx,y/scale-cy
    if x*x+y*y<1 then return end
    G.db.mapAngle=math.atan2(y,x)
    position()
end
function G.updateMinimap()
    if not Minimap then return end
    if not button then
        button=CreateFrame("Button","BurgersGrimoireMinimapButton",Minimap)
        button:SetSize(31,31)
        button:SetFrameStrata("MEDIUM")
        button:SetFrameLevel(Minimap:GetFrameLevel()+8)
        button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
        local background=button:CreateTexture(nil,"BACKGROUND")
        background:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
        background:SetSize(20,20)
        background:SetPoint("TOPLEFT",7,-5)
        local icon=button:CreateTexture(nil,"ARTWORK")
        icon:SetTexture("Interface\\Icons\\INV_Misc_Book_04")
        icon:SetPoint("TOPLEFT",7,-6)
        icon:SetSize(17,17)
        icon:SetTexCoord(.06,.94,.06,.94)
        local ring=button:CreateTexture(nil,"OVERLAY")
        ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
        ring:SetSize(53,53)
        ring:SetPoint("TOPLEFT",0,0)
        button:RegisterForClicks("LeftButtonUp","RightButtonUp")
        button:RegisterForDrag("LeftButton")
        button:SetScript("OnEnter",function(self)
            if self:GetScript("OnUpdate") then return end
            local x=self:GetCenter()
            local left=x and x*self:GetEffectiveScale()<UIParent:GetWidth()*UIParent:GetEffectiveScale()/2
            GameTooltip:SetOwner(self,left and "ANCHOR_RIGHT" or "ANCHOR_LEFT")
            GameTooltip:AddLine("Burger's Grimoire",1,.82,.46)
            GameTooltip:AddLine("Left-click for the journal",1,1,1)
            GameTooltip:AddLine("Right-click for options  •  Drag to move",.84,.78,.67)
            GameTooltip:Show()
        end)
        button:SetScript("OnLeave",leave)
        button:SetScript("OnClick",function(self,which)
            leave(self)
            if which=="RightButton" then G.openOptions() else G.open() end
        end)
        button:SetScript("OnDragStart",function(self)
            if self:GetParent()~=Minimap then return end
            leave(self)
            self:SetScript("OnUpdate",drag)
        end)
        button:SetScript("OnDragStop",stop)
        button:SetScript("OnHide",stop)
        Minimap:HookScript("OnSizeChanged",position)
        -- Other minimap addons can install their shape hook later in PLAYER_LOGIN.
        C_Timer.After(0,position)
    end
    position()
    button:SetShown(G.db.minimap)
end
