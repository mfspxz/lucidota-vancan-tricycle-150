-- VanCan Database Schema
-- Simulation Mode: is_simulated=true for all current activity

CREATE TABLE lots (
    lot_id TEXT PRIMARY KEY,
    canner_id TEXT NOT NULL,
    status TEXT NOT NULL,
    created_at INTEGER NOT NULL,
    is_simulated BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE depot_receipts (
    receipt_id TEXT PRIMARY KEY,
    lot_id TEXT NOT NULL,
    depot_count INTEGER NOT NULL,
    rejected_count INTEGER NOT NULL,
    total_redeemed_cents INTEGER NOT NULL,
    receipt_photo_url TEXT,
    entered_at INTEGER NOT NULL,
    is_simulated BOOLEAN NOT NULL DEFAULT TRUE,
    FOREIGN KEY (lot_id) REFERENCES lots(lot_id)
);
