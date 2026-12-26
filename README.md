# Space Revolution 0.0.6 · Weapons of Annihilation

Keep space-revolution_0.0.6.zip intact in your Factorio mods folder. Use Factorio 2.1 with Space Age enabled. Back up existing worlds before upgrading. Everyone in a multiplayer session needs the same version.

### Mass Destruction · Eclipse

All three guns target automatically. Version 0.0.6 removes manual operation and releases old camera locks during upgrade.

Only Mass Destruction changes the atmosphere. Over its 20-second charge, ash blows across the surface and a black core forms inside a belt of falling sparks. Forked bolts converge on the muzzle. On discharge, concentric shocks race outward, lightning branches from the beam and an incandescent column rises at its endpoint. After the beam shuts down, the red haze fades over ten seconds and the scorched path smolders.

The darkening applies to players viewing the same surface. It leaves time, solar output, weather and enemy activity unchanged. Several cannons share the strongest eclipse instead of stacking darkness. Expect intense moving light and a heavy rendering load, especially on ULTRA. LOW reduces the number of electrical branches and refresh rate.

### Cannon controls

Click a cannon with an empty cursor or hover and press **Ctrl+O**. The panel shows live buffer capacity, cycle progress, aiming speeds and weapon specs. It refreshes ten times per game second.

* **Play warning** sounds the full siren for the operator and nearby players. It costs no energy and does not fire.
* **Restart** enables targeting and drops the old target. Mass Destruction re-arms its startup warning. Restart preserves recovery time.
* **Drain buffer** discards this cannon's stored energy after a second click within three seconds. The grid can immediately recharge it. Restart, drain and disable lock during charging and firing.

Factorio sound priority runs from 0 (highest) to 255. Warning and fire use 0, charge uses 1, and motors and shutdown use 16. The engine can replace lower-priority sounds when channels are full. Equally important simultaneous sounds can still compete.

Research Age of Steel, then unlock the three weapons in order. Hover over a cannon or industrial machine and press **Ctrl+O**. You can rebind this shortcut in Controls. The panel adjusts machine speed from 100% to 500% in 25-point increments. Each machine has one controller slot. At 200% it runs twice as fast and draws approximately four times the active power.

| Cannon | Footprint | Range | Width | Laser DPS | Charge | Beam | Recovery | Stored energy | Input |
|---|---|---|---|---|---|---|---|---|---|
| Thunderhawk | 5×5 | 96 | 5 | 5,000 | 1.5 s | 3 s | 8 s | 150 MJ | 50 MW |
| Point Breaker | 9×9 | 224 | 10 | 30,000 | 2.5 s | 5 s | 12 s | 1.25 GJ | 250 MW |
| Mass Destruction | 15×15 | 512 | 22 | 250,000 | 20 s | 19 s | 45 s | 38 GJ | 2 GW |

Place each cannon within electric pole coverage. A cannon reserves the entire shot once aligned and powered. It follows its target, reacquires if needed and completes the discharge even if the target disappears. The cycle times above exclude initial power storage, target acquisition and aiming. Damage is sampled ten times per second along the full ground path. Mass Destruction traverses at 9.9°/s and sweeps at 2.772°/s during fire.

**Collateral damage is permanent.** Beams clear destructible natural scenery and cliffs. Automatic targeting still requires a hostile. Player forces, allies, ore and terrain are protected. The mod records neutral objects placed by players, robots and agricultural towers from this version onward. Legacy neutral crops may lack placement records.

Mass Destruction sounds the full warning alongside its first charge. Restart or re-enable it to re-arm that warning for the next charge. Every discharge plays the full 10.43-second warning during recovery. Restart preserves cooldown. The controls lock during charge and fire.

Choose **Settings → Mod settings → Map → Cannon visual effects**. LOW reduces smoke and refreshes beam effects every six ticks. HIGH updates every two ticks with moving filaments. ULTRA updates every tick with extra electrical branches and scorches. The map setting is shared by all players.

### Building from source

Zip the versioned folder with its name intact. From the repository root run `zip -qr space-revolution_0.0.6.zip space-revolution_0.0.6`. The folder contains the complete playable mod. Blender 4.3 can rebuild the models with `blender -b -P tools/model.py`, followed by `python tools/pack.py`. The two audio generators use Python, NumPy, SciPy and FFmpeg. Run `python tools/sustain.py` to regenerate the 19 overlapping firing cues from the unmodified original.

For the external Factorio headless test, install the ZIP and copy tools/release-test.lua to scenarios/release/control.lua. Run `factorio --test-scenario release --test-ticks 3300`. For the internal test, append tools/integration.lua to control.lua in a disposable unpacked copy only. Provide an empty scenarios/check/control.lua and run `factorio --test-scenario check --test-ticks 5600 --test-arg ULTRA`. Repeat with HIGH and LOW.

The Blender source scenes and rendered previews are in tools. Run `python tools/preview.py` after packing to regenerate the comparison image. The integration harness also simulates a player upgrading while a legacy camera is locked.
