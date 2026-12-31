-- *****************************************************************
-- created by Wei Shuai <cpuwolf@gmail.com> 2026-08-08
-- MobiFlight KayeRoof / Kaye Roof for IFLY 737
-- MSFS RPN from: IFLY 737
-- *****************************************************************
if ilua_require_ifly_737max8() then return end

-- Do not remove below lines: hardware detection
local kayeroof = com.sim.mf.KayeRoof.Open()
if not kayeroof then return end
-- Do not remove above lines: hardware detection

uluaLog('MobiFlight KayeRoof for IFLY 737')

-- ===========================================================
-- button binding (keysmap bits from mobiflight/KayeRoof.json)

---- LIGHT BRT (Encoder MapToBits 54..57; mfproj onLeft=+, onRight=-)
function INTEG_LT_inc1_action(isup)
    uluaWriteCmd("11 (>L:VC_Miscellaneous_trigger_VAL,number) 114 (>L:VC_Instruments_trigger_VAL,number)")
end

function INTEG_LT_inc2_action()
    uluaWriteCmd("49 (>L:VC_Miscellaneous_trigger_VAL,number) 116 (>L:VC_Instruments_trigger_VAL,number)")

    uluasetTimeout("INTEG_LT_inc1_action()", 100)
end

kayeroof:CfgFc(54, "INTEG_LT_inc2_action()")

function INTEG_LT_dec1_action(isup)
    uluaWriteCmd("10 (>L:VC_Miscellaneous_trigger_VAL,number) 113 (>L:VC_Instruments_trigger_VAL,number)")
end

function INTEG_LT_dec2_action()
    uluaWriteCmd("48 (>L:VC_Miscellaneous_trigger_VAL,number) 115 (>L:VC_Instruments_trigger_VAL,number)")

    uluasetTimeout("INTEG_LT_dec1_action()", 100)
end

kayeroof:CfgFc(57, "INTEG_LT_dec2_action()")

function INTEG_LT_inc3_action(isup)
    uluaWriteCmd("11 (>L:VC_Miscellaneous_trigger_VAL,number) 114 (>L:VC_Instruments_trigger_VAL,number)")
end

function INTEG_LT_inc4_action()
    uluaWriteCmd("49 (>L:VC_Miscellaneous_trigger_VAL,number) 116 (>L:VC_Instruments_trigger_VAL,number)")

    uluasetTimeout("INTEG_LT_inc3_action()", 100)
end

kayeroof:CfgFc(55, "INTEG_LT_inc4_action()")

function INTEG_LT_dec5_action(isup)
    uluaWriteCmd("10 (>L:VC_Miscellaneous_trigger_VAL,number) 113 (>L:VC_Instruments_trigger_VAL,number)")
end

function INTEG_LT_dec6_action()
    uluaWriteCmd("48 (>L:VC_Miscellaneous_trigger_VAL,number) 115 (>L:VC_Instruments_trigger_VAL,number)")

    uluasetTimeout("INTEG_LT_dec5_action()", 100)
end

kayeroof:CfgFc(56, "INTEG_LT_dec6_action()")
--kayeroof:CfgRpn(54, '11 (>L:VC_Miscellaneous_trigger_VAL,number)')
--kayeroof:CfgRpn(57, '10 (>L:VC_Miscellaneous_trigger_VAL,number)')
--kayeroof:CfgRpn(55, '11 (>L:VC_Miscellaneous_trigger_VAL,number)')
--kayeroof:CfgRpn(56, '10 (>L:VC_Miscellaneous_trigger_VAL,number)')

-- GNADIRS_1 GND / OFF / CONT (bits 0..2) → IR1
local pswhignition1 = QmdevPosSwitchInit("(L:VC_Engine_1_Start_SW_VAL)", 10, "4 (>L:VC_Engine_APU_trigger_VAL,number)",
    "3 (>L:VC_Engine_APU_trigger_VAL,number)",
    500)
kayeroof:CfgPSw(0, pswhignition1, 0)
kayeroof:CfgPSw(1, pswhignition1, 10)
kayeroof:CfgPSw(2, pswhignition1, 20)

-- GNADIRS_2 GND / OFF / CONT (bits 3..5) → IR3
local pswhignition2 = QmdevPosSwitchInit("(L:VC_Engine_2_Start_SW_VAL)", 10, "6 (>L:VC_Engine_APU_trigger_VAL,number)",
    "5 (>L:VC_Engine_APU_trigger_VAL,number)",
    500)
