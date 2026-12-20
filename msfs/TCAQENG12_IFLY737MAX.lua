-- *****************************************************************
-- created by Carson Lou @ QQ 2026-08-09
-- *****************************************************************
if ilua_require_ifly_737max8() then return end

-- Do not remove below lines: hardware detection
local tcaqeng12 = com.sim.qm.Tcaqeng12.Open()
if not tcaqeng12 then return end
-- Do not remove above lines: hardware detection

uluaLog('TCA Q-Eng 1&2 for iFly 737-MAX8\n')

-- ===========================================================
-- button binding

---- ENG STSRT
-- ENG L IDEL/CUTOFF
tcaqeng12:CfgRpn(2, '12 (>L:VC_Engine_APU_trigger_VAL,number)',
    '11 (>L:VC_Engine_APU_trigger_VAL,number)')
-- ENG R IDEL/CUTOFF
tcaqeng12:CfgRpn(3, '14 (>L:VC_Engine_APU_trigger_VAL,number)',
    '13 (>L:VC_Engine_APU_trigger_VAL,number)')
