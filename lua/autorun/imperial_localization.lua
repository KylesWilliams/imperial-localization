if SERVER then AddCSLuaFile("imperial_localization/core.lua") end
ImperialLocalization=include("imperial_localization/core.lua")

-- Explicit local data directory only; no download or automatic synchronization.
function ImperialLocalization.LoadDataJSON(catalog, locale, name)
    if type(name)~="string" or #name>64 or not name:match("^[%w_-]+$") then
        return nil,"invalid dictionary filename"
    end
    local path="imperial_localization/"..name..".json"
    local size=file.Size(path,"DATA")
    if type(size)~="number" or size<1 or size>262144 then return nil,"missing or oversized dictionary" end
    local text=file.Read(path,"DATA")
    return catalog:loadJSON(locale,text,function(raw) return util.JSONToTable(raw,true,true) end)
end
