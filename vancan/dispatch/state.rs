// Placeholder for state machine as required by layout map
pub enum LotState {
    Pending,
    Assigned,
    PickedUp,
    Delivered,
}

pub struct DispatchState {
    pub lot_id: u32,
    pub current_state: LotState,
    pub assigned_driver_id: Option<u32>,
}
