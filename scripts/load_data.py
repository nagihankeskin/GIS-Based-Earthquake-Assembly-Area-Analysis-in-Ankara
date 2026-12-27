"""Load real OSM layers + TUIK district totals into PostGIS.
Connection: standard PGHOST/PGPORT/PGUSER/PGPASSWORD/PGDATABASE environment variables."""
import gzip, io, json, random, sys
from collections import Counter
from pathlib import Path
import psycopg2
from pyproj import Transformer
from shapely import make_valid
from shapely.geometry import LineString, MultiPolygon, Point, Polygon
from shapely.ops import polygonize, unary_union
from shapely.strtree import STRtree

ROOT = Path(__file__).resolve().parents[1]
T = Transformer.from_crs(4326, 32636, always_xy=True)
OSM = "OpenStreetMap contributors (ODbL), Overpass API, 2026-12-27"
# TUIK ADNKS district totals as republished by ATO "Rakamlarla Ankara"
DISTRICT_POP = {"Çankaya": {2023: 937546, 2024: 947330, 2025: 952198},
                "Keçiören": {2023: 923404, 2024: 932128, 2025: 931722},
                "Yenimahalle": {2023: 701638, 2024: 714866, 2025: 721531}}
MIN_PARK_M2 = 500

def load(n):
    return json.load(gzip.open(ROOT / "data/raw" / f"{n}.json.gz", "rt", encoding="utf-8"))["elements"]
def xy(geom):
    x, y = T.transform([p["lon"] for p in geom], [p["lat"] for p in geom])
    return list(zip(x, y))
def multi(g):
    g = make_valid(g)
    ps = [p for p in getattr(g, "geoms", [g]) for p in getattr(p, "geoms", [p]) if p.geom_type == "Polygon"]
    return MultiPolygon(ps) if ps else None
def poly(e):
    if e["type"] == "way":
        c = xy(e["geometry"])
        return multi(Polygon(c)) if len(c) > 3 and c[0] == c[-1] else None
    parts = {"outer": [], "inner": []}
    for m in e["members"]:
        if m["type"] == "way" and m.get("geometry"):
            parts["inner" if m["role"] == "inner" else "outer"].append(LineString(xy(m["geometry"])))
    out = unary_union(list(polygonize(unary_union(parts["outer"])))) if parts["outer"] else None
    if out is None or out.is_empty: return None
    if parts["inner"]: out = out.difference(unary_union(list(polygonize(unary_union(parts["inner"])))))
    return multi(out)

con = psycopg2.connect(""); cur = con.cursor()
cur.execute((ROOT / "sql/01_schema.sql").read_text(encoding="utf-8"))
def copy(table, cols, rows):
    f = io.StringIO()
    for r in rows:
        f.write("\t".join("\\N" if v is None else str(v).replace("\\", "\\\\").replace("\t", " ").replace("\n", " ") for v in r) + "\n")
    f.seek(0); cur.copy_expert(f"COPY geosafe.{table} ({cols}) FROM STDIN", f)
wkt = lambda g: "SRID=32636;" + g.wkt

# --- neighbourhoods: keep only those lying inside one of the three districts
dist = {e["tags"]["name"]: poly(e) for e in load("dist")}
nbs, dropped = [], []
for e in load("nb"):
    g = poly(e)
    d = next((k for k, v in dist.items() if g and v.contains(g.representative_point())), None)
    (nbs if d else dropped).append((e["id"], e["tags"].get("name"), d, g))
print("neighbourhoods", len(nbs), Counter(n[2] for n in nbs), "| dropped:", [n[1] for n in dropped])
copy("neighborhood", "neighborhood_id,osm_id,name,district_name,source_name,boundary",
     [(i, o, n, d, OSM, wkt(g)) for i, (o, n, d, g) in enumerate(nbs, 1)])
