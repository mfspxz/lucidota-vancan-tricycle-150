// These are new deterministic pure functions, not the pt-oracle crate.

pub enum GateResult {
    Allow,
    Deny(u16), // Reason code
}

pub fn check_driver_eligibility(driver_id: u32, is_active: bool) -> GateResult {
    if !is_active {
        return GateResult::Deny(101); // Driver inactive
    }
    if driver_id == 0 {
        return GateResult::Deny(102); // Invalid driver ID
    }
    GateResult::Allow
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_eligibility_gate() {
        assert!(matches!(check_driver_eligibility(1, true), GateResult::Allow));
        assert!(matches!(check_driver_eligibility(1, false), GateResult::Deny(101)));
        assert!(matches!(check_driver_eligibility(0, true), GateResult::Deny(102)));
    }
}
