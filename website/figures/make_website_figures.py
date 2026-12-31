"""Website version of figure 2: the example images only, without the profiles (panel B).
Input: ohbm_abstract/figures/figure2_2x.png. pipeline_figure_*.png in this folder is the
pipeline figure of the abstract with the Zenodo DOI in the last line."""
from pathlib import Path
from PIL import Image, ImageDraw
here = Path(__file__).parent
im = Image.open(here.parents[1] / "ohbm_abstract/figures/figure2_2x.png").convert("RGB")
im = im.crop((0, 50, im.width, 1840))
ImageDraw.Draw(im).rectangle((0, 0, 120, 90), fill="white")  # panel letter
im.save(here / "example_images_2x.png")
im.resize((im.width // 2, im.height // 2), Image.LANCZOS).save(here / "example_images_1000px.png")
