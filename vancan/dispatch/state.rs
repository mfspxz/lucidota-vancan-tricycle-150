#[derive(Debug, Clone, Copy, PartialEq)]
#[repr(u64)]
pub enum LotState {
    Pending = 0,
    Assigned = 1,
    PickedUp = 2,
    Delivered = 3,
}

pub struct DispatchState {
    pub lot_id: u32,
    pub state: LotState,
}
