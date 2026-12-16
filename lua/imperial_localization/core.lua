local L = {}
L.version = "0.1.0"
function L.new(fallback)
    local self={fallback=fallback or "en", dictionaries={}}
    function self:register(locale, entries)
        assert(type(locale)=="string" and locale:match("^[%w_-]+$"),"invalid locale")
        assert(type(entries)=="table","dictionary must be a table")
        local nextDict={}
        for key,value in pairs(self.dictionaries[locale] or {}) do nextDict[key]=value end
        for key,value in pairs(entries) do
            assert(type(key)=="string" and type(value)=="string","expected string keys and values")
            nextDict[key]=value
        end
        self.dictionaries[locale]=nextDict
        return self
    end
    function self:translate(locale,key,params)
        assert(type(key)=="string","key must be string")
        local dict=self.dictionaries[locale] or {}
        local base=self.dictionaries[self.fallback] or {}
        local value=dict[key] or base[key] or key
        return (value:gsub("{([%w_]+)}",function(name)
            local v=params and params[name]
            if type(v)=="string" or type(v)=="number" then return tostring(v) end
            return "{"..name.."}"
        end))
    end
    function self:missing(locale)
        local missing={}
        local dict=self.dictionaries[locale] or {}
        for key in pairs(self.dictionaries[self.fallback] or {}) do
            if dict[key]==nil then missing[#missing+1]=key end
        end
        table.sort(missing)
        return missing
    end
    return self
end
return L