kayeroof:CfgPSw(3, pswhignition2, 0)
kayeroof:CfgPSw(4, pswhignition2, 10)
kayeroof:CfgPSw(5, pswhignition2, 20)


-- GNADIRS_3 OFF / NAV / ATT (bits 6..8) → IR2
local pswh66 = QmdevPosSwitchInit("(L:VC_IRS_1_SW_VAL,number)", 10, "36 (>L:VC_Navigation_trigger_VAL,number)",
    "35 (>L:VC_Navigation_trigger_VAL,number)",
    500)
local pswh76 = QmdevPosSwitchInit("(L:VC_IRS_2_SW_VAL,number)", 10, "38 (>L:VC_Navigation_trigger_VAL,number)",
    "37 (>L:VC_Navigation_trigger_VAL,number)",
    500)

function ir3_for_ir12_action(val)
    uluasetTimeout(kayeroof:GenPSwStr(pswh66, val), 0)
    uluasetTimeout(kayeroof:GenPSwStr(pswh76, val), 100)
end

kayeroof:CfgFc(6, "ir3_for_ir12_action(0)")
kayeroof:CfgFc(7, "ir3_for_ir12_action(20)")
kayeroof:CfgFc(8, "ir3_for_ir12_action(30)")

-- APU BLEED (bit 9)

kayeroof:CfgRpn(9,
    "(L:VC_APU_Bleed_Air_SW_VAL) 0 ==  if{ 37 (>L:VC_Air_Systems_trigger_VAL,number) } els{ 36 (>L:VC_Air_Systems_trigger_VAL,number) }")

-- ELEC PUMP (bit 10)  FOR APU GEN ON/OFF
local apugenoff_flap = iDataRef:New('(L:VC_ELECTRICAL_LIGHT_APU_GEN_OFF_BUS_LIGHT_VAL)')
function apugen2_action(isup)
    if isup > 0 then
        uluaWriteCmd("28 (>L:VC_Electrical_trigger_VAL,number)")
    else
        uluaWriteCmd("27 (>L:VC_Electrical_trigger_VAL,number)")
    end
end

function apugen1_action()
    local isup = apugenoff_flap:Get()
    if isup > 0 then
        uluaWriteCmd("26 (>L:VC_Electrical_trigger_VAL,number)")
    else
        uluaWriteCmd("25 (>L:VC_Electrical_trigger_VAL,number)")
    end
    uluasetTimeout("apugen2_action(" .. tonumber(isup) .. ")", 100)
end

kayeroof:CfgFc(10, "apugen1_action()")

-- WING / ENG1 / ENG2 anti-ice (bits 11..13)
kayeroof:CfgRpn(11,
    "(L:VC_Wing_AntiIce_SW_VAL) 10 ==  if{ 19 (>L:VC_Anti_Ice_trigger_VAL,number) } els{ 20 (>L:VC_Anti_Ice_trigger_VAL,number) }")
kayeroof:CfgRpn(12,
    "(L:VC_Engine_1_AntiIce_SW_VAL) 10 ==  if{ 21 (>L:VC_Anti_Ice_trigger_VAL,number) } els{ 22 (>L:VC_Anti_Ice_trigger_VAL,number) }")
kayeroof:CfgRpn(13,
    "(L:VC_Engine_2_AntiIce_SW_VAL) 10 ==  if{ 23 (>L:VC_Anti_Ice_trigger_VAL,number) } els{ 24 (>L:VC_Anti_Ice_trigger_VAL,number) }")

-- GND CTL (bit 14)  CAB/UTIL&IFE/PASS SEAT
local pswhcabutil = QmdevPosSwitchInit("(L:VC_CAB_UTIL_SW_VAL)", 10, "10 (>L:VC_Electrical_trigger_VAL,number)",
    "9 (>L:VC_Electrical_trigger_VAL,number)",
    500)
local pswhifepass = QmdevPosSwitchInit("(L:VC_IFE_PASS_SEAT_SW_VAL)", 10, "30 (>L:VC_Electrical_trigger_VAL,number)",
    "29 (>L:VC_Electrical_trigger_VAL,number)",
    500)
dr_qmovh_pmdg737_cab_util = iDataRef:New("(L:VC_CAB_UTIL_SW_VAL)")

function cabutil_action()
    local val = 10 - dr_qmovh_pmdg737_cab_util:Get()
    uluasetTimeout(kayeroof:GenPSwStr(pswhcabutil, val), 0)
    uluasetTimeout(kayeroof:GenPSwStr(pswhifepass, val), 100)
