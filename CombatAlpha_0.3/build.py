from pathlib import Path
import sys

output = Path("CombatAlpha_Installer.lua")
chunks = []
for path in sorted(Path(".").glob("*.lua")):
    if path == output:
        continue
    name = path.stem
    var, kind = {"CombatAlphaClient": ("client", "LocalScript"),
                 "CombatAlphaServer": ("server", "Script")}.get(name, ("module" + name, "ModuleScript"))
    source = path.read_text()
    assert "]====]" not in source
    chunks.append(f'local {var} = Instance.new("{kind}")\n{var}.Name = "{name}"\n{var}.Source = [====[\n{source}]====]')
    if kind == "ModuleScript":
        chunks.append(f"{var}.Parent = root")
result = Path("Installer.template").read_text().replace("-- SOURCES", "\n".join(chunks))
if "--check" in sys.argv:
    assert output.read_text() == result, "Rebuild installer"
else:
    output.write_text(result)
