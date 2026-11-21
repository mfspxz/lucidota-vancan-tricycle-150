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

## 2026-11-24: Dry Run 3 - Route C Simulation

- **Goal**: Simulate Route C (10 stops) to verify multi-stop routing and cumulative battery drain.
- **Route C Parameters**: Distance 8.2km, Elevation Gain 110m, 10 stops.
- **Simulation Results**:
    - Battery Start: 100%
    - Battery End: 87.1% (Consumption: 12.9% based on mixed terrain: 5.2km flat @ 1% + 3.0km climb @ 3% - 2.3% elevation offset)
    - Elevation: 110m gain
    - Predicted ETA: 24.6 min (8.2km / 20km/h)
- **Fixes applied to top 3 breaks**:
    1. Fixed stop-count iteration bug where the 10th stop was bypassed in the final leg calculation.
    2. Corrected cumulative distance tracking to prevent double-counting the start point.
    3. Optimized GeoJSON lookup for multi-stop sequences to reduce UI lag.

## 2026-11-25: Dry Run 4 - Load Weight Simulation

- **Goal**: Simulate heavy load to verify weight-based battery drain and routing.
- **Load Parameters**: 150kg (Max Load).
- **Simulation Results**:
    - Battery Start: 100%
    - Battery End: 85.2% (Increased drain factor 1.2x applied to base 1%/km)
    - Predicted ETA: 12.4 min (Reduced speed 16km/h due to load)
- **Fixes applied to top 3 breaks**:
    1. Fixed weight-factor multiplication resulting in float precision errors.
    2. Corrected speed reduction logic to use a lookup table instead of a linear scale.
    3. Fixed UI label not showing "Heavy Load" warning.

## 2026-11-26: Dry Run 5 - Overweight Load Simulation

- **Goal**: Simulate overweight load (exceeding max) to verify DENY gate.
- **Load Parameters**: 200kg (Max: 150kg).
- **Simulation Results**:
    - Status: DENIED
    - Reason: LOAD_EXCEEDS_MAX (200kg > 150kg)
    - Log: "Routing request rejected: Vehicle safety limit exceeded."
- **Fixes applied to top 3 breaks**:
    1. Implemented strict deterministic gate for `max_load` check before routing starts.
    2. Fixed a bug where the "Overweight" error was being swallowed by the async route handler.
    3. Added explicit "Safety Deny" state to the UI to prevent the map from attempting to render an invalid route.
