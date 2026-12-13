"""Extract the chosen Veedor design from the user-provided concept sheet.

Source: docs/concepts/veedor_design_sheet.png
Chosen design: bottom-right hooded knight with sword and shield.
The output is a single static frame; frame-by-frame animation is still pending.

Run from the project root:
    python tools/process_hero_sprite.py
"""

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "docs" / "concepts" / "veedor_design_sheet.png"
DESTINATION = ROOT / "assets" / "art" / "characters" / "player" / "veedor_hero__static.png"
TARGET_HEIGHT = 56


def main() -> None:
    image = Image.open(SOURCE).convert("RGBA")
    width, height = image.size
    quadrant = image.crop((width // 2, height // 2, width, height))
    bounds = quadrant.getbbox()
    if bounds is None:
        raise SystemExit("The chosen quadrant is empty.")
    character = quadrant.crop(bounds)

    scale = TARGET_HEIGHT / character.height
    target_width = max(1, round(character.width * scale))
    scaled = character.resize((target_width, TARGET_HEIGHT), Image.Resampling.NEAREST)

    DESTINATION.parent.mkdir(parents=True, exist_ok=True)
    scaled.save(DESTINATION)
    print(f"Saved {DESTINATION.relative_to(ROOT)} ({scaled.width}x{scaled.height})")


if __name__ == "__main__":
    main()