geoms = [n[3] for n in nbs]; tree = STRtree(geoms)
def nb_of(pt):
    hit = tree.query(pt, predicate="within")
    return int(hit[0]) + 1 if len(hit) else None

# --- roads: split OSM ways at shared nodes so the graph is routable
ways = {e["id"]: e for d in ("cankaya", "kecioren", "yenimahalle") for e in load("roads_" + d)}
use = Counter(n for w in ways.values() for n in w["nodes"])
rows, res_len = [], Counter()
for w in ways.values():
    ns, pts, s = w["nodes"], xy(w["geometry"]), 0
    for i in range(1, len(ns)):
        if use[ns[i]] > 1 or i == len(ns) - 1:
            if len(set(pts[s:i + 1])) > 1:
                ln = LineString(pts[s:i + 1]); t = w["tags"]["highway"]
                rows.append((w["id"], t, "t", ln.length, ns[s], ns[i], wkt(ln)))
                if t in ("residential", "living_street"):
                    k = nb_of(ln.interpolate(.5, normalized=True))
                    if k: res_len[k] += ln.length
            s = i
copy("road_segment", "osm_way_id,road_type,pedestrian_access,length_m,source,target,geom", rows)
print("road segments", len(rows))

# --- population: REAL district totals allocated to neighbourhoods by residential street length
pop = []
for d, years in DISTRICT_POP.items():
    ids = [i for i, n in enumerate(nbs, 1) if n[2] == d]; tot = sum(res_len[i] for i in ids)
    for y, p in years.items():
        raw = {i: p * res_len[i] / tot for i in ids}; v = {i: int(r) for i, r in raw.items()}
        for i in sorted(ids, key=lambda i: v[i] - raw[i])[:p - sum(v.values())]: v[i] += 1
        pop += [(i, y, v[i] if res_len[i] else None, "t", "ESTIMATE: TUIK ADNKS district total allocated by residential street length") for i in ids]
copy("population_record", "neighborhood_id,reference_year,population_total,is_estimated,source_name", pop)

# --- assembly areas: OSM assembly points (unverified) + OSM parks as candidates
parks = [(e["tags"].get("name"), g) for e in load("parks") if (g := poly(e)) and g.area >= MIN_PARK_M2]
ptree = STRtree([g for _, g in parks]); used, areas = set(), []
for e in load("ap"):
    c = e if "lat" in e else e["center"]; p = Point(T.transform(c["lon"], c["lat"]))
    if not (k := nb_of(p)): continue
    hit = [int(h) for h in ptree.query(p, predicate="within")]; fp = parks[hit[0]][1] if hit else None
    used.update(hit)
    areas.append((k, e["tags"].get("name"), "osm_mapped", fp.area if fp else None, wkt(p), wkt(fp) if fp else None, OSM + "; emergency=assembly_point"))
for i, (n, g) in enumerate(parks):
    if i not in used and (k := nb_of(g.representative_point())):
        areas.append((k, n, "candidate", g.area, wkt(g.representative_point()), wkt(g), OSM + "; leisure=park"))
copy("assembly_area", "neighborhood_id,name,verification_status,footprint_area_m2,location,footprint,source_name", areas)
print("assembly areas", Counter(a[2] for a in areas))

# --- hazard zones: ARTIFICIAL test polygons (fixed seed), never to be read as real hazards
rnd = random.Random(352); hz = []
for i in range(250):
    g = parks[rnd.randrange(len(parks))][1].centroid
    c = Point(g.x + rnd.uniform(-400, 400), g.y + rnd.uniform(-400, 400))
    hz.append((rnd.choice(["liquefaction_test", "landslide_test", "flood_test"]), "t", "SYNTHETIC test record, seed 352", wkt(c.buffer(rnd.uniform(100, 350), 4))))
copy("hazard_zone", "hazard_type,is_synthetic,source_name,geom", hz)
con.commit(); con.autocommit = True; cur.execute("ANALYZE"); print("loaded")
