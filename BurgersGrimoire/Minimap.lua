local _,G=...
local button

local shapes={
    ROUND={true,true,true,true},SQUARE={false,false,false,false},
    ["CORNER-TOPLEFT"]={false,false,false,true},["CORNER-TOPRIGHT"]={false,false,true,false},
    ["CORNER-BOTTOMLEFT"]={false,true,false,false},["CORNER-BOTTOMRIGHT"]={true,false,false,false},
    ["SIDE-LEFT"]={false,true,false,true},["SIDE-RIGHT"]={true,false,true,false},
    ["SIDE-TOP"]={false,false,true,true},["SIDE-BOTTOM"]={true,true,false,false},
    ["TRICORNER-TOPLEFT"]={false,true,true,true},["TRICORNER-TOPRIGHT"]={true,false,true,true},
    ["TRICORNER-BOTTOMLEFT"]={true,true,false,true},["TRICORNER-BOTTOMRIGHT"]={true,true,true,false},
}
local function position()
    if button:GetParent()~=Minimap then return end
    local angle=tonumber(G.db.mapAngle) or math.rad(210)
    local x,y=math.cos(angle),math.sin(angle)
    local q=(x<0 and 1 or 0)+(y<0 and 2 or 0)+1
    local shape=GetMinimapShape and shapes[GetMinimapShape()]
    if shape and not shape[q] then
        local m=math.max(math.abs(x),math.abs(y))
        x,y=x/m,y/m
    end
    button:ClearAllPoints()
    button:SetPoint("CENTER",Minimap,"CENTER",x*(Minimap:GetWidth()/2+5),y*(Minimap:GetHeight()/2+5))
end
local function leave(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end
local function stop(self) self:SetScript("OnUpdate",nil) leave(self) end
local function drag()
    if button:GetParent()~=Minimap or (IsMouseButtonDown and not IsMouseButtonDown("LeftButton")) then stop(button) return end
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
        button:SetClampedToScreen(true)
        button:SetFrameStrata("MEDIUM")
        button:SetFrameLevel(Minimap:GetFrameLevel()+8)
        button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
        local bg=button:CreateTexture(nil,"BACKGROUND")
        bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
        bg:SetSize(20,20)
        bg:SetPoint("TOPLEFT",7,-5)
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
            GameTooltip:AddLine(G.title,1,.82,.46)
            GameTooltip:AddLine("Left-click for the journal",1,1,1)
            GameTooltip:AddLine("Right-click for options  •  Drag to move",.84,.78,.67)
            GameTooltip:Show()
        end)
        button:SetScript("OnLeave",leave)
        button:SetScript("OnClick",function(self,which) leave(self) if which=="RightButton" then G.openOptions() else G.open() end end)
        button:SetScript("OnDragStart",function(self)
            if self:GetParent()~=Minimap then return end
            leave(self)
            self:SetScript("OnUpdate",drag)
        end)
        button:SetScript("OnDragStop",stop)
        button:SetScript("OnHide",stop)
        Minimap:HookScript("OnSizeChanged",position)
        C_Timer.After(0,position)
    end
    position()
    button:SetShown(G.db.minimap)
end
