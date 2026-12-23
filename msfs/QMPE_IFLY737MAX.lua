-- *****************************************************************
-- created by Carson Lou <carsonlu@sohu.com> 2026-12-23
-- *****************************************************************
if ilua_require_ifly_737max8() then
    return
end
-- Do not remove below lines: hardware detection
local qmpe = com.sim.qm.Qmpe.Open()
if not qmpe then return end
-- Do not remove above lines: hardware detection

uluaLog("QMPE for ifly 737MAX8")

-- ===========================================================
-- button binding

-- RMP
local lua_nav1_or_nav2 = 0 -- NAV1 default value
if g_qmpe_pmdg737_use_nav ~= 0 then
    --NAV1/NAV2
    qmpe:CfgRpn(28, "(>K:NAV1_RADIO_FRACT_DEC)")
    qmpe:CfgRpn(29, "(>K:NAV1_RADIO_FRACT_INC)")

    qmpe:CfgRpn(30, "(>K:NAV1_RADIO_WHOLE_DEC)")
    qmpe:CfgRpn(31, "(>K:NAV1_RADIO_WHOLE_INC)")
    qmpe:CfgRpn(33, "(>K:NAV1_RADIO_SWAP)")
    uluaWriteCmd(tostring(lua_nav1_or_nav2) .. " (>L:A32NX_RMP_R_SELECTED_MODE)")
    function set_nav1_nav2()
        uluaWriteCmd(tostring(lua_nav1_or_nav2) .. " (>L:A32NX_RMP_R_SELECTED_MODE)")
        if lua_nav1_or_nav2 == 0 then
            qmpe:CfgRpn(28, "(>K:NAV1_RADIO_FRACT_DEC)")
            qmpe:CfgRpn(29, "(>K:NAV1_RADIO_FRACT_INC)")

            qmpe:CfgRpn(30, "(>K:NAV1_RADIO_WHOLE_DEC)")
            qmpe:CfgRpn(31, "(>K:NAV1_RADIO_WHOLE_INC)")
            qmpe:CfgRpn(33, "(>K:NAV1_RADIO_SWAP)")
        else
            qmpe:CfgRpn(28, "(>K:NAV2_RADIO_FRACT_DEC)")
            qmpe:CfgRpn(29, "(>K:NAV2_RADIO_FRACT_INC)")

            qmpe:CfgRpn(30, "(>K:NAV2_RADIO_WHOLE_DEC)")
            qmpe:CfgRpn(31, "(>K:NAV2_RADIO_WHOLE_INC)")
            qmpe:CfgRpn(33, "(>K:NAV2_RADIO_SWAP)")
        end
    end

    function flip_nav1_nav2()
        lua_nav1_or_nav2 = 1 - lua_nav1_or_nav2
        set_nav1_nav2()
    end

    qmpe:CfgFc(32, "flip_nav1_nav2()")
else
    qmpe:CfgRpn(32, "(L:A32NX_RMP_R_TOGGLE_SWITCH) ! (>L:A32NX_RMP_R_TOGGLE_SWITCH)")
end
-- Power On/Off
qmpe:CfgRpn(4, "17 (>L:VC_Communications_trigger_VAL,number)", "18 (>L:VC_Communications_trigger_VAL,number)")
qmpe:CfgRpn(32, "333 (>L:VC_Navigation_trigger_VAL,number)", "334 (>L:VC_Navigation_trigger_VAL,number)")
-- VHF1
qmpe:CfgRpn(7, "23 (>L:VC_Communications_trigger_VAL,number)", "24 (>L:VC_Communications_trigger_VAL,number)")
-- VHF2
qmpe:CfgRpn(6, "29 (>L:VC_Communications_trigger_VAL,number)", "30 (>L:VC_Communications_trigger_VAL,number)")

