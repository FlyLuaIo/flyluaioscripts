-- *****************************************************************
-- created by Carson Lou @ QQ 2026-08-09
-- *****************************************************************
if ilua_require_ifly_737max8() then return end

-- Do not remove below lines: hardware detection
local wwursa = com.sim.qm.Wwursa.Open()
if not wwursa then return end
-- Do not remove above lines: hardware detection

uluaLog('URSA Throttle L for ifly B737')

-- ===========================================================
-- button binding
local key_ruddertrim_fast_timeout_handle = nil
function ifly_ruddertrim_fast_dec()
	uluaLog("ruddertrim--")
	uluaWriteCmd("29 (>L:VC_Flight_Control_trigger_VAL,number)")
	key_ruddertrim_fast_timeout_handle = uluasetTimeout("ifly_ruddertrim_fast_dec()", 50)
end

function ifly_ruddertrim_stop()
	if key_ruddertrim_fast_timeout_handle ~= nil then
		uluaclearTimeout(key_ruddertrim_fast_timeout_handle)
	end
end

wwursa:CfgFc(25, 'ifly_ruddertrim_fast_dec()', 'ifly_ruddertrim_stop()')
function ifly_ruddertrim_fast_inc()
	uluaLog("ruddertrim++")
	uluaWriteCmd("30 (>L:VC_Flight_Control_trigger_VAL,number)")
	key_ruddertrim_fast_timeout_handle = uluasetTimeout("ifly_ruddertrim_fast_inc()", 50)
end

wwursa:CfgFc(27, 'ifly_ruddertrim_fast_inc()', 'ifly_ruddertrim_stop()')

--wwursa:CfgRpn(25, "29 (>L:VC_Flight_Control_trigger_VAL,number)")
--wwursa:CfgRpn(27, "30 (>L:VC_Flight_Control_trigger_VAL,number)")

--parking brake
--wwursa:CfgRpn(28, "7 (>L:VC_Gear_trigger_VAL,number)")
--wwursa:CfgRpn(29, "8 (>L:VC_Gear_trigger_VAL,number)")
-- SET SPOILERS ARM
--wwursa:CfgRpn(38, '(L:switch_679_73X) 0 == if{ 679201 (>K:ROTOR_BRAKE) }')
-- SPOILERS DOWN
--wwursa:CfgRpn(37, '679101 (>K:ROTOR_BRAKE)')
---- ENG STSRT
-- ENG L IDEL
wwursa:CfgRpn(0, "12 (>L:VC_Engine_APU_trigger_VAL,number)")
-- ENG L CUTOFF
wwursa:CfgRpn(1, "11 (>L:VC_Engine_APU_trigger_VAL,number)")
-- ENG R IDEL
wwursa:CfgRpn(2, "14 (>L:VC_Engine_APU_trigger_VAL,number)")
-- ENG R CUTOFF
wwursa:CfgRpn(3, "13 (>L:VC_Engine_APU_trigger_VAL,number)")


local pswheng1 = QmdevPosSwitchInit("(L:VC_Engine_1_Start_SW_VAL)", 10, "4 (>L:VC_Engine_APU_trigger_VAL,number)",
	"3 (>L:VC_Engine_APU_trigger_VAL,number)",
	500)
local pswheng2 = QmdevPosSwitchInit("(L:VC_Engine_2_Start_SW_VAL)", 10, "6 (>L:VC_Engine_APU_trigger_VAL,number)",
	"5 (>L:VC_Engine_APU_trigger_VAL,number)",
	500)

function eng_starter_select(idx)
	if idx == 0 then
		--uluaCmdOnce(dr_cmd_ign1)
		wwursa:CfgPSw(6, pswheng1, 0)
		wwursa:CfgPSw(7, pswheng1, 10)
		wwursa:CfgPSw(8, pswheng1, 20)
	else
		--uluaCmdOnce(dr_cmd_ign2)
		wwursa:CfgPSw(6, pswheng2, 0)
		wwursa:CfgPSw(7, pswheng2, 10)
		wwursa:CfgPSw(8, pswheng2, 20)
	end
end

eng_starter_select(0)
wwursa:CfgFc(4, 'eng_starter_select(0)')
wwursa:CfgFc(5, 'eng_starter_select(1)')
-- ====backlight / LEDs
wwursa:GetBkl('(L:VC_Aft_Electronics_Panel_Light_SW_VAL)', 2.55)         -- 0~100
wwursa:GetOverallBkl("(L:VC_Aft_Electronics_Panel_Light_SW_VAL,number)") --
wwursa:GetFault1('(L:switch_695_73X, number)')
wwursa:GetFault2('(L:switch_706_73X, number)')
wwursa:GetFire1('(L:switch_700_73X, number)')
wwursa:GetFire2('(A:ENG FIRE:2,Bool)')

-- ====vibration
wwursa:GetVibL('(A:SIM ON GROUND,Bool) (A:GPS GROUND SPEED,Meters per second) * 10 *')
wwursa:GetVibR('(A:SIM ON GROUND,Bool) (A:GPS GROUND SPEED,Meters per second) * 10 *')

-- ====LCD
local dr_trim = iDataRef:New('(L:VC_RUDDER_PEDAL_VAL)') --0~100

GlobalFrameLoopManager:add(function()
	wwursa:SetBkl()
	wwursa:SetOverallBkl()
	wwursa:Setleds() -- boolean LEDs only (FAULT/FIRE)
	wwursa:SetVibL()
	wwursa:SetVibR()
	wwursa:setLcdText(wwursa:formatTrimText(dr_trim:Get() * 0.003, false))
end)
