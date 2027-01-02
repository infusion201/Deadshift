import {LuauState} from 'luau-web'
import {readFileSync, readdirSync} from 'node:fs'
const state = await LuauState.createAsync()
const files = {}
for (const name of readdirSync('.').filter(n => n.endsWith('.lua'))) {
    files[name] = readFileSync(name, 'utf8')
    state.loadstring(files[name], name, true)
    console.log('Compiled', name)
}
for (const helper of ['BakeR15','InstallMeshes','ApproveWeapon','InstallSounds','InstallGatehouse']) state.loadstring(readFileSync('art/'+helper+'.luau','utf8'),helper,true)
const server = files['CombatAlphaServer.lua']
const logic = server.slice(server.indexOf('local states ='), server.indexOf('Players.PlayerRemoving'))
const modules = ['GateCatalog','Arsenal','Moves','Config','Powers','Ranked','Movement','Dash','Lobby','MatchRules','Cosmetics','EliminationEffects','Parties','QueueState','Season','Settings','Extinction','Motion','BodyMotion','MeshIndex'].map(name =>
    'local '+(name==='Arsenal'?'A':name)+'=(function()\n' +files[name+'.lua'].replace('require(script.Parent.GateCatalog)','GateCatalog')+'\nend)()').join('\n')
await state.loadstring(modules+'\n'+readFileSync('spec.luau','utf8').replace('-- SERVER',logic),'simulation',true)()
await state.loadstring(modules+'\n'+readFileSync('ranked.spec.luau','utf8'),'ranked',true)()
const profileCode = files['Profiles.lua'].replace('local A = require(script.Parent.Arsenal)', '').replace('return Profiles', 'return Profiles')
const wrapper = 'local Profiles=(function()\n'+profileCode+'\nend)()'
await state.loadstring(modules+'\n'+readFileSync('persistence.spec.luau','utf8').replace('-- PROFILES',wrapper),'persistence',true)()
await state.loadstring(modules+'\n'+wrapper+'\n'+readFileSync('gatehouse.spec.luau','utf8'),'gatehouse',true)()
const receiptModule = 'local Receipts=(function()\n'+files['Receipts.lua'].replace('local Catalog = require(script.Parent.Cosmetics)', 'local Catalog = Cosmetics')+'\nend)()'
const cosmeticsStore = files['CosmeticStore.lua'].replace('local Catalog = require(script.Parent.Cosmetics)', 'local Catalog = Cosmetics')
    .replace('local Settings = require(script.Parent.Settings)','')
    .replace('local Receipts = require(script.Parent.Receipts)','')
const cosmeticSpec = readFileSync('cosmetics.spec.luau','utf8').replace('-- STORE','local Store=(function()\n'+cosmeticsStore+'\nend)()')
await state.loadstring(modules+'\n'+receiptModule+'\n'+cosmeticSpec.replace('-- JOURNAL','local Journal=(function()\n'+files['TransferJournal.lua']+'\nend)()'),'cosmetics',true)()
await state.loadstring(modules+'\n'+readFileSync('visual.spec.luau','utf8'),'visual',true)()
const bake = readFileSync('art/bake.spec.luau','utf8').replace('-- BAKE', readFileSync('art/BakeR15.luau','utf8'))
await state.loadstring('local CFrame={Angles=vector.create}\n'+modules+'\n'+bake,'bake',true)()
await state.loadstring(modules+'\n'+readFileSync('twelve.spec.luau','utf8'),'twelve',true)()
await state.loadstring(readFileSync('mechanics.spec.luau','utf8').replace('-- RUNTIME','local Runtime=(function()\n'+files['Revival.lua']+'\nend)()'),'mechanics',true)()
await state.loadstring('local Registry=(function()\n'+files['AssetRegistry.lua']+'\nend)()\n'+readFileSync('asset-registry.spec.luau','utf8'),'registry',true)()
const powerTest=readFileSync('powers-runtime.spec.luau','utf8').replace('-- RUNTIME','local runtime=(function()\n'+files['PowerRuntime.lua']+'\nend)()')
await state.loadstring(modules+'\n'+powerTest,'power-casts',true)()
state.destroy()
const exchangeState = await LuauState.createAsync()
await exchangeState.loadstring('local Exchange=(function()\n'+readFileSync('Exchange.lua','utf8')+'\nend)()\n'+readFileSync('exchange.spec.luau','utf8'),'exchange',true)()
exchangeState.destroy()
const journalState = await LuauState.createAsync()
await journalState.loadstring('local Journal=(function()\n'+readFileSync('TransferJournal.lua','utf8')+'\nend)()\n'+readFileSync('journal.spec.luau','utf8'),'journal',true)()
journalState.destroy()
const crateState = await LuauState.createAsync()
const crateCode=readFileSync('CrateService.lua','utf8').replace('local Pools = require(script.Parent.Crates)','').replace('local Catalog = require(script.Parent.Cosmetics)','')
await crateState.loadstring('local Pools=(function()\n'+readFileSync('Crates.lua','utf8')+'\nend)()\nlocal Catalog=(function()\n'+readFileSync('Cosmetics.lua','utf8')+'\nend)()\nlocal Service=(function()\n'+crateCode+'\nend)()\n'+readFileSync('crate.spec.luau','utf8'),'crateflow',true)()
crateState.destroy()

