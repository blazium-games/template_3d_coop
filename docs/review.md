# Review: Co-op starter (phase 2)

## What was missing or weak

- Art: both bodies were plain 0.6 x 1.6 boxes on a grey slab, and the roster was two flat coloured squares on a dark rectangle. Nothing said "runner" or "anchor" beyond colour.
- Readability: health only showed as numbers in a top-left label. The runner "lost health" by squashing its box, which read more like a bug than damage. Bodies started 2 m apart, so after the demo walk the runner overlapped the anchor.
- Feedback: an applied hit had no visible reaction apart from the squash; a rejected hit was a 0.4 s red tint of a box. No sound at all. Pausing froze the frame with no sign it was paused.
- A downed runner could still slide around the deck.
- Docs: README had relative media links (broken in the release zip, which leaves out docs/media), no header image, no credits, no publishing section.

## What changed

- Art (CC0, about 2.8 MB added): KayKit Rogue as the runner and KayKit Knight as the anchor, animated with the shared Rig_Medium libraries (idle, run, hit, death). A small KayKit dungeon room: 3 x 3 large floor tiles, back and side walls, pillars, two torches with warm lights, blue and yellow banners for the two roles, a barrel, crates, and a chest.
- Look: dark purple environment close to the Hub base colour, filmic tonemap, glow, SSAO, light depth fog, shadowed moonlight, and a soft Hub-accent fill light. Camera lowered a little so faces read.
- HUD: m5x7 font theme (`scenes/hub_theme.tres`). Readout on a #231C37 plate with an #AD41DE accent bar. A health bar over each head (`scripts/body_bar.gd`) that eases down after a hit and flares on hit or reject. "Made with Blazium" line. A pause veil with "Paused / Esc to resume".
- Feedback: applied hit = flinch clip, red blink, flying chips (tweened cubes, which show in Movie Maker captures), small screen shake, floating "-5", hit sound. Runner at 0 = death clip, "DOWN", a bigger shake, impact sound, and it no longer moves. Rejected client hit = red blink and red ring round the anchor, floating "REJECTED", bar flare, error tone.
- Roster: Hub-coloured screen with a title, an accent band, and two cards that render the live 3D character in a SubViewport. Picking pops the card and plays a confirm tone before the scene change.
- Sound: five short CC0 sounds, all between -10 and -14 dB.
- Demo driver: Hub-styled captions, `DEMO_NO_CAPTIONS=1` and `DEMO_NO_HUD=1` switches, and a short step south so the runner faces the camera during the hits. All demo CHECKs still pass.
- README: absolute media URLs, header image, updated "What you get", "How to play", "Where to start editing", new "Publish on Blazium Games" and "Credits" sections. `assets/CREDITS.md` lists every file.
- Node names the scripts, tests, MCP tools, and demo rely on are kept (`Opener`, `Follow`, `RunnerMark`, `AnchorMark`, `Readout/Text`, `SheetLens`, `RunnerPick`, `AnchorPick`). `RunnerMark`/`AnchorMark` are now `Node3D` with the model as a child instead of a `MeshInstance3D`.

## Still left

- The two bodies are still on one machine; the "client" is the Space key, not a second peer. The `ENetMultiplayerPeer` in the presenter is unused.
- There is no way back to the roster from the room, so a downed runner stays down until the game restarts.
- Bodies have no collision with each other or with the props; movement is a clamp to the floor area.
- First headless import of the KayKit .glb/.gltf files prints `ERROR: Parameter "t" is null.` once per model (engine importer bug); a second import is clean and the models render.
- No music; the room could use a quiet ambient loop.
