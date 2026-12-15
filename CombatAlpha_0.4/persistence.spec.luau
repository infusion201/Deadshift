local ds={}
local closes={}
local game={GetService=function() return ds end,BindToClose=function(_,f) table.insert(closes,f) end}
local task={spawn=function(f) f() end,wait=function() end}
local script={Parent={Arsenal=true}}
local function require() return A end
-- PROFILES
local contents={version=1,builds={}}
local failing=false
local store={UpdateAsync=function(_,key,transform)
    if failing then error("offline") end
    local value=transform(contents)
    if value then contents=value end
    return value
end}
local profiles=Profiles.new(store,function() return true end,function() end)
assert(profiles:load(1).version==2)
local ok
profiles:saveSlot(1,"Raptor",{slot=1,name="test",parts={}},function(value) ok=value end)
assert(ok and contents.builds.Raptor["1"])
failing=true
assert(not profiles:load(2))
local before=contents
profiles:saveSlot(2,"Wasp",{slot=1,name="test",parts={}},function(value) ok=value end)
assert(not ok and contents==before)
failing=false
contents={version=99,builds={}}
assert(not profiles:load(3))
assert(contents.version==99)
print("Passed mock preset migration, save, failed-load protection and future-schema protection")
