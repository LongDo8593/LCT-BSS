--[[
	BeeconHub_Run.lua — loader nho, chay trong Bee Swarm Simulator
	Repo: https://github.com/LongDo8593/LCT-BSS

	Cach dung (trong executor, dang o trong Bee Swarm):
		loadstring(game:HttpGet("https://raw.githubusercontent.com/LongDo8593/LCT-BSS/refs/heads/main/BeeconHub_Run.lua"))()

	Can up cung repo o thu muc goc:
	- BeeconHub_Run.lua                    (file nay, loader)
	- BeeconHub_final_stage3_patched.lua   (payload cuoi, da va check het han token)
	- ToggleUI_decoded.lua                 (khuyen nghich co mat; neu thieu loader se tu dung ToggleUI goc tu repo BaconBossScript)

	Khong chua license key. Khong can nhap key.
]]
local REPO = "https://raw.githubusercontent.com/LongDo8593/LCT-BSS/refs/heads/main/"

local function tryRun(url, ...)
	local okHttp, src = pcall(function() return game:HttpGet(url) end)
	if not okHttp or type(src) ~= "string" or #src < 10 then
		warn("[BeeconHub] HttpGet failed: " .. url)
		return false
	end
	local fn = loadstring(src)
	if not fn then
		warn("[BeeconHub] loadstring failed: " .. url)
		return false
	end
	local okRun, err = pcall(fn, ...)
	if not okRun then
		warn("[BeeconHub] run failed (" .. url .. "): " .. tostring(err))
	end
	return okRun
end

repeat task.wait(0) until game:IsLoaded()

-- 1) ToggleUI (nut logo) — uu tien ban decoded trong repo, fallback ban goc
if not tryRun(REPO .. "ToggleUI_decoded.lua") then
	tryRun("https://raw.githubusercontent.com/BaconBossScript/BeeconHub/main/ToggleUI")
end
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
tryRun(REPO .. "BeeconHub_final_stage3_patched.lua", HS)
