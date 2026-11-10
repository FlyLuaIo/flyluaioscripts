-- *****************************************************************
-- Don't modify this file
-- created by Wei Shuai <cpuwolf@gmail.com> 2024-05-16
-- *****************************************************************
local Qmdev = oop.class()

local bit = require("bit")
-- Initialize Qmdev object fields.
-- No parameters.
-- No return value.
function Qmdev:init()
    self.QmdevId = 0
    -- Optional: every QmdevId this device model has reported.  The hardware id
    -- is a CRC32 of the USB product-name string, so a firmware change or a new
    -- batch renames the device and the old id stops matching.  Device scripts
    -- list all of them, e.g.
    --     self.QmdevId  = 0x247CC218
    --     self.QmdevIds = {0x247CC218, 0x31E593F2}
    self.QmdevIds = nil
    self.FastTurnsPerSecond = 40
    self.MaxBrightness = 100
    self.KeyTable = {}
    self.Bits = {}

    -- uluaLog('Qmdev:init')
end

-- The ids this device answers to.  QmdevIds wins when a device script sets it,
-- otherwise the single QmdevId is used, so existing scripts behave unchanged.
function Qmdev:IdList()
    if self.QmdevIds ~= nil and #self.QmdevIds > 0 then
        return self.QmdevIds
    end
    return { self.QmdevId }
end

-- Send one config record to every id of this model.  A record aimed at an id
-- that is not present is dropped by the core (it logs "UPD_CFG dropped"), so
-- sending to all of them is how a model with several hardware ids is covered.
function Qmdev:SendConfig(str)
    for _, id in ipairs(self:IdList()) do
        uluaQmdevConfig(id, str)
    end
end

function Qmdev:SendRegisterKey(KeyIdx, PressStr, ReleaseStr, FastStr)
    for _, id in ipairs(self:IdList()) do
        uluaQmdevRegisterKey(id, KeyIdx, PressStr, ReleaseStr, FastStr)
    end
end

function Qmdev:SendClearKey(KeyIdx)
    for _, id in ipairs(self:IdList()) do
        uluaQmdevClearKey(id, KeyIdx)
    end
end

-- Set FastTurnsPerSecond and MaxBrightness if provided.
-- @ftpsdefval: (number, optional) Fast turns per second default value.
-- @maxBright: (number, optional) Maximum brightness value.
-- No return value.
function Qmdev:CfgInit(ftpsdefval, maxBright)
    self.FastTurnsPerSecond = ftpsdefval == nil and self.FastTurnsPerSecond or ftpsdefval
    self.MaxBrightness = maxBright == nil and self.MaxBrightness or maxBright
end

-- Add a key index to KeyTable if not already present. Log if already assigned.
-- @KeyIdx: (number) The key index to add.
-- No return value.
function Qmdev:AddKey(KeyIdx)
    if self.KeyTable[KeyIdx] == nil then
        self.KeyTable[KeyIdx] = true
    else
        uluaLog(self:getClassName() .. " [" .. KeyIdx .. "] already assigned")
    end
end

-- uluaQmdevConfig(7, 'ROTATE;"f";0;1;1;1;0;0;380;"B:AUTOPILOT_Speed"')
-- config encoder rotation
-- @DecKey: (number) Decrement key index
-- @IncKey: (number) Increment key index
-- @Rpnstr: (string) RPN string for the encoder
-- @SlowStep: (number, optional) Slow step value (default 1)
-- @FastStep: (number, optional) Fast step value (default 1)
-- @StepMode: (number, optional) Step mode (default 0)
-- @MinStep: (number, optional) Minimum step value (default 0)
-- @MaxStep: (number, optional) Maximum step value (default 99999)
-- No return value.
function Qmdev:CfgEncTypeFull(DataType, DecKey, IncKey, Rpnstr, SlowStep, FastStep, StepMode, MinStep, MaxStep)
    if math.abs(DecKey - IncKey) < 1 or DecKey < 0 or IncKey < 0 then
        error("key id error")
    end
    self:AddKey(DecKey)
    self:AddKey(IncKey)
    SlowStep = SlowStep == nil and 1 or SlowStep
    FastStep = FastStep == nil and 1 or FastStep
    StepMode = StepMode == nil and 0 or StepMode
    MinStep = MinStep == nil and 0 or MinStep
    MaxStep = MaxStep == nil and 99999 or MaxStep
    str = 'ROTATE;"' .. DataType .. '";' .. tostring(DecKey) .. ';' .. tostring(IncKey) .. ';'
    str = str .. tostring(FastStep) .. ';' .. tostring(SlowStep) .. ';'
    str = str .. tostring(StepMode) .. ';'
    str = str .. tostring(MinStep) .. ';' .. tostring(MaxStep) .. ';'
    str = str .. '"' .. Rpnstr .. '"'
    self:SendConfig(str)
    -- uluaLog(self.QmdevId .. ', ' .. str)
