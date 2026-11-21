# Tricycle Zone Definitions

This document defines the routing constraints for the Tricycle GIS application. It distinguishes between zones accessible by tricycles and those restricted to cars (car-only). These definitions are based on simulation parameters for the GIS environment.

## Zone Classification Rules

1. **Tricycle-OK**: All residential side-streets, bike lanes, and designated low-traffic zones.
2. **Car-Only**: Major arterial roads, highways, and high-speed transit corridors where tricycle operation is prohibited or unsafe.

## Street Access Map

| Street/Zone Name | Access Level | Reason |
| :--- | :--- | :--- |
| Residential Loop A | Tricycle-OK | Low speed, residential |
| Residential Loop B | Tricycle-OK | Low speed, residential |
| Main Arterial Way | Car-Only | High speed, arterial |
| Industrial Bypass | Car-Only | High speed, heavy vehicle traffic |
| Community Path 1 | Tricycle-OK | Dedicated light vehicle path |
| Community Path 2 | Tricycle-OK | Dedicated light vehicle path |
| Central Expressway | Car-Only | Highway restriction |

## Simulation Hubs

The following hub locations are used for simulation routing and agent coordination.

| Hub Name | Latitude | Longitude | Hours of Operation |
| :--- | :--- | :--- | :--- |
| North Hub | 45.523062 | -122.676482 | 08:00 - 20:00 |
| South Hub | 45.516500 | -122.678000 | 08:00 - 20:00 |
| East Hub | 45.520000 | -122.660000 | 08:00 - 20:00 |
| West Hub | 45.520000 | -122.690000 | 08:00 - 20:00 |
| Central Hub | 45.521000 | -122.675000 | 24/7 |

## Simulation Constraints

- **Routing Engine**: The router must filter out 'Car-Only' segments when calculating paths for tricycle agents.
- **Validation**: Any path containing a 'Car-Only' segment for a tricycle agent must be flagged as INVALID.
- **Simulation Mode**: These constraints apply to all GIS simulation runs to ensure realistic movement patterns.
