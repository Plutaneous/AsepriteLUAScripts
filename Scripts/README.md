
# Aseprite Lua Scripts by Plutaneous

A collection of useful Lua scripts for Aseprite.

---

# 1. All Frames to Horizontal Tileset

**AllFramesToHorizontalTileset.lua**

**Aseprite Lua Script by Plutaneous**

Creates a horizontal tileset from every frame of the currently active sprite.

## Overview

All Frames to Horizontal Tileset takes every frame in an Aseprite animation and arranges them side by side in a single horizontal image.

The script creates a new sprite containing the completed tileset while leaving the original sprite unchanged.

The resulting tileset is opened as a new, unsaved sprite, allowing you to review, edit, and save it wherever you choose.

## Features

- Exports every frame from the active sprite.
- Arranges frames horizontally in their original order.
- Preserves the original frame dimensions.
- Creates a new sprite with a single layer named `Tileset`.
- Preserves the source sprite's color mode.
- Leaves the original sprite untouched.
- Does not automatically save or overwrite any files.
- Displays the frame count, tile dimensions, and final tileset dimensions when finished.

## Requirements

- [Aseprite](https://www.aseprite.org/)
- An open sprite containing at least one frame.

## Installation

1. Download `AllFramesToHorizontalTileset.lua`.
2. Open Aseprite.
3. Go to **File → Scripts → Open Scripts Folder**.
4. Copy the Lua file into the Scripts folder.
5. Restart Aseprite or refresh the Scripts menu.

## Usage

1. Open an Aseprite file containing the animation you want to export.
2. Go to **File → Scripts → AllFramesToHorizontalTileset**.
3. The script will generate a new sprite containing all animation frames arranged horizontally.
4. Review or edit the resulting tileset.
5. Use **File → Save As** to save your tileset.

## Example

If your original sprite contains 8 frames, each measuring 32 × 32 pixels, the resulting tileset will measure:

| Property | Value |
|---|---:|
| Number of frames | 8 |
| Frame width | 32 px |
| Frame height | 32 px |
| Tileset width | 256 px |
| Tileset height | 32 px |

## Notes

- The original sprite is never modified.
- Frames are exported in their existing animation order.
- The script creates a single horizontal row of frames.
- The generated tileset is not automatically saved. You choose when and where to save it.

---

# 2. Axial Roll (2.5D)

**Axial_Roll_2_5D.lua**

**Aseprite Lua Script by Plutaneous**

Creates a faux-3D axial rolling animation from a single top-down spaceship sprite.

![Spaceship Axial Roll 2.5D](Axial_Roll_2_5_D.gif)

↑Exact Output of Script. No Editing.

## Overview

Spaceship Axial Roll (2.5D) generates an animated sprite that simulates a spaceship rotating around its longitudinal axis.

Instead of requiring an actual 3D model, the script estimates the ship's silhouette, row widths, and hull thickness to create a convincing faux-3D effect.

It projects the original sprite through a complete 360-degree rotation, adding shaded underside and side surfaces to give the animation a sense of depth.

The original sprite is never modified. The animation is generated as a completely new sprite.

## Features

- Creates a faux-3D axial roll from a single top-down sprite.
- Generates a complete 360-degree rotation.
- Supports left and right rolling directions.
- Allows customizable frame counts from 4 to 120.
- Allows customizable frame durations from 1 to 1000 milliseconds.
- Automatically analyzes the sprite's alpha silhouette.
- Estimates hull thickness based on sprite width and individual row widths.
- Generates shaded underside surfaces.
- Adds simulated side hull surfaces for additional depth.
- Automatically detects certain solid-color backgrounds and removes connected background pixels.
- Preserves internal details that share the detected background color.
- Adds horizontal padding to prevent the projected hull from clipping.
- Creates a new animated sprite with a layer named `2.5D Axial Roll`.
- Leaves the original sprite untouched.

## Requirements

- [Aseprite](https://www.aseprite.org/)
- An open sprite containing a visible spaceship or other suitable top-down object.
- A sprite with a recognizable silhouette works best.

## Installation

1. Download `Axial_Roll_2_5D.lua`.
2. Open Aseprite.
3. Go to **File → Scripts → Open Scripts Folder**.
4. Copy the Lua file into the Scripts folder.
5. Restart Aseprite or refresh the Scripts menu.

## Usage

1. Open an Aseprite file containing your top-down spaceship sprite.
2. Select the frame you want to use as the source.
3. Go to **File → Scripts → Axial_Roll_2_5D**.
4. Configure the animation settings in the dialog.
5. Choose the desired roll direction.
6. Click **Generate**.
7. The script will create a new animated sprite containing the completed axial roll.
8. Review the animation and use **File → Save As** to save it.

## Animation Settings

When the script runs, it displays a dialog with the following options:

| Setting | Default | Allowed Values |
|---|---:|---|
| Frame Count | 16 | 4–120 |
| Frame Duration | 100 ms | 1–1000 ms |
| Roll Direction | Right | Right / Left |

### Recommended Settings

| Setting | Recommendation |
|---|---|
| Frame Count | 16–24 frames |
| Frame Duration | 50–250 ms |
| Roll Direction | Either direction |

Higher frame counts produce smoother rotations but create larger animations.

Lower frame durations make the animation play faster.

## How It Works

The script uses several techniques to approximate a 3D rotation using 2D pixel art.

### Silhouette Analysis

The script analyzes the source sprite's visible pixels to determine the left and right boundaries of each row.

### Background Detection

If all four corners are opaque and at least two share the same color, the script attempts to identify that color as a background. Only matching pixels connected to the canvas border are removed.

### Hull Thickness Estimation

The script estimates the ship's hull thickness using the sprite width. Wider rows are treated as thinner sections, while narrower rows are treated as thicker sections.

### Axial Projection

Each frame is generated using sine and cosine calculations to simulate the ship rotating around its longitudinal axis.

### Underside Shading

When the ship rotates away from the viewer, the original top surface is replaced with an estimated darker underside.

### Side Hull Rendering

Additional shaded pixels are drawn along the silhouette edges to simulate the visible thickness of the ship.

## Script Settings

The following values can be adjusted directly inside the Lua script:

```lua
local UNDERSIDE_DARKNESS = 0.35
local SIDE_DARKNESS = 0.20
```

- `UNDERSIDE_DARKNESS` controls the brightness of the estimated underside.
- `SIDE_DARKNESS` controls the brightness of the simulated side surfaces.

The maximum inferred hull thickness is calculated automatically:

- Approximately 8% of the original sprite width.
- Minimum thickness: 2 pixels.
- Maximum thickness: 12 pixels.

## Notes and Limitations

- The original sprite is never modified.
- The script uses a single source frame rather than an existing animation.
- The resulting animation is a silhouette-based approximation, not a true 3D reconstruction.
- The underside is generated using average sprite colors rather than actual backside artwork.
- Complex silhouettes and irregular shapes may produce less convincing results.
- Background detection is optional and only activates when its corner-color conditions are met.
- The generated sprite is not automatically saved. You choose when and where to save it.

---

## License

This project is licensed under the MIT License.

See the [LICENSE](../LICENSE) file for the full license text.

---

**Created by Plutaneous**