-- VHF1 RX
qmpe:CfgRpn(10, "113 (>L:VC_Communications_trigger_VAL,number)")
-- VHF2 RX
qmpe:CfgRpn(11, "122 (>L:VC_Communications_trigger_VAL,number)")
-- INT RX
qmpe:CfgRpn(12, "158 (>L:VC_Communications_trigger_VAL,number)")
-- CAB RX
qmpe:CfgRpn(13, "167 (>L:VC_Communications_trigger_VAL,number)")
-- PA RX
qmpe:CfgRpn(14, "176 (>L:VC_Communications_trigger_VAL,number)")
-- VHF1 TX
qmpe:CfgRpn(15, "83 (>L:VC_Communications_trigger_VAL,number)")
-- VHF2 TX
qmpe:CfgRpn(24, "86 (>L:VC_Communications_trigger_VAL,number)")
-- INT TX
qmpe:CfgRpn(25, "98 (>L:VC_Communications_trigger_VAL,number)")
-- CAB TX
qmpe:CfgRpn(26, "101 (>L:VC_Communications_trigger_VAL,number)")
-- PA TX nop, Airbus PA send is not latched
qmpe:CfgRpn(27, "104 (>L:VC_Communications_trigger_VAL,number)")

-- VHF1 RX volume
qmpe:CfgRpn(16, "116 (>L:VC_Communications_trigger_VAL,number)")
qmpe:CfgRpn(17, "117 (>L:VC_Communications_trigger_VAL,number)")
-- VHF2 RX volume
qmpe:CfgRpn(18, "125 (>L:VC_Communications_trigger_VAL,number)")
qmpe:CfgRpn(19, "126 (>L:VC_Communications_trigger_VAL,number)")
-- INT RX volume(FLY ALT)
qmpe:CfgRpn(20, "38 (>L:VC_Air_Systems_trigger_VAL,number)")
qmpe:CfgRpn(21, "39 (>L:VC_Air_Systems_trigger_VAL,number)")
-- CAB RX volume(LAND ALT)
qmpe:CfgRpn(22, "40 (>L:VC_Air_Systems_trigger_VAL,number)")
qmpe:CfgRpn(23, "41 (>L:VC_Air_Systems_trigger_VAL,number)")
-- PA volume(WX GAIN CAL CAP)
qmpe:CfgRpn(8, "419 (>L:VC_Navigation_trigger_VAL,number)")
qmpe:CfgRpn(9, "420 (>L:VC_Navigation_trigger_VAL,number)")
-- RMP2
if g_qmpe_pmdg737_use_nav == 0 then
    -- RMP2
    -- VHF1
    qmpe:CfgRpn(34, "(>H:A32NX_RMP_R_VHF1_BUTTON_PRESSED)")
    -- VHF2
    qmpe:CfgRpn(35, "(>H:A32NX_RMP_R_VHF2_BUTTON_PRESSED)")
else
    function force_nav1_nav2(val)
        lua_nav1_or_nav2 = val
        set_nav1_nav2()
    end

    qmpe:CfgFc(34, "force_nav1_nav2(0)")
    qmpe:CfgFc(35, "force_nav1_nav2(1)")
end


-- weather SYS 1/OFF/2
qmpe:CfgRpn(36, "0 (>L:XMLVAR_A320_WeatherRadar_Sys)")
-- 80 is middle key
qmpe:CfgRpn(80, "1 (>L:XMLVAR_A320_WeatherRadar_Sys)")
qmpe:CfgRpn(37, "2 (>L:XMLVAR_A320_WeatherRadar_Sys)")

-- weather PWS off/auto
qmpe:CfgRpn(38, "0 (>L:A32NX_SWITCH_RADAR_PWS_POSITION)")
-- 39 is right key
qmpe:CfgRpn(39, "1 (>L:A32NX_SWITCH_RADAR_PWS_POSITION)")

-- XPDR STBY/AUTO/ON
local pswh10 = QmdevPosSwitchInit("(L:VC_Transponder_Reply_SW_VAL,number)", 10,
    "386 (>L:VC_Navigation_trigger_VAL,number)",
    "385 (>L:VC_Navigation_trigger_VAL,number)", 500)
