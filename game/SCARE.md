# SCARE DIRECTION (mandatory, overrides any "make it readable" instinct)

The user's note: "it must look like Mouthwashing... make sure it's scary as fuck". Current framework already makes everything near-black with a crushed, sickly, grainy, warped post. Your job per scene is to USE the scare kit hard.

## New G calls (added to Game.gd, already working)
- `G.flicker(dur)` lamps stutter/cut out (all lit lamps already breathe subtly on their own).
- `G.glitch(dur, strength)` screen tears + chromatic blast (G.smash now glitches automatically).
- `await G.subliminal(kind, dur=0.09, loud=true)` a giant face fills the screen for a few frames + stinger. kinds: "hollow","june","wade_scared","wade","ezra".
- `await G.scare(kind)` full jump scare: boom + lights out + subliminal.
- `G.breathe(true/false, db)` heavy breathing loop for panic moments.
- New sounds: "stinger", "boom", "breath".
- Defaults are now: black background, ambient ~0.1, fog 0.09, player glow 0.3. Light only what matters. Light sources = small pools; let the rest drown.

## Rules
1. Faces carry the horror. Frame characters close, lit from one side or below (OmniLight3D near their chest/below the face). Wade's face must be readable when he speaks.
2. Silence before scares. Drop all audio for 1-3 s, then hit.
3. At least 2 scares per scene beyond the script's own beats: subliminal flashes (hollow face) on ringing peaks and ??? lines, figures standing at the edge of the fog that are gone when you look back, a light that dies right as you pass, a door that is open when it was shut.
4. When the ringing (G.ring) rises: also G.post_fx("aberr", 3.0, t), blur creep, G.breathe(true). Undo after.
5. Don't overdo constant noise: dread comes from contrast (quiet, still, dark â†’ sudden).
6. Never flash brighter than needed; never pitch-black for gameplay: the player must always see where to walk (player glow + one light source in view).

## The hollow woman (user direction, 01:25)
- She is HEAVENLY, PALE and BEAUTIFUL: a lure. Face "hollow" is now a beautiful porcelain face with glassy all-black almond eyes. Use skin Color(0.96,0.93,0.9), cream pants/dress Color(0.85,0.82,0.78), yellow cardigan, long near-black hair. Light her softly (cool key light from below/front, warm rim); she should look like an icon, not a monster.
- Her true face ("hollow_void": huge dripping black holes) is ONLY for G.subliminal flashes (G.subliminal("hollow") auto-maps to it).
- EYES ARE NOT RANDOM. They are ethereal, seraph-like, deliberate and symmetric: `B.eye_formation(parent, centre, "halo"|"wings"|"veil", count, radius, size)` returns CLOSED eyes; open them in slow waves with `B.eye_open(e, 1.6)` (stagger ~0.05-0.15 s, centre outward), blink with `B.eye_blink(e)` in slow ripples, never pop them in. `B.angel_eye(parent,pos,size)` for single ones (also closed). Progression: one eye opens on her shoulder -> halo opens behind her head -> wings of eyes unfold from her back -> veils down her arms -> finally rings of eyes open across walls/ceiling/floor in concentric symmetric rings around her. All eyes turn to look at the camera.
- Sound: `G.play("music","choir", db)` is an ethereal choir pad: swell it in as the eyes open (beautiful, not loud). Silence/hum underneath. The horror is how calm and lovely it is.
