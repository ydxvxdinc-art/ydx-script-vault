-- SOLACE-INTEGRITY:f91e76ddcdee9bc8f9bd3091a2dda341466777741a35a6e8
--!native
--!optimize 2
-- PRIME_CROSS_PLATFORM_COMPAT_V2
-- PRIME_SOL_INFERENCE_MOBILE_V3
-- PRIME_SOL_CONTROL_AUDIT_V4
-- PRIME_SOL_LIVE_RECOVERY_V5
-- PRIME_BOT_DISPLAY_V6
-- PRIME_MOBILE_FRAME_PACING_V7
-- PRIME_MOBILE_INFERENCE_RECOVERY_V8
-- PRIME_MOBILE_BACKOFF_V9
-- PRIME_MOBILE_DECISION_CADENCE_V10
-- PRIME_MOBILE_INPUT_DETECTION_V11
-- PRIME_MOBILE_JOB_LIFECYCLE_V12
-- PRIME_MOBILE_SNAPSHOT_GRACE_V13
-- PRIME_MOBILE_BOOST_PAD_STABILITY_V14
-- PRIME_SOL_RUNTIME_RECOVERY_V15
-- PRIME_SOL_MOBILE_PLATFORM_SYNC_V16
-- Experimental local Luau policy. Blox League and Turbo Soccer adapters.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local function primeTouchPrimary()
    -- PRIME_SOL_MOBILE_PLATFORM_SYNC_V16: match Prime Hub mobile platform detection.
    -- A paired keyboard, gamepad, or mouse must not disable SOL mobile safeguards.
    local platformOk,platform=pcall(function() return UIS:GetPlatform() end)
    if platformOk and (platform==Enum.Platform.Android or platform==Enum.Platform.IOS) then
        return true
    end
    local ok,isTouch=pcall(function() return UIS.PreferredInput==Enum.PreferredInput.Touch end)
    if ok and isTouch then return true end
    if UIS.TouchEnabled and not UIS.KeyboardEnabled then return true end
    return UIS.TouchEnabled and not UIS.MouseEnabled
end
local primeIsTouchClient=primeTouchPrimary()
local RS=game:GetService("ReplicatedStorage")
local LP=Players.LocalPlayer
local env=type(getgenv)=="function" and getgenv() or _G
if type(env.ExperimentalBotUnload)=="function"then pcall(env.ExperimentalBotUnload)end

local alive,enabled,ready=false,false,false
alive=true
local connections={}
local gui=Instance.new("ScreenGui")
gui.Name="ExperimentalBot"
gui.ResetOnSpawn=false
gui.IgnoreGuiInset=true
gui.DisplayOrder=80
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
gui.Parent=LP:WaitForChild("PlayerGui")
local solaceEmbedded=(env.SolaceExperimentalEmbedded == true)
local frame=Instance.new("Frame")
frame.Name="Panel";frame.Size=UDim2.fromOffset(250,124);frame.Position=UDim2.new(0,20,.28,0)
frame.BackgroundColor3=Color3.fromRGB(22,24,32);frame.BorderSizePixel=0;frame.Active=true;frame.Parent=gui
frame.Visible=not solaceEmbedded
local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,12);corner.Parent=frame
local header=Instance.new("TextLabel")
header.Name="DragHandle";header.Size=UDim2.new(1,-20,0,34);header.Position=UDim2.fromOffset(12,0)
header.BackgroundTransparency=1;header.Text="Prime";header.Font=Enum.Font.GothamBold
header.TextColor3=Color3.fromRGB(223,227,244);header.TextSize=14;header.TextXAlignment=Enum.TextXAlignment.Left;header.Active=true;header.Parent=frame
local toggle=Instance.new("TextButton")
toggle.Name="Toggle";toggle.Size=UDim2.new(1,-24,0,38);toggle.Position=UDim2.fromOffset(12,36)
toggle.BackgroundColor3=Color3.fromRGB(60,64,83);toggle.Text="PRIME OFF";toggle.Font=Enum.Font.GothamBold
toggle.TextSize=15;toggle.TextColor3=Color3.new(1,1,1);toggle.BorderSizePixel=0;toggle.Parent=frame
local tc=Instance.new("UICorner");tc.CornerRadius=UDim.new(0,8);tc.Parent=toggle
local label=Instance.new("TextLabel")
label.Name="Status";label.Size=UDim2.new(1,-24,0,38);label.Position=UDim2.fromOffset(12,80)
label.Text="Loading Prime...";label.TextColor3=Color3.fromRGB(172,182,208);label.Font=Enum.Font.Gotham
label.TextSize=12;label.TextWrapped=true;label.TextXAlignment=Enum.TextXAlignment.Left;label.TextYAlignment=Enum.TextYAlignment.Top
label.BackgroundTransparency=1;label.Parent=frame
local message="Loading Prime..."
local function connect(signal,callback)local c=signal:Connect(callback);table.insert(connections,c);return c end
local function status(value)message=value end
env.SolaceExperimentalGetStatus=function() return message end
env.SolaceExperimentalIsReady=function() return alive and ready end
env.SolaceExperimentalIsEnabled=function() return alive and enabled end
local function clampPanel(x,y)
    local camera=workspace.CurrentCamera
    if camera then local s=camera.ViewportSize;x=math.clamp(x,0,math.max(0,s.X-frame.AbsoluteSize.X));y=math.clamp(y,0,math.max(0,s.Y-frame.AbsoluteSize.Y))end
    frame.Position=UDim2.fromOffset(x,y)
end
local drag
connect(header.InputBegan,function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
        drag={input=input,start=input.Position,position=frame.AbsolutePosition,touch=input.UserInputType==Enum.UserInputType.Touch}
    end
end)
connect(UIS.InputChanged,function(input)
    if drag and ((drag.touch and input==drag.input)or(not drag.touch and input.UserInputType==Enum.UserInputType.MouseMovement))then
        local delta=input.Position-drag.start;clampPanel(drag.position.X+delta.X,drag.position.Y+delta.Y)
    end
end)
connect(UIS.InputEnded,function(input)
    if drag and(input==drag.input or(not drag.touch and input.UserInputType==Enum.UserInputType.MouseButton1))then drag=nil end
end)

local generation=0
local action,job,pending
local nextTick,lastProgress,lastTick=0,0,nil
local lastResyncAttempt,lastObservedPhase=0,nil
-- DEVIL_RUNTIME_V26: reject stale actions and release outputs on data errors.
local lastPublished,decisions,computeMs,latencyMs=0,0,0,0
local actionStarted=0
local MAX_ACTION_AGE=primeIsTouchClient and .6 or .5
local typing=UIS:GetFocusedTextBox()~=nil
local attachedAt=0
local function actionFresh(now)
    return action~=nil and actionStarted>0 and now-actionStarted<=MAX_ACTION_AGE
