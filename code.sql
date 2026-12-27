-- =============================================================================
-- CCTV & Network Monitoring System Database Schema (SQLite 3)
-- Covers IP monitoring across subnets 192.168.x.x and 172.23.x.x
-- Tables: state, checks, events, live, assets, docs
-- =============================================================================

PRAGMA foreign_keys = ON;
PRAGMA journal_mode = WAL;

-- 1. Current monitoring state for each tracked IP / device
CREATE TABLE IF NOT EXISTS state (
    ip          TEXT PRIMARY KEY,
    name        TEXT,
    online      INTEGER,              -- 1 = online, 0 = offline
    ms          REAL,                 -- Last latency / response time in ms
    via         TEXT,                 -- Check method: 'ping', 'tcp:80', 'none', etc.
    checked_at  TEXT,                 -- Timestamp of the last check
    since       TEXT,                 -- Timestamp since current status started
    fails       INTEGER DEFAULT 0,    -- Consecutive failure count
    alerted     INTEGER DEFAULT 0     -- 1 = alert sent, 0 = not alerted
);

-- 2. Historical ping / TCP check logs
CREATE TABLE IF NOT EXISTS checks (
    ts      TEXT NOT NULL,            -- Check timestamp
    ip      TEXT NOT NULL,            -- Target IP address
    online  INTEGER,                  -- 1 = online, 0 = offline
    ms      REAL                      -- Latency / response time in ms
);

CREATE INDEX IF NOT EXISTS ix_checks ON checks (ip, ts);

-- 3. Status transition / downtime event logs
CREATE TABLE IF NOT EXISTS events (
    ts      TEXT NOT NULL,            -- Event timestamp
    ip      TEXT NOT NULL,            -- Target IP address
    name    TEXT,                     -- Device name at event time
    event   TEXT NOT NULL             -- Event type (e.g., 'down', 'up')
);

-- 4. Latest live status snapshot payload per IP
CREATE TABLE IF NOT EXISTS live (
    ip      TEXT PRIMARY KEY,
    at      TEXT,                     -- Timestamp of the live snapshot
    data    BLOB                      -- Raw binary / serialized live data
);

-- 5. Binary assets (camera snapshots, map images, etc.)
CREATE TABLE IF NOT EXISTS assets (
    id      TEXT PRIMARY KEY,         -- Asset identifier
    ctype   TEXT,                     -- MIME content type (e.g., 'image/jpeg')
    data    BLOB                      -- Binary file content
);

-- 6. JSON document store grouped by collection
-- Collections observed: 'cam' (CAM-*, NVR-*, WL-*, PC-*, MAP-*), 'NET', 'LOG'
CREATE TABLE IF NOT EXISTS docs (
    coll    TEXT NOT NULL,            -- Collection name
    id      TEXT NOT NULL,            -- Document ID within collection
    data    TEXT,                     -- JSON payload
    PRIMARY KEY (coll, id)
);
