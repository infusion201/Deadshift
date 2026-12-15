import {LuauState} from 'luau-web'
import {readFileSync, readdirSync} from 'node:fs'
const state = await LuauState.createAsync()
const files = {}
for (const name of readdirSync('.').filter(n => n.endsWith('.lua'))) {
    files[name] = readFileSync(name, 'utf8')
    state.loadstring(files[name], name, true)
    console.log('Compiled', name)
}
const server = files['CombatAlphaServer.lua']
const logic = server.slice(server.indexOf('local states ='), server.indexOf('Players.PlayerRemoving'))
const modules = ['Arsenal','Moves','Config'].map(name =>
    'local '+(name==='Arsenal'?'A':name)+'=(function()\n'+files[name+'.lua']+'\nend)()').join('\n')
await state.loadstring(modules+'\n'+readFileSync('spec.luau','utf8').replace('-- SERVER',logic),'simulation',true)()
state.destroy()
