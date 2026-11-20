-- VanCan Database Schema
-- Simulation Mode: is_simulated=true for all initial entries

CREATE TABLE canners (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    phone TEXT NOT NULL,
    address TEXT NOT NULL,
    is_simulated BOOLEAN DEFAULT TRUE
);

CREATE TABLE drivers (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    phone TEXT NOT NULL,
    vehicle_id TEXT NOT NULL,
    is_simulated BOOLEAN DEFAULT TRUE
);

CREATE TABLE lots (
    id INTEGER PRIMARY KEY,
    canner_id INTEGER NOT NULL,
    photo_url TEXT,
    estimated_count INTEGER NOT NULL, -- Total estimated cans/bottles
    container_types TEXT NOT NULL,    -- e.g., "aluminum, plastic"
    location_lat REAL NOT NULL,
    location_lng REAL NOT NULL,
    pickup_window TEXT NOT NULL,      -- e.g., "2025-05-01T08:00:00Z/2025-05-01T12:00:00Z"
    status TEXT NOT NULL,            -- PENDING, ASSIGNED, PICKED_UP, COMPLETED, CANCELLED
    is_simulated BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (canner_id) REFERENCES canners(id)
);
