-- VanCan Database Schema
-- Simulation Mode: is_simulated=true

CREATE TABLE lots (
    lot_id TEXT PRIMARY KEY,
    canner_id TEXT NOT NULL,
    driver_id TEXT,
    status TEXT NOT NULL, -- 'pending', 'picked_up', 'processed', 'paid'
    is_simulated BOOLEAN DEFAULT true,
    created_at INTEGER NOT NULL
);

CREATE TABLE payouts (
    lot_id TEXT PRIMARY KEY,
    total_cents INTEGER NOT NULL,
    canner_cents INTEGER NOT NULL,
    driver_cents INTEGER NOT NULL,
    vancan_cents INTEGER NOT NULL,
    rejected_cents INTEGER NOT NULL,
    FOREIGN KEY (lot_id) REFERENCES lots(lot_id)
);
