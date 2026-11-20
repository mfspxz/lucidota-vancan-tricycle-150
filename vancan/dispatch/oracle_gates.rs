// These are new deterministic pure functions implementing business rules.
// They are NOT the pt-oracle crate.

#[derive(Debug, PartialEq)]
pub enum GateResult {
    Allow,
    Deny(String),
}

pub struct AssignmentRequest {
    pub driver_id: u32,
    pub lot_id: u32,
}

pub struct SystemState {
    pub active_assignments: Vec<(u32, u32)>, // (driver_id, lot_id)
}

/// Gate 030: Prevents double-assignment of drivers or lots.
/// Rule 1: Driver already has active lot = DENY.
/// Rule 2: Lot already assigned = DENY.
pub fn check_assignment_validity(req: &AssignmentRequest, state: &SystemState) -> GateResult {
    for (driver_id, lot_id) in &state.active_assignments {
        if *driver_id == req.driver_id {
            return GateResult::Deny("DRIVER_ALREADY_ACTIVE".to_string());
        }
        if *lot_id == req.lot_id {
            return GateResult::Deny("LOT_ALREADY_ASSIGNED".to_string());
        }
    }
    GateResult::Allow
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_allow_new_assignment() {
        let state = SystemState { active_assignments: vec![] };
        let req = AssignmentRequest { driver_id: 1, lot_id: 100 };
        assert_eq!(check_assignment_validity(&req, &state), GateResult::Allow);
    }

    #[test]
    fn test_deny_driver_busy() {
        let state = SystemState { active_assignments: vec![(1, 100)] };
        let req = AssignmentRequest { driver_id: 1, lot_id: 101 };
        assert_eq!(
            check_assignment_validity(&req, &state),
            GateResult::Deny("DRIVER_ALREADY_ACTIVE".to_string())
        );
    }

    #[test]
    fn test_deny_lot_taken() {
        let state = SystemState { active_assignments: vec![(2, 100)] };
        let req = AssignmentRequest { driver_id: 1, lot_id: 100 };
        assert_eq!(
            check_assignment_validity(&req, &state),
            GateResult::Deny("LOT_ALREADY_ASSIGNED".to_string())
        );
    }

    #[test]
    fn test_deny_both_busy() {
        let state = SystemState { active_assignments: vec![(1, 50), (2, 100)] };
        let req = AssignmentRequest { driver_id: 1, lot_id: 100 };
        // Should hit driver check first based on implementation order
        assert_eq!(
            check_assignment_validity(&req, &state),
            GateResult::Deny("DRIVER_ALREADY_ACTIVE".to_string())
        );
    }
}