qmpe:CfgPSw(42, pswh10, 0)
qmpe:CfgPSw(43, pswh10, 20)
qmpe:CfgPSw(82, pswh10, 10)


-- XPDR STBY/TA/TARA
local pswh20 = QmdevPosSwitchInit("(L:VC_Transponder_Mode_SW_VAL,number)", 10,
    "408 (>L:VC_Navigation_trigger_VAL,number)",
    "407 (>L:VC_Navigation_trigger_VAL,number)", 500)
qmpe:CfgPSw(40, pswh20, 10)
qmpe:CfgPSw(41, pswh20, 20)
qmpe:CfgPSw(81, pswh20, 30)

-- CAUT
qmpe:CfgRpn(44, "13 (>L:VC_Warning_Systems_trigger_VAL,number)", "14 (>L:VC_Warning_Systems_trigger_VAL,number)")
-- WARN
qmpe:CfgRpn(79, "9 (>L:VC_Warning_Systems_trigger_VAL,number)", "10 (>L:VC_Warning_Systems_trigger_VAL,number)")

-- INTEG LT Push
qmpe:CfgRpn(45, "1 (>L:A32NX_DCDU_ATC_MSG_ACK)")

-- INTEG LT
    function INT_LT_dec1_action(isup)
            uluaWriteCmd("46 (>L:VC_Miscellaneous_trigger_VAL,number) 137 (>L:VC_Instruments_trigger_VAL,number)")
    end

    function INT_LT_dec2_action()
        uluaWriteCmd("139 (>L:VC_Instruments_trigger_VAL,number) 8 (>L:VC_Miscellaneous_trigger_VAL,number)")
        
        uluasetTimeout("INT_LT_dec1_action()", 100)
    end

    qmpe:CfgFc(46, "INT_LT_dec2_action()")
    
    function INT_LT_inc1_action(isup)
            uluaWriteCmd("47 (>L:VC_Miscellaneous_trigger_VAL,number) 138 (>L:VC_Instruments_trigger_VAL,number)")
    end

    function INT_LT_inc2_action()
        uluaWriteCmd("140 (>L:VC_Instruments_trigger_VAL,number) 9 (>L:VC_Miscellaneous_trigger_VAL,number)")
        
        uluasetTimeout("INT_LT_inc1_action()", 100)
    end

    qmpe:CfgFc(47, "INT_LT_inc2_action()")
    
--qmpe:CfgRpn(46, "46 (>L:VC_Miscellaneous_trigger_VAL,number) , 137 (>L:VC_Instruments_trigger_VAL,number)")
--与顶板一致，我想多加这两个代码同时控制，麻烦你加一下延迟试试
--139 (>L:VC_Instruments_trigger_VAL,number) , 8 (>L:VC_Miscellaneous_trigger_VAL,number)
--qmpe:CfgRpn(47, "47 (>L:VC_Miscellaneous_trigger_VAL,number) , 138 (>L:VC_Instruments_trigger_VAL,number)")
--同上
--140 (>L:VC_Instruments_trigger_VAL,number) , 9 (>L:VC_Miscellaneous_trigger_VAL,number)

-- ECAM
-- TO CONFIG
qmpe:CfgRpn(78, "153 (>L:VC_Instruments_trigger_VAL,number)")

--ENG
qmpe:CfgRpn(48, "15 (>L:VC_Engine_APU_trigger_VAL,number)", "16 (>L:VC_Engine_APU_trigger_VAL,number)")
qmpe:CfgRpn(49, "1 (>L:A32NX_ECAM_SD_CURRENT_PAGE_INDEX)")
qmpe:CfgRpn(50, "2 (>L:A32NX_ECAM_SD_CURRENT_PAGE_INDEX)")
qmpe:CfgRpn(51, "3 (>L:A32NX_ECAM_SD_CURRENT_PAGE_INDEX)")
qmpe:CfgRpn(52, "4 (>L:A32NX_ECAM_SD_CURRENT_PAGE_INDEX)")
qmpe:CfgRpn(53, "5 (>L:A32NX_ECAM_SD_CURRENT_PAGE_INDEX)")

