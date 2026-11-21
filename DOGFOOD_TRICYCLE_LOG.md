# Tricycle GIS Dogfood Log

## 2026-11-20: Experiment 125 - Flat vs Hilly
- **Goal**: Compare battery and ETA for identical stops using flat vs hilly routing.
- **Method**: Implemented `gis/experiment_flat_vs_hilly.rs` using deterministic pure functions.
- **Parameters**: 
    - Distance: 5000m (constant)
    - Flat Elevation Gain: 10m
    - Hilly Elevation Gain: 200m
- **Results**:
    - Flat Route: Battery 5%, ETA 1100s
    - Hilly Route: Battery 9%, ETA 3000s
    - Delta: +4% Battery, +1900s Time.
- **Conclusion**: Elevation gain significantly impacts ETA more than battery percentage in this model.
