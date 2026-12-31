-- *****************************************************************
-- created by Wei Shuai <cpuwolf@gmail.com> 2026-08-12
-- WinWing PDC3N (captain / 3N L) for PMDG 737 (USB HID WwPdc3n)
-- MSFS RPN from: PMDG-737.mfproj (WINCTRL 3N PDC L only)
-- *****************************************************************

if ilua_require_ifly_737max8() then return end

-- Do not remove below lines: hardware detection
local wwpdc3n = com.sim.qm.Wwpdc3n.Open()
if not wwpdc3n then return end
-- Do not remove above lines: hardware detection

uluaLog('Wwpdc3n for IFLY 737MAX (capt)')

-------------------- Input Keys Binding ---------------------
-- Push buttons (Button 1..9 -> bits 0..8)
wwpdc3n:CfgRpn(0, "19 (>L:VC_Instruments_trigger_VAL,number)", "20 (>L:VC_Instruments_trigger_VAL,number)")  -- FPV
wwpdc3n:CfgRpn(1, "23 (>L:VC_Instruments_trigger_VAL,number)", "24 (>L:VC_Instruments_trigger_VAL,number)")  -- MTRS
wwpdc3n:CfgRpn(2, "63 (>L:VC_Instruments_trigger_VAL,number)", "64 (>L:VC_Instruments_trigger_VAL,number)")  -- WXR
wwpdc3n:CfgRpn(3, "67 (>L:VC_Instruments_trigger_VAL,number)", "68 (>L:VC_Instruments_trigger_VAL,number)")  -- STA
wwpdc3n:CfgRpn(4, "71 (>L:VC_Instruments_trigger_VAL,number)", "72 (>L:VC_Instruments_trigger_VAL,number)")  -- WPT
wwpdc3n:CfgRpn(5, "75 (>L:VC_Instruments_trigger_VAL,number)", "76 (>L:VC_Instruments_trigger_VAL,number)")  -- ARPT
wwpdc3n:CfgRpn(6, "79 (>L:VC_Instruments_trigger_VAL,number)", "80 (>L:VC_Instruments_trigger_VAL,number)")  -- DATA
wwpdc3n:CfgRpn(7, "83 (>L:VC_Instruments_trigger_VAL,number)", "84 (>L:VC_Instruments_trigger_VAL,number)")  -- POS
wwpdc3n:CfgRpn(8, "87 (>L:VC_Instruments_trigger_VAL,number)", "88 (>L:VC_Instruments_trigger_VAL,number)")  -- TERR


-- VOR1 selector (Buttons 10..12 -> bits 9..11: VOR / OFF / ADF)
local pswh_efisvor1 = QmdevPosSwitchInit("(L:VC_CAPT_EFIS_VORADF_L_SW_VAL,number)", 10,
    "40 (>L:VC_Instruments_trigger_VAL,number)",
    "39 (>L:VC_Instruments_trigger_VAL,number)", 300)
wwpdc3n:CfgPSw(9, pswh_efisvor1, 0)
wwpdc3n:CfgPSw(10, pswh_efisvor1, 10)
wwpdc3n:CfgPSw(11, pswh_efisvor1, 20)

-- VOR2 selector (Buttons 13..15 -> bits 12..14: VOR / OFF / ADF)
local pswh_efisvor2 = QmdevPosSwitchInit("(L:VC_CAPT_EFIS_VORADF_R_SW_VAL,number)", 10,
    "60 (>L:VC_Instruments_trigger_VAL,number)",
    "59 (>L:VC_Instruments_trigger_VAL,number)", 300)
wwpdc3n:CfgPSw(12, pswh_efisvor2, 0)
wwpdc3n:CfgPSw(13, pswh_efisvor2, 10)
wwpdc3n:CfgPSw(14, pswh_efisvor2, 200)

-- Push buttons (Buttons 16..19 -> bits 15..18)
wwpdc3n:CfgRpn(15, "15 (>L:VC_Instruments_trigger_VAL,number)", "16 (>L:VC_Instruments_trigger_VAL,number)")  -- MINS push (RST)
wwpdc3n:CfgRpn(16, "47 (>L:VC_Instruments_trigger_VAL,number)", "48 (>L:VC_Instruments_trigger_VAL,number)")  -- CTR
wwpdc3n:CfgRpn(17, "55 (>L:VC_Instruments_trigger_VAL,number)", "56 (>L:VC_Instruments_trigger_VAL,number)")  -- TFC
wwpdc3n:CfgRpn(18, "35 (>L:VC_Instruments_trigger_VAL,number)", "36 (>L:VC_Instruments_trigger_VAL,number)")  -- BARO push (STD)

