#[derive(Debug, PartialEq, Clone)]
pub struct Route {
    pub path: Vec<(f64, f64)>,
    pub distance_km: u32,
    pub estimated_energy_cost_pct: u32,
    pub is_feasible: bool,
    pub reason_code: Option<&'static str>,
}

/// Pure deterministic routing function for Tricycle GIS.
/// No LLM, no time, no randomness.
/// 
/// Logic:
/// 1. Check battery: If battery_pct < 10, DENY (Low Battery).
/// 2. Check load: If load_kg > 200, DENY (Overload).
/// 3. Energy Cost: 1% battery per 2km base + (load_kg / 100)% per 2km.
/// 4. Distance: Simple Manhattan distance for simulation purposes.
pub fn route_tricycle(
    origin: (f64, f64),
    destination: (f64, f64),
    load_kg: u32,
    battery_pct: u32,
) -> Route {
    if battery_pct < 10 {
        return Route {
            path: vec![],
            distance_km: 0,
            estimated_energy_cost_pct: 0,
            is_feasible: false,
            reason_code: Some("LOW_BATTERY"),
        };
    }

    if load_kg > 200 {
        return Route {
            path: vec![],
            distance_km: 0,
            estimated_energy_cost_pct: 0,
            is_feasible: false,
            reason_code: Some("OVERLOAD"),
        };
    }

    // Deterministic Manhattan distance calculation
    let dx = (origin.0 - destination.0).abs();
    let dy = (origin.1 - destination.1).abs();
    let distance_km = ((dx + dy) * 111.0) as u32; // Rough approximation for simulation

    // Energy calculation: base 1% per 2km + (load/100)% per 2km
    // Cost = (dist / 2) * (1 + load/100)
    let base_cost = distance_km / 2;
    let load_penalty = (distance_km / 2) * (load_kg / 100);
    let estimated_energy_cost_pct = base_cost + load_penalty;

    if estimated_energy_cost_pct > battery_pct {
        return Route {
            path: vec![],
            distance_km,
            estimated_energy_cost_pct,
            is_feasible: false,
            reason_code: Some("INSUFFICIENT_ENERGY"),
        };
    }

    Route {
        path: vec![origin, destination],
        distance_km,
        estimated_energy_cost_pct,
        is_feasible: true,
        reason_code: None,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_battery_too_low() {
        let route = route_tricycle((0.0, 0.0), (0.1, 0.1), 50, 5);
        assert!(!route.is_feasible);
        assert_eq!(route.reason_code, Some("LOW_BATTERY"));
    }

    #[test]
    fn test_overload() {
        let route = route_tricycle((0.0, 0.0), (0.1, 0.1), 250, 80);
        assert!(!route.is_feasible);
        assert_eq!(route.reason_code, Some("OVERLOAD"));
    }

    #[test]
    fn test_insufficient_energy() {
        // Dist approx 22km. Cost: (22/2) * (1 + 100/100) = 11 * 2 = 22%
        // We provide 15% battery
        let route = route_tricycle((0.0, 0.0), (0.1, 0.1), 100, 15);
        assert!(!route.is_feasible);
        assert_eq!(route.reason_code, Some("INSUFFICIENT_ENERGY"));
    }

    #[test]
    fn test_feasible_route() {
        let route = route_tricycle((0.0, 0.0), (0.01, 0.01), 20, 80);
        assert!(route.is_feasible);
        assert!(route.distance_km > 0);
        assert!(route.estimated_energy_cost_pct < 80);
    }
}