qmpe:CfgRpn(54, "6 (>L:A32NX_ECAM_SD_CURRENT_PAGE_INDEX)")
qmpe:CfgRpn(55, "7 (>L:A32NX_ECAM_SD_CURRENT_PAGE_INDEX)")
qmpe:CfgRpn(56, "8 (>L:A32NX_ECAM_SD_CURRENT_PAGE_INDEX)")
qmpe:CfgRpn(57, "9 (>L:A32NX_ECAM_SD_CURRENT_PAGE_INDEX)")
qmpe:CfgRpn(58, "10 (>L:A32NX_ECAM_SD_CURRENT_PAGE_INDEX)")

qmpe:CfgRpn(59, "1 (>L:A32NX_ECAM_ALL_Push_IsDown)", "0 (>L:A32NX_ECAM_ALL_Push_IsDown)")

--ENG TFR SWITCH
qmpe:CfgRpn(60, "23 (>L:VC_Engine_APU_trigger_VAL,number)", "24 (>L:VC_Engine_APU_trigger_VAL,number)")

--SYS
qmpe:CfgRpn(61,
    "17 (>L:VC_Engine_APU_trigger_VAL,number)", "18 (>L:VC_Engine_APU_trigger_VAL,number)")
--C/R
qmpe:CfgRpn(62, "21 (>L:VC_Engine_APU_trigger_VAL,number)", "22 (>L:VC_Engine_APU_trigger_VAL,number)")

-- Terrain
qmpe:CfgRpn(63, "(L:A32NX_EFIS_TERR_L_ACTIVE,bool) ! (>L:A32NX_EFIS_TERR_L_ACTIVE)")

-- XDRD IDENT
-- qmpe:CfgRpn(64, "(>H:A320_Neo_ATC_BTN_IDENT)")
qmpe:CfgRpn(64, "(>K:XPNDR_IDENT_ON)")

-- Chrone
qmpe:CfgRpn(65, "109 (>L:VC_Instruments_trigger_VAL,number)", "110 (>L:VC_Instruments_trigger_VAL,number)")

-- XPRD ATC Keypad
qmpe:CfgRpn(66, "389 (>L:VC_Navigation_trigger_VAL,number)", "390 (>L:VC_Navigation_trigger_VAL,number)")
qmpe:CfgRpn(67, "391 (>L:VC_Navigation_trigger_VAL,number)", "392 (>L:VC_Navigation_trigger_VAL,number)")
qmpe:CfgRpn(68, "393 (>L:VC_Navigation_trigger_VAL,number)", "394 (>L:VC_Navigation_trigger_VAL,number)")
qmpe:CfgRpn(69, "395 (>L:VC_Navigation_trigger_VAL,number)", "396 (>L:VC_Navigation_trigger_VAL,number)")
qmpe:CfgRpn(70, "397 (>L:VC_Navigation_trigger_VAL,number)", "398 (>L:VC_Navigation_trigger_VAL,number)")
qmpe:CfgRpn(71, "399 (>L:VC_Navigation_trigger_VAL,number)", "400 (>L:VC_Navigation_trigger_VAL,number)")
qmpe:CfgRpn(72, "401 (>L:VC_Navigation_trigger_VAL,number)", "402 (>L:VC_Navigation_trigger_VAL,number)")
qmpe:CfgRpn(73, "387 (>L:VC_Navigation_trigger_VAL,number)", "388 (>L:VC_Navigation_trigger_VAL,number)")
qmpe:CfgRpn(74, "403 (>L:VC_Navigation_trigger_VAL,number)", "404 (>L:VC_Navigation_trigger_VAL,number)")

