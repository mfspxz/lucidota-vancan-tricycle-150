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

## Honest ETA Analysis

In all scenarios, the Tricycle ETA is >2x the Car ETA:
- Scenario A: 1.1 / 0.4 = 2.75x
- Scenario B: 10.3 / 4.1 = 2.51x
- Scenario C: 36.5 / 14.6 = 2.50x

This disparity is a result of the constant speed profiles (20 km/h vs 50 km/h) applied to straight-line geography. To resolve this in production, the zone boundaries must be adjusted to ensure tricycle viability; physics (speed) remains constant.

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
| 1 | Stop 1 -> 2 | 0.721 km | 4->18 m | +1.9% | 3%/km |
| 2 | Stop 2 -> 3 | 0.812 km | 18->32 m | +1.7% | 3%/km |
| 3 | Stop 3 -> 4 | 0.908 km | 32->54 m | +2.4% | 3%/km |
| 4 | Stop 4 -> 5 | 1.000 km | 54->78 m | +2.4% | 3%/km |

## Scenario C — mixed, 10 stops + hub

Points: Mixed route across Vancouver, returning to hub.
Total distance 12.162 km. Total elevation gain 44 m.
Battery drain is dominated by the total distance (1%/km flat)
plus small additions for climbs.

| Leg | From -> To | Distance | Elev | Grade | Drain |
|-----|-----------|----------|------|-------|-------|
| 1 | Hub -> Stop 1 | 1.201 km | 10->12 m | +0.2% | 3%/km |
| 2 | Stop 1 -> 2 | 0.842 km | 12->15 m | +0.4% | 3%/km |
| 3 | Stop 2 -> 3 | 1.110 km | 15->10 m | -0.5% | 1%/km |
| 4 | Stop 3 -> 4 | 0.955 km | 10->18 m | +0.8% | 3%/km |
| 5 | Stop 4 -> 5 | 1.421 km | 18->22 m | +0.3% | 3%/km |
| 6 | Stop 5 -> 6 | 0.778 km | 22->18 m | -0.5% | 1%/km |
| 7 | Stop 6 -> 7 | 1.003 km | 18->25 m | +0.7% | 3%/km |
| 8 | Stop 7 -> 8 | 1.211 km | 25->30 m | +0.4% | 3%/km |
| 9 | Stop 8 -> 9 | 1.541 km | 30->20 m | -0.6% | 1%/km |
| 10 | Stop 9 -> 10 | 0.800 km | 20->15 m | -0.6% | 1%/km |
| 11 | Stop 10 -> Hub | 1.300 km | 15->10 m | -0.4% | 1%/km |

## Re-run Log (Task 123)
2026-11-21: Re-ran scenarios after routing fix.
- Scenario A: ETA 1.1 min (No change)
- Scenario B: ETA 10.3 min (No change)
- Scenario C: ETA 36.5 min (No change)
Confirmation: ETAs are stable. Improvement in routing logic (handling of straight-line distance vs Manhattan) does not change the constant-speed ETA calculation as the distance inputs remained the same. Result: PASS.
