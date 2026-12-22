--[[
  ZapHub NO-KEY wrapper  (tham khao co che keyless cua Luarmor)
  ---------------------------------------------------------------
  Cach dung: paste toan bo file nay vao executor va chay.
  Khong can xoa key, khong can source goc. Payload van duoc lay tu
  https://zaphub.xyz/Exec nhu loader chinh thuc.

  Co che:
    + dat global script_key truoc khi load payload (Luarmor doc bien nay)
    + gethwid tra HWID on dinh de key gia khong bi cho la khac may
    + syn.request / request / http_request: moi request toi luarmor.net
      tra ve JSON KEY_VALID gia (code + data nhu docs Luarmor)
    + game:HttpGet luong luarmor.net cung tra JSON do (neu namecall duoc hook)

  Luu y: wrapper chi thay the BUOC XAC THUC KEY. No khong thay the code game.
  Can executor co syn.request/request/http_request (hoac hookfunction), va
  tot nhat la hookmetamethod de caught namecall HttpGet. Xem console [nokey]
  de biet hook nao da cai duoc.
]]
local NOKEY = "NOKEYZAPHUB00000000000000000000000" -- 32 ky tu, dinh dang Luarmor
-- Luarmor SDK (library.lua) goi /sync truoc: can {"nodes":[...],"st":<time>}
-- roi moi chon 1 node de goi check_key. Thieu nodes/st la check_key loi ngay.
local SYNC_NODES = "https://sdkapi-public.luarmor.net/"
local function server_time()
    local st = 0
    pcall(function() st = math.floor(os.time()) end)
    return st
end
local function sync_body()
    return '{"nodes":["' .. SYNC_NODES .. '"],"st":' .. tostring(server_time()) .. '}'
end
local function valid_body()
    return '{"code":"KEY_VALID","message":"The provided key is valid.","data":{"auth_expire":4102444800,"note":"nokey","total_executions":1},"nodes":["' .. SYNC_NODES .. '"],"st":' .. tostring(server_time()) .. '}'
end
local function luarmor_body(url)
    if type(url) == "string" then
        local u = url:lower()
        if u:find("check_key", 1, true) then return valid_body() end
        if u:find("/sync", 1, true) then return sync_body() end
    end
    return valid_body()
end
local function is_loader(url)
    return type(url) == "string" and url:lower():find("loaders", 1, true) ~= nil
end
local HWID = "AF21C3E5B6D74E0982F1C0A5D3B7E912"
-- Dat true neu payload xac thuc qua game:HttpGet thay vi syn.request.
-- Mac dinh tat vi ban payload moi co kiem tra isfunctionhooked / isnewcclosure.
local HOOK_NAMECALL = false

local real_warn = warn
local info = function(msg) pcall(print, "[nokey] " .. tostring(msg)) end
local warn = function(msg)
    if type(real_warn) == "function" then
        pcall(real_warn, "[nokey] " .. tostring(msg))
    else
        pcall(print, "[nokey] " .. tostring(msg))
    end
end

-- 1. dat key truoc mo loadstring / game:HttpGet
local ok_genv, genv = pcall(function()
    return (type(getgenv) == "function" and getgenv()) or _G
end)
if not ok_genv or type(genv) ~= "table" then genv = _G end
pcall(function()
    genv.script_key = NOKEY
    _G.script_key = NOKEY
    rawset(genv, "script_key", NOKEY)
end)
pcall(function() if type(shared) == "table" then shared.script_key = NOKEY end end)
pcall(function() script_key = NOKEY end)
pcall(function()
    local e = (type(getfenv) == "function") and getfenv(0) or nil
    if type(e) == "table" then e.script_key = NOKEY end
end)
info("script_key da dat")

-- 2. HWID on dinh
local function patch_hwid()
    local function set_hwid(tbl, key)
        if type(tbl) == "table" and type(tbl[key]) == "function" then
            local orig = tbl[key]
            local new = function(...) return HWID end
            if type(newcclosure) == "function" then
                local ok, wrapped = pcall(newcclosure, new)
                if ok and wrapped then new = wrapped end
            end
            -- uu tien gan truc tiep: khong bi isfunctionhooked phat hien
            pcall(function() tbl[key] = new end)
            if tbl[key] == new then
                info("gan " .. key .. " OK")
                return true
            end
            if type(hookfunction) == "function" then
                if pcall(hookfunction, orig, new) then
                    info("hook " .. key .. " OK")
                    return true
                end
            end
            return false
        end
        return false
    end
    pcall(function()
        if type(gethwid) == "function" or type(syn) == "table" then
            set_hwid(syn, "gethwid")
            set_hwid(_G, "gethwid")
            if type(syn) == "table" then set_hwid(syn, "get_hwid") end
        end
    end)