-- autobrake(AP/AT/FMC)
qmpe:CfgRpn(75, "61 (>L:VC_Automatic_Flight_trigger_VAL,number)", "62 (>L:VC_Automatic_Flight_trigger_VAL,number)")
qmpe:CfgRpn(76, "65 (>L:VC_Automatic_Flight_trigger_VAL,number)", "66 (>L:VC_Automatic_Flight_trigger_VAL,number)")
qmpe:CfgRpn(77, "39 (>L:VC_Navigation_trigger_VAL,number)", "40 (>L:VC_Navigation_trigger_VAL,number)")

---- RMP1
-- inner
qmpe:CfgRpn(0, "77 (>L:VC_Communications_trigger_VAL,number)")
qmpe:CfgRpn(1, "78 (>L:VC_Communications_trigger_VAL,number)")
-- outer
qmpe:CfgRpn(2, "71 (>L:VC_Communications_trigger_VAL,number)")
qmpe:CfgRpn(3, "72 (>L:VC_Communications_trigger_VAL,number)")
-- flip
qmpe:CfgRpn(5, "11 (>L:VC_Communications_trigger_VAL,number)", "12 (>L:VC_Communications_trigger_VAL,number)")

---- RMP2
if g_qmpe_pmdg737_use_nav == 0 then
    -- inner
    qmpe:CfgRpn(28, "(>K:COM2_RADIO_FRACT_DEC)")
    qmpe:CfgRpn(29, "(>K:COM2_RADIO_FRACT_INC)")
    -- outer
    qmpe:CfgRpn(30, "(>K:COM2_RADIO_WHOLE_DEC)")
    qmpe:CfgRpn(31, "(>K:COM2_RADIO_WHOLE_INC)")
    -- flip

    qmpe:CfgRpn(33, "321 (>L:VC_Navigation_trigger_VAL,number)", "322 (>L:VC_Navigation_trigger_VAL,number)")
end
-- inner
--qmpe:CfgRpn(28, "341 (>L:VC_Navigation_trigger_VAL,number)")
--qmpe:CfgRpn(29, "342 (>L:VC_Navigation_trigger_VAL,number)")
-- outer
--qmpe:CfgRpn(30, "429 (>L:VC_Navigation_trigger_VAL,number)")
--qmpe:CfgRpn(31, "430 (>L:VC_Navigation_trigger_VAL,number)")
-- flip

--qmpe:CfgRpn(33, "321 (>L:VC_Navigation_trigger_VAL,number)", "322 (>L:VC_Navigation_trigger_VAL,number)")
-- qmpe:CfgRpn(33, "(>K:COM2_STBY_RADIO_SWAP)")

-- ===========================================================
-- Read data

-- =====XPDR
local dr_ac_bus = iDataRef:New("(L:VC_Battery_SW_VAL, Bool)")

-- =====XPDR
qmpe:GetXpdr("(A:TRANSPONDER CODE:1, Number)")
-- XPDR
-- @ AUTO CLR = true
-- @ TIMEOUT = 9s
-- @ Fast CLR = 99999
qmpe:FakeXpdrInit(false)
local b_xpdr_act = iDataRef:New("(A:TRANSPONDER CODE:1, Number)")
local function xpdr_update()
    local b_ac_bus = dr_ac_bus:Get()
    if b_ac_bus == 0 then
        qmpe:OffXpdr()
        return
    end

    if qmpe:FakeXpdrIsTimeOut() or b_xpdr_act:ChangedUpdate() then
        qmpe:FakeXpdrCopy()
    end
    local xpdr_stby, stdr_num = qmpe:FakeXpdrGet()
    if stdr_num == 0 and qmpe:FakeXpdrIsTimeOut() then
        qmpe:SetXpdr(qmpe:EncXpdr(b_xpdr_act:Get()))
    else
        qmpe:SetXpdr(qmpe:EncXpdr(xpdr_stby, stdr_num))
    end
