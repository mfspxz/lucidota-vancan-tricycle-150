/// VanCan State Machine
/// Handles transitions for simulated lots.
/// All transitions must be deterministic.
/// Illegal transitions result in a DENY result.

#[derive(Debug, PartialEq, Clone, Copy)]
pub enum LotState {
    Created,
    Assigned,
    PickedUp,
    Delivered,
    Paid,
}

#[derive(Debug, PartialEq)]
pub enum TransitionResult {
    ALLOW(LotState),
    DENY(String),
}

pub struct StateMachine;

impl StateMachine {
    /// Pure function to determine the next state.
    /// Returns ALLOW(newState) or DENY(reason).
    pub fn transition(current: LotState, event: StateEvent) -> TransitionResult {
        match (current, event) {
            (LotState::Created, StateEvent::Assign) => TransitionResult::ALLOW(LotState::Assigned),
            (LotState::Assigned, StateEvent::PickUp) => TransitionResult::ALLOW(LotState::PickedUp),
            (LotState::PickedUp, StateEvent::Deliver) => TransitionResult::ALLOW(LotState::Delivered),
            (LotState::Delivered, StateEvent::Pay) => TransitionResult::ALLOW(LotState::Paid),
            
            // All other transitions are illegal
            (state, event) => TransitionResult::DENY(format!(
                "Illegal transition: cannot {:?} while in state {:?}", 
                event, state
            )),
        }
    }
}

#[derive(Debug, PartialEq)]
pub enum StateEvent {
    Assign,
    PickUp,
    Deliver,
    Pay,
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_legal_transitions() {
        assert_eq!(StateMachine::transition(LotState::Created, StateEvent::Assign), TransitionResult::ALLOW(LotState::Assigned));
        assert_eq!(StateMachine::transition(LotState::Assigned, StateEvent::PickUp), TransitionResult::ALLOW(LotState::PickedUp));
        assert_eq!(StateMachine::transition(LotState::PickedUp, StateEvent::Deliver), TransitionResult::ALLOW(LotState::Delivered));
        assert_eq!(StateMachine::transition(LotState::Delivered, StateEvent::Pay), TransitionResult::ALLOW(LotState::Paid));
    }

    #[test]
    fn test_illegal_transitions() {
        // Cannot pay before delivery
        match StateMachine::transition(LotState::Created, StateEvent::Pay) {
            TransitionResult::DENY(_) => {},
            _ => panic!("Should have been DENY"),
        }

        // Cannot pick up before assignment
        match StateMachine::transition(LotState::Created, StateEvent::PickUp) {
            TransitionResult::DENY(_) => {},
            _ => panic!("Should have been DENY"),
        }

        // Cannot deliver before pickup
        match StateMachine::transition(LotState::Assigned, StateEvent::Deliver) {
            TransitionResult::DENY(_) => {},
            _ => panic!("Should have been DENY"),
        }

        // Cannot re-assign after delivery
        match StateMachine::transition(LotState::Delivered, StateEvent::Assign) {
            TransitionResult::DENY(_) => {},
            _ => panic!("Should have been DENY"),
        }
    }
}
