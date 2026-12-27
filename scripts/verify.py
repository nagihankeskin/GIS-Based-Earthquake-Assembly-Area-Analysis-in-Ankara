"""Independent check of the pgRouting distances with SciPy, plus integrity checks."""
import numpy as np, psycopg2
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import dijkstra
cur = psycopg2.connect("").cursor()
def q(s): cur.execute("SET search_path=geosafe,public;" + s); return cur.fetchall()
e = q("select source,target,length_m from road_segment where pedestrian_access")
ids = {n: i for i, n in enumerate({x for r in e for x in r[:2]})}
best = {}
for s, t, l in e:
    k = tuple(sorted((ids[s], ids[t])))
    if k[0] != k[1]: best[k] = min(l, best.get(k, 9e9))
k = np.array(list(best)); w = list(best.values()); N = len(ids)
acc = q("select node,min(gap_m) from area_access_node group by 1")
# virtual source N; +1 mm keeps zero-cost links in the sparse matrix (removed below)
rows = np.r_[k[:, 0], k[:, 1], [N] * len(acc)]; cols = np.r_[k[:, 1], k[:, 0], [ids[n] for n, _ in acc]]
G = coo_matrix((np.r_[w, w, [g + .001 for _, g in acc]], (rows, cols)), shape=(N + 1,) * 2).tocsr()
D = dijkstra(G, directed=True, indices=N) - .001
bad = missing = 0; diffs = []
for nb, node, nd in q("select o.neighborhood_id,o.node,a.network_distance_m from neighborhood_origin o left join accessibility_assessment a on a.neighborhood_id=o.neighborhood_id and proximity_rank=1"):
    if nd is None: missing += 1; print("no assessment:", nb, "true nearest", D[ids[node]]); continue
    diffs.append(nd - D[ids[node]])
diffs = np.array(diffs); print("nearest compared:", len(diffs), "max abs diff m:", abs(diffs).max(), "mismatch >0.1 m:", (abs(diffs) > .1).sum())
nd = q("select node,dist_m from node_distance"); print("coverage nodes:", len(nd), "max diff m:", max(abs(d - D[ids[n]]) for n, d in nd), "expected count:", int((D <= 1000).sum()))
for name, s in {
 "district totals 2023-25": "select district_name,reference_year,sum(population_total) from neighborhood join population_record using(neighborhood_id) group by 1,2 order by 1,2",
 "network<straight by more than 25 m entry tolerance (expect 0)": "select count(*) from accessibility_assessment where network_distance_m<straight_distance_m-25.1",
 "neighbourhoods without origin": "select name,district_name from neighborhood where neighborhood_id not in (select neighborhood_id from neighborhood_origin)",
 "without residential streets": "select name,district_name from neighborhood where neighborhood_id not in (select neighborhood_id from residential_coverage)",
 "unknown population rows": "select count(*) from population_record where population_total is null",
 "overlapping neighbourhoods m2": "select count(*),round(sum(ST_Area(ST_Intersection(a.boundary,b.boundary)))) from neighborhood a join neighborhood b on a.neighborhood_id<b.neighborhood_id and ST_Overlaps(a.boundary,b.boundary)",
}.items(): print(name, "->", q(s))
