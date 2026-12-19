# TouchEQ 8 for MPC

An 8-band parametric EQ for standalone Akai MPCs (built on an MPC Key 61), in the spirit of the big desktop
"graph" EQs. It has a live filled curve, a spectrum analyser, and band points you drag with a finger. Each band is a
row of four Q-Link knobs: Freq, Gain, Q, Type.

**First release (0.1.3).** Tested on an MPC Key 61 (MPC OS 3.10.1); please report what you find on other models.

![BAND 1-4](docs/screenshots/toucheq-8.png)

## Install

Needs MPC OS 3.10.1 or later. On the MPC: **Menu > Preferences > Enhancements**, tick **Enable Enhancements** and
**External Plugin Support**, accept the warning, then restart the MPC.

### With the OpenMPC Plugin Manager (easiest)

The [Open MPC catalog](https://open-mpc.github.io/) lists TouchEQ 8 (id `toucheq-8`), and its Plugin Manager
installs, updates and removes it for you.

1. **Get the Plugin Manager onto the MPC (once).** Follow
   [Install the Plugin Manager](https://open-mpc.github.io/install.html): download its `-mpc-sdk.zip`, unzip it, and
   copy the folder `OpenMPC - VST - Plugin Manager` into `VST2 Plugins` on a USB stick, an SD card or the MPC's
   internal drive.
2. **Open it.** Add a Plugin track and choose **External VST Plugins > OpenMPC > Plugin Manager**.
3. **Find TouchEQ 8.** Browse on the MPC's screen, or open the web address shown on the Plugin Manager's status line
   on a phone or computer on the same Wi-Fi.
4. **Install.** Pick TouchEQ 8, press **Apply**, and let the MPC restart once.
5. **Use it.** On an audio, drum or plugin track, add an insert effect: **External VST Plugins > GreasyCratez >
   TouchEQ 8**.

To **update**, install the newer version the same way. To **remove** it, select it under **Installed**, press
**Remove**, then **Apply**. Your projects are kept.

**Can't find it?** The catalog lists a plugin only after its entry is merged and the nightly catalog build has
run. Beta versions (GitHub pre-releases) show up only in the beta channel.

### By hand

Download `TouchEQ-8-<version>-mpc-sdk.zip` from the [Releases](../../releases) page and unzip it. Copy the folder
`GreasyCratez - VST - TouchEQ 8` into a folder named `VST2 Plugins` at the root of an MPC drive, then restart the
MPC. One folder works on every model, 32-bit and 64-bit. To remove it, delete the folder.

The `-mpc-armv7.zip` (Key 61, Key 37, Live, Live II, One, X, Force) and `-mpc-aarch64.zip` (64-bit models such as
Live III and XL) on each
release are the catalog's packages. The Plugin Manager uses them, and each one also carries its own `install.sh` and
`INSTALL.md` for installing over SSH.

## Using it

* **Pick a point:** tap a band's number button (1-8) at the left of its row. That band's point gets a white ring.
* **Drag it:** drag on the graph. Left/right is frequency, up/down is gain. For cut and notch types (which have no
  gain), up/down is Q, so the point rises as the filter gets more resonant.
* **Power button** next to the number turns a band on or off. Off points are drawn hollow.
* **Knobs:** every row is Freq, Gain, Q, Type. Double-tap a knob for the large editor; double-tap Type for the list.
* **Header:** shows the selected band's type, frequency, gain and Q.

| Tab | Q-Link rows (top to bottom; one bank of four each) |
|---|---|
| BAND 1-4 | Band 1, Band 2, Band 3, Band 4: Freq, Gain, Q, Type |
| BAND 5-8 | Band 5, Band 6, Band 7, Band 8: Freq, Gain, Q, Type |
| OUTPUT | Output, Scale, Mix, Band (which point the finger drags) |

On the Key 61's four Q-Links, touching any knob brings its band's row under the knobs; the Q-Link bank button
steps through the rows. With **QLink Follow** on (OUTPUT tab, on by default), tapping a band's number button also
puts the Q-Links on that band's row, so tap 3 and the knobs are Band 3's Freq, Gain, Q, Type. Turn it off to keep
the Q-Links where they are while you pick points. A number button only reaches the rows of the tab it is on
(the skin cannot switch tabs), so for bands 5-8 use the BAND 5-8 tab. The switches (band On, Adapt Q, Analyzer,
QLink Follow) are touch buttons, not Q-Links. They are ordinary plugin parameters, so they can still be automated or
MIDI-mapped like any other.

### Filter types

| Type | Gain | Q does |
|---|---|---|
| LoCut48 / HiCut48 | - | resonance (0.71 = plain 48 dB/oct Butterworth) |
| LoCut12 / HiCut12 | - | resonance (0.71 = Butterworth) |
| LoShelf / HiShelf | +-15 dB | slope / overshoot |
| Bell | +-15 dB | width (Adapt Q narrows it as the gain grows) |
| Notch | - | width |

**Scale** multiplies every band's gain (0-200 %). **Mix** blends the dry signal back in. **Output** is +-24 dB.
The curve is the EQ's real response, computed from the same filter coefficients the audio uses.

### Programs

Init (Flat), Vocal Presence, Kick Punch, Clean Bass, Air Lift, Lo-Fi Phone, Mix Smile, Hat Tamer.

### CPU

About 0.7 % of one x86 core with all 8 bands and the analyser on. The MPC's ARM cores are much slower; expect
roughly 5-15 % of one core on a 32-bit MPC. Turning the analyser off saves its FFT.

## How the graph is made

MPC plugin screens are JSON plus images; a plugin cannot draw on them. So the plugin **publishes** what the graph
shows as read-only parameters, and the skin draws them:

| Layer (bottom to top) | Widgets | Bound to |
|---|---|---|
| Analyser | 96 vertical sliders, revealed from the bottom | `Spectrum 01..96` (post-EQ FFT, -90..0 dBFS, 4.5 dB/oct tilt) |
| Curve | 192 vertical sliders, revealed from the 0 dB line, bright cap | `Curve 001..192` (the EQ's magnitude response, +-15 dB) |
| Touch shield | an empty component | stops a finger from moving a column |
| Points | 8 bands x 3 type groups x on/off XY pads, display only | `Freq n` (x), `Gain n` or `Q n` (y) |
| Grab pad | the selected band's XY pad, on top | the same |

Band-number buttons are film-strip images inside a component whose actions toggle a `Pick n` trigger (the plugin
then sets `Band`) and, while `QLink Follow` is on, bank the Q-Links to that band's row.

The plugin recomputes the curve on a screen thread when a parameter changes and announces the columns that moved,
up to 30 times a second.
Previews: [docs/skin-preview/](docs/skin-preview/). Design notes: [docs/DESIGN.md](docs/DESIGN.md).

## MPC Sample (Knob FX)

On the MPC Sample (firmware 1.4.0 or later) TouchEQ 8 runs as a Knob FX: a three-band tone control on the knobs and
the mid band's frequency and width on SHIFT. The Sample has no plugin screen, so the graph, the other bands and the
switches stay at the Init (Flat) program's values. The Q-Links and screen on the other MPCs are unchanged.

| Knob | Normal | SHIFT |
|---|---|---|
| 1 | Low: band 2 gain (low shelf, 90 Hz) | Mid Freq: band 4 frequency |
| 2 | Mid: band 4 gain (bell, 600 Hz) | Mid Q: band 4 width |
| 3 | High: band 7 gain (high shelf, 8 kHz) | Scale: every band's gain, 0-200 % |

## Build

The project lives in the Akai MPC Plugin SDK's `plugins/` folder
([inmusic-software/mpc-plugin-builder-sdk](https://github.com/inmusic-software/mpc-plugin-builder-sdk)): clone the SDK,
then clone this repo into `plugins/TouchEQ 8` (or set `MPC_SDK` to the SDK's path). With a Python that has Pillow:

```
python tools/build_all.py        # DSP tests, skin + previews, native + arm32 + arm64, validation, host_sim, dist/ zip
python tools/build_all.py test   # DSP tests only
```

On Linux or WSL, `tools/check_linux.sh` then adds the DSP tests under ASan/UBSan, the arm32 libc-import check and an
end-to-end test of the real library. Design notes: [docs/DESIGN.md](docs/DESIGN.md).

* DSP: `src/toucheq_engine.h` (header-only, shared with the tests). Plugin: `src/TouchEQ8.cpp`.
* Screen: `tools/make_skin.py` writes every image, `TUI.json` and `Q-Links.json` from code.
* **The parameter order is frozen**, because saved projects and the skin depend on it. Only ever append.

## Changes

* **0.2.2** (2026-12-19): new installer only. It now picks the drive that already holds your plugins, instead of an empty `VST2 Plugins` folder on another drive. The plugin itself (sound, screens, parameters) is the same as 0.2.1.
* **0.2.1** (2026-12-12): picking a preset in the MPC's PRESET menu now moves the knobs on the screen to the preset's values. Before, the sound changed but the knobs kept showing the old settings. Sound and parameters unchanged.
* **0.2.0** (2026-12-08): MPC Sample support: a Knob FX mapping (Low, Mid, High; SHIFT: Mid Freq, Mid Q, Scale). Nothing changes on the other MPCs.
* **0.1.3**: first release.

## Release

`python tools/release.py` makes the OpenMPC catalog zips, checksums and pull-request text in `release/`.
The steps are in [docs/RELEASING.md](docs/RELEASING.md); the catalog entry is [catalog/toucheq-8.json](catalog/toucheq-8.json).
Device tests go in [tested.json](tested.json).

## Status

**On the MPC Key 61 (MPC OS 3.10.1.12), 0.1.3:** the curve and analyser follow the controls live, the points drag
the right way up, the band-number buttons select a band and (QLink Follow) bank the Q-Links to its row. Occasional
clicks while dragging fast were traced to the number of screen updates sent to the MPC; 0.1.3 budgets them (see
[docs/DESIGN.md](docs/DESIGN.md)). Not measured on the device yet: CPU per instance.

**Offline, every build:** 53 DSP checks (every filter type's measured audio matches the drawn curve within 0.1 dB),
Akai SDK validation (0 errors, 0 warnings) and host_sim (20 pass). On Linux, `tools/check_linux.sh` adds the DSP
checks under ASan/UBSan and an end-to-end test of the real library (curve, analyser, band picking, state,
host-notification budget in real time). ThreadSanitizer clean.

## Contact

Found a bug? Open an issue here with the plugin version, your MPC model and MPC OS version.
Anything else: [support@greasy.wtf](mailto:support@greasy.wtf). New releases and announcements:
[Discord](https://greasy.wtf/discord). Made something with it? We love being tagged:
[X @GreasyCratez](https://x.com/GreasyCratez) · [Instagram @greasy.wtf](https://instagram.com/greasy.wtf),
or post it in #show-and-tell on [Discord](https://greasy.wtf/discord).
All GreasyCratez plugins: [greasy.wtf/cratez](https://greasy.wtf/cratez).

## Licence and credits

MIT ([LICENSE](LICENSE)). All DSP is original: the filters follow Andrew Simper's published "Linear trap optimised
SVF" equations (Cytomic, 2013). No code from FreeEQ8 (GPL-3) or any other EQ is used; FreeEQ8 was only read for its
feature set and parameter ranges. Skin font: Barlow Semi Condensed (SIL Open Font License,
[tools/fonts/OFL.txt](tools/fonts/OFL.txt)); only images rendered from it ship in the plugin. Built with Akai's MPC
Plugin SDK.

Akai Professional and MPC are trademarks of their owners. TouchEQ 8 is an unofficial plugin: not affiliated with or
endorsed by Akai Professional or inMusic.
