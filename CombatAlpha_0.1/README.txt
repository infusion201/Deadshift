COMBAT ALPHA 0.1 — UNTESTED ROBLOX STUDIO STARTER

Use a NEW empty Roblox Studio place, not an existing production place.
1. Open CombatAlpha_Installer.lua in a text editor. Copy its entire contents.
2. In Studio Edit mode, enable View > Command Bar, paste and run the script.
3. The two editable preview maps appear in Workspace > CombatAlphaPreview.
   The actual map templates are in ServerStorage > CombatAlphaMaps. Edit the templates
   to affect matches. Remove the default Baseplate if it interferes with your edits.
4. Save your new place as an .rbxl or .rbxlx file from Studio.
5. For testing, edit ReplicatedStorage > CombatAlpha > Config, setting Mode to
   "Duel", "Duos", or "TeamElimination". The default is TeamElimination.
6. Use Studio's Server & Clients / local multiplayer testing with 2, 4, or 8 clients
   respectively. Solo Play will wait for more players. The server clones the map at runtime.

Maps: Duel (80 x 66 studs), Medium (180 x 140 studs). Muted gray industrial blocks,
symmetrical spawn areas, cover, raised platform and designated wall-running surfaces.

PC controls: WASD move; mouse/camera aim; left click fire or left melee; right click
right melee; W + click high melee; S + click low melee; Space jump/hold near wall;
Q knife dash; C manual martial-arts stance; Z launch; X pull; V repel;
1 gun; 2 knife; R reload; F hold guard, then A/D/W/S to select direction;
5 rifle / 6 shotgun between rounds. Roblox's default camera is used for this alpha.
The client has rough mobile touch action buttons, including separate block directions.

Current scope: three server-configured elimination modes, server-side hit and cooldown
checks, round wins, basic rifle/shotgun, dual-knife logic, Vector, directional melee
telegraphs and guard checks, rudimentary dash/wall-running, placeholder HUD and FX.
No polished attack animations, weapon meshes, shop, lobby/matchmaking, power selection
screen, other seven implemented powers, guard stamina, full feint system, or other
modes yet. Auto rematches are used after the match in this test version.

This package was generated as source code, not executed in Roblox Studio. Studio
multiplayer playtesting, input/camera refinement, networking and exploit review are
required before publishing. The installer replaces objects with its own named folders
and scripts and changes lighting; run only in a new test place or backup.
Separate Config/Server/Client Lua files are included for Codex review and editing.