end
local identity,arenaIdentity,carIdentity,opponentIdentity
local centered=false
local previous={0,0,0,0,0,0,0,0}
local P,Input,Prediction,refreshGame
local Controller
local matchWaiting="Waiting for match"
local lastMatchSnapshotAt=0
local function waitState()
    -- A replay can temporarily remove the active match tick.
    -- Do not mistake that for leaving the match.
    if lastMatchSnapshotAt>0 and os.clock()-lastMatchSnapshotAt<30 then
        return "Waiting for round"
    end
    return "Waiting for match"
end
env.SolaceExperimentalGetWaitState=function()
    if not alive then return "WAITING FOR MATCH" end
    return waitState()=="Waiting for round" and "WAITING FOR ROUND" or "WAITING FOR MATCH"
end
local blocked=false
local primeMobileReset
local hooked={}
local errorAt=0
local function reset()
    -- A stale suspended neural computation must not keep its captured
    -- observation/live buffers in memory after a new round or input pause.
    if job and type(coroutine.close)=="function" and
       coroutine.status(job)=="suspended" then
        pcall(coroutine.close,job)
    end
    if primeMobileReset then primeMobileReset() end
    generation+=1;action=nil;job=nil;pending=nil;nextTick=0;lastPublished=0;actionStarted=0
    for i=1,8 do previous[i]=0 end
end
connect(UIS.TextBoxFocused,function()
    typing=true;reset()
end)
connect(UIS.TextBoxFocusReleased,function()
    typing=UIS:GetFocusedTextBox()~=nil;reset()
end)
-- Alt takeover: suspend model outputs but retain weights and enable ordinary controls.
local manualOverride=false
local function setManualOverride(value)
    if not alive then return false end
    local nextValue=value==true
    if manualOverride~=nextValue then
        manualOverride=nextValue
        reset()
        status(enabled and (manualOverride and "ON - MANUAL CONTROL" or ("ON - "..waitState())) or "OFF")
    end
    return true
end
env.SolaceExperimentalSetManualOverride=setManualOverride
env.SolaceExperimentalIsManualOverride=function() return alive and manualOverride end
local unload
unload=function()
    if not alive then return end
    alive=false;enabled=false;reset()
    for _,c in connections do c:Disconnect()end
    for i=#hooked,1,-1 do
        local h=hooked[i]
        if h.object[h.key]==h.wrapper then h.object[h.key]=h.original end
    end
    table.clear(hooked)
    if env.ExperimentalBotUnload==unload then env.ExperimentalBotUnload=nil end
    if env.SolaceExperimentalUnload==unload then env.SolaceExperimentalUnload=nil end
    env.SolaceExperimentalSetEnabled=nil
    env.SolaceExperimentalGetStatus=nil
    env.SolaceExperimentalIsReady=nil
    env.SolaceExperimentalIsEnabled=nil
    env.SolaceExperimentalSetManualOverride=nil
    env.SolaceExperimentalIsManualOverride=nil
    env.SolaceExperimentalGetWaitState=nil
    gui:Destroy()
end
env.ExperimentalBotUnload=unload
-- Release the last AI controls after STOP while keeping trained policy weights in RAM.
local neutralUntil=0
local function neutralInput(controls)
    if type(controls)~="table" then return controls end
    local out=table.clone(controls)
    out.throttle=0;out.steer=0;out.pitch=0;out.yaw=0;out.roll=0
    out.jump=false;out.boost=false;out.handbrake=false
    return out
end
local function solaceSetEnabled(value)
    if not alive then return false end
    enabled=value==true
    reset()
    neutralUntil=enabled and 0 or (os.clock()+0.4)
    toggle.Text=enabled and "PRIME ON" or "PRIME OFF"
    toggle.BackgroundColor3=enabled and Color3.fromRGB(76,122,219)or Color3.fromRGB(60,64,83)
    status(enabled and (manualOverride and "ON - MANUAL CONTROL" or ("ON · "..waitState())) or "OFF")
    return true
end
env.SolaceExperimentalSetEnabled=solaceSetEnabled
env.SolaceExperimentalUnload=unload
connect(gui.Destroying,unload)
connect(toggle.Activated,function() solaceSetEnabled(not enabled) end)
local uiClock=0
connect(RunService.Heartbeat,function(dt)
    uiClock+=dt
    if uiClock>=.2 then uiClock=0;if label.Text~=message then label.Text=message end end
end)

