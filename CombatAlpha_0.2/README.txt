DEADSHIFT — COMBAT ALPHA 0.2

Install in Roblox Studio
1. Create a new Baseplate place and stay in Edit mode.
2. Enable View > Command Bar. Open CombatAlpha_Installer.lua in a text
   editor, copy the entire file, paste it into the Command Bar, and run it.
   Confirm the Output window reports a successful install.
3. Inspect the preview maps in Workspace > CombatAlphaPreview. Edit the
   templates in ServerStorage > CombatAlphaMaps to change the playable maps.
   Save a local place file. Reinstalling replaces the managed templates,
   including any edits you made to them. Keep a copy before reinstalling.
4. In Explorer open ReplicatedStorage > CombatAlpha > Config. Set Mode
   to Training for solo Play, or use Studio's Server & Clients test with
   2 clients for Duel (default), 4 for Duos, or 8 for TeamElimination.
   Stop the current test before editing Config.

Controls
- WASD to move and aim with the camera. 1 equips the gun, 2 equips knives.
  5 selects rifle and 6 selects shotgun between rounds. R reloads.
- Q dashes horizontally and equips knives. Hold Space near runnable walls.
- C enters or leaves martial arts. Click to punch or kick. Hold W or S
  while attacking to strike high or low. Each melee strike needs an input.
- Hold F for high guard. While holding F, use A/W/S/D to change to
  left/high/low/right guard. Face the attacker. E feints during early
  melee startup. A well-timed block gives the defender time to respond.
- Z launches, X pulls, and V repels. Aim at the opponent before triggering
  a power. Use the startup tell to read the direction and defend.
- Touch has buttons for attacks, directional guard, Vector, weapon equip,
  stance, reload, dash and feint. Rifle/shotgun selection is keyboard-only.

Studio playtest
- Training: confirm the dummy respawns after defeat, and that all three
  Vector moves respect line of sight. Try launch, dash, pull, stance,
  punch, repel, then manual gunfire.
- Duel: test every guard direction against matching and mismatched
  attacks, rear attacks, bullets, perfect timing, guard break and recovery.
  Compare early and late feints. Test dash cooldown, wall-run timeout,
  rifle and shotgun reload, and switching weapons during combat.
- Multiplayer: check roster sizes, avatar spawns, round and match replay,
  and leaving mid-round. Check mobile layout in Studio's device emulator.

Validation and scope
The cloud compiler checked all four Luau scripts, installer/source parity,
and configuration for the three competitive modes. Studio is required
to validate Roblox APIs, physics, latency, input and actual gameplay.
The two arenas reuse the starter layouts. Direction text and simple
effects provide feedback while animation assets are pending. The starter
knife combat has directional strikes and dash but lacks visible paired
knife assets. Detailed martial arts variants, touch loadout selection and
mobile wall-run tuning still need implementation. The training dummy is
a stationary target and does not practice defense or counterattacks.

Tune Vector, animations and movement after a two-client playtest. Add a
server-side move definition and client input bindings for each remaining
power. Add new mode controllers beyond the existing round elimination
flow for respawn, free-for-all and objective modes. Verify movement
reconciliation under latency before competitive play.