end

kayeroof:CfgFc(14, "cabutil_action()")
--kayeroof:CfgRpn(14, "(L:VC_CAB_UTIL_SW_VAL) 10 ==  if{ 9 (>L:VC_Electrical_trigger_VAL,number) } els{ 10 (>L:VC_Electrical_trigger_VAL,number) }")

-- CREW SUPPLY (bit 15) FOR ENG1 GEN BUS
kayeroof:CfgRpn(15,
    "(L:VC_ENG_1_Generator_SW_VAL) 20 ==  if{ 21 (>L:VC_Electrical_trigger_VAL,number) } els{ 22 (>L:VC_Electrical_trigger_VAL,number) }")

-- BAT1 / BAT2 (bits 16..17)
local dr_bat = iDataRef:New('(L:VC_BATTERY_SW_VAL, number)')
local pswhbat = QmdevPosSwitchInit("(L:VC_Flap_Inhibit_SW_VAL, number)", 10,
    "8 (>L:VC_Electrical_trigger_VAL,number)",
    "7 (>L:VC_Electrical_trigger_VAL,number)")
function bat_cover()
    local val = dr_bat:Get() == 10 and 0 or 10
    uluaWriteCmd("8 (>L:VC_Electrical_trigger_VAL,number)")
    uluasetTimeout(kayeroof:GenPSwStr(pswhbat, val), 100)
end

kayeroof:CfgFc(16, "bat_cover()")
--kayeroof:CfgRpn(16, '(L:S_OH_ELEC_BAT1) ! (>L:S_OH_ELEC_BAT1)')
--BAT2 FOR EMER LIGHT
local dr_emer = iDataRef:New('(L:VC_Emergency_Light_SW_VAL,number)')
local pswhemer = QmdevPosSwitchInit("L:VC_Emergency_Light_SW_VAL,number", 10,
    "13 (>L:VC_Miscellaneous_trigger_VAL,number)",
    "12 (>L:VC_Miscellaneous_trigger_VAL,number)")
function emer_cover()
    local val = dr_emer:Get() == 0 and 0 or 10
    uluaWriteCmd("12 (>L:VC_Miscellaneous_trigger_VAL,number)")
    uluasetTimeout(kayeroof:GenPSwStr(pswhemer, val), 100)
end

kayeroof:CfgFc(17, "emer_cover()")
--kayeroof:CfgRpn(17, '(L:S_OH_ELEC_BAT2) ! (>L:S_OH_ELEC_BAT2)')

-- Fuel pumps / MODE SEL / XFEED (bits 18..25)
kayeroof:CfgRpn(18,
    "(L:VC_FUEL_L_AFT_SW_VAL, Bool) if{ 7 (>L:VC_Fuel_trigger_VAL,number) } els{ 6 (>L:VC_Fuel_trigger_VAL,number) }")
kayeroof:CfgRpn(19,
    "(L:VC_FUEL_L_FWD_SW_VAL, Bool) if{ 9 (>L:VC_Fuel_trigger_VAL,number) } els{ 8 (>L:VC_Fuel_trigger_VAL,number) }")
kayeroof:CfgRpn(20,
    "(L:VC_FUEL_CENTER_L_SW_VAL, Bool) if{ 3 (>L:VC_Fuel_trigger_VAL,number) } els{ 2 (>L:VC_Fuel_trigger_VAL,number) }")
kayeroof:CfgRpn(21,
    "(L:VC_FUEL_CENTER_R_SW_VAL, Bool) if{ 5 (>L:VC_Fuel_trigger_VAL,number) } els{ 4 (>L:VC_Fuel_trigger_VAL,number) }")
kayeroof:CfgRpn(22,
    "(L:VC_ELEC_1_HYD_SW_VAL) 10 ==  if{ 6 (>L:VC_Hydraulics_trigger_VAL,number) } els{ 5 (>L:VC_Hydraulics_trigger_VAL,number) }")
kayeroof:CfgRpn(23,
    "(L:VC_FUEL_R_FWD_SW_VAL, Bool) if{ 11 (>L:VC_Fuel_trigger_VAL,number) } els{ 10 (>L:VC_Fuel_trigger_VAL,number) }")
kayeroof:CfgRpn(24,
    "(L:VC_FUEL_R_AFT_SW_VAL, Bool) if{ 13 (>L:VC_Fuel_trigger_VAL,number) } els{ 12 (>L:VC_Fuel_trigger_VAL,number) }")
