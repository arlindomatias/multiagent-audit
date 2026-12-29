# Run from: $HOME/github/machine-learning
#   DATA=/mnt/sda2/HD/Datasets $HOME/anaconda3/envs/multiclass-cancer/bin/python -B <this file>
# Read-only: figures are regenerated into memory, nothing is saved.
# Expected: 22 embedded images, all identical to plots/; all 22 regenerated images "same";
# a code button only above some figures.
import base64, io, re, runpy, sys
from pathlib import Path
import numpy as np, matplotlib
matplotlib.use("Agg")
import matplotlib.image as mi
from matplotlib.figure import Figure

src = Path(".").resolve()
proj = src / "multiclass_cancer_classification"
html = (proj / "reports/report.html").read_text()
emb = re.findall(r'<img src="data:image/png;base64,([^"]+)" alt="([^"]+)"', html)
print("embedded", len(emb), "identical", sum(base64.b64decode(d) == (proj / "plots" / n).read_bytes() for d, n in emb))
prev = 0
for i, m in enumerate(re.finditer(r'<img src="data:[^"]+" alt="([^"]+)"', html), 1):
    print(i, m.group(1), "code button" if '<details class="code">' in html[prev:m.start()] else "no code")
    prev = m.end()

made = {}
original = Figure.savefig
def to_memory(self, path, **kwargs):
    buffer = io.BytesIO()
    original(self, buffer, format="png", **kwargs)
    made[Path(path).name] = buffer.getvalue()
Figure.savefig = to_memory
sys.dont_write_bytecode = True
sys.argv = ["generate_figures.py", "--project", str(proj)]
runpy.run_path(str(src / "scripts/expression_classification/generate_figures.py"), run_name="__main__")
for name, data in sorted(made.items()):
    a, b = mi.imread(proj / "plots" / name), mi.imread(io.BytesIO(data))
    print(name, "same" if a.shape == b.shape and np.array_equal(a, b) else "DIFFERENT")
print("regenerated", len(made))