end

function Qmdev:CfgEncFull(DecKey, IncKey, Rpnstr, SlowStep, FastStep, StepMode, MinStep, MaxStep)
    self:CfgEncTypeFull("a", DecKey, IncKey, Rpnstr, SlowStep, FastStep, StepMode, MinStep, MaxStep)
end

-- Configure an encoder with default step and mode values.
-- @DecKey: (number) Decrement key index
-- @IncKey: (number) Increment key index
-- @Rpnstr: (string) RPN string for the encoder
-- No return value.
function Qmdev:CfgEnc(DecKey, IncKey, Rpnstr)
    self:CfgEncFull(DecKey, IncKey, Rpnstr)
end

-- @KeyIdx: (number) Key index
-- @BeventStr: (string) B Event string
-- @RpnStr: (string) RPN string
-- uluaQmdevRegisterKey(7, 39, 'uluaSet(uluaFind("B:AIRLINER_ARPT"), 1-uluaGet(uluaFind("(L:BTN_ARPT_FILTER_ACTIVE)")))', "")
-- No return value.
function Qmdev:CfgTog(KeyIdx, BeventStr, RpnStr)
    self:AddKey(KeyIdx)
    str = 'uluaSet(uluaFind("' .. BeventStr .. '"), 1-uluaGet(uluaFind("' .. RpnStr .. '")))'
    self:SendRegisterKey(KeyIdx, str, "", "")
    -- uluaLog(self.QmdevId .. ', ' .. str)
end

-- @KeyIdx: (number) Key index
-- @FuncPressStr: (string) Lua code for key press
-- @FuncReleaseStr: (string, optional) Lua code for key release
-- uluaQmdevRegisterKey(2, 71, "qmcp737c_zibo738_cmd_disconnect(1)", "qmcp737c_zibo738_cmd_disconnect(0)")
-- No return value.
function Qmdev:CfgFc(KeyIdx, FuncPressStr, FuncReleaseStr, FuncFastStr)
    self:AddKey(KeyIdx)
    FuncReleaseStr = FuncReleaseStr == nil and "" or FuncReleaseStr
    FuncFastStr = FuncFastStr == nil and "" or FuncFastStr
    self:ClearKey(KeyIdx)
    self:SendRegisterKey(KeyIdx, FuncPressStr, FuncReleaseStr, FuncFastStr)
    -- uluaLog(self.QmdevId .. ', ' .. FuncPressStr .. ', '.. FuncReleaseStr .. ', '.. FuncFastStr)
end

-- Clear all registered lua script strings of a key, so it can be re-registered.
-- @KeyIdx: (number) Key index
-- No return value.
function Qmdev:ClearKey(KeyIdx)
    self:SendClearKey(KeyIdx)
    self.KeyTable[KeyIdx] = nil
end

-- Long press
_G.LongPressStartTime = {}
_G.LongPressTimeoutHandle = {}
_G.LongPressFunc = {}
_G.ShortPressFunc = {}
_G.InitPressFunc = {}
_G.ReleaseFunc = {}

-- global callback function
_G.QmdevPressTimeoutCallBackFunc = function(KeyIdx)
    _G.LongPressFunc[KeyIdx]()
