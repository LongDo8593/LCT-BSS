--[[
	BeeconHub_Run.lua — loader nho, chay trong Bee Swarm Simulator
	Repo: https://github.com/LongDo8593/LCT-BSS

	Cach dung (trong executor, dang o trong Bee Swarm):
		loadstring(game:HttpGet("https://raw.githubusercontent.com/LongDo8593/LCT-BSS/refs/heads/main/BeeconHub_Run.lua"))()

	Can up cung repo 3 file nay o thu muc goc:
	- BeeconHub_Run.lua               (file nay, loader)
	- ToggleUI_decoded.lua            (nut toggle da giai ma)
	- BeeconHub_final_stage3_patched.lua (payload cuoi, da va check het han token)

	Khong chua license key. Khong can nhap key.
]]
local REPO = "https://raw.githubusercontent.com/LongDo8593/LCT-BSS/refs/heads/main/"

repeat task.wait(0) until game:IsLoaded()

-- 1) ToggleUI (nut logo)
loadstring(game:HttpGet(REPO .. "ToggleUI_decoded.lua"))()
task.wait(0.2)

-- 2) Handshake tu phien verify thanh cong (co che giai ma payload, khong phai license key)
local HS = "BGH2.b494ecb0.d225a37d.6b1bf2f5.1f40204b.b1.7de4ebbbadf26830.4b5e5710.afee795c.1e"
local CH = "e31b73f0"
if type(getgenv) == "function" then
	local _g = getgenv()
	_g.__BG_HS = HS
	_g.__BG_CH = CH
end
if type(_G) == "table" then
	_G.__BG_HS = HS
	_G.__BG_CH = CH
end

-- 3) Payload cuoi (stage-3 FORGE)
local _src = game:HttpGet(REPO .. "BeeconHub_final_stage3_patched.lua")
local _fn = loadstring(_src)
if _fn then
	_fn(HS)
else
	warn("[BeeconHub] loadstring stage3 failed, len=" .. #_src)
end
