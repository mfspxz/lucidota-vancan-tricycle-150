# GIS Simulation — Scenarios A, B, C

Computed 2026-11-21 from the scenario GeoJSON files in `gis/`.
All numbers below are computed, not asserted — the script is
`/tmp/sim-compute.py` (run 2026-11-21; inputs are the three GeoJSON
files plus the contour elevations listed here).

## Method

- **Leg distance:** equirectangular straight line between consecutive
  stops (1 deg lat = 111 km, 1 deg lon at 49N = 72.8 km). Straight-line
  legs, NOT road-routed distance. The router's own distance formula
  (Manhattan over degrees x 111 km/deg) is a different approximation
  and overstates east-west legs; the simulation uses honest geography
  and says so.
- **Leg order:** file order (stop 1 -> stop 2 -> ...), NOT an optimized
  tour. A real router would reorder the stops; this simulation does not.
- **Elevations:** City of Vancouver 2-metre contour lines (official open
  data, pulled 2026-11-21). Each point's elevation is its nearest
  contour vertex's elevation. Scenario B carries its elevations in the
  GeoJSON file; A and C elevations were measured in the same lookup run
  and are listed per leg below.
- **Speeds:** tricycle 20 km/h (profile max_speed_kmh), car 50 km/h
  (the router test fixture's car_speed_kmh — a fixture value, not a
  measured car speed).
- **Battery:** profile model applied per leg — climbing legs at the
  uphill rate (3%/km), flat/downhill legs at the flat rate (1%/km).
- **Highway:** 0 in every scenario. All stops are on Vancouver city
  streets; no stop sits on a highway and no straight-line leg follows
  one. (Verified by location, not by routing — the legs are not routed.)

## Summary

| Scenario | Distance | Tricycle ETA | Car ETA | Elevation gain | Battery used | Highway | Legs grade >10% | Max grade |
|----------|----------|--------------|---------|----------------|--------------|---------|-----------------|-----------|
| A flat downtown, 5 stops | 0.372 km | 1.1 min | 0.4 min | 0 m | 0.37% | 0 | 0 | +0.0% |
| B hilly Ontario St, 5 stops | 3.441 km | 10.3 min | 4.1 min | 74 m | 8.77% | 0 | 0 | +4.5% |
| C mixed, 10 stops + hub | 12.162 km | 36.5 min | 14.6 min | 44 m | 23.99% | 0 | 0 | +1.6% |

## Scenario A — flat, downtown, 5 stops

Points: Gastown area, all within ~90 m x 170 m. Elevations all read
28 m (nearest contour 24–120 m away — flat ground, contours sparse).
Flat claim SUPPORTED: zero elevation change across all five stops at
2 m contour resolution.

Honest scale note: this scenario is toy-scale. Total distance 372 m,
ETA just over a minute. It exercises the flat case, not a real shift.

| Leg | From -> To | Distance | Elev | Grade | Drain |
|-----|-----------|----------|------|-------|-------|
| 1 | Downtown Stop 1 -> 2 | 58 m | 28->28 m | +0.0% | 1%/km |
| 2 | Downtown Stop 2 -> 3 | 89 m | 28->28 m | +0.0% | 1%/km |
| 3 | Downtown Stop 3 -> 4 | 58 m | 28->28 m | +0.0% | 1%/km |
| 4 | Downtown Stop 4 -> 5 | 167 m | 28->28 m | +0.0% | 1%/km |

Provenance: stop coordinates hand-picked (committed as task 111),
not sourced from CoV data. They are real downtown Vancouver
locations; the flatness is measured from contours, not assumed.

## Scenario B — hilly, Ontario St, 5 stops

Points: Ontario St from the False Creek seawall south to the Queen
Elizabeth Park approach. A real climb: 4 m to 78 m, 74 m total gain.
No leg exceeds 10% — the steepest is the False Creek to Broadway
leg at +4.5%. Vancouver's Ontario climb is steady, not steep; the
>10% column exists to catch steep legs, and this route has none.

| Leg | From -> To | Distance | Elev | Grade | Drain |
|-----|-----------|----------|------|-------|-------|
| 1 | False Creek seawall -> Broadway | 888 m | 4->44 m | +4.5% | 3%/km |
| 2 | Broadway -> 16th Ave | 888 m | 44->58 m | +1.6% | 3%/km |
| 3 | 16th Ave -> 30th Ave | 888 m | 58->78 m | +2.3% | 3%/km |
| 4 | 30th Ave -> 37th Ave (QE Park approach) | 777 m | 78->78 m | +0.0% | 1%/km |

Provenance: rebuilt by the orchestrator. The committed version's
points were in Portland, Oregon, its elevations were invented, and
its start point was labelled a depot. The rebuilt points are on
Ontario St, Vancouver, with elevations measured from CoV 2 m
contours (nearest vertex 9–73 m away per point; see the GeoJSON).

## Scenario C — mixed, 10 stops + hub

Points: downtown grid, hub at Gastown plus ten stops. Elevations
range 2 m (near the water, Coal Harbour side) to 44 m (west end) —
genuinely mixed terrain, 44 m total gain. No leg exceeds 10%.

| Leg | From -> To | Distance | Elev | Grade | Drain |
|-----|-----------|----------|------|-------|-------|
| 1 | Hub C -> Stop 1 | 404 m | 28->34 m | +1.5% | 3%/km |
| 2 | Stop 1 -> Stop 2 | 728 m | 34->22 m | -1.6% | 1%/km |
| 3 | Stop 2 -> Stop 3 | 915 m | 22->32 m | +1.1% | 3%/km |
| 4 | Stop 3 -> Stop 4 | 728 m | 32->26 m | -0.8% | 1%/km |
| 5 | Stop 4 -> Stop 5 | 1132 m | 26->44 m | +1.6% | 3%/km |
| 6 | Stop 5 -> Stop 6 | 1456 m | 44->14 m | -2.1% | 1%/km |
| 7 | Stop 6 -> Stop 7 | 1124 m | 14->2 m | -1.1% | 1%/km |
| 8 | Stop 7 -> Stop 8 | 1665 m | 2->8 m | +0.4% | 3%/km |
| 9 | Stop 8 -> Stop 9 | 1797 m | 8->12 m | +0.2% | 3%/km |
| 10 | Stop 9 -> Stop 10 | 2212 m | 12->4 m | -0.4% | 1%/km |

Honest order note: the 12.162 km total reflects file-order legs that
zigzag across downtown (e.g. leg 10 runs 2.2 km corner to corner).
A real router would reorder the stops into a shorter tour; this
simulation measures the file order as committed.

Provenance: stop coordinates hand-picked (committed as task 113),
not sourced from CoV data. They are real downtown Vancouver
locations; elevations measured from contours as for A.