task.spawn(function()
while alive do
local connectionStart=#connections
local ok,err=xpcall(function()
    assert(type(vector)=="table" and type(vector.create)=="function","This runner needs Luau vector support")
    assert(type(buffer)=="table" and type(buffer.readf32)=="function","This runner needs Luau buffer support")
    local Policy=(function()
local Policy = {}
Policy.__index = Policy
local create, zero = vector.create, vector.zero
local specs = {{109,512},{512,512},{512,512},{512,512},{512,1024},{1024,512},{512,512},{512,512},{512,512},{512,90}}
Policy.bytes = 10955112
Policy.actions = {}
for _,throttle in {-1,0,1} do
    for _,steer in {-1,0,1} do
        for _,boost in {0,1} do
            for _,brake in {0,1} do
                if boost==0 or throttle==1 then
                    table.insert(Policy.actions,{throttle,steer,0,steer,0,0,boost,brake})
                end
            end
        end
    end
end
for _,pitch in {-1,0,1} do
    for _,yaw in {-1,0,1} do
        for _,roll in {-1,0,1} do
            for _,jump in {0,1} do
                for _,boost in {0,1} do
                    if not(jump==1 and yaw~=0) and not(pitch==0 and roll==0 and jump==0) then
                        table.insert(Policy.actions,{boost,yaw,pitch,yaw,roll,jump,boost,(jump==1 and (pitch~=0 or yaw~=0 or roll~=0)) and 1 or 0})
                    end
                end
            end
        end
    end
end
assert(#Policy.actions==90,"Invalid action table")

function Policy.decode(encoded, checkpoint, fastDecoder)
    if fastDecoder then
        local ok, decoded = pcall(fastDecoder,encoded)
        if ok and type(decoded)=="string" and #decoded==Policy.bytes then
            return buffer.fromstring(decoded)
        end
    end
    local map=table.create(256,0)
    local alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    for i=1,64 do map[string.byte(alphabet,i)]=i-1 end
    local output=buffer.create(Policy.bytes)
    local at=0
    for i=1,#encoded,4 do
        local a,b,c,d=string.byte(encoded,i,i+3)
        local n=map[a]*262144+map[b]*4096+map[c]*64+map[d]
        if at<Policy.bytes then buffer.writeu8(output,at,bit32.rshift(n,16));at+=1 end
        if at<Policy.bytes then buffer.writeu8(output,at,bit32.band(bit32.rshift(n,8),255));at+=1 end
        if at<Policy.bytes then buffer.writeu8(output,at,bit32.band(n,255));at+=1 end
        if i%16384==1 and checkpoint then checkpoint("Decoding weights",i/#encoded) end
    end
    assert(at==Policy.bytes,"Incomplete model data")
    return output
end

function Policy.load(bytes,checkpoint)
    assert(buffer.len(bytes)==Policy.bytes,"Model size mismatch")
    local layers, offset = {}, 0
    local read=buffer.readf32
    for index,spec in specs do
        local inputs, outputs = spec[1],spec[2]
        local groups=math.ceil(inputs/3)
        local layer={inputs=inputs,outputs=outputs,groups=groups,w=table.create(outputs*groups),b=table.create(outputs),packed=table.create(groups),x=table.create(outputs,0)}
        for row=0,outputs-1 do
            local base=offset+row*inputs*4
            for group=0,groups-1 do
                local col=group*3
                layer.w[row*groups+group+1]=create(read(bytes,base+col*4),col+1<inputs and read(bytes,base+(col+1)*4) or 0,col+2<inputs and read(bytes,base+(col+2)*4) or 0)
            end
            if row%16==0 and checkpoint then checkpoint("Preparing layer "..index.."/10",(index-1+row/outputs)/10) end
        end
        offset+=inputs*outputs*4
        for i=1,outputs do layer.b[i]=read(bytes,offset);offset+=4 end
        if index<#specs then
            layer.g,layer.n=table.create(outputs),table.create(outputs)
            for i=1,outputs do layer.g[i]=read(bytes,offset);offset+=4 end
            for i=1,outputs do layer.n[i]=read(bytes,offset);offset+=4 end
        end
        layers[index]=layer
    end
    assert(offset==Policy.bytes,"Model layout mismatch")
    return setmetatable({layers=layers},Policy)
end

function Policy:forward(observation,checkpoint)
    assert(#observation==109,"Expected 109 observations")
    local x=observation
    for _,layer in self.layers do
        local packed, weights, groups, y = layer.packed,layer.w,layer.groups,layer.x
        for j=1,groups do
            local col=(j-1)*3
            packed[j]=create(x[col+1],col+2<=layer.inputs and x[col+2] or 0,col+3<=layer.inputs and x[col+3] or 0)
        end
        for row=0,layer.outputs-1 do
            local acc=zero
            local base=row*groups
            for j=1,groups do acc+=weights[base+j]*packed[j] end
            y[row+1]=acc.x+acc.y+acc.z+layer.b[row+1]
            if row%16==15 and checkpoint then checkpoint() end
        end
        if layer.g then
            local mean=0
            for i=1,layer.outputs do mean+=y[i] end
            mean/=layer.outputs
            local variance=0
            for i=1,layer.outputs do local d=y[i]-mean;variance+=d*d end
            local inv=1/math.sqrt(variance/layer.outputs+1e-5)
            for i=1,layer.outputs do y[i]=math.max(0,(y[i]-mean)*inv*layer.g[i]+layer.n[i]) end
        end
        x=y
        if checkpoint then checkpoint() end
    end
    return x
end

function Policy.allowed(index,flags)
    local a=Policy.actions[index]
    if not flags.boost and a[7]==1 then return false end
    if flags.turtle then
        return index>24 or (a[1]==0 and a[7]==0)
    elseif flags.ground then
        if index>24 and (a[6]==0 or a[3]~=0 or a[5]~=0) then return false end
        if not flags.jump and a[6]==1 then return false end
    else
        if index<=24 and not(a[8]==0 and a[1]==a[7]) then return false end
        if (not flags.flip or flags.flipping) and a[6]==1 then return false end
    end
    return true
end

function Policy.select(logits,flags)
    local best, value = nil,-math.huge
    for i=1,90 do
        local v=logits[i]
        assert(v==v and math.abs(v)<math.huge,"Non-finite model output")
        if Policy.allowed(i,flags) and v>value then best,value=i,v end
    end
    if not best then
        for i=1,24 do if logits[i]>value then best,value=i,logits[i] end end
    end
    return best, Policy.actions[best]
end
return Policy

end)()
    Controller=(function()
-- Scheduling only. Never modifies, replaces, or reselects a policy action.
local Controller={}
function Controller.budget(dt,age)
    -- FPS-aware CPU slices: avoid 7-10ms neural bursts on slower devices.
    -- A slightly larger slice prevents decisions from remaining stale too long.
    local slice
    if dt>=1/40 then
        slice=.005
    elseif dt>=1/55 then
        slice=.006
    else
        slice=math.clamp(dt*.38,.0025,.007)
    end
    if type(age)=="number" and age>.15 then
        slice=math.min(slice+.001,.007)
    end
    return slice
end
return Controller

end)()
    -- PRIME_SOL_INFERENCE_MOBILE_V3: adapt compute slices using real inference latency.
    local primeSlowScore=primeIsTouchClient and .32 or 0
    local primeLastControlAt=0
    local primeLastDiagnosticsAt=0
    local function primeComputeBudget(dt,age)
        local standard=Controller.budget(dt,age)
        if not primeIsTouchClient then return standard end
        local fps=1/math.max(dt,.001)
        -- Do not steal render time if the phone has slowed below 40 FPS.
        if fps<38 then return math.min(standard,.0048) end
        local ceiling=fps>=55 and .0103 or (fps>=45 and .0083 or .0066)
        local desired=math.max(standard,math.min(ceiling,dt*.65))
        local score=primeSlowScore
        -- A slow in-flight inference may need a little more time
        -- even before its first latency measurement is published.
        if type(age)=="number" and age>.20 then
            score=math.min(1,score+.20)
        end
        return standard+(desired-standard)*score
    end
    local primeControlRecoveryCount=0
    local primeLastControlRecoveryAt=-math.huge
    local primeAppliedControls=0
    local primeLastGate="unknown"
    local primeLastReportAt=0
    local Observation=(function()
local Observation={}
Observation.locations={{0,-4240,70},{-1792,-4184,70},{1792,-4184,70},{-3072,-4096,73},{3072,-4096,73},{-940,-3308,70},{940,-3308,70},{0,-2816,70},{-3584,-2484,70},{3584,-2484,70},{-1788,-2300,70},{1788,-2300,70},{-2048,-1036,70},{0,-1024,70},{2048,-1036,70},{-3584,0,73},{-1024,0,70},{1024,0,70},{3584,0,73},{-2048,1036,70},{0,1024,70},{2048,1036,70},{-1788,2300,70},{1788,2300,70},{-3584,2484,70},{3584,2484,70},{0,2816,70},{-940,3310,70},{940,3308,70},{-3072,4096,73},{3072,4096,73},{-1792,4184,70},{1792,4184,70},{0,4240,70}}
local function append(o,v,scale,invert)
    local sign=invert and -scale or scale
    o[#o+1]=v.x*sign;o[#o+1]=v.y*sign;o[#o+1]=v.z*scale
end
local function localVec(o,v,rotation,scale)
    o[#o+1]=vector.dot(v,rotation.forward)*scale
    o[#o+1]=vector.dot(v,rotation.right)*scale
    o[#o+1]=vector.dot(v,rotation.up)*scale
end
function Observation.flags(st)
    local ground=st.isOnGround==true
    local jumped=st.hasJumped==true
    local used=st.hasDoubleJumped==true or st.hasFlipped==true
    local timer=st.airTimeSinceJump
    -- Missing private flip timers must not freeze SOL's entire inference.
    -- Never invent a usable aerial flip when the timer is unavailable.
    local timerKnown=type(timer)=="number" and timer==timer and
        timer>=0 and timer<math.huge
    local canFlip=ground or (not used and (not jumped or
        (timerKnown and timer<1.25)))
    return {ground=ground,jump=ground or not jumped,flip=not st.isDemoed and canFlip,boost=st.boost>0,
        flipping=st.isFlipping==true or (st.hasFlipped==true and (st.flipTime or math.huge)<.65),turtle=not ground and st.pos.z<45 and st.rot.up.z<-.8}
end
local function player(o,st,ball,invert)
    append(o,st.pos,1/5000,invert);append(o,st.rot.forward,1,invert);append(o,st.rot.up,1,invert)
    append(o,st.vel,1/2300,invert);append(o,st.angVel,1/3,invert)
    localVec(o,st.angVel,st.rot,1/3)
    localVec(o,ball.pos-st.pos,st.rot,1/5000)
    localVec(o,ball.vel-st.vel,st.rot,1/2300)
    o[#o+1]=st.boost/100;o[#o+1]=st.isOnGround and 1 or 0
    o[#o+1]=Observation.flags(st).flip and 1 or 0
    o[#o+1]=st.isDemoed and 1 or 0;o[#o+1]=st.hasJumped and 1 or 0
end
function Observation.mapPads(pads)
    assert(#pads==34,"Expected the standard 34 boost pads")
    local result,used={},{}
    for i,target in Observation.locations do
        local chosen,best
        for _,pad in pads do
            if not used[pad] and pad.pos then
                local p=pad.pos
                local d=(p.x-target[1])^2+(p.y-target[2])^2+(p.z-target[3])^2
                if not best or d<best then chosen,best=pad,d end
            end
        end
        assert(chosen and best<256,"Boost-pad coordinates do not match training")
        result[i]=chosen;used[chosen]=true
    end
    return result
end
function Observation.build(ball,own,opponent,pads,previous,team)
    local o={};local invert=team==1
    append(o,ball.pos,1/5000,invert);append(o,ball.vel,1/2300,invert);append(o,ball.angVel,1/3,invert)
    for i=1,8 do o[#o+1]=previous[i] end
    for i=1,34 do
        local pad=pads[invert and 35-i or i]
        assert(type(pad.isActive)=="boolean","Boost-pad active flag unavailable")
        assert(pad.isActive or type(pad.cooldown)=="number","Boost cooldown unavailable")
        o[#o+1]=pad.isActive and 1 or 1/(1+math.max(0,pad.cooldown))
    end
    player(o,own,ball,invert)
    if opponent then player(o,opponent,ball,invert)else for _=1,29 do o[#o+1]=0 end end
    assert(#o==109,"Invalid observation layout")
    for _,v in o do assert(type(v)=="number" and v==v and math.abs(v)<math.huge,"Non-finite observation") end
    return o
end
return Observation

end)()
    -- Solace staged adapter: weights are supplied by the authenticated host.
    -- No private server token or weight data is embedded in this client source.
    local encoded=nil
    local loadSlice=os.clock()
    local function loading(stage,fraction)
        if not alive then error("Unloaded",0)end
        if os.clock()-loadSlice>=.005 then
            status(stage.." · "..math.floor(fraction*100).."%")
            task.wait();loadSlice=os.clock()
        end
    end
    local provider=env.SolaceExperimentalModelProvider
    assert(type(provider)=="function", "Solace: authenticated model provider missing")
    local rawBytes=provider()
    assert(type(rawBytes)=="string" and #rawBytes==Policy.bytes, "Solace: experimental model bytes invalid")
    local bytes=buffer.fromstring(rawBytes)
    rawBytes=nil
    encoded=nil
    local network=Policy.load(bytes,loading)
    bytes=nil
    ready=true
    status(enabled and ("ON - "..waitState()) or "OFF")

    local function warnOnce(value)
        local now=os.clock()
        if now-errorAt>3 then errorAt=now;warn("[Experimental] "..tostring(value))end
    end
    local function install(object,key,factory)
        local original=object[key]
        assert(type(original)=="function","Missing "..key.." interface")
        local wrapper=factory(original)
        object[key]=wrapper
        table.insert(hooked,{object=object,key=key,wrapper=wrapper,original=original})
    end
        local function attachTurbo(input,prediction,const)
        local function vec(value)
            if typeof(value)=="vector"then return value end
            return vector.create(value.X,value.Y,value.Z)
        end
        local proxy,sourceMatch,padSourceTurbo
        local cachedTick,cachedPrint,cachedIndex
        -- Cache the executor's full-GC discovery across match rebinds.
        local numericKeys=env.SolaceTurboTimerKeysV18
        if type(numericKeys)~="table" then
            numericKeys={}
            env.SolaceTurboTimerKeysV18=numericKeys
        end
        local function discover()
            if primeIsTouchClient or #numericKeys>0 or type(getgc)~="function" then return end
            local now=os.clock()
            if type(env.SolaceTurboTimerScanAtV18)=="number" and
                now-env.SolaceTurboTimerScanAtV18<6 then return end
            env.SolaceTurboTimerScanAtV18=now
            local ok,items=pcall(getgc,true)
            if not ok or type(items)~="table" then
                ok,items=pcall(getgc)
            end
            if not ok or type(items)~="table" then return end
            for _,item in items do
                if type(item)=="table" and rawget(item,1)=="boost" and
                    rawget(item,7)=="supersonicTime" and #item==13 then
                    numericKeys[#numericKeys+1]=item
                end
            end
        end
        discover()
        local function timer(car,index,name)
            if type(car[name])=="number"then return car[name]end
            for _,keys in numericKeys do
                if type(car[keys[2]])=="number"and type(car[keys[3]])=="number"and type(car[keys[4]])=="number"then return car[keys[index]]end
            end
            return nil
        end
        local function refresh(self,force)
            local match=self.match
            local print=match and self.prints and self.prints[match.tick]
            if not print then
                -- On a touch client, 1 missing prediction print can otherwise
                -- discard a partly evaluated 2.7M-parameter AI decision.
                -- Only keep the last VERIFIED snapshot for a short gap.
                if primeIsTouchClient and not force and
                   match==sourceMatch and cachedPrint~=nil and proxy~=nil and
                   cachedTick~=nil and self.localIndex==cachedIndex and
                   type(match.tick)=="number" and
                   match.tick>=cachedTick and match.tick-cachedTick<=4 and
                   lastProgress>0 and os.clock()-lastProgress<=.085 and
                   proxy.arena.phase=="play" then
                    P=proxy
                    return
                end
                -- Longer gaps, replays and new matches still wait for data.
                P=nil
                matchWaiting=waitState()
                return
            end
            -- _remember refreshes corrected data immediately. A following step
            -- with the same print can reuse it without rebuilding every table.
            if not force and match==sourceMatch and match.tick==cachedTick
                and print==cachedPrint and self.localIndex==cachedIndex then
                P=proxy
                return
            end
            if match~=sourceMatch then
                reset();sourceMatch=match;padSourceTurbo=nil
                local arena={cars={},boostPads={},phase=print[1],ball={}}
                function arena:IsBallScored()return self.phase~="play"end
                function arena.ball:GetState()return self.state end
                proxy={arena=arena,tick=match.tick,localCarId=self.localIndex}
                function proxy:LocalCar()return self.localCarId and self.arena.cars[self.localCarId]end
            end
            proxy.tick=match.tick;proxy.localCarId=self.localIndex
            lastMatchSnapshotAt=os.clock()
            local arena=proxy.arena
            arena.phase=print[1]
            if lastObservedPhase~=arena.phase then
                reset()
                lastObservedPhase=arena.phase
            end
            local ballState=arena.ball.state
            if not ballState then ballState={};arena.ball.state=ballState end
            ballState.pos=vec(print[6])
            ballState.vel=vec(print[7])
            ballState.angVel=vec(print[8])
            for i,record in match.cars do
                local at=9+(i-1)*7
                local car=arena.cars[i]
                if not car or car.source~=record.car then
                    car={id=i,source=record.car}
                    function car:GetState()return self.state end
                    arena.cars[i]=car
                end
                car.team=record.team
                local flags=print[at+6]
                assert(type(flags)=="number","Incomplete Turbo Soccer car snapshot")
                -- Reuse per-car state and rotation tables rather than allocating
                -- multiple new tables on every 120 Hz prediction update.
                local st=car.state
                if not st then
                    st={rot={}}
                    car.state=st
                end
                local rot=st.rot
                local forward,up=vec(print[at+3]),vec(print[at+4])
                st.pos=vec(print[at])
                st.vel=vec(print[at+1])
                st.angVel=vec(print[at+2])
                rot.forward=forward
                rot.up=up
                rot.right=vector.cross(up,forward)
                st.boost=print[at+5]
                st.isOnGround=bit32.band(flags,1)~=0
                st.hasJumped=bit32.band(flags,2)~=0
                st.hasDoubleJumped=bit32.band(flags,4)~=0
                st.hasFlipped=bit32.band(flags,8)~=0
                st.isFlipping=bit32.band(flags,16)~=0
                st.isJumping=bit32.band(flags,32)~=0
                st.isDemoed=bit32.band(flags,2048)~=0
                local measuredJumpTime=timer(record.car,4,"airTimeSinceJump")
                if type(measuredJumpTime)=="number" then
                    st.airTimeSinceJump=measuredJumpTime
                else
                    if st.isOnGround or not st.hasJumped then
                        car.primeFallbackJumpStartTick=nil
                        st.airTimeSinceJump=0
                    else
                        car.primeFallbackJumpStartTick=car.primeFallbackJumpStartTick or match.tick
                        st.airTimeSinceJump=math.max(0,(match.tick-car.primeFallbackJumpStartTick)*(const.TICK_TIME or 1/120))
                    end
                end
                local measuredFlipTime=timer(record.car,3,"flipTime")
                if type(measuredFlipTime)=="number" then
                    st.flipTime=measuredFlipTime
                elseif primeIsTouchClient then
                    if st.isOnGround or not st.hasFlipped then
                        car.primeFallbackFlipTick=nil
                        st.flipTime=math.huge
                    else
                        car.primeFallbackFlipTick=car.primeFallbackFlipTick or match.tick
                        st.flipTime=math.max(0,(match.tick-car.primeFallbackFlipTick)*(const.TICK_TIME or 1/120))
                    end
                else
                    st.flipTime=measuredFlipTime
                end
            end
            for i=#arena.cars,#match.cars+1,-1 do arena.cars[i]=nil end
            local rawPads=assert(match.pads and match.pads.pads,"Missing Turbo Soccer boost pads")
            if padSourceTurbo~=rawPads then
                -- Turbo Soccer pad locations are fixed for this match.
                -- On touch clients, reuse the verified 34 positional records
                -- if only the external per-frame pad table was replaced.
                -- pad.isActive and pad.cooldown are still updated below.
                if #arena.boostPads~=34 then
                    arena.boostPads={}
                    local index=0
                    for _,positions in {const.PADS_BIG,const.PADS_SMALL}do
                        for _,position in positions do
                            index+=1
                            arena.boostPads[index]={pos=vec(position)}
                        end
                    end
                    assert(index==34,"Unsupported Turbo Soccer boost-pad layout")
                end
                padSourceTurbo=rawPads
            end
            for i,pad in arena.boostPads do
                local raw=assert(rawPads[i],"Missing Turbo Soccer boost pad")
                pad.isActive=raw.isActive
                pad.cooldown=raw.isActive and 0 or raw.cooldown or (raw.ticks and raw.ticks*(const.TICK_TIME or 1/120))
                assert(type(pad.cooldown)=="number","Missing Turbo Soccer boost-pad timer")
            end
            cachedTick,cachedPrint,cachedIndex=match.tick,print,self.localIndex
            P=proxy
            matchWaiting=arena.phase~="play" and "Waiting for round" or
                (proxy.localCarId and "Waiting for round" or "Waiting for match")
            if proxy~=identity or proxy.tick~=lastTick then lastProgress=os.clock()end
            lastTick=proxy.tick
        end
        install(input,"read",function(original)
            return function(controls,camera,allowed,...)
                if alive then
                    if primeIsTouchClient then
                        primeLastGate=type(allowed)=="boolean" and tostring(allowed) or type(allowed)
                    end
                    local nextBlocked=(allowed~=true) and not(primeIsTouchClient and allowed==nil)
                    if nextBlocked~=blocked then reset()end
                    blocked=nextBlocked
                end
                return original(controls,camera,allowed,...)
            end
        end)
        install(prediction,"step",function(original)
            return function(self,controls,...)
                if alive and type(self.localIndex)=="number"then
                    local good,why=pcall(refresh,self)
                    if not good then reset();P=nil;matchWaiting=waitState();warnOnce(why)end
                    local now=os.clock()
                    local own=P and P:LocalCar()
                    if good and enabled and ready and not manualOverride and not blocked and not typing and actionFresh(now) and own
                        and own==carIdentity and P==identity and P.arena==arenaIdentity
                        and not own.state.isDemoed and not P.arena:IsBallScored()
                        and now-lastProgress<0.7 and controls then
                        controls=table.clone(controls)
                        controls.throttle,controls.steer,controls.pitch,controls.yaw,controls.roll=action[1],action[2],action[3],action[4],action[5]
                        controls.jump,controls.boost,controls.handbrake=action[6]>0,action[7]>0,action[8]>0
                        primeLastControlAt=now
                        if primeControlRecoveryCount>0 and
                           now-primeLastControlRecoveryAt>20 then
                            primeControlRecoveryCount=0
                        end
                        primeAppliedControls+=1
                        for i=1,8 do previous[i]=action[i]end
                    end
                end
                if alive and not enabled and os.clock()<neutralUntil then
                    controls=neutralInput(controls)
                end
                return original(self,controls,...)
            end
        end)
        if type(prediction._remember)=="function"then install(prediction,"_remember",function(original)
            return function(self,...)
                local result=table.pack(original(self,...))
                if alive and self.localIndex then
                    local good,why=pcall(refresh,self,true)
                    if not good then reset();P=nil;matchWaiting=waitState();warnOnce(why)end
                end
                return table.unpack(result,1,result.n)
            end
        end)end
        if type(prediction.reset)=="function"then install(prediction,"reset",function(original)
            return function(self,...)
                if alive then reset();P=nil;sourceMatch=nil;identity=nil end
                return original(self,...)
            end
        end)end
        Input,Prediction=input,prediction
        attachedAt=os.clock();lastProgress=0
        matchWaiting=waitState()
        if not primeIsTouchClient and type(getgc)=="function"then pcall(function()
            for _,item in getgc(true)do
                if type(item)=="table"and rawget(item,"match")and rawget(item,"prints")and type(rawget(item,"localIndex"))=="number"then
                    local mt=getmetatable(item)
                    if mt==prediction or(type(mt)=="table"and mt.__index==prediction)then
                        local good=pcall(refresh,item)
                        if good and P then break end
                    end
                end
            end
        end)end
        status(enabled and ("ON · "..waitState()) or "OFF")
    end

    local function attach(input,prediction)
        Input,Prediction=input,prediction
        attachedAt=os.clock();lastProgress=0
        install(prediction,"Step",function(original)
            return function(self,...)
                if alive then
                    P=self
                    local tick=self.tick or 0
                    if self~=identity or tick~=lastTick then lastProgress=os.clock()end
                    lastTick=tick
                end
                return original(self,...)
            end
        end)
        if type(prediction.Clear)=="function"then install(prediction,"Clear",function(original)
            return function(self,...)
                if alive and self==P then reset();P=nil;identity=nil end
                return original(self,...)
            end
        end)end
        if type(input.Gate)=="function"then install(input,"Gate",function(original)
            return function(value,...)
                if alive then
                    local nextBlocked=value==true
                    if nextBlocked~=blocked then reset()end
                    blocked=nextBlocked
                end
                return original(value,...)
            end
        end)end
        install(input,"Read",function(original)
            return function(...)
                local controls=original(...)
                if not alive then return controls end
                if not enabled then
                    if os.clock()<neutralUntil then return neutralInput(controls) end
                    return controls
                end
                if manualOverride or typing then return controls end
                if os.clock()-lastProgress>0.7 then return controls end
                if not ready or blocked or not P or not P.localCarId then return controls end
                -- PRIME_SOL_BLOXX_TRAINING_V1: no server match data (training/free play): stay idle.
                if (tonumber(P.lastSnapshotTick) or -1)<0 then return controls end
                local now=os.clock()
                local own=P:LocalCar()
                if not own or own~=carIdentity or P~=identity or P.arena~=arenaIdentity or own.state and own.state.isDemoed then return controls end
                local selected=action
                if not selected or not actionFresh(now) then return controls end
                local result=table.clone(controls)
                result.throttle,result.steer,result.pitch,result.yaw,result.roll=selected[1],selected[2],selected[3],selected[4],selected[5]
                -- Keep each policy action's jump duration; never add alternating jump pulses.
                result.jump,result.boost,result.handbrake=selected[6]>0,selected[7]>0,selected[8]>0
                for i=1,8 do previous[i]=selected[i]end
                return result
            end
        end)
        if type(getgc)=="function"then
            pcall(function()
                for _,item in getgc(true)do
                    if type(item)=="table" and rawget(item,"shadow") and rawget(item,"carsById") and rawget(item,"arena")then
                        local mt=getmetatable(item)
                        if mt==prediction or (type(mt)=="table" and mt.__index==prediction)then P=item;lastTick=item.tick;lastProgress=os.clock();break end
                    end
                end
            end)
        end
        status(enabled and ("ON · "..waitState()) or "OFF")
    end
    local acquisitionAt,acquiring=0,false
    local function acquire()
        if Input or acquiring or os.clock()<acquisitionAt then return end
        acquisitionAt=os.clock()+2;acquiring=true
        task.spawn(function()
            local hookStart=#hooked
            local good,why=pcall(function()
                if game.PlaceId==101880234193261 then
                    local scripts=LP:FindFirstChild("PlayerScripts")
                    local function modules(holder,clientOverride)
                        local shared=holder and holder:FindFirstChild("Shared")
                        local client=clientOverride or(holder and holder:FindFirstChild("Client"))
                        local net=shared and shared:FindFirstChild("Net")
                        local sim=shared and shared:FindFirstChild("Sim")
                        local im=client and client:FindFirstChild("Input")
                        local pm=net and net:FindFirstChild("Prediction")
                        local cm=sim and sim:FindFirstChild("Const")
                        if im and pm and cm then return im,pm,cm end
                    end
                    local im,pm,cm=modules(scripts)
                    if not im and scripts then
                        for _,holder in scripts:GetDescendants()do
                            im,pm,cm=modules(holder)
                            if im then break end
                        end
                    end
                    if not im and not(scripts and scripts:FindFirstChild("PrivateLiveHost"))then
                        im,pm,cm=modules(RS,RS:FindFirstChild("Client")or(scripts and scripts:FindFirstChild("Client")))
                    end
                    if im then
                        local input,prediction,const=require(im),require(pm),require(cm)
                        if alive and not Input then attachTurbo(input,prediction,const)end
                    end
                    return
                end
                local shared=RS:FindFirstChild("Shared")
                local playerScripts=LP:FindFirstChild("PlayerScripts")
                local client=playerScripts and playerScripts:FindFirstChild("Client")
                local net=shared and shared:FindFirstChild("Net")
                local inputModule=client and client:FindFirstChild("Input")
                local predictionModule=net and net:FindFirstChild("Prediction")
                if not(inputModule and predictionModule)then return end
                local input=require(inputModule);local prediction=require(predictionModule)
                if alive and not Input then attach(input,prediction)end
            end)
            acquiring=false
            if not good then
                -- Roll back partial attachment before the next acquire attempt.
                for i=#hooked,hookStart+1,-1 do
                    local h=hooked[i]
                    if h.object[h.key]==h.wrapper then h.object[h.key]=h.original end
                    hooked[i]=nil
                end
                reset();P=nil;Input=nil;Prediction=nil;attachedAt=0
                identity=nil;arenaIdentity=nil;carIdentity=nil;opponentIdentity=nil
                matchWaiting=waitState();status("ON · "..matchWaiting);warnOnce(why)
            end
        end)
    end
    -- Recover prediction modules swapped on a new round, without scanning each frame.
    local function rebindTurboIfStalled()
        if game.PlaceId~=101880234193261 or not enabled or not Input then return end
        local now=os.clock()
        local inRoundPause=(P and P.arena and P.arena.phase~="play") or
            (lastMatchSnapshotAt>0 and now-lastMatchSnapshotAt<14 and not P)
        local timeout=inRoundPause and 12 or 2.5
        local progressAt=lastProgress>0 and lastProgress or attachedAt
        local primeNoControlAttempts = primeIsTouchClient and
            P~=nil and P.arena~=nil and P.arena.phase=="play" and
            not blocked and not typing and not manualOverride and
            attachedAt>0 and now-attachedAt>6 and
            lastPublished>0 and now-lastPublished<1 and
            decisions>0 and (primeLastControlAt==0 or now-primeLastControlAt>5) and
            primeControlRecoveryCount<2 and now-primeLastControlRecoveryAt>8
        local primeSimulationStalled = progressAt>0 and now-progressAt>=timeout
        if (not primeSimulationStalled and not primeNoControlAttempts)
            or now-lastResyncAttempt<5 then return end
        if primeNoControlAttempts then
            primeControlRecoveryCount+=1
            primeLastControlRecoveryAt=now
            status("ON - RECONNECTING CONTROLS")
        end
        lastResyncAttempt=now
        reset()
        for i=#hooked,1,-1 do
            local h=hooked[i]
            if h.object[h.key]==h.wrapper then h.object[h.key]=h.original end
            hooked[i]=nil
        end
        P,Input,Prediction,refreshGame=nil,nil,nil,nil
        identity,arenaIdentity,carIdentity,opponentIdentity=nil,nil,nil,nil
        lastObservedPhase=nil
        matchWaiting=waitState()
        lastProgress=now
    end
    local padArena,padSource,pads
    local function snapshot()
        if refreshGame then refreshGame() end
        if not P or not P.tick or not P.localCarId then return nil,waitState() end
        local arena=P.arena
        local car=P:LocalCar()
        if not arena or not car then return nil,waitState() end
        if blocked then return nil,waitState() end
        if arena:IsBallScored()then return nil,"Goal · Waiting for kickoff"end
        local st=car:GetState()
        if st.isDemoed then return nil,"Respawning"end
        if padArena~=arena or padSource~=arena.boostPads then
            pads=Observation.mapPads(arena.boostPads);padArena,padSource=arena,arena.boostPads
        end
        local opponent
        for _,other in arena.cars do
            if other~=car and other.team~=car.team and (not opponent or other.id<opponent.id) then opponent=other end
        end
        local ball=arena.ball:GetState()
        local isCenter=math.abs(ball.pos.x)<1 and math.abs(ball.pos.y)<1 and vector.magnitude(ball.vel)<1 and st.isOnGround and vector.magnitude(st.vel)<10 and vector.magnitude(st.pos-ball.pos)>1000
        local changed=P~=identity or arena~=arenaIdentity or car~=carIdentity or opponent~=opponentIdentity or(P.tick<(nextTick-16))
        if changed or(isCenter and not centered)then reset();primeLastControlAt=0 end
        identity,arenaIdentity,carIdentity,opponentIdentity=P,arena,car,opponent
        centered=isCenter
        return {tick=P.tick,ball=ball,own=st,opponent=opponent and opponent:GetState(),team=car.team}
    end
    local primeJobStartedAt=0
    local primeExpiredJobs=0
    local primeExpiredStreak=0
    local primeRetryAfter=0
    local primeRecentLatency=math.huge
    local primeFastDecisions=0
    primeMobileReset=function()
        if not primeIsTouchClient then return end
        -- Expiration penalties only apply to the match which incurred them.
        primeExpiredStreak=0
        primeRetryAfter=0
        primeRecentLatency=math.huge
        primeFastDecisions=0
        primeJobStartedAt=0
    end
    local averageFrame=1/60
    local function publish(frame)
        if not pending then return end
        local result=pending;pending=nil
        if result.generation==generation and os.clock()-result.started<=MAX_ACTION_AGE then
            local flags=Observation.flags(frame.own)
            local best,chosen=Policy.select(result.logits,flags)
            action=chosen;actionStarted=result.started;lastPublished=os.clock();decisions+=1
            computeMs=result.compute*1000;latencyMs=(os.clock()-result.started)*1000
            if primeIsTouchClient then
                primeExpiredStreak=0
                primeRetryAfter=0
                if primeRecentLatency==math.huge then
                    primeRecentLatency=latencyMs
                else
                    primeRecentLatency=primeRecentLatency*.78+latencyMs*.22
                end
                if latencyMs<80 then
                    primeFastDecisions=math.min(8,primeFastDecisions+1)
                else
                    primeFastDecisions=0
                end
            end
            if primeIsTouchClient then
                if averageFrame>1/40 then
                    primeSlowScore=math.max(0,primeSlowScore-.15)
                elseif latencyMs>150 then
                    primeSlowScore=math.min(1,primeSlowScore+.18)
                elseif latencyMs<90 then
                    primeSlowScore=math.max(0,primeSlowScore-.10)
                end
            end
            if (primeLastControlAt==0 or os.clock()-primeLastControlAt>1.5) then
                status(string.format("ON - AI DECISIONS / NO CONTROL ATTEMPT - %.0f ms",latencyMs))
            else
                status(string.format("ON - Playing - %.0f FPS - %.0f ms",1/math.max(averageFrame,.001),latencyMs))
            end
        elseif result.generation==generation then
            latencyMs=(os.clock()-result.started)*1000
            if primeIsTouchClient then primeSlowScore=1 end
            status(string.format("ON - COMPUTE TOO SLOW - %.0f ms",(os.clock()-result.started)*1000))
        end
    end
    connect(RunService.Heartbeat,function(dt)
        if not alive then return end
        averageFrame=averageFrame*.9+math.min(dt,.1)*.1
        -- No prediction polling or module searches while the bot is OFF.
        if not enabled then return end
        rebindTurboIfStalled()
        acquire()
        if action and not actionFresh(os.clock()) then action=nil;status("ON - COMPUTE DELAY") end
        typing=UIS:GetFocusedTextBox()~=nil
        if typing then
            if action or pending or job then reset() end
            status("ON - INPUT PAUSED")
            return
        end
        if manualOverride then
            if action or pending or job then reset() end
            status("ON - MANUAL CONTROL")
            return
        end
        if Input and lastProgress>0 and os.clock()-lastProgress>0.8 then
            if action or pending or job then reset() end
            status("ON · "..waitState())
            return
        end
        local worked,why=pcall(function()
            local frame,waiting=snapshot()
            if not frame then
                if job or action or pending then reset()end
                centered=false
                status("ON · "..waiting)
                return
            end
            publish(frame)
            -- A completed decision older than MAX_ACTION_AGE gets rejected.
            -- Cancel its coroutine early rather than wasting subsequent frames.
            if job and primeJobStartedAt>0 and
               os.clock()-primeJobStartedAt>MAX_ACTION_AGE then
                local expired=job
                job=nil
                if type(coroutine.close)=="function" and
                   coroutine.status(expired)=="suspended" then
                    pcall(coroutine.close,expired)
                end
                primeJobStartedAt=0
                nextTick=frame.tick
                if primeIsTouchClient then
                    primeExpiredJobs+=1
                    primeExpiredStreak=math.min(8,primeExpiredStreak+1)
                    primeFastDecisions=0
                    primeRecentLatency=math.huge
                    -- Keep touch-only inference pacing and bounded backoff.
                    if primeExpiredStreak>=2 then
                        primeRetryAfter=os.clock()+math.min(.8,.12*primeExpiredStreak)
                    end
                    primeSlowScore=1
                    if primeExpiredJobs==1 then
                        status("ON - MOBILE COMPUTE LIMIT")
                    end
                else
                    status("ON - COMPUTE TIMEOUT / RETRY")
                end
            end
            if primeIsTouchClient and game.PlaceId==101880234193261 and os.clock()-primeLastDiagnosticsAt>10 then
                primeLastDiagnosticsAt=os.clock()
                local age=primeLastControlAt>0 and (os.clock()-primeLastControlAt) or -1
                if latencyMs>250 or age<0 or age>1.5 or (primeLastGate~="true" and primeLastGate~="nil") then
                    warn(string.format("[PRIME SOL] mobile inference %.0f ms, control age %.1f s, decisions %d, blocked %s, cpu boost %.0f%%",
                        latencyMs,age,decisions,tostring(blocked),primeSlowScore*100))
                    warn(string.format("[PRIME SOL] controls attempted %d, input gate %s, round tick %s",primeAppliedControls,primeLastGate,tostring(frame.tick)))
                end
            end
            if not job and frame.tick>=nextTick and
               (not primeIsTouchClient or os.clock()>=primeRetryAfter) then
                local obs=Observation.build(frame.ball,frame.own,frame.opponent,pads,previous,frame.team)
                local requestedGeneration,requestedTick= generation,frame.tick
                local began=os.clock()
                primeJobStartedAt=began
                -- 120 Hz match ticks: 8=67ms baseline, 6=50ms, 4=33ms.
                -- Speed up only when several FULL original-model passes
                -- have completed promptly and Roblox is above ~50 FPS.
                local primeInterval=8
                if primeIsTouchClient and primeExpiredStreak==0 then
                    if averageFrame<=1/52 and primeFastDecisions>=3 and
                       primeRecentLatency<70 then
                        primeInterval=4
                    elseif averageFrame<=1/46 and
                       primeRecentLatency<115 then
                        primeInterval=6
                    end
                end
                nextTick=frame.tick+primeInterval
                job=coroutine.create(function()
                    local sliceStart=os.clock();local compute=0
                    local function checkpoint()
                        if not alive or not enabled or generation~=requestedGeneration then error("cancelled",0)end
                        local duration=os.clock()-sliceStart
                        if duration>=primeComputeBudget(averageFrame,os.clock()-began)then
                            compute+=duration;coroutine.yield();sliceStart=os.clock()
                        end
                    end
                    local logits=network:forward(obs,checkpoint)
                    compute+=os.clock()-sliceStart
                    return {generation=requestedGeneration,tick=requestedTick,started=began,logits=table.clone(logits),compute=compute}
                end)
            end
            if job then
                local current=job
                local success,result=coroutine.resume(current)
                if not success then job=nil;error(result,0)end
                if coroutine.status(current)=="dead"then
                    job=nil;pending=result;publish(frame)
                        end
            end
        end)
        if not worked then
            reset();status("ON · Data error · "..tostring(why):sub(1,60));warnOnce(why)
        end
    end)
    if enabled then acquire() end
end,function(problem)return tostring(problem)end)
if ok then break end
if alive then
    ready=false;reset()
    for i=#connections,connectionStart+1,-1 do connections[i]:Disconnect();connections[i]=nil end
    for i=#hooked,1,-1 do
        local h=hooked[i]
        if h.object[h.key]==h.wrapper then h.object[h.key]=h.original end
        hooked[i]=nil
    end
    P,Input,Prediction,refreshGame=nil,nil,nil,nil
    status(enabled and ("ON · "..waitState()) or "OFF")
    warn("[Experimental] "..tostring(err))
    task.wait(2)
end
end
end)
