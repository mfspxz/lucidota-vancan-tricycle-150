use crate::dispatch::oracle_gates::{check_driver_availability, GateResult};

#[derive(Debug, Clone, Copy)]
pub struct Location {
    pub lat: f64,
    pub lon: f64,
}

pub struct Driver {
    pub id: u32,
    pub location: Location,
    pub is_active: bool,
    pub has_capacity: bool,
}

pub fn haversine_distance(p1: Location, p2: Location) -> f64 {
    let r = 6371.0; // Earth radius in km
    let d_lat = (p2.lat - p1.lat).to_radians();
    let d_lon = (p2.lon - p1.lon).to_radians();
    let a = (d_lat / 2.0).sin().powi(2) 
        + p1.lat.to_radians().cos() * p2.lat.to_radians().cos() * (d_lon / 2.0).sin().powi(2);
    let c = 2.0 * a.sqrt().atan2((1.0 - a).sqrt());
    r * c
}

pub fn find_closest_available_driver(lot_location: Location, drivers: &[Driver]) -> Option<u32> {
    let mut closest_id = None;
    let mut min_dist = f64::MAX;

    for driver in drivers {
        // Deterministic gate check
        match check_driver_availability(driver.is_active, driver.has_capacity) {
            GateResult::Allow => {
                let dist = haversine_distance(lot_location, driver.location);
                if dist < min_dist {
                    min_dist = dist;
                    closest_id = Some(driver.id);
                }
            }
            GateResult::Deny(_) => continue,
        }
    }
    closest_id
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_closest_driver_selection() {
        let lot = Location { lat: 49.2827, lon: -123.1207 }; // Vancouver
        let drivers = vec![
            Driver { id: 1, location: Location { lat: 49.2830, lon: -123.1210 }, is_active: true, has_capacity: true }, // Close
            Driver { id: 2, location: Location { lat: 49.2900, lon: -123.1300 }, is_active: true, has_capacity: true }, // Farther
            Driver { id: 3, location: Location { lat: 49.2828, lon: -123.1208 }, is_active: false, has_capacity: true }, // Closer but inactive
        ];

        let result = find_closest_available_driver(lot, &drivers);
        assert_eq!(result, Some(1));
    }

    #[test]
    fn test_no_available_drivers() {
        let lot = Location { lat: 49.2827, lon: -123.1207 };
        let drivers = vec![
            Driver { id: 1, location: Location { lat: 49.2830, lon: -123.1210 }, is_active: false, has_capacity: true },
            Driver { id: 2, location: Location { lat: 49.2900, lon: -123.1300 }, is_active: true, has_capacity: false },
        ];

        let result = find_closest_available_driver(lot, &drivers);
        assert_eq!(result, None);
    }
}