const locker = await LuauState.createAsync()
await locker.loadstring('local matches=(function()\n'+files['LockerFilter.lua']+'\nend)()\n'+`
assert(matches("Arctic Steel", "Rare", " RARE ", true, true))
assert(not matches("Arctic Steel", "Rare", "", false, true))
assert(matches("Arctic Steel", "Rare", "", false, false))
assert(not matches("Arctic Steel", "Rare", "[", true, false))
print("Passed Locker ownership, rarity and literal search filters")
`,'locker',true)()
locker.destroy()

const delivery = await LuauState.createAsync()
await delivery.loadstring('local newQueue=(function()\n'+files['PendingDelivery.lua']+'\nend)()\n'+`
local records, grants = {}, {}
local store = {}
function store:UpdateAsync(key, change)
 records[key] = change(records[key])
 return records[key]
end
function store:GetAsync(key) return records[key] end
local loseResponse = true
function store:RemoveAsync(key)
 if loseResponse then error("storage unavailable") end
 records[key] = nil
end
local interrupted = true
local function deliver(id, users)
 for index, user in users do
  if interrupted and index == 2 then return false end
  grants[user] = grants[user] or id
 end
 return true
end
local first = newQueue(store, "rank:", deliver)
assert(first.submit("match", {1,2}))
assert(first.submit("match", {3}))
assert(not first.retry("rank:match"))
assert(grants[1] and not grants[2] and records["rank:match"])
interrupted = false
local restarted = newQueue(store, "rank:", deliver)
assert(not restarted.retry("rank:match"))
assert(grants[2] and not grants[3])
loseResponse = false
assert(restarted.retry("rank:match"))
assert(not records["rank:match"])
assert(restarted.retry("rank:match"))
print("Passed pending delivery restart, immutable payload and cleanup retry")
`,'delivery',true)()
delivery.destroy()

const trades = await LuauState.createAsync()
const tradeModules = ['Cosmetics','Settings','Receipts','CosmeticStore','Exchange','TransferJournal','PendingDelivery','TradeRuntime']
const tradeSources = tradeModules.map(name => "script.Parent."+name+"='"+name+"'\nmodules."+name+"=(function()\n" +files[name+'.lua'].replace('require(script.Parent.GateCatalog)','GateCatalog')+"\nend)()").join('\n')
await trades.loadstring(readFileSync('tradeflow.spec.luau','utf8').replace('-- MODULES',tradeSources),'tradeflow',true)()
trades.destroy()
const contracts = await LuauState.createAsync()
const loadModule=(name,imports)=>'local '+name+'=(function()\n'+files[name+'.lua'].replace(/local (\w+)\s*=\s*require\(script\.Parent\.(\w+)\)/g,(_,a,b)=>'local '+a+'='+b)+'\nend)()'
await contracts.loadstring(['Cosmetics','Moves','Powers','ShopOffers','AnimationManifest'].map(name=>loadModule(name)).join('\n')+`
local bundle=Cosmetics.Bundles[1]
local cfg={Purchases=true,Offers={[bundle.Name]={product=1,starts=10,ends=20}},Products={[1]=bundle.Items}}
assert(ShopOffers.lookup(cfg,bundle.Name,{},10))
assert(not ShopOffers.lookup(cfg,bundle.Name,{},20))
local owned={}
for _,id in bundle.Items do owned[id]=true end
assert(not ShopOffers.lookup(cfg,bundle.Name,owned,12))
cfg.Products[1]={"gun4"}
assert(not ShopOffers.lookup(cfg,bundle.Name,{},12))
cfg.Purchases=false
assert(not ShopOffers.lookup(cfg,bundle.Name,{},12))
for name,move in Moves.List do assert(AnimationManifest.Clips[name].Contact==move.Startup) end
for style in Powers.Definitions do
 for _,key in {"Z","X","V"} do assert(AnimationManifest.Clips[style..key]) end
end
print("Passed gated bundle fulfillment mapping, date and ownership checks, and combat animation manifest coverage")
`,'contracts',true)()
contracts.destroy()
