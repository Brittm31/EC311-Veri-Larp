# Pokémon Battle Game — Sprites and Art Pipeline

## Overview

The sprites and art pipeline is responsible for converting Pokémon artwork into FPGA-compatible memory files and rendering Pokémon sprites and the battle background using Verilog.

## Features

- Six selectable Pokémon sprites
- 64 × 64 pixel sprite resolution
- 320 × 240 logical screen resolution
- 4-bit indexed sprite colors
- 16-entry color palettes
- 12-bit RGB output
- Transparent pixels
- Horizontal sprite mirroring
- Configurable sprite positions
- Battle background and platforms

## Pokémon IDs

| ID | Pokémon |
|---|---|
| 0 | Gengar |
| 1 | Lickitung |
| 2 | Snorlax |
| 3 | Pikachu |
| 4 | Wobbuffet |
| 5 | Caterpie |

## Verilog Modules

- `sprite_rom.v`: Stores and retrieves indexed sprite pixel data.
- `palette_rom.v`: Converts pixel indices into 12-bit RGB colors.
- `sprite_renderer.v`: Handles sprite positioning, addressing, mirroring and transparency.
- `background.v`: Generates the battle environment and platforms.

## Art Conversion

The Python script `convert_sprites.py` converts the six PNG images into six sprite memory files and six palette memory files.

To regenerate the memory files, install Pillow and run:

```bash
python -m pip install pillow
python convert_sprites.py
```

## Integration

Add all four design modules and all twelve memory files to the main Vivado project.

Instantiate two sprite renderers, one for the player and one for the enemy, and one background module.

The battle FSM supplies the Pokémon IDs, while the VGA controller supplies the logical screen coordinates and clock.

Use the valid signal to determine whether a sprite pixel should be displayed or whether the background should remain visible.

The renderer and background use a one-clock-cycle coordinate-to-output delay. Other graphics layers and VGA timing signals must be aligned accordingly.

## Testing Results

- Behavioral simulation: 0 errors
- Sprite renderer synthesis: Successful
- All six Pokémon visually verified
- Battle scene visualization: Successful

## FPGA Resource Utilization

Standalone sprite renderer on the Nexys A7-100T:

- Slice LUTs: 1,102 (1.74%)
- Slice registers: 8
- Block RAM: 0
- DSPs: 0

## Remaining Tasks

- Integration with the battle FSM
- Integration with the HUD and VGA compositor
- Full-system synthesis and implementation
- Physical FPGA and VGA monitor testing
