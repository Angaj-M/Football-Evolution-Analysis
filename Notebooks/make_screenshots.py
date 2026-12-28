from pathlib import Path
import pymupdf

pdf_path = Path("Power_BI/European_Football_Evolution.pdf")
out_dir = Path("Power_BI/Screenshots")
out_dir.mkdir(parents=True, exist_ok=True)

names = [
    "01_overview_dna.png",
    "02_goals_attacking.png",
    "03_home_advantage.png",
    "04_discipline.png",
    "05_club_explorer.png",
]

with pymupdf.open(pdf_path) as doc:
    assert len(doc) == len(names), f"Expected {len(names)} pages, got {len(doc)}"
    for page, filename in zip(doc, names):
        pix = page.get_pixmap(dpi=150)
        pix.save(out_dir / filename)
        print(f"Saved {out_dir / filename} ({pix.width}x{pix.height})")