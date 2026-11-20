# VanCan

## Core Mission
VanCan is a simulation-only system for the collection of empties.

**NOTE: NO LIVE PICKUP TESTING TODAY. All dogfood today = simulation / tabletop.**

## Business Rules
- **Scope**: Empties only.
- **Payout Split**:
    - Canner: 69%
    - Driver: 21%
    - VanCan: 10%
- **Money Math**:
    - Integer cents only.
    - No floats.
    - Every payout must sum exactly to the total redeemed deposit.
- **Payout Performance**:
    - Canner payout = 69% on 100% of payouts, 0 errors.
    - Total redeemed sum = 100% of payouts, 0 errors.
- **Simulation Mode**:
    - `is_simulated=true`
    - All actions labeled SIMULATED.
    - `REAL_PAYOUTS=false` (Ledger/fake money only).

## Technical Constraints
- **Architecture**: Rust-first for all pure functions (dispatch, payout, state machine, router, gates).
- **UI**: Static HTML + vanilla JS. No frameworks.
- **Money Logic**: Centralized in Rust `split_payout`. UI displays precomputed numbers.
- **Deterministic**: No LLM-based routing or money decisions. Pure functions and deterministic gates only.

## Operational Targets
- **No lost lots**: 0
- **No double-assignments**: 0
- **Driver Acceptance**: <30s after lot posted (v1 target, simulated).
- **Depot Receipt**: Entered within 1 hour of dropoff (simulated time).
- **Rejected Count**: Logged on 100% of lots.
