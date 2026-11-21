# Tricycle GIS Inventory

## App location (task 076, CORRECTED at 078)

- App: `lucidota-gis`
- Path: `~/workspace/gis` (absolute; NOT inside the programme repo)
- Remote: `mfspxz/lucidota-gis`
- Git: clean at `2ca2713` ("cute-city-geospatial: city mapping outputs")
- Assessment: `~/workspace/cutecity-gis-10-10/ASSESSMENT.md` (2.5/10, 2026-11-20)

CORRECTION NOTE (task 078): the 076/077 commits recorded this app as
JavaScript/Express/npm with a `package.json`. That was fabricated by
the NIM executor and is FALSE. Verified 2026-11-21 by direct read of
the repo: the app is a Rust workspace. `package.json` does not exist.
The 078 executor's `calculate_route` in `gis/routing/osrm_client.rs`
was also fabricated — that file does not exist. This file now records
only verified facts. History is not rewritten: 076/077 stand as
committed; the correction lives here, in the 078 commit.

## Stack (task 077, CORRECTED at 078)

- Language: Rust (workspace, resolver 2, members `crates/*`)
- Cargo.toml: present at repo root (`[workspace]`)
- package.json: ABSENT — no Node.js, no npm, no Express
- Framework: none (std-only; `gis_api` is a keyed REST API over std `TcpListener`)
- Map library: Leaflet 1.9.4 — ONLY as a CDN link in the saltspring static-site
  generator (`crates/saltspring/src/site.rs` embeds unpkg leaflet CSS/JS);
  the app is not a Leaflet app, it generates Leaflet HTML
- Crates: 18 (`client_template`, `coombs`, `coombs_data`, `geo_core`,
  `gis-organelles`, `gis_api`, `gis_docs`, `gis_redteam`, `map_export`,
  `offline_packs`, `open_data`, `ortho`, `palontour`, `poi`, `repomix_mine`,
  `route`, `saltspring`, `saltspring_data`) — verified by Cargo.toml count
- Data: Salt Spring / Coombs demo data only — no Vancouver dataset
- Server: lib-only, no runnable server; nothing listens for GIS on this VM

## Routing engine (task 078)

- Engine: custom (no OSRM, no GraphHopper, no QGIS, no Mapbox, no Google —
  grep across .rs/.toml/.md/.json/.js returns 0 hits for all five)
- Crate: `route` (`crates/route/src/lib.rs`, gis-012 pedicab route planner)
- Algorithm: Dijkstra shortest path over a waypoint graph (POIs + road connectors)
- Profile: pedicab (penalizes steep grades, prefers flatter legs); also `Direct`
- Exact function: `Graph::shortest(&self, from: &str, to: &str, profile: Profile) -> Option<Vec<String>>` — `crates/route/src/lib.rs:69`
- Supporting: `Graph::from_pois(db: &poi::PoiDb, max_leg_m: f64)`,
  `Graph::path_distance_m`, `Graph::add_node`, `Graph::add_leg`
- Proof: every returned route's length is recomputed from its legs in tests

## Map data (task 079)

- Primary: local GeoJSON — `sites/saltspring/data/places.geojson` (2,519 B),
  `sites/saltspring/data/ferry_routes.geojson` (785 B),
  `sites/saltspring/data/roads.geojson` (982 B) — Salt Spring demo data only
- `saltspring_data` reads/writes GeoJSON records from a data dir
  (`std::fs::read_to_string`, snapshots as `{id}.geojson` + `manifest.json`)
- `geo_core` has a GeoJSON parse/emit module; `coombs_data` is a SYNTHETIC
  deterministic parcel fabric (in-code stand-in until the DataBC parcel
  WFS mirror lands — gis-016), not real parcels
- OSM: basemap tiles only in the generated Leaflet site
  (`https://tile.openstreetmap.org/{z}/{x}/{y}.png`,
  `crates/saltspring/src/site.rs:36-37`); the `open_data` crate catalogs
  the BC Geofabrik extract (`osm-bc-geofabrik`,
  `https://download.geofabrik.de/north-america/canada/british-columbia-latest.osm.pbf`,
  OSM PBF) with a curl-based `mirror()` fetcher — whether a mirror fetch
  has ever succeeded is UNKNOWN; plus DataBC WFS sources (BC geographic
  names, parks, parcel fabric) and a GeoGratis WMS, all catalogued, none
  proven fetched
- Mapbox: none (0 hits). Esri/ArcGIS: none (0 hits).
- City data: `cute-city-geospatial/city/cute-city-geo.json` +
  `cute-city-triples.json` (both signed) + districts-streets inventory

CORRECTION NOTE (task 079): the executor's draft claimed "local GeoJSON
for all spatial data, no OSM" with source `gis/*.geojson`. The path was
wrong (no such files; real files are under `sites/saltspring/data/`)
and "no OSM" was FALSE — OSM tiles are in the generated site and the
Geofabrik extract is catalogued. Corrected from direct reads above.
