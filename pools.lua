local _, NS = ...
local Ui = NS.Ui

Ui.CriteriaFramePool = CreateFramePool('Frame', nil, nil,
    function(_, frame)
        frame:Hide()
        frame:ClearAllPoints()
        frame:SetParent()
        frame.text:SetText("")
    end, false,
    function(frame)
        frame:SetSize(40, 20)
        frame.text = frame:CreateFontString(nil, 'OVERLAY', 'GameFontNormal')
        frame.text:SetPoint('TOPRIGHT', frame, 'TOPRIGHT', 0, 0)
        frame.text:SetJustifyH('RIGHT')
        frame.text:SetTextColor(1, 1, 1)
    end
)