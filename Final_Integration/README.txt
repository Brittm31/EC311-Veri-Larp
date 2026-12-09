EC311 Veri-Larp — Final Integration
Roberto, Brittney, Katia, Sriram
December 2026

Project Overview

This project is a Pokémon-inspired turn-based battle game implemented in Verilog on the Nexys A7 FPGA. The game integrates custom pixel art, sprite rendering, VGA output, battle logic, button-controlled navigation, and a heads-up display (HUD).

The final integration also includes LED and seven-segment display outputs for hardware debugging.

Folder Organization

| Folder | Description |

| `01_Sprites_and_Art` | Pokémon sprites, color palettes, background and rendering modules |
| `02_HUD_and_Input` | Text, HP bars, menus and button controls |
| `03_Battle_FSM` | Battle states, attack calculations, Pokémon statistics and HP updates |
| `04_VGA` | VGA timing and synchronization |
| `05_FPGA_Debug` | Seven-segment display modules |
| `06_Constraints` | FPGA pin assignments |
| `07_Testbenches` | Behavioral and visual simulations |
| `08_Bitstream` | Final FPGA programming file |

`pokemon_game_top.v` is the main integration module connecting all subsystems.

Hardware and Software

- Nexys A7-100T FPGA
- Vivado 2024.1
- Verilog HDL
- VGA monitor and cable
- 100 MHz system clock
- 640 × 480 VGA output

Game Controls

| Button | Function |

| BTNU | Scroll up |
| BTND | Scroll down |
| BTNC | Confirm move or advance dialogue |
| BTNL | Cancel selection |
| BTNR | Reset game |

FPGA Debugging

The leftmost three LEDs indicate enemy Pokémon fainted, while the rightmost three indicate player Pokémon fainted. LED 8 indicates the player turn signal.

| Enemy fainted | Player turn | Player fainted |

The seven-segment display shows the attacking Pokémon ID, target maximum HP, target current HP, moves completed, move result and current FSM state in hexadecimal.

| ID | Max HP | HP | Moves | Result | State


Running the Project

1. Create a Vivado RTL project for the Nexys A7-100T.
2. Import all design modules and `.mem` files.
3. Import the `.xdc` constraint files.
4. Set `pokemon_game_top` as the top module.
5. Run synthesis and implementation.
6. Verify timing and design rule checks.
7. Generate the bitstream.
8. Connect the FPGA and VGA monitor.
9. Open Hardware Manager and program the device.

The provided bitstream can also be used directly on the compatible FPGA without rebuilding the project.

Testing

The project was tested through behavioral simulation, visual simulation and physical FPGA testing to verify gameplay, sprite rendering, menu navigation, battle transitions and hardware debugging.