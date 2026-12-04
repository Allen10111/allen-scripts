-- Compatibility adapter for older GitHub hub wrappers.
-- Feature logic and controls are now created inside the protected Luarmor build.
return function(hub)
    if type(hub)=="table" and not hub.Destroyed then return hub.TargetDash end
end