kayeroof:CfgRpn(25,
    "(L:VC_ELEC_2_HYD_SW_VAL) 10 ==  if{ 8 (>L:VC_Hydraulics_trigger_VAL,number) } els{ 7 (>L:VC_Hydraulics_trigger_VAL,number) }")

-- MASTER SW / START (bits 26..27)
kayeroof:CfgRpn(26,
    "(L:VC_APU_SW_VAL) 10 ==  if{ 7 (>L:VC_Engine_APU_trigger_VAL,number) } els{ 8 (>L:VC_Engine_APU_trigger_VAL,number) }")
kayeroof:CfgRpn(27, "8 (>L:VC_Engine_APU_trigger_VAL,number)")

-- Fire / CVR tests (bits 28..31) — press/release
-- YAW DAMPER
kayeroof:CfgRpn(28,
    "(L:VC_YAW_DAMPER_SW_VAL) 0 ==  if{ 14 (>L:VC_Flight_Control_trigger_VAL,number) } els{ 13 (>L:VC_Flight_Control_trigger_VAL,number) }")
-- PROBE HEAT L
kayeroof:CfgRpn(29,
    "(L:VC_Probe_Heat_1_SW_VAL,number) 0 ==  if{ 16 (>L:VC_Anti_Ice_trigger_VAL,number) } els{ 15 (>L:VC_Anti_Ice_trigger_VAL,number) }")
-- CVR TEST FOR ENG 2 GEN BUS
kayeroof:CfgRpn(30,
    "(L:VC_ENG_2_Generator_SW_VAL) 20 ==  if{ 23 (>L:VC_Electrical_trigger_VAL,number) } els{ 24 (>L:VC_Electrical_trigger_VAL,number) }")
-- PROBE HEAT R
kayeroof:CfgRpn(31,
    "(L:VC_Probe_Heat_2_SW_VAL,number) 0 ==  if{ 18 (>L:VC_Anti_Ice_trigger_VAL,number) } els{ 17 (>L:VC_Anti_Ice_trigger_VAL,number) }")

-- EMER EXIT LT (bits 32..33) FOR ISOLATION VALVE CLOSE/AUTO/OPEN
local pswh20 = QmdevPosSwitchInit("(L:VC_Isolation_Valve_SW_VAL,number)", 10,
    "29 (>L:VC_Air_Systems_trigger_VAL,number)",
    "28 (>L:VC_Air_Systems_trigger_VAL,number)", 500)
kayeroof:CfgPSw(32, pswh20, 0, 10)
kayeroof:CfgPSw(33, pswh20, 20, 10)


-- SEAT BELTS (bit 34) — OFF detent; release → AUTO
local pswh34 = QmdevPosSwitchInit("(L:VC_Fasten_Belts_SW_VAL,number)", 10,
    "16 (>L:VC_Miscellaneous_trigger_VAL,number)",
    "17 (>L:VC_Miscellaneous_trigger_VAL,number)", 500)
kayeroof:CfgPSw(34, pswh34, 0, 20)

-- NO SMOKING (bits 35..36)
local pswh35 = QmdevPosSwitchInit("(L:VC_No_Smoking_SW_VAL,number)", 10,
    "14 (>L:VC_Miscellaneous_trigger_VAL,number)",
    "15 (>L:VC_Miscellaneous_trigger_VAL,number)", 500)
kayeroof:CfgPSw(35, pswh35, 0, 10)
kayeroof:CfgPSw(36, pswh35, 20, 10)

-- EXT LT STROBE (bits 37..38)
local pswh37 = QmdevPosSwitchInit("(L:VC_Position_Light_SW_VAL,number)", 10,
    "31 (>L:VC_Miscellaneous_trigger_VAL,number)",
    "30 (>L:VC_Miscellaneous_trigger_VAL,number)", 500)
kayeroof:CfgPSw(37, pswh37, 0, 10)
kayeroof:CfgPSw(38, pswh37, 20, 10)

-- EXT LT BEACON (bits 39..40)
kayeroof:CfgRpn(39, "33 (>L:VC_Miscellaneous_trigger_VAL,number)")
kayeroof:CfgRpn(40, "32 (>L:VC_Miscellaneous_trigger_VAL,number)")

