-- VanCan Simulation Schema
-- All money values are stored as integer cents.
-- REAL_PAYOUTS = false.

CREATE TABLE canners (
    canner_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    phone TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE drivers (
    driver_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    phone TEXT NOT NULL,
    is_active BOOLEAN DEFAULT 1,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE lots (
    lot_id INTEGER PRIMARY KEY AUTOINCREMENT,
    canner_id INTEGER NOT NULL,
    address TEXT NOT NULL,
    status TEXT NOT NULL, -- 'PENDING', 'ASSIGNED', 'PICKED_UP', 'DEPOSITED', 'COMPLETED'
    estimated_bags INTEGER DEFAULT 0,
    is_simulated BOOLEAN DEFAULT 1,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (canner_id) REFERENCES canners(canner_id)
);

CREATE TABLE assignments (
    assignment_id INTEGER PRIMARY KEY AUTOINCREMENT,
    lot_id INTEGER NOT NULL,
    driver_id INTEGER NOT NULL,
    assigned_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    completed_at DATETIME,
    FOREIGN KEY (lot_id) REFERENCES lots(lot_id),
    FOREIGN KEY (driver_id) REFERENCES drivers(driver_id)
);

CREATE TABLE depot_receipts (
    receipt_id INTEGER PRIMARY KEY AUTOINCREMENT,
    lot_id INTEGER NOT NULL,
    total_redeemed_cents INTEGER NOT NULL, -- Total deposit value returned by depot
    receipt_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    is_simulated BOOLEAN DEFAULT 1,
    FOREIGN KEY (lot_id) REFERENCES lots(lot_id)
);

CREATE TABLE payouts (
    payout_id INTEGER PRIMARY KEY AUTOINCREMENT,
    receipt_id INTEGER NOT NULL,
    canner_id INTEGER NOT NULL,
    driver_id INTEGER NOT NULL,
    -- VANCAN_SPLIT = { canner: 69, driver: 21, vancan: 10 }
    canner_amount_cents INTEGER NOT NULL, 
    driver_amount_cents INTEGER NOT NULL,
    vancan_amount_cents INTEGER NOT NULL,
    total_amount_cents INTEGER NOT NULL, -- Must equal canner + driver + vancan
    payout_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    is_simulated BOOLEAN DEFAULT 1,
    FOREIGN KEY (receipt_id) REFERENCES depot_receipts(receipt_id),
    FOREIGN KEY (canner_id) REFERENCES canners(canner_id),
    FOREIGN KEY (driver_id) REFERENCES drivers(driver_id)
);

CREATE TABLE events (
    event_id INTEGER PRIMARY KEY AUTOINCREMENT,
    lot_id INTEGER,
    event_type TEXT NOT NULL, -- 'LOT_CREATED', 'LOT_ASSIGNED', 'LOT_PICKED_UP', 'LOT_DEPOSITED', 'PAYOUT_GENERATED'
    description TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (lot_id) REFERENCES lots(lot_id)
);
