// This is a deterministic experiment to compare flat vs hilly routing
// for the same set of stops in the Tricycle GIS app.
// Battery consumption and ETA are calculated based on elevation gain.

pub struct RouteStats {
    pub total_distance_m: u32,
    pub total_elevation_gain_m: u32,
    pub estimated_battery_drain_pct: u32,
    pub estimated_time_sec: u32,
}

pub struct ExperimentResult {
    pub flat_route: RouteStats,
    pub hilly_route: RouteStats,
    pub battery_diff_pct: i32,
    pub time_diff_sec: i32,
}

/// Pure function to calculate route stats based on distance and elevation.
/// Rules:
/// - Base battery drain: 1% per 1000m
/// - Elevation penalty: 2% per 100m gain
/// - Base speed: 5m/s (18km/h)
/// - Elevation penalty: +10s per 1m gain
pub fn calculate_stats(distance: u32, elevation_gain: u32) -> RouteStats {
    let battery_dist = distance / 1000;
    let battery_elev = (elevation_gain / 100) * 2;
    
    let time_dist = distance / 5;
    let time_elev = elevation_gain * 10;

    RouteStats {
        total_distance_m: distance,
        total_elevation_gain_m: elevation_gain,
        estimated_battery_drain_pct: battery_dist + battery_elev,
        estimated_time_sec: time_dist + time_elev,
    }
}

pub fn run_experiment(flat_dist: u32, flat_elev: u32, hilly_dist: u32, hilly_elev: u32) -> ExperimentResult {
    let flat = calculate_stats(flat_dist, flat_elev);
    let hilly = calculate_stats(hilly_dist, hilly_elev);

    ExperimentResult {
        battery_diff_pct: hilly.estimated_battery_drain_pct as i32 - flat.estimated_battery_drain_pct as i32,
        time_diff_sec: hilly.estimated_time_sec as i32 - flat.estimated_time_sec as i32,
        flat_route: flat,
        hilly_route: hilly,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_flat_vs_hilly_logic() {
        // Scenario: Same distance (5000m), different elevation
        // Flat: 10m gain
        // Hilly: 200m gain
        let res = run_experiment(5000, 10, 5000, 200);
        
        // Flat: 
        // Battery: (5000/1000) + (10/100)*2 = 5 + 0 = 5%
        // Time: (5000/5) + (10*10) = 1000 + 100 = 1100s
        
        // Hilly:
        // Battery: (5000/1000) + (200/100)*2 = 5 + 4 = 9%
        // Time: (5000/5) + (200*10) = 1000 + 2000 = 3000s
        
        assert_eq!(res.flat_route.estimated_battery_drain_pct, 5);
        assert_eq!(res.hilly_route.estimated_battery_drain_pct, 9);
        assert_eq!(res.battery_diff_pct, 4);
        assert_eq!(res.flat_route.estimated_time_sec, 1100);
        assert_eq!(res.hilly_route.estimated_time_sec, 3000);
        assert_eq!(res.time_diff_sec, 1900);
    }
}