-- EXT LT WING (bits 41..42)
kayeroof:CfgRpn(41, "35 (>L:VC_Miscellaneous_trigger_VAL,number)")
kayeroof:CfgRpn(42, "34 (>L:VC_Miscellaneous_trigger_VAL,number)")

-- EXT LT NAV (bits 43..44)
kayeroof:CfgRpn(43, "37 (>L:VC_Miscellaneous_trigger_VAL,number)", "36 (>L:VC_Miscellaneous_trigger_VAL,number)")
kayeroof:CfgRpn(44, "28 (>L:VC_Miscellaneous_trigger_VAL,number)", "29 (>L:VC_Miscellaneous_trigger_VAL,number)")

-- EXT LT RWY TURN (bits 45..46)  FOR LANDING LIGHT
local pswh45 = QmdevPosSwitchInit("(L:VC_Landing_Light_1_SW_VAL,number)", 10,
    "19 (>L:VC_Miscellaneous_trigger_VAL,number)",
    "18 (>L:VC_Miscellaneous_trigger_VAL,number)", 500)
local pswh46 = QmdevPosSwitchInit("(L:VC_Landing_Light_2_SW_VAL,number)", 10,
    "21 (>L:VC_Miscellaneous_trigger_VAL,number)",
    "20 (>L:VC_Miscellaneous_trigger_VAL,number)", 500)

function LANDING_LIGHT_action(val)
    uluasetTimeout(kayeroof:GenPSwStr(pswh45, val), 0)
    uluasetTimeout(kayeroof:GenPSwStr(pswh46, val), 100)
end

kayeroof:CfgFc(45, "LANDING_LIGHT_action(20)")
kayeroof:CfgFc(46, "LANDING_LIGHT_action(0)")

-- EXT LT LAND L (bits 47..48) FOR L PACK
local pswh47 = QmdevPosSwitchInit("(L:VC_Pack_1_SW_VAL,number)", 10,
    "25 (>L:VC_Air_Systems_trigger_VAL,number)",
    "24 (>L:VC_Air_Systems_trigger_VAL,number)", 500)
kayeroof:CfgPSw(47, pswh47, 0, 10)
kayeroof:CfgPSw(48, pswh47, 20, 10)

-- EXT LT LAND R (bits 49..50) FOR R PACK
local pswh49 = QmdevPosSwitchInit("(L:VC_Pack_2_SW_VAL,number)", 10,
    "27 (>L:VC_Air_Systems_trigger_VAL,number)",
    "26 (>L:VC_Air_Systems_trigger_VAL,number)", 500)
kayeroof:CfgPSw(49, pswh49, 0, 10)
kayeroof:CfgPSw(50, pswh49, 20, 10)

-- EXT LT NOSE (bits 51..52)  FOR TAXI&RUNWAY TURNOFF
local pswh51 = QmdevPosSwitchInit("(L:VC_Runway_Turnoff_Light_L_SW_VAL,number)", 10,
    "23 (>L:VC_Miscellaneous_trigger_VAL,number)",
    "22 (>L:VC_Miscellaneous_trigger_VAL,number)")
local pswh52 = QmdevPosSwitchInit("(L:VC_Runway_Turnoff_Light_R_SW_VAL,number)", 10,
    "25 (>L:VC_Miscellaneous_trigger_VAL,number)",
    "24 (>L:VC_Miscellaneous_trigger_VAL,number)", 500)

function RUNWAY_TRUNOFF_action(val)
    uluasetTimeout(kayeroof:GenPSwStr(pswh51, val), 0)
    uluasetTimeout(kayeroof:GenPSwStr(pswh52, val), 100)
end

kayeroof:CfgFc(51, "RUNWAY_TRUNOFF_action(10)", "RUNWAY_TRUNOFF_action(0)")
kayeroof:CfgRpn(52, "26 (>L:VC_Miscellaneous_trigger_VAL,number)", "27 (>L:VC_Miscellaneous_trigger_VAL,number)")

-- EXT PWR (bit 53)
function key_53_long_func()
    uluaWriteCmd("17 (>L:VC_Electrical_trigger_VAL,number)")
end

function key_53_short_func()
    uluaWriteCmd(
        "(L:VC_ELECTRICAL_LIGHT_GRD_POWER_AVAILAB_LIGHT_VAL, Bool) if{ 18 (>L:VC_Electrical_trigger_VAL,number) } els{ 17 (>L:VC_Electrical_trigger_VAL,number) }")
end

kayeroof:CfgLongFc(53, 1000, key_53_long_func, key_53_short_func)

