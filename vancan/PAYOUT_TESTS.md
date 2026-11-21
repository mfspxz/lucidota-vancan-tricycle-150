# Payout Tests & Rounding Logic

## Split Configuration
VANCAN_SPLIT = { canner: 69%, driver: 21%, vancan: 10% }

## Rounding Strategy
To avoid floating point errors and ensure the ledger always balances to the cent:
1. All shares are calculated using integer division (floor).
2. The `vancan` share is calculated as the residual: `Total - Canner - Driver`.
3. This ensures `Canner + Driver + VanCan == Total` is always true.

## Test Case: Task 043 (Single Can)
- **Input**: 10 cents (1 can)
- **Canner (69%)**: `floor(10 * 0.69)` = `floor(6.9)` = **6 cents**
- **Driver (21%)**: `floor(10 * 0.21)` = `floor(2.1)` = **2 cents**
- **VanCan (10% + residual)**: `10 - 6 - 2` = **2 cents**
- **Total**: 6 + 2 + 2 = **10 cents** (MATCH)
