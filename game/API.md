# Scene-builder API (Where the Road Was, Godot 4.3)

Story source: `HULDRA_SCRIPT.md` (project root). Follow it line by line: every dialogue line, task, minigame, pause.
Framework files are SHARED and must NOT be edited: `game/Game.gd, UI.gd, Player.gd, Build.gd, House.gd, ForestGen.gd, Follow.gd, psx.gdshader, post.gdshader`. If you need a helper, write it inside your own scene file.

## Scene file contract
`game/scenes/sNN_name.gd`:
```gdscript
extends Node3D
func _ready() -> void:        # build the world, spawn player, set env, rain
	...
func story() -> void:         # one linear coroutine following the script
	...
	G.goto(NEXT)              # last line
```
Scene numbers: 1 s01_car, 2 s02_forest, 3 s03_dream, 4 s04_house, 5 s05_basement, 6 s06_hollow, 7 s07_hammer, 8 s08_walk, 9 s09_infinite, 10 s10_eye. `G.goto(11)` = end of game.
On every goto, G resets: audio stopped, UI cleared, post reset, env reset, player unseated, lighter off, rain removed, step sound "step".

## G (autoload) â€” all awaitable unless noted
- `await G.say([[speaker, text, fx], ...])` speakers: "EZRA","WADE","JUNE","THE HOLLOW WOMAN", "" (=narration, grey italic). fx string may contain "shake", "wavy", "whisper" (combine with spaces). Script `(internal)` lines: speaker "EZRA".
- `await G.smash(text, dur=1.6, shake=false)` ??? lines: giant centre text + hit sound. Use UPPERCASE like the script.
- `G.task("TASK: Find Wade")` / `G.task("")` (not awaited)
- `await G.choice("Grab the wheel")` single button, waits for click/E/Space.
- `await G.green_bar(3, on_pass:=Callable(), freeze_first:=Callable())` on_pass(i) awaited after each success; freeze_first() awaited when the cursor first enters the zone (bar frozen meanwhile). Lambdas may `await`.
- `await G.can_circle()`  can lid minigame.  `await G.hold("Push the shelf", 2.0)` hold-E bar.
- `await G.interact(node, "Open the door", size:=Vector3(.8,.8,.8), offset:=Vector3.ZERO)` waits until player presses E while looking at node (adds a hit area of `size`).
- `var n = await G.interact_any([a,b,c], "Light the lamp")` returns which one.
- `await G.reach(pos, r=2.0)` wait until player within r (XZ). `await G.wander(sec)` wait for sec of player walking.
- `await G.wait(sec)`; `await G.fade_out(t)`, `await G.fade_in(t)`, `G.black(true/false)` instant.
- `await G.credits(text, dur)`.
- `G.set_env(bg:Color, ambient:Color, ambient_energy:float, fog:Color, fog_density:float)` defaults are dark red-grey, density 0.06.
- `G.post_fx(param, value, t=0)` params: levels(20), dither(.8), vignette(.6), blur(0..3), dark(0..1), tint(Color), redness(0..1), aberr(.7), grain(.05).
- `G.cam_shake(amount, dur)`.
- Audio: `G.play(channel, name, db=0, loop=true, fade=0)`, `G.vol(ch, db, t)`, `G.stop(ch, fade)`, `G.sfx(name, db, pitch)`, `G.ring(db, t)` (tinnitus loop; `G.ring(-80)` fades out).
  Channels: "amb", "music", "ring", "voice", "extra".
  Sounds (game/audio): rain_light, rain_heavy, ring, phone (3 rings dying out, ~11s, one-shot), whisper_l, whisper_r, whisper_lr, knock, slam, hit, hammer, creak, crash (screech+crash), scream1, scream2, scream3 (cut off), heartbeat, drone, tense, resolve, hum, jingle (warped Ben's Beans, never finishes), step, step_wood, lighter, can, scrape (loop), click, fail, good.
- `G.player`: `spawn(pos, yaw_deg, pitch_deg=0)` (yaw 0 = facing -Z, 90 = facing -X, 180 = facing +Z), `seat(pos, yaw_deg, limit_deg)` / `unseat()`, `can_move`, `can_look`, `speed` (2.6), `step_kind` ("step"/"step_wood"), `set_lighter(bool)`, `await look_toward(world_pos, dur)`, `yaw/pitch`, `cam` (Camera3D), `lighter`/`glow` (OmniLight3D), `moving`.
- `G.busy_move = true` blocks walking (looking still works). `G.auto` true in test mode: keep logic working when it is true (everything resolves instantly).

## B (Build.gd, static) â€” characters face -Z
- `B.box(parent, size, pos, color, collide=true, rot_deg)`, `B.cyl(parent, r, h, pos, color, collide=false, sides=7, top_r=-1)`, `B.sphere(parent, r, pos, color)`, `B.quad(parent, size2, pos, tex, rot_deg, emit)`, `B.wall(parent, a, b, y0, h, color, gaps=[[offset,width,height]])`, `B.stairs(parent, bottom, top, width, color)`, `B.ground(parent, size, color)`.
- `B.tree(parent, pos, h)`, `B.lamp(parent,pos)` + `B.lamp_on(l, color=B.LAMP_WARM, energy)` / `B.lamp_off(l)` / `l.get_meta("lit")`, `B.can(parent,pos)` (Ben's Beans), `B.gas_can`, `B.sledgehammer(parent,pos,rot)`, `B.blood(parent,pos,r)`, `B.eye(parent,pos,size)` (look_at it toward the camera), `B.rain(G.player, heavy)`.
- `B.door(parent, hinge_pos, w, h, yaw)` / `B.open_door(d, angle=-100, t)` / `B.close_door(d, yaw)`.
- `B.person(parent, pos, {face, shirt, pants, hair, skin, bandage, long_hair, name})` faces: "wade","wade_scared","ezra","june","hollow". Pivots: LegL, LegR, ArmL, ArmR, Head (Head/Face is the face quad). `B.set_face(p, kind)`, `B.pose_kneel(p)`, `B.pose_sit(p)`, `B.follow(p, dist)` / `B.unfollow(p)`.
  Wade: `{"face":"wade","shirt":Color(0.3,0.33,0.24),"pants":Color(0.16,0.18,0.24),"hair":Color(0.18,0.12,0.08),"bandage":true}` (bandage from Scene 2 on).
  June / hollow woman: `{"face":"june"/"hollow","shirt":Color(0.85,0.68,0.2) (yellow cardigan),"pants":Color(0.12,0.1,0.1),"hair":Color(0.1,0.07,0.05),"long_hair":true}`.
- Palette consts: B.WOOD, WOOD_DARK, PLASTER, FOLIAGE, BARK, MUD, STONE, BLOOD, SKIN, LAMP_WARM, LAMP_RED.

## House (House.gd) â€” `var h := House.build(self)` (read House.gd header for every key + coordinates)
Front door (-2,0,5) faces +Z; back door (2,0,-5); stairs up bottom (4.4,0,-4.6) top (4.4,3,1.4); Wade's room A x[-1,3.8], Ezra's room B x[-5,-1] (upper floor y=3, rooms at z[2.2,5]); hatch handle (4.4,0,0.1), `House.open_hatch(h)`; basement y=-3; hidden door west wall basement z=0 (`h.hidden_door`, shelf `h.bm_door_shelf` in front); hollow room centre (-7.2,-3,0); shed centre (2,0,-18) with `h.shed_gas`, `h.shed_hammer`, `h.shed_door`. Lamps: `h.lamps_ground` (6), `h.lamps_upper` (4), `h.lamps_basement` (5); `House.light_all(arr, color, energy)`.

## ForestGen
`var f := ForestGen.new(); f.clear_zones = [[Vector3(0,0,0), 9.0]]; add_child(f)` endless forest + ground around the player. `f.reseed()` regenerates (forest "moves"). `f.density`, `f.ground_color`.

## Look & feel (Mouthwashing vibe)
Hard cuts to black, long silences, letterbox dialogue, ??? smashes, slow walking, heavy fog, very little light. Never show gore in detail: cut to black for violence. Use pauses (`await G.wait(1.5)`) where the script says "brief pause".

## Testing (must pass before you report)
- Logic: `powershell -NoProfile -File game/tools/check.ps1 -Scene N -Auto -Frames 4000` â†’ must print `SCENE N` then `SCENE N+1` with no SCRIPT ERROR / res:// errors.
- Visual: `./Godot_v4.3-stable_win64_console.exe --path . --quit-after 2000 -- --scene=N --shot --shotwait=3` â†’ saves `shots/sNN.png`; Read it and check it looks right (try other shotwait values to see later moments).

## Added later
- People are now sculpted low-poly humans (procedural head mesh). Pivots: LegL/LegR each with child "Knee"; ArmL/ArmR each with child "Elbow"; Torso; Head (mesh Head/Face, hair Head/Hair). Option `"jacket": Color` for Wade (use jacket Color(0.24,0.27,0.2), shirt Color(0.5,0.48,0.42)).
- Faces: "hollow" = beautiful pale doll (scene 6), "hollow_void" = horror version (subliminals only).
- Ethereal eyes: B.angel_eye, B.eye_formation, B.eye_open, B.eye_close, B.eye_blink (see SCARE.md). Sound "choir".