--IR1 BUTTON (bits 60) FOR WINDOW HEAT L SIDE&FWD
local win_heatls = iDataRef:New('(L:VC_Window_Heat_1_SW_VAL)')
function win_heatlsf_action(isup)
    if isup > 0 then
        uluaWriteCmd("7 (>L:VC_Anti_Ice_trigger_VAL,number)")
    else
        uluaWriteCmd("8 (>L:VC_Anti_Ice_trigger_VAL,number)")
    end
end

function win_heatls_action()
    local isup = win_heatls:Get()
    if isup > 0 then
        uluaWriteCmd("9 (>L:VC_Anti_Ice_trigger_VAL,number)")
    else
        uluaWriteCmd("10 (>L:VC_Anti_Ice_trigger_VAL,number)")
    end
    uluasetTimeout("win_heatlsf_action(" .. tonumber(isup) .. ")", 100)
end

kayeroof:CfgFc(60, "win_heatls_action()")
--IR3 BUTTON (bits 59) FOR WINDOW HEAT R FWD
kayeroof:CfgRpn(59,
    "(L:VC_Window_Heat_3_SW_VAL,number) 0 ==  if{ 12 (>L:VC_Anti_Ice_trigger_VAL,number) } els{ 11 (>L:VC_Anti_Ice_trigger_VAL,number) }")

--IR2 BUTTON (bits 58) FOR WINDOW HEAT R SIDE
kayeroof:CfgRpn(58,
    "(L:VC_Window_Heat_4_SW_VAL,number) 0 ==  if{ 14 (>L:VC_Anti_Ice_trigger_VAL,number) } els{ 13 (>L:VC_Anti_Ice_trigger_VAL,number) }")

-- ===========================================================
-- Read data for lights (Get* — keep all channels)

-- FIRE L / C / R
kayeroof:GetFireL('(L:VC_YAW_DAMPER_SW_VAL, bool) !')                                                         -- YAW DAMPER LIGHT 0~1.5
kayeroof:GetFireC('(L:VC_ANTIICE_LIGHT_L_ELEV_PITOT_LIGHT_VAL,number) (A:CIRCUIT GENERAL PANEL ON, Bool) * ') -- APU FIRE  0~1.5
kayeroof:GetFireR('(L:VC_ANTIICE_LIGHT_R_ELEV_PITOT_LIGHT_VAL,number) (A:CIRCUIT GENERAL PANEL ON, Bool) * ') -- ENG2 FIRE

-- Anti-ice
kayeroof:GetAntiIceEng2Up('(L:VC_ANTIICE_LIGHT_COWL_VALVE_2_LIGHT_VAL,number)')                                       -- ENG2 AI FAULT
kayeroof:GetAntiIceEng1Down('(L:VC_Engine_1_AntiIce_SW_VAL)')                                                         -- ENG1 AI ON
kayeroof:GetAntiIceEng2Down('(L:VC_Engine_2_AntiIce_SW_VAL)')                                                         -- ENG2 AI ON
kayeroof:GetAntiIceWingDown('(L:VC_Wing_AntiIce_SW_VAL)')                                                             -- WING AI ON
kayeroof:GetAntiIceWingUp('(L:VC_ANTIICE_LIGHT_L_VALVE_LIGHT_VAL) 0 > (L:VC_ANTIICE_LIGHT_R_VALVE_LIGHT_VAL) 0 > or') -- WING AI FAULT
kayeroof:GetAntiIceEng1Up('(L:VC_ANTIICE_LIGHT_COWL_VALVE_1_LIGHT_VAL,number)')                                       -- ENG1 AI FAULT

