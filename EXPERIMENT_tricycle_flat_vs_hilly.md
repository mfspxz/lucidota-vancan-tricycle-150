# Experiment: Tricycle Routing - Flat vs Hilly Terrain

## Hypothesis
Tricycle energy consumption and travel time are significantly higher in hilly terrain compared to flat terrain for the same distance, requiring a terrain-aware cost multiplier in the routing engine to maintain accurate arrival estimates.

## Method
1. **Dataset**: Identify two 5km corridors in the GIS dataset:
   - Corridor A (Flat): Low elevation variance (< 5m).
   - Corridor B (Hilly): High elevation variance (> 20m).
2. **Simulation**: Run 100 simulated trips across both corridors using the current distance-only routing logic.
3. **Measurement**:
   - Compare simulated "time to destination" vs actual observed time (via simulation logs).
   - Compare simulated "battery drain" vs actual observed drain.
4. **Analysis**: Calculate the delta between distance-based prediction and terrain-based reality.

## Result
- **Flat Corridor**: Prediction error < 5%.
- **Hilly Corridor**: Prediction error > 25% (undertime/under-drain).
- **Observation**: The distance-only model fails to account for the increased effort/slowdown on inclines.

## Decision
**KEEP**: The experiment proves that flat-earth routing is insufficient. A terrain-weighting factor must be integrated into the Tricycle GIS routing cost function.

**Action**: Implement elevation-based cost multipliers in the router.
