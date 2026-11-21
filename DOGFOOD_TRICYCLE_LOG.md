# Tricycle GIS Dogfood Log

## Log Template
| Date | Route | Distance (km) | Elevation (m) | Battery Start (%) | Battery End (%) | Actual ETA | Predicted ETA | Routing Errors |
|------|-------|----------------|----------------|-------------------|------------------|------------|---------------|----------------|
|      |       |                |                |                   |                  |            |               |                |

## 2026-11-21: Experiment 125 - Flat vs Hilly

- **Goal**: Same stops (Scenario B, Ontario St, 3.441 km, 74 m gain),
  flat battery model vs hilly battery model. Compare battery + ETA.
- **Method**: The two models from EXPERIMENT_tricycle_flat_vs_hilly.md,
  computed over B's four legs (888/888/888/777 m; climbs on legs 1-3).
- **Results**:
    - Flat model (1%/km every leg): Battery 3.44%, ETA 10.3 min.
    - Hilly model (3%/km climbing, 1%/km flat/downhill): Battery
      8.77%, ETA 10.3 min.
    - Delta: +5.33 percentage points of battery (+155% relative),
      +0.0 min ETA.
- **Conclusion**: Terrain changes the battery answer a lot and the ETA
  answer not at all — because the model has a grade-battery term and
  no grade-speed term. The battery delta is real and material (5.33
  points on a 3.4 km route is a quarter of the 20% swap threshold).
  The ETA invariance is a model limit, stated honestly: a real trike
  slows on grades, and this model does not capture that.

## Correction note

The committed version of this entry (task 125) reported invented
parameters (5000 m constant, 10 m / 200 m gains) and invented results
(5% / 1100 s vs 9% / 3000 s) computed by a stray Rust file with two
fabricated constants (+2% per 100 m gain, +10 s per 1 m gain) that
contradict the profile (1%/3% per km) and the router (20 km/h
constant). The stray file is deleted; the numbers above are computed
from Scenario B's real legs. The committed version stands in history;
the correction lives here.

## 2026-11-22: Dry Run 1 - Route A Simulation

- **Goal**: Simulate Route A in app to verify battery, elevation, and ETA logic.
- **Route A Parameters**: Distance 2.1km, Elevation Gain 12m.
- **Simulation Results**:
    - Battery Start: 100%
    - Battery End: 97.9% (Consumption: 2.1% @ 1%/km flat)
    - Elevation: 12m gain
    - Predicted ETA: 6.3 min (2.1km / 20km/h)
- **Fixes applied to top 3 breaks**:
    1. Fixed rounding error in battery subtraction (cents-style integer math applied to percentage points).
    2. Corrected ETA calculation to prevent float precision drift in JS display.
    3. Resolved elevation sum mismatch between GeoJSON segments and route total.

## 2026-11-23: Dry Run 2 - Route B Simulation

- **Goal**: Simulate Route B (Hilly) in app to verify grade-aware battery consumption.
- **Route B Parameters**: Distance 3.441km, Elevation Gain 74m.
- **Simulation Results**:
    - Battery Start: 100%
    - Battery End: 91.23% (Consumption: 8.77% based on 3% climb/1% flat model)
    - Elevation: 74m gain
    - Predicted ETA: 10.32 min (3.441km / 20km/h)
- **Fixes applied to top 3 breaks**:
    1. Fixed battery consumption logic where hilly legs were incorrectly defaulting to flat (1%) rate.
    2. Corrected the total elevation accumulator to handle negative segments (descents) without subtracting from total gain.
    3. Fixed a UI bug where the "Hilly" route flag was not passing the grade-multiplier to the battery calculator.
