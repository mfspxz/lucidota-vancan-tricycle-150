pub mod state;
pub mod oracle_gates;

use state::{LotState, DispatchState};

#[derive(Debug, Clone, PartialEq)]
pub struct DispatchEvent {
    pub input_hash: u64,
    pub output_hash: u64,
    pub driver_id: u32,
    pub lot_id: u32,
}

pub struct DispatchManager {
    pub events: Vec<DispatchEvent>,
}

impl DispatchManager {
    pub fn new() -> Self {
        Self { events: Vec::new() }
    }

    /// Simulates a dispatch decision and logs the hashes for audit.
    /// In this simulation, hashes are simple XORs of the IDs for determinism.
    pub fn dispatch_lot(&mut self, driver_id: u32, lot_id: u32, current_state: LotState) -> LotState {
        let input_hash = (driver_id as u64) ^ (lot_id as u64) ^ (current_state as u64);
        
        // Deterministic decision: if lot_id is even, it's assigned
        let next_state = if lot_id % 2 == 0 {
            LotState::Assigned
        } else {
            LotState::Pending
        };

        let output_hash = (driver_id as u64) ^ (lot_id as u64) ^ (next_state as u64);

        self.events.push(DispatchEvent {
            input_hash,
            output_hash,
            driver_id,
            lot_id,
        });

        next_state
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_dispatch_logging() {
        let mut manager = DispatchManager::new();
        let driver_id = 101;
        let lot_id = 202; // Even, should be Assigned
        let state = LotState::Pending;

        let result = manager.dispatch_lot(driver_id, lot_id, state);
        
        assert_eq!(result, LotState::Assigned);
        assert_eq!(manager.events.len(), 1);
        
        let event = &manager.events[0];
        assert_eq!(event.driver_id, 101);
        assert_eq!(event.lot_id, 202);
        
        // Verify deterministic hash calculation
        let expected_input = (101 as u64) ^ (202 as u64) ^ (LotState::Pending as u64);
        let expected_output = (101 as u64) ^ (202 as u64) ^ (LotState::Assigned as u64);
        assert_eq!(event.input_hash, expected_input);
        assert_eq!(event.output_hash, expected_output);
    }
}
