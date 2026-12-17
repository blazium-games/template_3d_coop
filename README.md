# Co-op

![Co-op](https://raw.githubusercontent.com/blazium-games/template_3d_coop/master/docs/media/header.png)

![Co-op screenshot](https://raw.githubusercontent.com/blazium-games/template_3d_coop/master/docs/media/screenshot.png)

[Watch the preview (MP4)](https://github.com/blazium-games/template_3d_coop/blob/master/docs/media/preview.mp4)

Two local bodies with different health pools. Primary applies a host hit. Leap tries a client hit and is rejected.

Follow-on scene: `scenes/roster.tscn`.

## What you get

- A roster screen in the Hub colours where you pick one of two bodies: the runner (KayKit Rogue, blue, 80 health) or the anchor (KayKit Knight, orange, 120 health). Each card shows the live 3D character.
- A small KayKit dungeon room with both bodies in it. The body you picked runs around the floor with idle, run, hit, and death animations.
- A host-authority rule: hits from the host change health, hits from a client are rejected. Each body has a health bar over its head. An applied hit makes the runner flinch and blink red, throws a few chips, shakes the view a little, and floats a "-5". A rejected hit flashes a red ring round the anchor and floats "REJECTED". The panel at the top shows both health pools and the result of the last hit.
- Short, quiet sound effects for picking, hits, rejections, going down, and pausing.
- Autowork tests for the rules and a scripted demo in `tools/capture` that plays the loop and checks it.

## How to play

1. Press Play. No body is picked yet, so the opener sends you to the roster.
2. Press F (or left click) to pick the runner, or Space to pick the anchor.
3. In the room, WASD or the d-pad moves the body you picked.
4. F or left click is a host hit on the runner. Each hit takes 5 health. At 0 the runner falls, shows DOWN, and stays where it fell.
5. Space is a client hit on the anchor. It is always rejected, so the anchor keeps its 120 health.
6. Escape pauses (the room dims and shows "Paused / Esc to resume") and resumes.

To watch the scripted demo, run `blazium --path . res://tools/capture/capture.tscn`. It prints a CHECK line for each rule and `DEMO PASS` at the end. Set `DEMO_NO_CAPTIONS=1` to hide its captions, and `DEMO_NO_HUD=1` to also hide the readout and health bars.

## Where to start editing

- `scripts/rules.gd`: health pools, the host-only hit rule, roster picks, and revive.
- `scripts/presenter.gd`: input, movement, hit and reject feedback, and the on-screen readout for the room.
- `scripts/body_look.gd`: the character model and its animations (shared by the room and the roster cards).
- `scripts/body_bar.gd`: the health bar drawn over each head.
- `scripts/follow.gd` and `scenes/roster.tscn`: the roster screen.
- `scenes/opener.tscn`: the room, camera, lights, bodies, HUD, and sounds.
- `scenes/hub_theme.tres`: the m5x7 font theme used by the HUD.
- `tests/gdscript/test_loop.gd`: Autowork tests for the rules.
- `docs/engineer.md`: how to extend this starter.

## Open

Download the editor from [blazium.app/download](https://blazium.app/download), or install it with:

```text
blazium-cli install latest-release
```

Open this folder and press Play. The main scene is `scenes/opener.tscn`.

## Controls

WASD or the d-pad moves the body you picked. Space or the south gamepad button leaps. Escape or Start pauses. F, left click, or the west gamepad button is the primary action.

## Tests

From this folder, with `blazium` on your PATH:

```text
blazium --headless --path . -s res://run_tests.gd
python tools/check_names.py
```

Exit code 0 on both is the pass. Crash reporting is in [docs/crash-reporting.md](docs/crash-reporting.md). How to extend this starter is in [docs/engineer.md](docs/engineer.md).

Game MCP tools: `read_coop, reset_coop, set_halt, exercise_coop`. `exercise_*` calls one public rule method. Pass `action` and an `args` array. It is not eval. Headless Autowork does not start MCP unless you also pass `--enable-mcp`.

## Blazium Engine

[Blazium Engine](https://blazium.app) is the free MIT game engine. The editor belongs to it. `blazium-cli` installs editors, manages projects, remote-controls a running editor, and deploys to Steam and itch.io. Two lines ship: `blazium-dev` is the Godot 4.3+ line, and `blazium_4.8` is the Godot 4.8+ line. Hub, the crash reporter, skills, and subagents track `blazium_4.8`.

## Blazium Games

[Blazium Games](https://blazium.games) is a separate store, operated by Divine Games, Inc. It is the platform for playing and publishing games, applications, mods, and assets. A game on that store does not have to be made with the Blazium engine, and the engine does not require that store. `chauffeur` is the only upload tool for Blazium Games. Docs are at [docs.blazium.games](https://docs.blazium.games).

## Publish on Blazium Games

Games made from this starter can be published on [Blazium Games](https://blazium.games). Read the docs at [docs.blazium.games](https://docs.blazium.games), then upload your builds with `chauffeur` (the `@blazium-games/cli` package). Publishing there is optional: the Blazium engine and the Blazium Games store are independent of each other.

## Community

- Official website: [https://blazium.app/](https://blazium.app/)
- IndieDB blog: [https://www.indiedb.com/engines/blazium-engine](https://www.indiedb.com/engines/blazium-engine)
- Official community: [Discord](https://blazium.app/chat)
- Docs: [docs.blazium.app](https://docs.blazium.app)

## Platform

- Docs: [docs.blazium.app](https://docs.blazium.app) and [docs.blazium.games](https://docs.blazium.games)
- Skills: `npm install @blazium-engine/skills`
- Editor MCP: http://127.0.0.1:6506/mcp for scenes, scripts, and Autowork tools
- Game MCP: http://127.0.0.1:6507/mcp for this starter only
- CLI: [blazium-cli](https://github.com/blazium-games/blazium-cli) installs the editor. It is not the Games uploader.
- Hub: [BlaziumHub](https://github.com/blazium-games/blazium-hub) opens projects in the editor
- Launcher: [BlaziumLauncher](https://github.com/blazium-games/games_launcher) plays store games. It does not open this starter.
- Support: [blazium-games/support](https://github.com/blazium-games/support/issues). Status: [status.blazium.games](https://status.blazium.games)

Run one starter at a time. Every starter uses ports 6506 and 6507.

## Support

- Bugs in this starter: open an issue on this repository.
- Engine bugs: [blazium-games/blazium](https://github.com/blazium-games/blazium/issues).
- Store, account, or payment issues: [blazium-games/support](https://github.com/blazium-games/support/issues) or [blazium.games/support](https://blazium.games/support). Email [support@blazium.games](mailto:support@blazium.games) for account and payment problems. Do not post passwords, login codes, API keys, or payment details.
- Security reports: use the private advisory on [blazium-games/support](https://github.com/blazium-games/support/security/advisories/new). Do not open a public issue.
- Status: [status.blazium.games](https://status.blazium.games).

## Credits

Art, sounds, and the font are CC0 packs from itch.io: KayKit Adventurers and KayKit Dungeon Pack (Kay Lousberg), Ninja Adventure (pixel-boy), Interface SFX Pack 1 (obsydianx), and m5x7 (Daniel Linssen). The full list of files is in [assets/CREDITS.md](assets/CREDITS.md).

## License

Licensed under the MIT License. See [LICENSE](LICENSE).