-- APU BLEED / EXT PWR / ELEC PUMP
kayeroof:GetApuBleedDown('(L:VC_APU_Bleed_Air_SW_VAL)')                                                                                                                                                                                               -- APU BLEED ON
kayeroof:GetApuBleedUp('(L:VC_OVHD_AC_Eng_APU_Bleed_Button_TOP)')                                                                                                                                                                                     -- APU BLEED FAULT
kayeroof:GetExtPwrDown(
'(L:VC_ELECTRICAL_LIGHT_TRANSFER_BUS_OFF_2_LIGHT_VAL,number) 0 == (L:VC_ELECTRICAL_LIGHT_GRD_POWER_AVAILAB_LIGHT_VAL) (L:iFly737MAX_Sound_APU_N1_VAL) 90 >= (L:VC_ELECTRICAL_LIGHT_APU_GEN_OFF_BUS_LIGHT_VAL,number) 0 > and')                        -- EXT PWR AVAIL/ON
kayeroof:GetExtPwrUp('(L:VC_ELECTRICAL_LIGHT_GRD_POWER_AVAILAB_LIGHT_VAL)')                                                                                                                                                                           -- EXT PWR AVAIL
kayeroof:GetElecPumpDown(
'(L:VC_ELECTRICAL_LIGHT_APU_GEN_OFF_BUS_LIGHT_VAL,number) (A:CIRCUIT GENERAL PANEL ON, Bool) * ')                                                                                                                                                     -- APU GEN AVAIL
kayeroof:GetElecPumpUp('(L:I_OH_HYD_YELLOW_ELEC_PUMP_U)')                                                                                                                                                                                             -- Y ELEC PUMP FAULT

-- BAT1 / BAT2
kayeroof:GetBat1Down('(L:VC_BATTERY_SW_VAL) !')                                                              -- BAT1 ON
kayeroof:GetBat1Up('(L:VC_ELECTRICAL_LIGHT_BAT_DISCHARGE_LIGHT_VAL,number)')                                 -- BAT1 FAULT
kayeroof:GetBat2Up('(L:VC_ENGAPU_LIGHT_APU_FAULT_LIGHT_VAL,number)')                                         -- BAT2 FAULT
kayeroof:GetBat2Down('(L:VC_GENERAL_LIGHT_NOT_ARMED_LIGHT_VAL,number) (A:CIRCUIT GENERAL PANEL ON, Bool) *') -- BAT2 ON

-- IR1..3
kayeroof:GetIr1Lower('(L:VC_ANTIICE_LIGHT_WINDOW_HEAT_ON_1_LIGHT_VAL,number) (A:CIRCUIT GENERAL PANEL ON, Bool) * ') -- IR1 ALIGN
kayeroof:GetIr1Up('(L:VC_ANTIICE_LIGHT_WINDOW_OVERHEAT_1_LIGHT_VAL,number) (A:CIRCUIT GENERAL PANEL ON, Bool) * ')   -- IR1 FAULT
kayeroof:GetIr2Lower('(L:VC_ANTIICE_LIGHT_WINDOW_HEAT_ON_4_LIGHT_VAL,number) (A:CIRCUIT GENERAL PANEL ON, Bool) * ') -- IR2 ALIGN
kayeroof:GetIr2Up('(L:VC_ANTIICE_LIGHT_WINDOW_OVERHEAT_4_LIGHT_VAL,number) (A:CIRCUIT GENERAL PANEL ON, Bool) * ')   -- IR2 FAULT
kayeroof:GetIr3Lower('(L:VC_ANTIICE_LIGHT_WINDOW_HEAT_ON_3_LIGHT_VAL,number) (A:CIRCUIT GENERAL PANEL ON, Bool) * ') -- IR3 ALIGN
kayeroof:GetIr3Up('(L:VC_ANTIICE_LIGHT_WINDOW_OVERHEAT_3_LIGHT_VAL,number) (A:CIRCUIT GENERAL PANEL ON, Bool) * ')   -- IR3 FAULT

-- CREW SUPPLY / GND CTL
kayeroof:GetCrewSupply('(L:VC_ELECTRICAL_LIGHT_GEN_OFF_BUS_1_LIGHT_VAL)') -- L ENG GEN OFF BUS
kayeroof:GetGndCtl('(L:VC_IFE_PASS_SEAT_SW_VAL,number) !')                -- CAB/UTIL&IFE/PASS SEAT ON LIGHT

