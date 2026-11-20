# VanCan Simulation

VanCan is a simulation of a can-collection and payout system. 
Current status: SIMULATION ONLY. No real pickups, no real depot trips.

## Local Development Setup

To run the VanCan simulation locally on a clean clone, execute these three commands from the programme repo root:

1. **Build the core logic:**
   `cargo build -p vancan`

2. **Initialize the simulated database:**
   `mkdir -p vancan/data && touch vancan/data/sim_state.json`

3. **Launch the UI:**
   `python3 -m http.server 8080 --directory vancan`
   (Then navigate to `http://localhost:8080/canner/index.html` in your browser)

## Architecture Notes
- **Money Math:** All payouts are handled by the Rust `vancan::payout` module using integer cents.
- **Split:** 69% Canner, 21% Driver, 10% VanCan.
- **Simulation:** All actions are marked `is_simulated=true`.
- **UI:** Static HTML/JS. No build step.
