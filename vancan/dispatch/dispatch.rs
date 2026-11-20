//! Dispatch module for VanCan.
//! Handles the assignment of drivers to lots using pure functions.

pub struct Lot {
    pub id: u64,
    pub status: LotStatus,
}

#[derive(PartialEq, Clone, Copy)]
pub enum LotStatus {
    Pending,
    Assigned,
    PickedUp,
}

pub struct Driver {
    pub id: u64,
    pub is_available: bool,
}

/// Pure function to assign the first available driver to a lot.
/// Returns the ID of the assigned driver or None if no drivers are available.
pub fn assign_driver(lot: &Lot, available_drivers: &[Driver]) -> Option<u64> {
    // Only assign if the lot is Pending
    if lot.status != LotStatus::Pending {
        return None;
    }

    // Deterministic selection: pick the first driver who is actually available
    available_drivers
        .iter()
        .find(|d| d.is_available)
        .map(|d| d.id)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_assign_driver_success() {
        let lot = Lot { id: 101, status: LotStatus::Pending };
        let drivers = vec![
            Driver { id: 1, is_available: false },
            Driver { id: 2, is_available: true },
            Driver { id: 3, is_available: true },
        ];
        
        // Should pick the first available driver (ID 2)
        assert_eq!(assign_driver(&lot, &drivers), Some(2));
    }

    #[test]
    fn test_assign_driver_none_available() {
        let lot = Lot { id: 102, status: LotStatus::Pending };
        let drivers = vec![
            Driver { id: 1, is_available: false },
            Driver { id: 2, is_available: false },
        ];
        
        assert_eq!(assign_driver(&lot, &drivers), None);
    }

    #[test]
    fn test_assign_driver_lot_not_pending() {
        let lot = Lot { id: 103, status: LotStatus::Assigned };
        let drivers = vec![
            Driver { id: 1, is_available: true },
        ];
        
        // Should not assign if lot is already Assigned
        assert_eq!(assign_driver(&lot, &drivers), None);
    }
}
