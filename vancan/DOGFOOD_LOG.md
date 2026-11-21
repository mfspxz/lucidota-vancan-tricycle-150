# VanCan Dogfood Log

This log tracks the simulation of lot processing, payout calculations, and gate results.
All entries today are SIMULATED.

## Log Template
| Date | Lot ID | SIMULATED | Estimated | Depot | Rejected | Total | Canner (69%) | Driver (21%) | VanCan (10%) | Breaks |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| YYYY-MM-DD | ID-000 | true | 0c | 0c | 0c | 0c | 0c | 0c | 0c | None |

## Entries

### SIM RUN 1 — Lot SIM-001 (2026-11-20)

**Task 057: lot created (SIMULATED).** 40 cans, 10 plastic, 0 glass = 50 items.
Estimated 500c (50 x 10c). Posted in the canner UI. No pickup initiated.

**Task 058: driver accept, pickup, depot receipt (all SIMULATED).**
State machine: LOT_POSTED -> DRIVER_ASSIGNED -> PICKED_UP ->
DEPOT_RECEIPT_ENTERED. Depot receipt entered: depot 48 items, rejected
2 items, total 480c. Payout via split_payout(480, 69):
- Total: 480c
- Canner (69%): floor(480 * 69 / 100) = 331c
- Driver (21%): floor(480 * 21 / 100) = 100c
- VanCan (remainder): 480 - 331 - 100 = 49c
- Sum: 331 + 100 + 49 = 480c. Canner payout verified at 331c.

| Date | Lot ID | SIMULATED | Estimated | Depot | Rejected | Total | Canner (69%) | Driver (21%) | VanCan (10%) | Breaks |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 2026-11-20 | SIM-001 | true | 500c | 480c | 2 items | 480c | 331c | 100c | 49c | None |