end
-- =====RMP
qmpe:GetR1vhf1("(L:VC_RTP_1_VHF1_LIGHT_VAL)")
qmpe:GetR1vhf2("(L:VC_RTP_1_VHF2_LIGHT_VAL)")
if g_qmpe_pmdg737_use_nav == 0 then
    qmpe:GetR2vhf1("(L:A32NX_RMP_R_SELECTED_MODE) 1 ==")
    qmpe:GetR2vhf2("(A:CIRCUIT AVIONICS ON,Bool)")
else
    qmpe:GetR2vhf1("(L:A32NX_RMP_R_SELECTED_MODE) 0 ==")
    qmpe:GetR2vhf2("(L:A32NX_RMP_R_SELECTED_MODE) 1 ==")
end
-- =====ACP
-- VHF1 TX LIGHT
qmpe:GetSVhf1("(L:VC_ACP_1_Transmitter_VHF1_Line_LIGHT_VAL)")
-- VHF1 CALL LIGHT
qmpe:GetCVhf1("(L:I_ASP_VHF_1_CALL)")
-- VHF1 RX LIGHT
qmpe:GetRVhf1("(L:VC_ACP_1_RVC_VHF1_Light_LIGHT_VAL)")
-- VHF2 TX LIGHT
qmpe:GetSVhf2("(L:VC_ACP_1_Transmitter_VHF2_Line_LIGHT_VAL)")
-- VHF2 CALL LIGHT
qmpe:GetCVhf2("(L:I_ASP_VHF_2_CALL)")
-- VHF2 RX LIGHT
qmpe:GetRVhf2("(L:VC_ACP_1_RVC_VHF2_Light_LIGHT_VAL)")
-- MECH TX LIGHT
qmpe:GetSMech("(L:VC_ACP_1_Transmitter_INT_Line_LIGHT_VAL)")
-- MECH CALL LIGHT
qmpe:GetCMech("(L:I_ASP_INT_CALL)")
-- MECH RX LIGHT
qmpe:GetRMech("(L:VC_ACP_1_RVC_INT_Light_LIGHT_VAL)")
-- ATT TX LIGHT
qmpe:GetSAtt("(L:VC_ACP_1_Transmitter_CABIN_Line_LIGHT_VAL)")
-- ATT CALL LIGHT
qmpe:GetCAtt("(L:I_ASP_CAB_CALL)")
-- ATT RX LIGHT
qmpe:GetRAtt("(L:VC_ACP_1_RVC_CABIN_Light_LIGHT_VAL)")
-- PX TX LIGHT
qmpe:GetSPa("(L:VC_ACP_1_Transmitter_PA_Line_LIGHT_VAL)")
-- ATT RX LIGHT
qmpe:GetRPa("(L:VC_ACP_1_RVC_PA_Light_LIGHT_VAL)")

-- =====ECAM
qmpe:GetEEng("(L:A32NX_ECAM_SD_CURRENT_PAGE_INDEX) 20 ==")
qmpe:GetEBleed("(L:A32NX_ECAM_SD_CURRENT_PAGE_INDEX) 1 ==")
qmpe:GetEPress("(L:A32NX_ECAM_SD_CURRENT_PAGE_INDEX) 2 ==")
qmpe:GetEElec("(L:A32NX_ECAM_SD_CURRENT_PAGE_INDEX) 3 ==")
qmpe:GetEHyd("(L:A32NX_ECAM_SD_CURRENT_PAGE_INDEX) 4 ==")
qmpe:GetEFuel("(L:A32NX_ECAM_SD_CURRENT_PAGE_INDEX) 5 ==")

qmpe:GetEApu("(L:A32NX_ECAM_SD_CURRENT_PAGE_INDEX) 6 ==")
qmpe:GetECond("(L:A32NX_ECAM_SD_CURRENT_PAGE_INDEX) 7 ==")
qmpe:GetEDoor("(L:A32NX_ECAM_SD_CURRENT_PAGE_INDEX) 8 ==")
qmpe:GetEWheel("(L:A32NX_ECAM_SD_CURRENT_PAGE_INDEX) 9 ==")
qmpe:GetEFctl("(L:A32NX_ECAM_SD_CURRENT_PAGE_INDEX) 10 ==")