-- MINS/BARO fast-repeat knobs (Buttons 20..23 -> bits 19..22)
-- mfproj FULL variants accumulate L:CAMinsKnob / L:CABaroKnob, reset on release
local key_mins_fast_timeout_handle = nil
function ifly_min_fast_dec()
    uluaLog("mini--")
    uluaWriteCmd("11 (>L:VC_Instruments_trigger_VAL,number)")
    key_mins_fast_timeout_handle = uluasetTimeout("ifly_min_fast_dec()", 50)
end

function ifly_min_stop()
    if key_mins_fast_timeout_handle ~= nil then
        uluaclearTimeout(key_mins_fast_timeout_handle)
    end
end

wwpdc3n:CfgFc(19, 'ifly_min_fast_dec()', 'ifly_min_stop()')
function ifly_min_fast_inc()
    uluaLog("mini++")
    uluaWriteCmd("12 (>L:VC_Instruments_trigger_VAL,number)")
    key_mins_fast_timeout_handle = uluasetTimeout("ifly_min_fast_inc()", 50)
end

wwpdc3n:CfgFc(20, 'ifly_min_fast_inc()', 'ifly_min_stop()')

local key_baro_fast_timeout_handle = nil
function ifly_baro_fast_dec()
    uluaLog("baro--")
    uluaWriteCmd("31 (>L:VC_Instruments_trigger_VAL,number)")
    key_baro_fast_timeout_handle = uluasetTimeout("ifly_baro_fast_dec()", 50)
end

function ifly_baro_stop()
    if key_baro_fast_timeout_handle ~= nil then
        uluaclearTimeout(key_baro_fast_timeout_handle)
    end
end

wwpdc3n:CfgFc(21, 'ifly_baro_fast_dec()', 'ifly_baro_stop()')

function ifly_baro_fast_inc()
    uluaLog("baro++")
    uluaWriteCmd("32 (>L:VC_Instruments_trigger_VAL,number)")
    key_baro_fast_timeout_handle = uluasetTimeout("ifly_baro_fast_inc()", 50)
end

wwpdc3n:CfgFc(22, 'ifly_baro_fast_inc()', 'ifly_baro_stop()')

-- MINS RADIO/BARO selector (Buttons 24/25 -> bits 23/24)
wwpdc3n:CfgRpn(23, "7 (>L:VC_Instruments_trigger_VAL,number)") -- RADIO
wwpdc3n:CfgRpn(24, "8 (>L:VC_Instruments_trigger_VAL,number)") -- BARO

-- BARO IN/HPA selector (Buttons 26/27 -> bits 25/26)
wwpdc3n:CfgRpn(25, "27 (>L:VC_Instruments_trigger_VAL,number)") -- IN
wwpdc3n:CfgRpn(26, "28 (>L:VC_Instruments_trigger_VAL,number)") -- HPA

-- Mode rotary (Buttons 28..31 -> bits 27..30: APP / VOR / MAP / PLN)
local pswh_efismode = QmdevPosSwitchInit("(L:VC_CAPT_EFIS_ND_Mode_SW_VAL,number)", 10,
    "44 (>L:VC_Instruments_trigger_VAL,number)",
    "43 (>L:VC_Instruments_trigger_VAL,number)", 300)
wwpdc3n:CfgPSw(27, pswh_efismode, 0)
wwpdc3n:CfgPSw(28, pswh_efismode, 10)
wwpdc3n:CfgPSw(29, pswh_efismode, 20)
wwpdc3n:CfgPSw(30, pswh_efismode, 30)

-- Range rotary (Buttons 32..39 -> bits 31..38: 5..640)
local pswh_efisrange = QmdevPosSwitchInit("(L:VC_CAPT_EFIS_ND_Range_SW_VAL,number)", 10,
    "52 (>L:VC_Instruments_trigger_VAL,number)",
    "51 (>L:VC_Instruments_trigger_VAL,number)", 300)
