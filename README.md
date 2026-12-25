# Space Revolution 0.0.5 · Weapons of Annihilation

Keep space-revolution_0.0.5.zip intact in your Factorio mods folder. Use Factorio 2.1 with Space Age enabled. Back up existing worlds before upgrading. Everyone in a multiplayer session needs the same version.

### Manual gunnery

Open a cannon panel and choose **Take manual control**. Remote view locks to the cannon. Your character stays in the world. One gunner can operate a cannon at a time.

* **Alt+G** sets the bearing through your cursor. Use it again to steer during a shot or to cancel a pending shot before charging starts.
* **Ctrl+G** aims and requests a full-range shot. The cannon waits for alignment and energy. During a charge or beam this changes course. During recovery it only turns the cannon.
* **Ctrl+Shift+G** or **Exit** returns control to automatic targeting. A committed shot finishes. The gold guide shows your requested direction and the colored guide shows the barrel direction.

Change these bindings in Settings → Controls. Aiming close to the cannon still fires to maximum range.

### Cannon controls

Click a cannon with an empty cursor or hover and press **Ctrl+O**. The panel shows live buffer capacity, cycle progress, aiming speeds and weapon specs. It refreshes ten times per game second.

* **Play warning** sounds the full siren for the operator and nearby players. It costs no energy and does not fire.
* **Restart** enables targeting and drops the old target. Mass Destruction re-arms its startup warning. Restart preserves recovery time.
* **Drain buffer** discards this cannon's stored energy after a second click within three seconds. The grid can immediately recharge it. Restart, drain and disable lock during charging and firing.

Factorio sound priority runs from 0 (highest) to 255. Warning and fire use 0, charge uses 1, and motors and shutdown use 16. The engine can replace lower-priority sounds when channels are full. Equally important simultaneous sounds can still compete.

Research Age of Steel, then unlock the three weapons in order. Hover over a cannon or industrial machine and press **Ctrl+O**. You can rebind this shortcut in Controls. The panel adjusts machine speed from 100% to 500% in 25-point increments. Each machine has one controller slot. At 200% it runs twice as fast and draws approximately four times the active power.

| Cannon | Footprint | Range | Width | Laser DPS | Charge | Beam | Recovery | Stored energy | Input |
|---|---|---|---|---|---|---|---|---|---|
| Thunderhawk | 5×5 | 80 | 4 | 5,000 | 1.5 s | 3 s | 8 s | 150 MJ | 50 MW |
| Point Breaker | 9×9 | 160 | 8 | 30,000 | 2.5 s | 5 s | 12 s | 1.25 GJ | 250 MW |
| Mass Destruction | 15×15 | 400 | 14 | 250,000 | 20 s | 19 s | 45 s | 38 GJ | 2 GW |

Place each cannon within electric pole coverage. A cannon reserves the entire shot once aligned and powered. It follows its target, reacquires if needed and completes the discharge even if the target disappears. The cycle times above exclude initial power storage, target acquisition and aiming. Damage is sampled ten times per second along the full ground path. Mass Destruction traverses at 9.9°/s and sweeps at 2.772°/s during fire.

**Collateral damage is permanent.** Beams clear destructible natural scenery and cliffs. Automatic targeting still requires a hostile. Player forces, allies, ore and terrain are protected. The mod records neutral objects placed by players, robots and agricultural towers from this version onward. Legacy neutral crops may lack placement records.

Mass Destruction sounds the full warning alongside its first charge. Restart or re-enable it to re-arm that warning for the next charge. Every discharge plays the full 10.43-second warning during recovery. Restart preserves cooldown. The controls lock during charge and fire.

Choose **Settings → Mod settings → Map → Cannon visual effects**. LOW reduces smoke and refreshes beam effects every six ticks. HIGH updates every two ticks with moving filaments. ULTRA updates every tick with extra electrical branches and scorches. The map setting is shared by all players.

### Building from source

Zip the versioned folder with its name intact. From the repository root run `zip -qr space-revolution_0.0.5.zip space-revolution_0.0.5`. The folder contains the complete playable mod. Blender 4.3 can rebuild the models with `blender -b -P tools/model.py`, followed by `python tools/pack.py`. The two audio generators use Python, NumPy, SciPy and FFmpeg. Run `python tools/sustain.py` to regenerate the 19 overlapping firing cues from the unmodified original.

For the external Factorio headless test, install the ZIP and copy tools/release-test.lua to scenarios/release/control.lua. Run `factorio --test-scenario release --test-ticks 3300`. For the internal test, append tools/integration.lua to control.lua in a disposable unpacked copy only. Provide an empty scenarios/check/control.lua and run `factorio --test-scenario check --test-ticks 5600 --test-arg ULTRA`. Repeat with HIGH and LOW.

For the manual control test, append tools/manual-test.lua instead of tools/integration.lua and use the same check scenario with --test-ticks 1350. It exercises camera lock, aim-only hold, manual fire, steering, exit, obstacle clearance, placement protection and the width and range boundaries.
