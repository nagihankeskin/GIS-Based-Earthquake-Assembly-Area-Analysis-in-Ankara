"""Result maps from PostGIS (EPSG:32636)."""
import warnings; warnings.filterwarnings("ignore")
import geopandas as gpd, matplotlib, psycopg2
matplotlib.use("Agg"); import matplotlib.pyplot as plt
from matplotlib.lines import Line2D
from matplotlib.patches import Patch
from pathlib import Path
O = Path(__file__).resolve().parents[1] / "outputs"; con = psycopg2.connect("")
g = lambda s: gpd.read_postgis(s, con, geom_col="geom")
nb = g("""select n.neighborhood_id,n.name,n.district_name,n.boundary geom,a.network_distance_m d,c.share_500m*100 s
 from geosafe.neighborhood n left join geosafe.accessibility_assessment a on a.neighborhood_id=n.neighborhood_id and proximity_rank=1
 left join geosafe.residential_coverage c on c.neighborhood_id=n.neighborhood_id""")
ar = g("select verification_status st,location geom from geosafe.assembly_area")
ds = nb.dissolve("district_name")
SRC = "Data: © OpenStreetMap contributors (ODbL). EPSG:32636. Academic prototype: not an official safety assessment."
def frame(title, ext):
    f, ax = plt.subplots(figsize=(9, 9.5)); ax.set_title(title, fontsize=12, loc="left"); ax.set_aspect("equal")
    ax.set_xlim(ext[0], ext[2]); ax.set_ylim(ext[1], ext[3]); ax.set_xticks([]); ax.set_yticks([])
    km = 5000; x, y = ext[0] + 1500, ext[1] + 1500
    ax.plot([x, x + km], [y, y], "k-", lw=3, zorder=9); ax.text(x + km / 2, y + 350, "5 km", ha="center", zorder=9)
    ax.annotate("N", (.95, .97), (.95, .89), xycoords="axes fraction", ha="center", arrowprops=dict(arrowstyle="->", lw=1.5))
    f.text(.12, .06, SRC, fontsize=7.5, color="#555"); return f, ax
def finish(f, ax, n):
    ax.set_xlabel(""); ax.set_ylabel("")
    ds.boundary.plot(ax=ax, color="#222", lw=1.4, zorder=5)
    f.savefig(O / n, dpi=170, bbox_inches="tight"); plt.close(f)
x0, y0, x1, y1 = nb.total_bounds; full = (x0 - 1000, y0 - 1000, x1 + 1000, y1 + 1000)
c = ar.geometry; urban = (c.x.quantile(.01) - 1500, c.y.quantile(.01) - 1500, c.x.quantile(.99) + 1500, c.y.quantile(.99) + 1500)

f, ax = frame("Mapped assembly points and candidate parks", urban)
nb.plot(ax=ax, color="#f3f2ee", edgecolor="#c4c2ba", lw=.4)
for st, col, m, z, l in [("candidate", "#2a78d6", 7, 3, "Candidate (OSM park ≥ 500 m²)"), ("osm_mapped", "#d1495b", 45, 6, "OSM-mapped assembly point (unverified)")]:
    s = ar[ar.st == st]; s.plot(ax=ax, color=col, markersize=m, zorder=z, label=f"{l}, n={len(s)}", edgecolor="white", lw=.2)
ax.legend(loc="lower right", fontsize=8); finish(f, ax, "map1_assembly_areas.png")

bins = [500, 1000, 2000, 5000]; cols = ["#cde2fb", "#86b6ef", "#3987e5", "#1c5cab", "#0d366b"]; lab = ["≤ 500 m", "500–1000 m", "1–2 km", "2–5 km", "> 5 km"]
f, ax = frame("Walking distance from neighbourhood origin to nearest area", full)
nb[nb.d.isna()].plot(ax=ax, color="#dddddd", hatch="///", edgecolor="#999", lw=.3)
v = nb[nb.d.notna()]; k = [sum(d > b for b in bins) for d in v.d]
v.plot(ax=ax, color=[cols[i] for i in k], edgecolor="white", lw=.3)
ax.legend(handles=[Patch(color=c_, label=f"{l} ({k.count(i)})") for i, (c_, l) in enumerate(zip(cols, lab))] + [Patch(fc="#ddd", ec="#999", hatch="///", label=f"No result ({nb.d.isna().sum()})")], loc="upper left", fontsize=8)
finish(f, ax, "map2_network_distance.png")

f, ax = frame("Residential street length within 500 m walk of an area (%)", urban)
nb.plot(ax=ax, column="s", cmap="Blues", vmin=0, vmax=100, edgecolor="white", lw=.3, legend=True, legend_kwds=dict(shrink=.5, label="%"), missing_kwds=dict(color="#ddd", hatch="///"))
finish(f, ax, "map3_coverage_500m.png")