wwpdc3n:CfgPSw(31, pswh_efisrange, 30)
wwpdc3n:CfgPSw(32, pswh_efisrange, 40)
wwpdc3n:CfgPSw(33, pswh_efisrange, 50)
wwpdc3n:CfgPSw(34, pswh_efisrange, 60)
wwpdc3n:CfgPSw(35, pswh_efisrange, 70)
wwpdc3n:CfgPSw(36, pswh_efisrange, 80)
wwpdc3n:CfgPSw(37, pswh_efisrange, 90)
wwpdc3n:CfgPSw(38, pswh_efisrange, 100)

-- MINS / BARO knob turns (Buttons 40..45 -> bits 39..44)
-- onHold repeats the same ROTOR_BRAKE step (keysmap fast-repeat)
local key_mins_lowfast_timeout_handle = nil
function ifly_min_lowfast_dec()
    uluaLog("mini-")
    uluaWriteCmd("11 (>L:VC_Instruments_trigger_VAL,number)")
    key_mins_lowfast_timeout_handle = uluasetTimeout("ifly_min_lowfast_dec()", 500)
end

function ifly_min_lowstop()
    if key_mins_lowfast_timeout_handle ~= nil then
        uluaclearTimeout(key_mins_lowfast_timeout_handle)
    end
end

wwpdc3n:CfgFc(39, 'ifly_min_lowfast_dec()', 'ifly_min_lowstop()')

function ifly_min_lowfast_inc()
    uluaLog("mini+")
    uluaWriteCmd("12 (>L:VC_Instruments_trigger_VAL,number)")
    key_mins_lowfast_timeout_handle = uluasetTimeout("ifly_min_lowfast_inc()", 500)
end

wwpdc3n:CfgFc(41, 'ifly_min_lowfast_inc()', 'ifly_min_lowstop()')

local key_baro_lowfast_timeout_handle = nil
function ifly_baro_lowfast_dec()
    uluaLog("baro-")
    uluaWriteCmd("31 (>L:VC_Instruments_trigger_VAL,number)")
    key_baro_lowfast_timeout_handle = uluasetTimeout("ifly_baro_lowfast_dec()", 500)
end

function ifly_baro_lowstop()
    if key_baro_lowfast_timeout_handle ~= nil then
        uluaclearTimeout(key_baro_lowfast_timeout_handle)
    end
end

wwpdc3n:CfgFc(42, 'ifly_baro_lowfast_dec()', 'ifly_baro_lowstop()')

function ifly_baro_lowfast_inc()
    uluaLog("baro+")
    uluaWriteCmd("32 (>L:VC_Instruments_trigger_VAL,number)")
    key_baro_lowfast_timeout_handle = uluasetTimeout("ifly_baro_lowfast_inc()", 500)
end

wwpdc3n:CfgFc(44, 'ifly_baro_lowfast_inc()', 'ifly_baro_lowstop()')

--wwpdc3n:CfgRpn(39, "11 (>L:VC_Instruments_trigger_VAL,number)") -- MINS DEC
--wwpdc3n:CfgRpn(40, 'ifly_min_stop()')  -- MINS Neutral
--wwpdc3n:CfgRpn(41, '12 (>L:VC_Instruments_trigger_VAL,number)')  -- MINS INC
--wwpdc3n:CfgRpn(42, "31 (>L:VC_Instruments_trigger_VAL,number)") -- BARO DEC
--wwpdc3n:CfgRpn(43, '0 (>L:CABaroKnob,number)')  -- BARO Neutral
--wwpdc3n:CfgRpn(44, "32 (>L:VC_Instruments_trigger_VAL,number)")  -- BARO INC

-------------------- Backlight ---------------------
-- mfproj BACKLIGHT: (L:BL_MainCA, number) $*100; HID BKL takes 0..255
wwpdc3n:GetBkl('(L:VC_CAPT_Main_Panel_Light_SW_VAL)', 2.55)

local dr_power
dr_power = iDataRef:New('(L:iFly737MAX_Sound_DCPower_VAL)')



GlobalFrameLoopManager:add(function()
    -- Avoid flooding USB HID with unchanged backlight values
    -- if dr_power:ChangedUpdate() then
    -- 	wwpdc3n:SetBkl(0)
    -- end

    wwpdc3n:SetBkl()
end)
