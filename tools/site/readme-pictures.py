"""Makes the pictures of README.md: python3 -I tools/site/readme-pictures.py <folder>

The folder holds what readme-frames.js has made. Each folder in it becomes a picture. One with many
frames moves three times and then rests, and gets a second one that stands still for people who want
less motion."""
import pathlib
import sys
from concurrent.futures import ProcessPoolExecutor

from PIL import Image

OUT = pathlib.Path(__file__).resolve().parent.parent.parent / "docs" / "readme"
FRAME, REST, MONDAY = 33, 2800, 500  # milliseconds
FIRST = 24  # the frame in which the glass stands on Monday


def keep(picture, name):
    file = OUT / f"{name}.webp"
    picture.save(file, quality=80, method=6)
    return f"{file.name} {file.stat().st_size / 1000:.0f} kB"


def make(folder):
    frames = [Image.open(file).convert("RGB") for file in sorted(folder.glob("*.png"))]
    if len(frames) == 1:
        return keep(frames[0], folder.name)
    times = [FRAME] * len(frames)
    times[0] = times[-1] = REST
    times[FIRST] = MONDAY
    moving = OUT / f"{folder.name}.webp"
    how = {"quality": 70, "method": 4, "minimize_size": True, "allow_mixed": True}
    frames[0].save(moving, save_all=True, append_images=frames[1:], duration=times, loop=3, **how)
    still = keep(frames[-1], f"{folder.name}-still")
    return f"{moving.name} {moving.stat().st_size / 1000:.0f} kB, {still}"


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    OUT.mkdir(parents=True, exist_ok=True)
    with ProcessPoolExecutor() as pool:
        print("\n".join(pool.map(make, sorted(pathlib.Path(sys.argv[1]).iterdir()))))
