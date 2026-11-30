# HULDRA

A short PS1-style narrative horror game made in Godot 4.3.

Ezra, six months after his wife's death, takes a night drive with an old friend. The road ends in a forest where the huldra lives: a woman from Scandinavian folklore who wears the face of whoever you lost.

- 10 scenes, one linear story (`game/scenes/s01_car.gd` to `s10_eye.gd`)
- Custom PSX vertex-snap and post-process shaders (`game/psx.gdshader`, `game/post.gdshader`)
- Low-poly characters built in code (`game/Build.gd`)
- All audio synthesized (`game/tools`)

Demo video: see the Releases page.

## Run
Open the folder in Godot 4.3 and press Play. Debug flags after `--`: `--scene=N`, `--auto`, `--speed=X`.
