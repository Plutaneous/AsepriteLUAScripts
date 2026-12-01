# All Frames to Horizontal Tileset 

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

## License

See the repository's LICENSE file for licensing information.

---

**Created by Plutaneous**