end
_G.QmdevPressCallBackFunc = function(KeyIdx, WaitMs)
    -- uluaLog("Press key " .. KeyIdx)
    _G.LongPressStartTime[KeyIdx] = uluagetTimestamp()
    _G.LongPressTimeoutHandle[KeyIdx] = uluasetTimeout("_G.QmdevPressTimeoutCallBackFunc(" .. tostring(KeyIdx) .. ")",
        WaitMs)
    if _G.InitPressFunc[KeyIdx] ~= nil then
        _G.InitPressFunc[KeyIdx]()
    end
end

_G.QmdevReleaseCallBackFunc = function(KeyIdx, WaitMs)
    if uluagetTimestamp() - _G.LongPressStartTime[KeyIdx] > WaitMs then
        uluaLog("Long Press key " .. KeyIdx)
        if _G.ReleaseFunc[KeyIdx] ~= nil then
            _G.ReleaseFunc[KeyIdx]()
        end
    else
        uluaLog("Short Press key " .. KeyIdx)
        uluaclearTimeout(_G.LongPressTimeoutHandle[KeyIdx])
        _G.ShortPressFunc[KeyIdx]()
        if _G.ReleaseFunc[KeyIdx] ~= nil then
            _G.ReleaseFunc[KeyIdx]()
        end
    end
end
-- @KeyIdx: (number) Key index
-- @WaitMs: (number) long press wait milliseconds
-- @LongPressFunc: (function) long press triggered function
-- @ShortPressFunc: (function) Short press triggered function
-- @InitPressFunc: (function, optional) when key down call back function
-- Qmdev:CfgLongFc(2, 1000, FlapsSet, FlapsSet)
-- No return value.
function Qmdev:CfgLongFc(KeyIdx, WaitMs, LongPressFunc, ShortPressFunc, InitPressFunc, ReleaseFunc)
    self:AddKey(KeyIdx)
    if type(LongPressFunc) == "function" then
        _G.LongPressFunc[KeyIdx] = LongPressFunc
    else
        uluaLog("CfgLongFc: wrong params 1")
    end
    if type(ShortPressFunc) == "function" then
        _G.ShortPressFunc[KeyIdx] = ShortPressFunc
    else
        uluaLog("CfgLongFc: wrong params 2")
    end
    if InitPressFunc ~= nil then
        if type(InitPressFunc) == "function" then
            _G.InitPressFunc[KeyIdx] = InitPressFunc
        else
            uluaLog("CfgLongFc: wrong params 3")
        end
    end
    if ReleaseFunc ~= nil then
        if type(ReleaseFunc) == "function" then
            _G.ReleaseFunc[KeyIdx] = ReleaseFunc
        else
            uluaLog("CfgLongFc: wrong params 4")
        end
    end
    strpress = "_G.QmdevPressCallBackFunc(" .. tostring(KeyIdx) .. "," .. tostring(WaitMs) .. ")"
    strrelease = "_G.QmdevReleaseCallBackFunc(" .. tostring(KeyIdx) .. "," .. tostring(WaitMs) .. ")"
    -- uluaLog(strpress)
    -- uluaLog(strrelease)
    self:SendRegisterKey(KeyIdx, strpress, strrelease, "")
end

-- CfgCmd(2, 9, "39101 (>K:ROTOR_BRAKE)", "")
-- @KeyIdx: (number) Key index
-- @RpnPressStr: (string) RPN string for key press
-- @RpnReleaseStr: (string, optional) RPN string for key release
-- No return value.
function Qmdev:CfgRpn(KeyIdx, RpnPressStr, RpnReleaseStr)
    RpnReleaseStr = RpnReleaseStr == nil and "" or RpnReleaseStr
    self:CfgCmd(KeyIdx, RpnPressStr, RpnReleaseStr)
    -- uluaLog(self.QmdevId ..', ' .. RpnPressStr.. ', '.. RpnReleaseStr)
end

