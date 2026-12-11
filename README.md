# EC311-Veri-Larp

## Team Members: Brittney Martinez, Roberto Colotl Miron, Katia Martinez, Sriram Kannan

## Purpose/Overview: 
We wanted to make a Pokémon style turn based game that allows the player to battle an opponent using teams of 3 Pokémon. The player selects their choice of moves using the buttons on the FPGA, and the the game calculates the damage, attack/attack-boost moves, move accuracy, and remaining health (HP). This is outputted to a monitor through VGA output. 

## Featues:
- 4 move options per Pokémon (variety of attacks and boosts).
- Pseudorandom opponent moves to add unpredictability in hit/miss outcomes.
- Visual feedback relayed through Pokémon sprites, health bars, and messages.
- Pokémon replaced when a Pokémon faints (three per team)

## Architecture
The primary architecture of this project consists of the battle logic, rendering of sprites for graphical display, VGA output, and the UI.

## Battle Logic/FSM
The FSM is responsible for controlling the different stages of the game, including the title screen, sending the Pokémon, selecting the moves, and carrying out the attacks. We attached the modules for damage calculation, updating HP, and move execution in the GitHub, and we used a separate module for each. The ROM also contains information regarding the Pokémon statistics and move information. 

For this project, we also decided to implement a 7-bit Linear Feedback Shift Register from class to allow us to use a sequence of pseudorandom values (~127) to determine whether an attack hits and which move the opponent selects. 

## Pokémon Sprites
We used a rendering module to store each Pokémon sprite, and it's stored as a 64 x 64 image in memory. The FSM determines which Pokémon is displayed by keeping track of how many Pokémon have fainted on each team (p_faint_count and e_faint_count). 

## VGA and Clock Controller
The VGA controller incorporates horizontal and vertical counters to track the position of each pixel and generates these signals using HSYNC and VSYNC. Because the FPGA runs at 100 MHz, we generated a signal every 4 clock cycles to get a 25 MHz pixel rate. The game also uses a 320 x 240 logical resolution, with each pixel scaled into a block for the 640 x 480 VGA output. 

## Heads-up Display and input
The HUD displays the Pokémon names, health bars, move options, and battle messages. The player is able to navigate this menu using the buttons on the FPGA. Here are some of the functions of each buttons. 

Button:
Up -> Scroll up
Down -> Scroll down
Center -> Confirm move
Left -> Cancel selection
Right -> Reset game

The debounce prevents one button from registering multiple times. 

## Top.v
The 'pokemon_game_top.v' module ensures that all of our code communicates with each other and connects for the final integration. The FSM receives the inputs, processes the battle, and sends information regarding the game to the other display modules. 

## Challenges and Future Implementations
One of the biggest challenges we faced was integrating the different components of this project since many of the names of the variable called were different and also ensuring consistent timing across the design. We also faced issues with Pokémon transitions and interface mismatches intially. However, for the future, we'd plan on expanding the number Pokémon per team to 6, and also implementing more transition animations and the option for customizable teams. 

## AI Attribution
Sriram: I used AI to learn more about Verilog syntax through examples, mainly for the assign statements, where I had to generate the pixel signal in the clock controller. I also used AI to better understand how Linear Feedback Shift Registers work and how they can be implemented. 

Brittney: In the Text, HUD, and Input section of the project, AI was used to create  and test Verilog modules that included all bit combination for the text that was present in the final VGA. Since it was a tedious and repetitive process, AI was efficient. It was also used to come up with fixes to the VGAs issue of drawing one pixel at a time, creating the HP bar, and the python scripts for retrieving names from the CSV files. 

Roberto: For the game’s main FSM AI was used to aid in the incorporation of message IDs as it was created first before the combination of any visual aids, it also assisted in clearing any misunderstandings I had about Verilog syntax and structure. 

Katia: Using AI was helpful to gaining insight into coding the sprites.

Video Link:
https://drive.google.com/file/d/1gb-KCTubAojrLl_OHi4Tmruu4nPLUZgn/view?usp=drive_link
