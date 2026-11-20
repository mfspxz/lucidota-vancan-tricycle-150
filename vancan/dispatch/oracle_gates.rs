// New pure functions for deterministic validation.
// These are NOT the pt-oracle crate.

pub enum GateResult {
    Allow,
    Deny(String),
}

pub fn check_driver_availability(is_active: bool, has_capacity: bool) -> GateResult {
    if !is_active {
        return GateResult::Deny("DRIVER_INACTIVE".to_string());
    }
    if !has_capacity {
        return GateResult::Deny("DRIVER_FULL".to_string());
    }
    GateResult::Allow
}