-- MF AnalogInput: hub writes ADC into keysmap[MapToBit]; PollAnalogs() maps in Lua.
-- @KeyIdx: (number) keysmap index (JSON MapToBit)
-- @storeRpn: (string) MSFS write op e.g. '(>L:A_WR_GAIN)'; XP: dataref path for uluaSet
-- @baseline, @scale: (number) value = (baseline - adc) / scale
-- @clampLo, @clampHi: (number, optional) clamp to [lo, hi]; default 0, 1
-- @postOffset: (number, optional) subtract after scale; default 0
--   Example: CfgAnalog(0, '(>L:FOO)', 220, 219)
-- No return value.
function Qmdev:CfgAnalog(KeyIdx, storeRpn, baseline, scale, clampLo, clampHi, postOffset)
    if type(storeRpn) ~= 'string' or storeRpn == '' then
        uluaLog('CfgAnalog: storeRpn must be a non-empty string for bit ' .. tostring(KeyIdx))
        return
    end
    if type(baseline) ~= 'number' or type(scale) ~= 'number' then
        uluaLog('CfgAnalog: baseline/scale must be numbers for bit ' .. tostring(KeyIdx))
        return
    end
    if scale == 0 then
        uluaLog('CfgAnalog: scale must be non-zero for bit ' .. tostring(KeyIdx))
        return
    end
    clampLo = clampLo == nil and 0 or clampLo
    clampHi = clampHi == nil and 1 or clampHi
    postOffset = postOffset == nil and 0 or postOffset
    if type(clampLo) ~= 'number' or type(clampHi) ~= 'number' then
        uluaLog('CfgAnalog: clampLo/clampHi must be numbers for bit ' .. tostring(KeyIdx))
        return
    end
    if type(postOffset) ~= 'number' then
        uluaLog('CfgAnalog: postOffset must be a number for bit ' .. tostring(KeyIdx))
        return
    end
    if self.Analogs == nil then
        self.Analogs = {}
    end
    -- keysmap board id = class name (MF ProductName); optional self.ProductName override
    local board = self.ProductName
    if board == nil or board == '' then
        board = self:getClassName()
    end
    local path = 'cpuwolf/flyluaio/' .. board .. '/keysmap[' .. tostring(KeyIdx) .. ']'
    local dr = iDataRef:New(path)
    if dr == nil then
        uluaLog('CfgAnalog: missing ' .. path)
        return
    end
    local entry = {
        dr = dr,
        store = storeRpn,
        baseline = baseline,
        scale = scale,
        lo = clampLo,
        hi = clampHi,
        postOffset = postOffset,
    }
    -- XP: resolve dataref once at cfg time (uluaFind is too slow for FrameLoop)
    if uluaCmdBegin ~= nil then
        entry.storeDr = uluaFind(storeRpn)
        if entry.storeDr == nil then
            uluaLog('CfgAnalog: missing store ' .. storeRpn)
            return
        end
    end
    self.Analogs[#self.Analogs + 1] = entry
end

-- Apply pending AnalogInput changes (Lua math; write final value only).
-- No return value.
function Qmdev:PollAnalogs()
    if self.Analogs == nil then
        return
    end
    for i = 1, #self.Analogs do
        local a = self.Analogs[i]
        if a.dr:ChangedUpdate() then
            local v = (a.baseline - a.dr:GetOld()) / a.scale - a.postOffset
            if v < a.lo then
                v = a.lo
            elseif v > a.hi then
                v = a.hi
            end
            if uluaCmdBegin == nil then
                uluaWriteCmd(tostring(v) .. ' ' .. a.store)
            else
                uluaSet(a.storeDr, v)
            end
        end
    end
end

-- uluaQmdevConfig(2, 'ASSIGN;6;"laminar/B738/autopilot/change_over_press"')
-- @KeyIdx: (number) Key index
-- @CmdPressStr: (string) Command string for key press
-- @CmdReleaseStr: (string, optional) Command string for key release
-- No return value.
function Qmdev:CfgCmd(KeyIdx, CmdPressStr, CmdReleaseStr)
    self:AddKey(KeyIdx)
    str = 'ASSIGN;' .. tostring(KeyIdx) .. ';"' .. CmdPressStr .. '"'
    if CmdReleaseStr ~= nil then
        str = str .. ';"' .. CmdReleaseStr .. '"'
    end
    self:SendConfig(str)
    -- uluaLog(self.QmdevId .. ', ' .. str)
end

-- uluaQmdevConfig(2, 'DFKEY;3;1;0;"laminar/B738/switches/autopilot/at_arm"')
-- uluaQmdevConfig(2, 'DFKEY;3;;0;"laminar/B738/switches/autopilot/at_arm"')
-- uluaQmdevConfig(2, 'DFKEY;3;1;;"laminar/B738/switches/autopilot/at_arm"')
-- @ValStr: (string) dataref string for XP or B event for MSFS
-- @PressInt: (number, optional) Integer value for press
-- @ReleaseInt: (number, optional) Integer value for release
-- No return value.
function Qmdev:CfgVal(KeyIdx, ValStr, PressInt, ReleaseInt)
    self:AddKey(KeyIdx)
    --PressInt = PressInt == nil and 1 or PressInt
    --ReleaseInt = ReleaseInt == nil and 0 or ReleaseInt
    str = 'DFKEY;' .. tostring(KeyIdx) .. ';'
    str = str .. (PressInt == nil and '' or tostring(PressInt)) .. ';'
    str = str .. (ReleaseInt == nil and '' or tostring(ReleaseInt)) .. ';"' .. ValStr .. '"'
    self:SendConfig(str)
    -- uluaLog(self.QmdevId .. ', ' .. str)
end

-- uluaQmdevConfig(7, 'TDFKEY;48;"B:AUTOPILOT_Baro_1_QNH";0;1')
-- @ValStr: (string) dataref string for XP or B event for MSFS
-- No return value.
function Qmdev:CfgValT(KeyIdx, ValStr, Int0, Int1)
    self:AddKey(KeyIdx)
    str = 'TDFKEY;' .. tostring(KeyIdx) .. ';"'
    str = str .. ValStr .. '";'
    str = str .. (Int0 == nil and '0' or tostring(Int0)) .. ';'
    str = str .. (Int0 == nil and '1' or tostring(Int1))
    self:SendConfig(str)
    -- uluaLog(self.QmdevId .. ', ' .. str)
end

-- =========================Bits
-- Bits Get/Set
-- @idx: (number) Index in Bits array
-- @dpath: (string) Dataref path string
-- @revert: (boolean, optional) invert bool threshold result
-- @base: (number, optional) threshold for ilua_bool_ternary (default 0)
-- No return value.
function Qmdev:GetBit(idx, dpath, revert, base)
    self.Bits[idx + 1] = iDataRef:New(dpath, nil, revert, base)
    if self.Bits[idx + 1] == nil then
        error("Qmdev:GetBit Error " .. dpath)
    end
end

-- @idx: (number) Index in Bits array
-- @idr: (handle) Dataref handle
-- @valbase: (number, optional) Base value (default 0)
-- @val: (number, optional) Value to set
-- No return value.
function Qmdev:SetBit(idx, idr, valbase, val)
    valbase = valbase == nil and 0 or valbase
    if val == nil then
        hdl = self.Bits[idx + 1]
        if hdl:ChangedUpdate() then
            local bitval = hdl:GetOldBit()
            -- uluaLog(string.format("SetBit=%f", bitval))
            uluaSet(idr, bitval)
        end
    else
        uluaSet(idr, ilua_bool_ternary(val, valbase))
    end
end

-- @idx: (number) Index in Bits array
-- @val: (number) Value to set as invalid
-- No return value.
function Qmdev:FreshBit(idx, val)
    self.Bits[idx + 1]:Invalid(val)
end

-- No parameters. Invalidates all bit values in Bits.
-- No return value.
function Qmdev:FreshBits()
    for k, v in pairs(self.Bits) do
        v:Invalid(-1)
    end
end

------------------------------------------------------------
-- PID position switch

_G["QmdevPosSwitch"] = {
    PosStatusDr = {},
    RpnIncStr = {},
    RpnDecStr = {},
    PosExpect = {},
    PosStepSize = {},
    PosDelay = {},

    RpnIncDr = {},
    RpnDecDr = {},
    DecimalAccu = {}
}

_G.QmdevPosSwitch.IsDecimal = function(fnum)
    if math.floor(fnum) ~= fnum then
        uluaLog("Contains decimals")
        return true
    end
    return false
end
_G.QmdevPosSwitch.allocator = IndexAllocator.new()

_G.QmdevPosSwitchInit = function(rpnstring, step, rpnIncstring, rpnDecstring, delay, decaccu)
    local idx = _G.QmdevPosSwitch.allocator:alloc()
    delayact = delay == nil and 100 or delay
    _G.QmdevPosSwitch.DecimalAccu[idx] = decaccu == nil and 0.1 or decaccu
    if _G.QmdevPosSwitch.PosExpect[idx] ~= nil then
        uluaLog(string.format("_G.QmdevPosSwitch.Init Duplicated %d, change 1st param", idx))
    end

    _G.QmdevPosSwitch.PosStepSize[idx] = step
    _G.QmdevPosSwitch.PosExpect[idx] = -1
    _G.QmdevPosSwitch.PosStatusDr[idx] = uluaFind(rpnstring)
    _G.QmdevPosSwitch.RpnIncStr[idx] = rpnIncstring
    _G.QmdevPosSwitch.RpnDecStr[idx] = rpnDecstring
    _G.QmdevPosSwitch.PosDelay[idx] = delayact
    if uluaCmdBegin ~= nil then
        _G.QmdevPosSwitch.RpnIncDr[idx] = uluaFind(rpnIncstring)
        _G.QmdevPosSwitch.RpnDecDr[idx] = uluaFind(rpnDecstring)
    end
    return idx
end

_G.QmdevPosSwitchSet = function(idx, dnum)
    _G.QmdevPosSwitch.PosExpect[idx] = dnum
    _G.QmdevPosSwitchSetAction(idx)
end

_G.QmdevPosSwitchSetAction = function(idx)
    local pos = uluaGet(_G.QmdevPosSwitch.PosStatusDr[idx])
    local steps = (_G.QmdevPosSwitch.PosExpect[idx] - pos) / _G.QmdevPosSwitch.PosStepSize[idx]
    local delta = 0
    if _G.QmdevPosSwitch.IsDecimal(steps) then
        delta = _G.QmdevPosSwitch.DecimalAccu[idx]
    end

    uluaLog(string.format("steps=%d %d = %d ", _G.QmdevPosSwitch.PosExpect[idx], pos, steps))

    if _G.QmdevPosSwitch.RpnIncStr[idx] == _G.QmdevPosSwitch.RpnDecStr[idx] then
        uluaLog("LOOP")
        if steps ~= 0 then
            if uluaCmdBegin == nil then
                uluaWriteCmd(_G.QmdevPosSwitch.RpnIncStr[idx])
            else
                uluaCmdOnce(_G.QmdevPosSwitch.RpnIncDr[idx])
                uluasetTimeout("uluaGet(_G.QmdevPosSwitch.PosStatusDr[" .. tostring(idx) .. "])",
                    _G.QmdevPosSwitch.PosDelay[idx] * 0.8)
            end

            uluasetTimeout("_G.QmdevPosSwitchSetAction(" .. tostring(idx) .. ")", _G.QmdevPosSwitch.PosDelay[idx])
        end
        return
    end

    if steps > 0 then
        for uup = 1, steps do
            uluaLog(string.format("UP %s", _G.QmdevPosSwitch.RpnIncStr[idx]))
            if uluaCmdBegin == nil then
                uluaWriteCmd(_G.QmdevPosSwitch.RpnIncStr[idx])
            else
                uluaCmdOnce(_G.QmdevPosSwitch.RpnIncDr[idx])
                uluasetTimeout("uluaGet(_G.QmdevPosSwitch.PosStatusDr[" .. tostring(idx) .. "])",
                    _G.QmdevPosSwitch.PosDelay[idx] / 2)
            end
            if steps > 1 then
                uluasetTimeout("_G.QmdevPosSwitchSetAction(" .. tostring(idx) .. ")", _G.QmdevPosSwitch.PosDelay[idx])
                break
            end
        end
    elseif steps < 0 then
        steps = steps * -1
        for ddn = 1, steps do
            uluaLog(string.format("DOWN %s", _G.QmdevPosSwitch.RpnDecStr[idx]))
            if uluaCmdBegin == nil then
                uluaWriteCmd(_G.QmdevPosSwitch.RpnDecStr[idx])
            else
                uluaCmdOnce(_G.QmdevPosSwitch.RpnDecDr[idx])
                uluasetTimeout("uluaGet(_G.QmdevPosSwitch.PosStatusDr[" .. tostring(idx) .. "])",
                    _G.QmdevPosSwitch.PosDelay[idx] / 2)
            end
            if steps > 1 then
                uluasetTimeout("_G.QmdevPosSwitchSetAction(" .. tostring(idx) .. ")", _G.QmdevPosSwitch.PosDelay[idx])
                break
            end
        end
    end
end
-- PID position switch string
function Qmdev:GenPSwStr(idx, intexpect)
    return "QmdevPosSwitchSet(" .. tostring(idx) .. ", " .. tostring(intexpect) .. ")"
end

-- PID position switch
function Qmdev:CfgPSw(KeyIdx, idx, presexpect, resexpect)
    resstr = resexpect ~= nil and self:GenPSwStr(idx, resexpect) or ""
    self:AddKey(KeyIdx)
    if resexpect ~= nil then
        self:CfgFc(KeyIdx, self:GenPSwStr(idx, presexpect), resstr)
    else
        self:CfgFc(KeyIdx, self:GenPSwStr(idx, presexpect))
    end
end

-- PID position switch Toggle
function Qmdev:GetPSw(idx)
    return uluaGet(_G.QmdevPosSwitch.PosStatusDr[idx])
end

function Qmdev:PSwDelay(idx, timeout, intexpect)
    local str = "QmdevPosSwitchSet(" .. tostring(idx) .. ", " .. tostring(intexpect) .. ")"
    uluasetTimeout(str, timeout)
end

function Qmdev:PSwTog(idx, timeout, presexpect, resexpect)
    local val = self:GetPSw(idx) == presexpect and resexpect or presexpect
    self:PSwDelay(idx, timeout, val)
    return val
end

_G.QmdevPosSwitchToggle = function(idx, presexpect, resexpect)
    local pos = uluaGet(_G.QmdevPosSwitch.PosStatusDr[idx])
    local val = pos == presexpect and resexpect or presexpect
    uluaLog(string.format("Toggle: %d -> %d ", pos, val))
    local str = "QmdevPosSwitchSet(" .. tostring(idx) .. ", " .. tostring(val) .. ")"
    uluasetTimeout(str, 0)
end
function Qmdev:CfgPSwTog(KeyIdx, idx, presexpect, resexpect)
    self:AddKey(KeyIdx)
    self:CfgFc(KeyIdx,
        "QmdevPosSwitchToggle(" .. tostring(idx) .. "," .. tostring(presexpect) .. "," .. tostring(resexpect) .. ")")
end

-- add a menu in GUI
function Qmdev:AddTogMenu(menuEn, menuCh, globalvarstr)
    uluaAddToggleMenu(self:getClassName() .. ': ' .. menuEn, self:getClassName() .. ': ' .. menuCh, globalvarstr)
end

function Qmdev:swap16(val)
    -- 1. Use bit.band to force the double into a 32-bit integer
    -- and then mask it to just the lowest 16 bits.
    -- This handles negative doubles and large doubles correctly.
    local u16  = bit.band(val, 0xFFFF)

    -- 2. Extract and move the bytes
    local high = bit.rshift(u16, 8)                   -- Move bits 9-16 to 1-8
    local low  = bit.band(bit.lshift(u16, 8), 0xFFFF) -- Move bits 1-8 to 9-16

    -- 3. Combine them
    return bit.bor(high, low)
end

function Qmdev:scaleValue(x)
    local oldMin, oldMax = 0, 1024
    local newMin, newMax = -16383, 16384

    -- Linear mapping formula
    return (x - oldMin) * (newMax - newMin) / (oldMax - oldMin) + newMin
end

function Qmdev.Open(class, ...)
    local self = class:new()
    if self:Init(...) then
        return self
    end
end

return Qmdev
