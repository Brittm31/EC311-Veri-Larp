
from PIL import Image
from pathlib import Path

BASE = Path(__file__).resolve().parent

INPUT = BASE / "sprites"
OUTPUT = BASE / "memory"

OUTPUT.mkdir(exist_ok=True)

pokemon = [
    "gengar",
    "lickitung",
    "snorlax",
    "pikachu",
    "wobbuffet",
    "caterpie"
]

for sprite_id, name in enumerate(pokemon):

    # Open the original PNG
    img = Image.open(INPUT / f"{name}.png")
    img = img.convert("RGBA")

    # Remove unnecessary transparent space
    bounds = img.getbbox()

    if bounds is None:
        raise ValueError(f"{name} is completely transparent")

    img = img.crop(bounds)

    # Resize while preserving proportions
    img.thumbnail((64, 64), Image.Resampling.NEAREST)

    # Create a transparent 64x64 canvas
    canvas = Image.new("RGBA", (64, 64))

    x = (64 - img.width) // 2
    y = 64 - img.height

    canvas.paste(img, (x, y))

    # Save transparency separately
    alpha = list(canvas.getchannel("A").getdata())

    # Reduce image to 15 visible colors
    indexed = canvas.convert("RGB").quantize(colors=15)

    pixels = list(indexed.getdata())
    
    palette = indexed.getpalette()
    palette = palette + [0] * max(0, 45 - len(palette))


    # Index 0 is reserved for transparency
    values = []

    for i in range(4096):
        if alpha[i] < 128:
            values.append(0)
        else:
            values.append(pixels[i] + 1)

    # Write sprite memory
    sprite_file = OUTPUT / f"sprite_{sprite_id}_{name}.mem"

    with open(sprite_file, "w") as f:
        for value in values:
            f.write(f"{value:X}\n")

    # Convert RGB888 colors to RGB444
    palette_file = OUTPUT / f"palette_{sprite_id}_{name}.mem"

    with open(palette_file, "w") as f:

        f.write("000\n")

        for i in range(15):
            r = palette[i * 3] >> 4
            g = palette[i * 3 + 1] >> 4
            b = palette[i * 3 + 2] >> 4

            f.write(f"{r:X}{g:X}{b:X}\n")

    print(f"Finished: {name}")

print("All sprites converted!")
