local L = {}
L.version = "0.3.0"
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
    -- Decode through an explicit adapter so the pure Lua core has no engine dependency.
    function self:loadJSON(locale, text, decoder)
        if type(text)~="string" or #text==0 or #text>262144 then return nil,"invalid JSON size" end
        if type(decoder)~="function" then return nil,"JSON decoder required" end
        local ok,entries=pcall(decoder,text)
        if not ok or type(entries)~="table" then return nil,"invalid JSON dictionary" end
        local count=0
        for key,value in pairs(entries) do
            count=count+1
            if count>4096 or type(key)~="string" or #key==0 or #key>128 or
                type(value)~="string" or #value>4096 then return nil,"invalid translation entry" end
        end
        local registered=pcall(self.register,self,locale,entries)
        if not registered then return nil,"invalid locale or dictionary" end
        return true
    end
    function self:export(locale)
        local copy={}
        for key,value in pairs(self.dictionaries[locale] or {}) do copy[key]=value end
        return copy
    end
    -- Optional caller-selected plural rule. Built-ins are deliberately limited.
    local rules = {en=function(n) return n==1 and "one" or "other" end,
                   tr=function() return "other" end}
    local function normalize(locale)
        return type(locale)=="string" and locale:lower():gsub("_","-") or ""
    end
    function self:resolveLocale(requested)
        local target=normalize(requested)
        for _, candidate in ipairs({target,target:match("^([^-]+)") or target}) do
            local matches={}
            for locale in pairs(self.dictionaries) do
                if normalize(locale)==candidate then matches[#matches+1]=locale end
            end
            table.sort(matches)
            if #matches>0 then return matches[1] end
        end
        return self.fallback
    end
    function self:plural(locale,key,count,params)
        assert(type(count)=="number" and count==count and math.abs(count)~=math.huge,"invalid count")
        assert(type(key)=="string","key must be string")
        assert(params==nil or type(params)=="table","params must be table")
        local values={}
        for k,v in pairs(params or {}) do values[k]=v end
        values.count=count
        local resolved=self:resolveLocale(locale)
        for _,loc in ipairs({resolved,self.fallback}) do
            local dict=self.dictionaries[loc] or {}
            local lang=normalize(loc):match("^([^-]+)")
            local rule=rules[lang] or rules.en
            local variant=key.."."..rule(count)
            if dict[variant]~=nil then return self:translate(loc,variant,values) end
            if dict[key..".other"]~=nil then return self:translate(loc,key..".other",values) end
            if dict[key]~=nil then return self:translate(loc,key,values) end
        end
        return key
    end
    function self:translate(locale,key,params)
        assert(type(key)=="string","key must be string")
        local dict=self.dictionaries[self:resolveLocale(locale)] or {}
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