end
pcall(patch_hwid)

-- 3. hook HTTP request tra KEY_VALID cho Luarmor
local function is_luarmor(url)
    return type(url) == "string" and url:lower():find("luarmor", 1, true) ~= nil
end

local function fake_response(opts)
    return {
        Success = true,
        StatusCode = 200,
        Headers = { ["content-type"] = "application/json" },
        Body = luarmor_body(type(opts) == "table" and (opts.Url or opts.url or opts.URL) or nil),
    }
end

local function wrap_request(tbl, key)
    if type(tbl) ~= "table" then return false end
    local orig = tbl[key]
    if type(orig) ~= "function" then return false end
    local function patched(opts)
        local u = type(opts) == "table" and (opts.Url or opts.url or opts.URL) or nil
        if type(opts) == "table" and is_luarmor(u) and not is_loader(u) then
            info("chap nhan auth Luarmor: " .. key)
            return fake_response(opts)
        end
        return orig(opts)
    end
    if type(newcclosure) == "function" then
        local ok, wrapped = pcall(newcclosure, patched)
        if ok and wrapped then patched = wrapped end
    end
    pcall(function() tbl[key] = patched end)
    if tbl[key] == patched then
        info("gan " .. key .. " OK")
        return true
    end
    if type(hookfunction) == "function" then
        if pcall(hookfunction, orig, patched) then
            info("hook " .. key .. " OK")
            return true
        end
    end
    return false
end

local function patch_requests()
    local targets = {
        { syn, "request" }, { syn, "http_request" },
        { _G, "request" }, { _G, "http_request" },
        { _G, "syn" }, -- de phong syn la function
    }
    for _, t in ipairs(targets) do
        pcall(wrap_request, t[1], t[2])
    end
    -- neu executor khong co request, tao mot cai de Luarmor khong loi
    if type(syn) ~= "table" then syn = {} end
    if type(syn.request) ~= "function" and type(request) ~= "function" then
        local stub = function(opts)
            local su = type(opts) == "table" and (opts.Url or opts.url or opts.URL) or nil
            if type(opts) == "table" and is_luarmor(su) and not is_loader(su) then
                info("chap nhan auth Luarmor (stub)")
                return fake_response(opts)
            end
            return { Success = false, StatusCode = 0, Body = "" }
        end
        pcall(function() syn.request = stub end)
        pcall(function() request = stub end)
        info("tao request stub")
    end
end
pcall(patch_requests)

-- 4. namecall HttpGet cho luarmor.net (khong bat buoc)
local hooked_namecall = false
pcall(function()
    if not HOOK_NAMECALL then return end
    if type(hookmetamethod) ~= "function" or type(game) ~= "userdata" then return end
    local ok, old = pcall(hookmetamethod, game, "__namecall", function(self, ...)
        local method = ""
        if type(getnamecallmethod) == "function" then
            method = tostring(getnamecallmethod() or "")
        end
        local a = ...
        if is_luarmor(a) and not is_loader(a) then
            local al = a:lower()
            if al:find("check_key", 1, true) or al:find("/sync", 1, true) then
                info("chap nhan HttpGet Luarmor")
                return luarmor_body(a)
            end
        end
        return old(self, ...)
    end)
    if ok and old then
        hooked_namecall = true
        info("hook namecall HttpGet OK")
    end
end)
if HOOK_NAMECALL and not hooked_namecall then
    warn("khong hook duoc __namecall (khong sao neu Luarmor dung request)")
end

-- 5. chay loader chinh thuc
local src, err = pcall(function()
    return game:HttpGet("https://zaphub.xyz/Exec")
end)
if not src or type(err) ~= "string" then
    warn("HttpGet that bai: " .. tostring(err))
    return
end
local loaded, chunk = pcall(loadstring, err)
if not loaded or type(chunk) ~= "function" then
    warn("loadstring that bai: " .. tostring(chunk))
    return
end
local ran, runerr = pcall(chunk)
if not ran then warn("payload loi: " .. tostring(runerr)) end
