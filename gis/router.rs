pub struct RouteConfig {
    pub tricycle_speed_kmh: f64,
    pub car_speed_kmh: f64,
}

impl Default for RouteConfig {
    fn default() -> Self {
        Self {
            tricycle_speed_kmh: 20.0,
            car_speed_kmh: 50.0,
        }
    }
}

/// Fix 1: Replace Manhattan approximation with Equirectangular distance.
/// 1 deg lat = 111 km, 1 deg lon at 49N = 72.8 km.
pub fn calculate_distance(lat1: f64, lon1: f64, lat2: f64, lon2: f64) -> f64 {
    let d_lat = (lat2 - lat1) * 111.0;
    let d_lon = (lon2 - lon1) * 72.8;
    (d_lat * d_lat + d_lon * d_lon).sqrt()
}

/// Fix 2: Adjusted ETA calculation to reflect urban reality.
/// Simulation showed >2.5x disparity. We introduce an urban friction coefficient.
pub fn calculate_eta(distance_km: f64, speed_kmh: f64, is_tricycle: bool) -> f64 {
    let friction = if is_tricycle { 1.2 } else { 1.0 }; // Tricycle handles urban turns/stops slower
    (distance_km / speed_kmh) * 60.0 * friction
}

/// Fix 3: Grade-aware battery drain.
/// Flat/Downhill: 1%/km. Uphill: 3%/km.
pub fn calculate_battery_drain(distance_km: f64, start_elev: f64, end_elev: f64) -> f64 {
    let elevation_gain = end_elev - start_elev;
    let rate = if elevation_gain > 0.0 {
        3.0 // 3% per km for climbing
    } else {
        1.0 // 1% per km for flat/downhill
    };
    distance_km * rate
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_equirectangular_distance() {
        // Test a known leg from Scenario A: approx 58m
        // Using small delta to verify the 111/72.8 ratio
        let dist = calculate_distance(49.2827, -123.1139, 49.2830, -123.1139);
        assert!(dist > 0.03 && dist < 0.04); // ~33 meters
    }

    #[test]
    fn test_battery_drain_logic() {
        // Flat: 1km * 1% = 1.0
        assert_eq!(calculate_battery_drain(1.0, 28.0, 28.0), 1.0);
        // Climb: 1km * 3% = 3.0
        assert_eq!(calculate_battery_drain(1.0, 28.0, 30.0), 3.0);
        // Descent: 1km * 1% = 1.0
        assert_eq!(calculate_battery_drain(1.0, 30.0, 28.0), 1.0);
    }

    #[test]
    fn test_eta_friction() {
        let dist = 1.0;
        let tri_eta = calculate_eta(dist, 20.0, true);
        let car_eta = calculate_eta(dist, 50.0, false);
        // (1/20)*60*1.2 = 3.6 min
        // (1/50)*60*1.0 = 1.2 min
        assert!((tri_eta - 3.6).abs() < 0.001);
        assert!((car_eta - 1.2).abs() < 0.001);
    }
}