-- Fuel LTK / CTR / RTK / MODE / XFEED
kayeroof:GetLtkPumps1Up('(L:VC_FUEL_LIGHT_AFT_1_LOW_PRESSURE_LIGHT_VAL)')                                                 -- L TK PUMP1 FAULT
kayeroof:GetLtkPumps2Down('(L:VC_FUEL_L_FWD_SW_VAL, bool) !')                                                             -- L TK PUMP2 OFF
kayeroof:GetLtkPumps1Down('(L:VC_FUEL_L_AFT_SW_VAL, bool) !')                                                             -- L TK PUMP1 OFF
kayeroof:GetLtkPumps2Up('(L:VC_FUEL_LIGHT_FWD_1_LOW_PRESSURE_LIGHT_VAL)')                                                 -- L TK PUMP2 FAULT
kayeroof:GetPump1Up('(L:VC_FUEL_LIGHT_CTR_L_LOW_PRESSURE_LIGHT_VAL)')                                                     -- CTR PUMP1 FAULT
kayeroof:GetPump1Down('(L:VC_FUEL_CENTER_L_SW_VAL) !')                                                                    -- CTR PUMP1 OFF
kayeroof:GetPump2Down('(L:VC_FUEL_CENTER_R_SW_VAL) !')                                                                    -- CTR PUMP2 OFF
kayeroof:GetPump2Up('(L:VC_FUEL_LIGHT_CTR_R_LOW_PRESSURE_LIGHT_VAL)')                                                     -- CTR PUMP2 FAULT
kayeroof:GetModeSelDown('(L:I_OH_FUEL_MODE_SEL_L)')                                                                       -- MODE SEL OFF
kayeroof:GetModeSelUp('(L:VC_HYDRAULIC_LIGHT_ELEC_1_LOW_PRESSURE_LIGHT_VAL,number) (A:CIRCUIT GENERAL PANEL ON, Bool) *') -- MODE SEL FAULT
kayeroof:GetRtkPumps1Up('(L:VC_FUEL_LIGHT_FWD_2_LOW_PRESSURE_LIGHT_VAL)')                                                 -- R TK PUMP1 FAULT
kayeroof:GetRtkPumps1Down('(L:VC_FUEL_R_FWD_SW_VAL, bool) !')                                                             -- R TK PUMP1 OFF
kayeroof:GetRtkPumps2Down('(L:VC_FUEL_R_AFT_SW_VAL, bool) !')                                                             -- R TK PUMP2 OFF
kayeroof:GetRtkPumps2Up('(L:VC_FUEL_LIGHT_AFT_2_LOW_PRESSURE_LIGHT_VAL)')                                                 -- R TK PUMP2 FAULT
kayeroof:GetXFeedUp('(L:VC_HYDRAULIC_LIGHT_ELEC_2_LOW_PRESSURE_LIGHT_VAL,number) (A:CIRCUIT GENERAL PANEL ON, Bool) * ')  -- X FEED FAULT
kayeroof:GetXFeedDown('(L:VC_ELECTRICAL_LIGHT_GRD_POWER_AVAILAB_LIGHT_VAL,number) (A:CIRCUIT GENERAL PANEL ON, Bool) * ')

-- APU MASTER / START
kayeroof:GetMasterSwUp('(L:INI_APU_MASTER_FAULT)')                                                            -- APU MASTER FAULT
kayeroof:GetMasterSwDown('(L:VC_APU_SW_VAL) 10 >=')                                                           -- APU MASTER ON
kayeroof:GetStartDown('(L:iFly737MAX_Sound_APU_N1_VAL) 90 < if{ (L:Animation_APU_Inlet_Door_VAL) } els{ 0 }') -- APU START ON
kayeroof:GetStartUp('(L:iFly737MAX_Sound_APU_N1_VAL) 90 >=')                                                  -- APU START AVAIL

-- BAT1V|BAT2V Output pins (mfproj Device "BAT2V|BAT1V", ≠ LedModule)
kayeroof:GetBat1v2('0') -- BAT2V|BAT1V PINS

-- BACKLIGHT (mfproj: A_OH_LIGHTING_OVD * 100)
kayeroof:GetBacklight('(L:VC_OVHD_Panel_Light_C330_VAL)', 340) -- OVHD INTEG LT

local dr_ac_bus = iDataRef:New("(L:iFly737MAX_Sound_DCPower_VAL)")
local dr_dc_bus = iDataRef:New("(L:iFly737MAX_Sound_DCPower_VAL)")

GlobalFrameLoopManager:add(function()
    -- expert code: cold and dark
    local b_ac_bus
    local b_dc_bus
    if dr_ac_bus:ChangedUpdate() then
        b_ac_bus = dr_ac_bus:GetOld()
        b_dc_bus = dr_dc_bus:GetOld()
        if b_ac_bus == 1 then
            -- kayeroof:SetLedsOff()
            -- else
            kayeroof:FreshBacklight()
            kayeroof:FreshBits()
        end
    else
        b_ac_bus = dr_ac_bus:Get()
        b_dc_bus = dr_dc_bus:Get()
    end

    kayeroof:SetLeds()

    if b_ac_bus == 1 then
        kayeroof:SetBacklight()
    else
        kayeroof:SetBacklight(0)
    end
end)
