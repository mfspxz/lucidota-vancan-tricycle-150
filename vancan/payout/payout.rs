/// Payout split logic for VanCan.
/// Config VANCAN_SPLIT = { canner: 69, driver: 21, vancan: 10 }
/// All calculations use integer cents. No floats.
/// Total redeemed must equal the sum of all splits.

#[derive(Debug, PartialEq, Eq)]
pub struct PayoutSplit {
    pub canner_cents: u64,
    pub driver_cents: u64,
    pub vancan_cents: u64,
    pub total_cents: u64,
}

/// Calculates the payout split based on the total redeemed deposit.
/// Distribution: 69% Canner, 21% Driver, 10% VanCan.
/// Remainder from integer division is allocated to the Canner to ensure
/// the total always sums to total_redeemed_cents.
pub fn split_payout(total_redeemed_cents: u64) -> PayoutSplit {
    let canner_cents = (total_redeemed_cents * 69) / 100;
    let driver_cents = (total_redeemed_cents * 21) / 100;
    let vancan_cents = (total_redeemed_cents * 10) / 100;

    // Calculate remainder to ensure sum is exact
    let current_sum = canner_cents + driver_cents + vancan_cents;
    let remainder = total_redeemed_cents.saturating_sub(current_sum);

    PayoutSplit {
        canner_cents: canner_cents + remainder,
        driver_cents,
        vancan_cents,
        total_cents: total_redeemed_cents,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_split_exact_hundred() {
        let result = split_payout(100);
        assert_eq!(result.canner_cents, 69);
        assert_eq!(result.driver_cents, 21);
        assert_eq!(result.vancan_cents, 10);
        assert_eq!(result.total_cents, 100);
    }

    #[test]
    fn test_split_with_remainder() {
        // 480 cents
        // Canner: 480 * 0.69 = 331.2 -> 331
        // Driver: 480 * 0.21 = 100.8 -> 100
        // VanCan: 480 * 0.10 = 48.0   -> 48
        // Sum: 331 + 100 + 48 = 479
        // Remainder: 1 (goes to canner)
        // Final: Canner 332, Driver 100, VanCan 48
        let result = split_payout(480);
        assert_eq!(result.canner_cents, 332);
        assert_eq!(result.driver_cents, 100);
        assert_eq!(result.vancan_cents, 48);
        assert_eq!(result.total_cents, 480);
    }

    #[test]
    fn test_split_zero() {
        let result = split_payout(0);
        assert_eq!(result.canner_cents, 0);
        assert_eq!(result.driver_cents, 0);
        assert_eq!(result.vancan_cents, 0);
        assert_eq!(result.total_cents, 0);
    }

    #[test]
    fn test_sum_integrity() {
        let inputs = [1, 10, 55, 123, 1000, 54321];
        for &amount in &inputs {
            let res = split_payout(amount);
            assert_eq!(
                res.canner_cents + res.driver_cents + res.vancan_cents,
                amount,
                "Sum must match total for amount {}",
                amount
            );
        }
    }
}
