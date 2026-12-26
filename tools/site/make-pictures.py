"""Makes the pictures of the homepage: python3 -I tools/site/make-pictures.py <folder> [name ...]

The folder is a checkout of the branch "pictures", and pictures.json says what is taken from it.
Each picture becomes an AVIF with three pixels for each point and a WebP with two for older browsers,
or fewer where the file has fewer. A picture whose file is not in the folder stays as it is."""
import json
import pathlib
import sys
from concurrent.futures import ProcessPoolExecutor

from PIL import Image

HERE = pathlib.Path(__file__).resolve().parent
OUT = HERE.parent.parent / "site" / "pictures"
LIST = json.loads((HERE / "pictures.json").read_text())
KINDS = {
    "avif": (3, {"quality": 50, "subsampling": "4:4:4", "speed": 4}),
    "webp": (2, {"quality": 72, "method": 6}),
}


def make(job):
    folder, entry, look = job
    name = f"{entry['name']}-{look}"
    source = folder / entry["from"].format(look=look)
    if not source.is_file():
        return f"{name}: stays as it is, there is no {source}"
    picture = Image.open(source).convert("RGB")
    scale = picture.width / entry.get("wide", LIST["wide"])
    x, y, width, height = entry["cut"]
    if (y + height) * scale > picture.height:
        sys.exit(f"{source} ends above the piece that pictures.json asks for")
    picture = picture.crop([round(v * scale) for v in (x, y, x + width, y + height)])
    line = name
    for kind, (dots, how) in KINDS.items():
        file = OUT / f"{name}.{kind}"
        size = [round(v * min(dots, scale)) for v in (width, height)]
        picture.resize(size, Image.LANCZOS).save(file, **how)
        line += f", {kind} {file.stat().st_size / 1000:.0f} kB"
    return line


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    folder, names = pathlib.Path(sys.argv[1]), sys.argv[2:]
    if not (folder / "screens").is_dir():
        sys.exit(f"{folder} is no checkout of the branch \"pictures\": it has no folder screens")
    jobs = [
        (folder, entry, look)
        for entry in LIST["pictures"]
        for look in ("light", "dark")
        if not names or entry["name"] in names
    ]
    with ProcessPoolExecutor() as pool:
        print("\n".join(pool.map(make, jobs)))
    print(f"{sum(file.stat().st_size for file in OUT.iterdir()) / 1000:.0f} kB in {OUT}")
