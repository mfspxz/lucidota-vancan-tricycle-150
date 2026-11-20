// New pure functions for deterministic validation.
// These are NOT using the pt-oracle crate.

#[derive(Debug, PartialEq)]
pub enum GateResult {
    Allow,
    Deny(String),
}

pub struct DriverState {
    pub active_lot_id: Option<String>,
}

/// Gate: Ensure a driver can only lock one lot at a time.
/// Rule: If active_lot_id is Some, DENY.
pub fn check_can_accept_lot(state: &DriverState) -> GateResult {
    match &state.active_lot_id {
        None => GateResult::Allow,
        Some(id) => GateResult::Deny(format!("Driver already has active lot {}", id)),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_accept_lot_when_empty() {
        let state = DriverState { active_lot_id: None };
        assert_eq!(check_can_accept_lot(&state), GateResult::Allow);
    }

    #[test]
    fn test_accept_lot_when_active() {
        let state = DriverState { 
            active_lot_id: Some("lot_123".to_string()) 
        };
        let result = check_can_accept_lot(&state);
        assert!(matches!(result, GateResult::Deny(_)));
        if let GateResult::Deny(msg) = result {
            assert!(msg.contains("lot_123"));
        }
    }
}
