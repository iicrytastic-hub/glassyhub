diff --git a/example.lua b/example.lua
index 6deb7b9..5b8d7f3 100644
--- a/example.lua
+++ b/example.lua
@@ -217,6 +217,88 @@ Window:OnDestroy(function()
     if h then h.WalkSpeed = 16 end
 end)
 
+-- Auto Green ---------------------------------------------------------------
+-- An experience-owned PlayerScripts.AutoGreenController ModuleScript can
+-- expose readMeter() and releaseShot() from its normal shooting controller.
+local function attachAutoGreen(window, readMeter, releaseShot)
+    assert(type(readMeter) == "function", "Auto Green needs a meter reader.")
+    assert(type(releaseShot) == "function", "Auto Green needs the shot release callback.")
+
+    local input = game:GetService("UserInputService")
+    local run = game:GetService("RunService")
+    local leftButton = Enum.UserInputType.MouseButton1
+    local shotTab = window:Tab("Shooting")
+    local toggle
+    local began, ended, focusReleased, frame
+    local armed = false
+
+    local function stop()
+        armed = false
+        if began then
+            began:Disconnect()
+            ended:Disconnect()
+            focusReleased:Disconnect()
+            frame:Disconnect()
+            began, ended, focusReleased, frame = nil, nil, nil, nil
+        end
+    end
+
+    toggle = shotTab:Toggle({
+        Name = "Auto Green",
+        Default = false,
+        Callback = function()
+            stop()
+            if window.Destroyed or not toggle:Get() then return end
+
+            began = input.InputBegan:Connect(function(event)
+                if event.UserInputType == leftButton then armed = true end
+            end)
+            ended = input.InputEnded:Connect(function(event)
+                if event.UserInputType == leftButton then armed = false end
+            end)
+            focusReleased = input.WindowFocusReleased:Connect(function()
+                armed = false
+            end)
+            frame = run.RenderStepped:Connect(function()
+                if not armed or not input:IsMouseButtonPressed(leftButton) then return end
+
+                local fill, zone = readMeter()
+                if not fill or not zone or fill.AbsoluteSize.X <= 0 or zone.AbsoluteSize.X <= 0 then
+                    return
+                end
+
+                local tip = fill.AbsolutePosition.X + fill.AbsoluteSize.X
+                local greenLeft = zone.AbsolutePosition.X
+                local greenRight = greenLeft + zone.AbsoluteSize.X
+                if tip >= greenLeft and tip <= greenRight then
+                    armed = false
+                    releaseShot()
+                end
+            end)
+        end,
+    })
+    window:OnDestroy(stop)
+end
+
+do
+    local playerScripts = lp:FindFirstChildOfClass("PlayerScripts")
+    local module = playerScripts and playerScripts:FindFirstChild("AutoGreenController")
+    local controller
+    if module and module:IsA("ModuleScript") then
+        local ok, result = pcall(require, module)
+        if ok and type(result) == "table" and type(result.readMeter) == "function"
+            and type(result.releaseShot) == "function" then
+            controller = result
+        end
+    end
+
+    if controller then
+        attachAutoGreen(Window, controller.readMeter, controller.releaseShot)
+    else
+        Window:Tab("Shooting"):Label("Auto Green unavailable: shot controller missing")
+    end
+end
+
 -- Settings ------------------------------------------------------------------
 local Settings = Window:Tab("Settings")
 

