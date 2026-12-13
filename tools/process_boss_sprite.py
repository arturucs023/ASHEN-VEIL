"""Extract the provided Sepulturero boss art into a game-ready static frame.

Source: docs/concepts/sepulturero_design.png (provided by the project owner)
Output: assets/art/characters/bosses/sepulturero_hero__static.png

Run from the project root:
    python tools/process_boss_sprite.py
"""

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "docs" / "concepts" / "sepulturero_design.png"
DESTINATION = ROOT / "assets" / "art" / "characters" / "bosses" / "sepulturero_hero__static.png"
TARGET_HEIGHT = 88


def main() -> None:
    image = Image.open(SOURCE).convert("RGBA")
    bounds = image.getbbox()
    if bounds is None:
        raise SystemExit("The boss source image is empty.")
    character = image.crop(bounds)

    scale = TARGET_HEIGHT / character.height
    target_width = max(1, round(character.width * scale))
    scaled = character.resize((target_width, TARGET_HEIGHT), Image.Resampling.NEAREST)

    DESTINATION.parent.mkdir(parents=True, exist_ok=True)
    scaled.save(DESTINATION)
    print(f"Saved {DESTINATION.relative_to(ROOT)} ({scaled.width}x{scaled.height})")


if __name__ == "__main__":
    main()