qmpe:GetEClr("(L:A32NX_ECAM_SD_CURRENT_PAGE_INDEX) 12 ==")
qmpe:GetESts("(L:A32NX_ECAM_SD_CURRENT_PAGE_INDEX) 11 ==")

-- =====MISC
qmpe:GetWarn('(L:VC_Fire_Warning_Light_1_LIGHT_VAL,number) (A:CIRCUIT GENERAL PANEL ON, Bool) * ')
qmpe:GetCaut('(L:VC_Master_Caution_Light_1_LIGHT_VAL,number) (A:CIRCUIT GENERAL PANEL ON, Bool) * ')

qmpe:GetMsg("(L:A32NX_DCDU_ATC_MSG_WAITING, bool)")
qmpe:GetFail("(L:I_XPDR_FAIL)")
qmpe:GetLand("(L:I_MIP_AUTOLAND_CAPT)")

qmpe:GetTerr("(L:A32NX_EFIS_TERR_L_ACTIVE)")

qmpe:GetLo("(L:VC_AP_1_Indicators_Light_LIGHT_VAL,number)")
qmpe:GetMed("(L:VC_AT_1_Indicators_Light_LIGHT_VAL,number)")
qmpe:GetMax("(L:VC_FMC_1_Indicators_Light_LIGHT_VAL,number)")

qmpe:GetBkl("(L:VC_Aft_Electronics_Panel_Light_SW_VAL,number)", 0.6) -- 0~100

qmpe:GetLock1('(L:VC_GEAR_LIGHT_LEFT_GEAR_GREEN_LIGHT_VAL,number) (A:CIRCUIT GENERAL PANEL ON, Bool) * ')
qmpe:GetLock2('(L:VC_GEAR_LIGHT_NOSE_GEAR_GREEN_LIGHT_VAL,number) (A:CIRCUIT GENERAL PANEL ON, Bool) * ')
qmpe:GetLock3('(L:VC_GEAR_LIGHT_RIGHT_GEAR_GREEN_LIGHT_VAL,number) (A:CIRCUIT GENERAL PANEL ON, Bool) * ')

qmpe:GetUnlock1('(L:VC_GEAR_LIGHT_LEFT_GEAR_RED_LIGHT_VAL,number) (A:CIRCUIT GENERAL PANEL ON, Bool) * ')
qmpe:GetUnlock2('(L:VC_GEAR_LIGHT_NOSE_GEAR_RED_LIGHT_VAL,number) (A:CIRCUIT GENERAL PANEL ON, Bool) * ')
qmpe:GetUnlock3('(L:VC_GEAR_LIGHT_RIGHT_GEAR_RED_LIGHT_VAL,number) (A:CIRCUIT GENERAL PANEL ON, Bool) * ')

-- =====RMP radio
qmpe:GetRmp1("(A:COM ACTIVE FREQUENCY:1,KHz)", "(A:COM STANDBY FREQUENCY:1, KHz) near")
if g_qmpe_pmdg737_use_nav ~= 0 then
    qmpe:GetRmp2("(A:NAV ACTIVE FREQUENCY:1,KHz)", "(A:NAV STANDBY FREQUENCY:1,KHz)")
else
    qmpe:GetRmp2("(A:COM ACTIVE FREQUENCY:2,KHz)", "(A:COM STANDBY FREQUENCY:2, KHz) near")
end
--qmpe:GetRmp2("(A:COM ACTIVE FREQUENCY:2,KHz)", "(A:COM STANDBY FREQUENCY:2, KHz) near")

