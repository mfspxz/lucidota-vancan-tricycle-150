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

## Simulation Constraints

- **Routing Engine**: The router must filter out 'Car-Only' segments when calculating paths for tricycle agents.
- **Validation**: Any path containing a 'Car-Only' segment for a tricycle agent must be flagged as INVALID.
- **Simulation Mode**: These constraints apply to all GIS simulation runs to ensure realistic movement patterns.
