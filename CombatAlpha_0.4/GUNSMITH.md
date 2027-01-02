# Gunsmith and provisional balance

Open with B or the Gunsmith button. Select a class and preset slot. Cycle each category to preview compatible items, continuing to the dash to remove one. Example loads an editable class build. Reset clears the preview. Pin holds a reference while changing parts or loading another slot on that weapon. Clear returns to the factory comparison.

Name a preset using 1–24 ASCII letters, digits, spaces, hyphens or underscores. Save + equip applies the validated build and returns to knives. Five free slots per gun are saved when storage is available. Check the storage status in the power menu. Slot saves overwrite the chosen slot. Training permits refills for testing. Competitive edits occur during preparation. Cosmetics and persistent inventory are pending.

| Class | ID | Damage | RPM | Capacity | Run / sprint / aimed | ADS / ready ms | Reload s |
|---|---|---:|---:|---:|---|---|---:|
| SMG | Wasp | 12 | 900 | 32 | 20 / 27 / 13 | 180 / 140 | 1.7 |
| AR | Raptor | 18 | 480 | 30 | 18 / 24 / 10 | 250 / 200 | 1.9 |
| Shotgun | Breach | 8 × 8 | 75 | 5 | 18 / 25 / 11 | 220 / 180 | 2.2 |
| LMG | Atlas | 20 | 420 | 75 | 15 / 20 / 7 | 420 / 350 | 4.2 |
| Sniper | Longshot | 75 | 48 | 5 | 15.5 / 21 / 7.5 | 450 / 380 | 3 |
| DMR | Falcon | 35 | 240 | 15 | 16.5 / 22 / 9 | 320 / 260 | 2.3 |

ADS measures transition to aimed accuracy. Ready measures the wait after sprinting. Strafe measures aimed movement in studs per second. Lower vertical and horizontal values reduce kick. Recovery controls the decay of accumulated spread. Hip and Aim are angular spread. Range marks falloff onset. Empty reload takes 16% longer. Weight influences wall speed and base switch timings. Gun-specific speed profiles represent equipped weight. Knives run at 22 and sprint at 30.

Arsenal.calculate accepts a weapon ID and a dictionary of slot to part ID. The server recomputes all values. Sum percentage points per stat, clamp once and multiply the base value. Round capacity to the nearest integer. Raptor with Quickdraw, Short and Compensator yields 250 × (1 − .15 − .08 + .05) = 205 ms. Reductions cap at 35% for ADS and Ready, 40% for recoil and 25% for reload. Sprint gains cap at 12% and 29.5 studs/s. Range gains cap at 30%.

Optics trade handling for camera zoom. The highest magnifications require Falcon or Longshot. Some attachment changes share the same procedural geometry. The preview represents a draft until server confirmation. A rejected save leaves the editor open. The cap is five gameplay slots. Dash has a fixed one-second cooldown after it ends, independent of weapons and attachments. Attachments affect ordinary equip duration only. Powers and guard remain independent of Arsenal.

## Catalog carbine

Choose **AR • switch rifle** to alternate between Raptor and Gatehouse. Browse named options in each slot, drag the preview to orbit, use the wheel or touch zoom controls, pin a comparison, apply an owned finish, and save one of five builds. [Gatehouse assets, stat mapping and Studio checks](art/gatehouse/README.md).
