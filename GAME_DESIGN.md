# THE ABYSS - Game Design & Architecture Document

This file contains all the core logic, aesthetics, and technical setup for "The Abyss" to ensure seamless continuation in future sessions.

## 1. Engine & Environment Setup
*   **Engine:** Godot 4.3 (Portable `.exe` located in the root folder).
*   **Project Location:** `C:\Users\sumed\Desktop\Abyss_Game`
*   **Resolution:** Renders natively at `426x240` (upscaled to 720p) for an authentic, chunky PS1 pixelated look.
*   **Launch Command:** Run the `Godot_v4.3-stable_win64.exe` executable or use the Desktop shortcut.

## 2. Aesthetic Rules (The "Scary Dungeon" Vibe)
*   **Lighting & Fog:** No bright lights. The ambient light is a very dim, reddish-grey. A dim headlamp follows the player. The sky is pitch black. Thick, dark grey/red fog (`density = 0.05`) swallows the environment a short distance away, creating an inescapable, claustrophobic feel.
*   **The Geometry:** 
    *   NO grid lines, NO textures (except the generated concrete noise), NO white blowouts. 
    *   Blocks are solid, continuous, dark "dungeon grey" (`Color(0.25, 0.15, 0.15)` for the floor, `Color(0.4, 0.25, 0.25)` for walls).
*   **PS1 Jitter:** The walls use a custom spatial shader (`ps1.gdshader`) to snap vertices to a grid, causing the geometry to "wobble" as the camera moves. The floor uses a standard material (no jitter) to prevent the ground from shaking and causing motion sickness.

## 3. World Generation (True Infinite Labyrinth)
*   **Algorithm:** `FastNoiseLite` (Perlin Noise) handles all generation in `LevelGen.gd`.
*   **Chunk Loader:** The world is endless. As the player walks, chunks (10x10 blocks) are dynamically generated in a radius around them and destroyed when left behind to save memory.
*   **The Architecture:**
    *   **Floor:** A perfectly flat, solid plane at `Y=0`.
    *   **Ceiling:** A perfectly flat, solid plane at `Y=12`.
    *   **The Labyrinth:** High-frequency Perlin noise scatters thin, 4x4 vertical pillars of varying heights randomly across the floor. This creates an endless "concrete forest" of winding corridors with no dead ends (finite endings are strictly avoided).

## 4. Player Controller
*   **Invisible Entity:** The player (`Player.gd`) is a First-Person Controller with `visible = False`. There is no orange box or physical body rendered on screen.
*   **Physics:** The player has a `CapsuleShape3D` collider. They bump into the monolithic pillars and walls perfectly.
*   **Movement:** W/A/S/D to move, Mouse to look.
*   **Restrictions:** Jumping is completely disabled. The crosshair is permanently destroyed/hidden.

## 5. Dialogue System ("Mouthwashing" Style)
*   **Location:** `DialogueSystem.gd` attached to `main.tscn` via a `CanvasLayer`.
*   **Visuals:** A sleek, pitch-black cinematic letterbox spanning the bottom of the screen with thin, dark-grey borders.
*   **Text:** Typewriter effect. Speaker names are color-coded. Supports text animations like `"shaky"` (jittering position) and `"wavy"` (sine wave vertical movement).
*   **Audio:** Procedural audio beeps generated via NumPy (`create_beep`). Uses smooth sine waves with an envelope fade (no harsh clipping or static). Each character has a unique frequency.
*   **Testing:** Currently mapped to the `1`, `2`, and `3` keys for easy in-game testing.
