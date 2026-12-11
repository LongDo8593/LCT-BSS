--[[
	BeeconHub_Run_Small.lua — loader nho de chay trong executor (Bee Swarm only)

	Cach dung:
	1) Up cac file nay len GitHub (cung repo): ToggleUI_decoded.lua, BeeconHub_final_stage3_patched.lua
	2) Sua USERNAME/REPO o duoi cho dung repo cua ban.
	3) Execute file nay trong executor khi dang o trong Bee Swarm Simulator.
	Khong can nhap key. Khong can dan file 3MB vao executor.
]]
local REPO = "https://raw.githubusercontent.com/USERNAME/REPO/main/"

loadstring(game:HttpGet(REPO .. "ToggleUI_decoded.lua"))()

getgenv().__BG_HS = "BGH2.b494ecb0.d225a37d.6b1bf2f5.1f40204b.b1.7de4ebbbadf26830.4b5e5710.afee795c.1e"
getgenv().__BG_CH = "e31b73f0"
if type(_G) == "table" then
	_G.__BG_HS = "BGH2.b494ecb0.d225a37d.6b1bf2f5.1f40204b.b1.7de4ebbbadf26830.4b5e5710.afee795c.1e"
	_G.__BG_CH = "e31b73f0"
end

local _src = game:HttpGet(REPO .. "BeeconHub_final_stage3_patched.lua")
local _fn = loadstring(_src)
if _fn then
	_fn(getgenv().__BG_HS)
else
	warn("[BeeconHub] stage3 loadstring failed, len=" .. #_src)
end