-- Expert: FBW own logic
-- RMP1 expert mode
local b_rmp1_power = iDataRef:New("(A:CIRCUIT AVIONICS ON,Bool)")
local b_rmp1_sel = iDataRef:New("(L:VC_RTP_1_VHF2_LIGHT_VAL)")
local b_rmp2_sel = iDataRef:New("(L:A32NX_RMP_R_SELECTED_MODE)")
local v_nav1_a = iDataRef:New("(A:NAV ACTIVE FREQUENCY:1,KHz)")
local v_nav2_a = iDataRef:New("(A:NAV ACTIVE FREQUENCY:2,KHz)")
local v_nav1_s = iDataRef:New("(A:NAV STANDBY FREQUENCY:1,KHz)")
local v_nav2_s = iDataRef:New("(A:NAV STANDBY FREQUENCY:2,KHz)")

local v_com1_a = iDataRef:New("(A:COM ACTIVE FREQUENCY:1,KHz)")
local v_com2_a = iDataRef:New("(A:COM ACTIVE FREQUENCY:2,KHz)")
local v_com1_s = iDataRef:New("(A:COM STANDBY FREQUENCY:1,KHz)")
local v_com2_s = iDataRef:New("(A:COM STANDBY FREQUENCY:2,KHz)")
local function rmp1_update()
    -- power control
    local rmp1_pow = b_rmp1_power:Get()
    if rmp1_pow == 0 then
        qmpe:OffRmp1()
        return
    end

    if b_rmp1_sel:Get() > 0 then
        qmpe:SetRmp1(v_com2_a:Get(), v_com2_s:Get())
        b_rmp1_sel:Update()
    else
        if b_rmp1_sel:ChangedUpdate() then
            qmpe:FreshRmp1()
        end
        qmpe:SetRmp1()
    end
end
-- RMP2 expert mode
local b_rmp2_power = iDataRef:New("(A:CIRCUIT AVIONICS ON,Bool)")
local function rmp2_update()
    -- power control
    local rmp2_pow = b_rmp2_power:Get()
    if rmp2_pow == 0 then
        qmpe:OffRmp2()
        return
    end

    if g_qmpe_pmdg737_use_nav ~= 0 then
        if b_rmp2_sel:Get() == 1 then
            qmpe:SetRmp2(v_nav2_a:Get(), v_nav2_s:Get())
            b_rmp2_sel:Update()
        else
            if b_rmp2_sel:ChangedUpdate() then
                qmpe:FreshRmp2()
            end
            qmpe:SetRmp2()
        end
    else
        qmpe:SetRmp2()
    end
end

-- =====Annunciator test
local dr_test = iDataRef:New("(L:VC_Lights_Test_SW_VAL)")          -- 20: DIM 10: BRT 0: test mode
local dr_ac_bus = iDataRef:New("(L:iFly737MAX_Sound_DCPower_VAL)") -- 0: OFF 1: ON
local qmcp737c_com_power = iDataRef:New("(A:AVIONICS MASTER SWITCH,Bool)")
local dr_power1 = iDataRef:New("(A:AVIONICS MASTER SWITCH,Bool)")
local dr_power = iDataRef:New("(L:iFly737MAX_Sound_DCPower_VAL)") -- 1 batt 2 AC bus

GlobalFrameLoopManager:add(function()
     -- expert code: cold and dark
    local b_power = dr_power:Get()
    local b_power1 = dr_power1:Get()
    if b_power == 0 then
        qmpe:Off()
        return
    else
        qmpe:FreshBkl()
    end
    -- expert code: test mode
    local b_test = dr_test:Get()
    if dr_test:ChangedUpdate() then
        if b_test == 0 then
            uluaLog("GA AV power off")
        else
            qmpe:SetBklMode(0)
            qmpe:SetBklCtrl(0)
            uluaSet(idr_qmpe_hid_invalid, -1)
        end
    end
    -- DATA

    -- RMP1/RMP2
    rmp1_update()
    rmp2_update()
    -- XPDR
    xpdr_update()
    -- LEDS
    qmpe:SetRmp()
    qmpe:SetAcp()
    qmpe:SetEcam()
    qmpe:SetMisc()
end)
