# Power prototypes

| Style | Z | X | V | Manual stance |
|---|---|---|---|---|
| Vector | Aimed launch | Aimed pull | Repulsion | Ten reference attacks |
| Voltage | Swept step | Brief interrupt | Delayed aimed bolt | Lower damage and alternating timing recovery |
| Rupture | Uppercut | One expiring charge, second press detonates | Warned impact area | Slower startup and stronger recoil |
| Singularity | Three bounded pull pulses | Three upward pulses | Warned downward impulse | Longer reach and gentler knockback |
| Sever | Delayed aimed slash | 320 ms frontal bullet defense | Directional cross | Alternating timing recovery and reach |
| Inferno | Rising strike | Swept step | Burst with capped energy | Varied hits build energy |
| Glitch | Swept blink | Sideways impulse | Collision-checked position history | More reach with reduced damage |
| Resonance | Sonic push | Delayed impact at last melee location | Capped energy burst | Rhythm and varied hits build energy |

Z/X/V retain 8/12/18 second cooldowns. Runtime effects use bounded short-lived parts. Bolts currently resolve an aimed ray after travel delay. Gravity uses discrete impulses. Teleport sweeps use Blockcast and stop before an obstacle. Rewind changes position only. Energy caps at four and decays after three seconds. Echo consumes its saved impact and cannot record itself.

Studio validation must cover eight styles with two opponents, cover and airborne targets. Check delayed attacks after death, friendly-fire exclusion, charge expiry, deflection facing, Rewind collision, repeated forced movement, power switching, and same-team simultaneous selection. Repeat with 4 and 8 clients. Inspect mobile selection and every rig pose.

Further presentation work includes unique animations, readable projectile models, less approximate gravity, stance-specific movement attacks and reduced-effects settings.
