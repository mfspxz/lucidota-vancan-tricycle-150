/// Payout logic for VanCan.
/// Config: VANCAN_SPLIT = { canner: 69, driver: 21, vancan: 10 }
/// Rules:
/// 1. Use integer cents only. No floats.
/// 2. Canner = floor(total * 69 / 100)
/// 3. Driver = floor(total * 21 / 100)
/// 4. VanCan = total - canner - driver (captures all remainders)
/// 5. Total must always sum to the redeemed amount (task 039:
///    check canner+driver+vancan == total, else DENY via Err).
///
/// DENY is encoded as `Err(PayoutError::SumMismatch)` — the
/// caller gets no Payout at all, never a wrong one.

#[derive(Debug, PartialEq, Eq)]
pub struct Payout {
    pub canner_cents: u64,
    pub driver_cents: u64,
    pub vancan_cents: u64,
    pub total_redeemed_cents: u64,
}

#[derive(Debug, PartialEq, Eq)]
pub enum PayoutError {
    SumMismatch,
}

/// Calculates payout based on VANCAN_SPLIT = { canner: 69, driver: 21, vancan: 10 }
/// Integer cents only. No floats.
pub fn split_payout(total_redeemed_cents: u64) -> Result<Payout, PayoutError> {
    // Use integer math: (amount * percentage) / 100
    // To ensure no cents are lost to rounding, we allocate the remainder to vancan
    let canner_cents = (total_redeemed_cents * 69) / 100;
    let driver_cents = (total_redeemed_cents * 21) / 100;
    let vancan_cents = total_redeemed_cents - canner_cents - driver_cents;

    let payout = Payout {
        canner_cents,
        driver_cents,
        vancan_cents,
        total_redeemed_cents,
    };

    // Task 039: Check canner + driver + vancan == total. If not, DENY.
    if payout.canner_cents + payout.driver_cents + payout.vancan_cents != payout.total_redeemed_cents {
        return Err(PayoutError::SumMismatch);
    }

    Ok(payout)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_split_payout_exact() {
        // 1000c: 690, 210, 100 (the canonical A2 case)
        let res = split_payout(1000).unwrap();
        assert_eq!(res.canner_cents, 690);
        assert_eq!(res.driver_cents, 210);
        assert_eq!(res.vancan_cents, 100);
        assert_eq!(res.total_redeemed_cents, 1000);
    }

    #[test]
    fn test_split_payout_standard() {
        // 480 cents: 69% = 331.2 -> 331, 21% = 100.8 -> 100, vancan = 480 - 331 - 100 = 49
        let res = split_payout(480).unwrap();
        assert_eq!(res.canner_cents, 331);
        assert_eq!(res.driver_cents, 100);
        assert_eq!(res.vancan_cents, 49);
        assert_eq!(res.canner_cents + res.driver_cents + res.vancan_cents, 480);
    }

    #[test]
    fn test_split_payout_zero() {
        let res = split_payout(0).unwrap();
        assert_eq!(res.canner_cents, 0);
        assert_eq!(res.driver_cents, 0);
        assert_eq!(res.vancan_cents, 0);
        assert_eq!(res.canner_cents + res.driver_cents + res.vancan_cents, 0);
    }

    #[test]
    fn test_split_payout_small() {
        // 10 cents: 69% = 6.9 -> 6, 21% = 2.1 -> 2, vancan = 10 - 6 - 2 = 2
        let res = split_payout(10).unwrap();
        assert_eq!(res.canner_cents, 6);
        assert_eq!(res.driver_cents, 2);
        assert_eq!(res.vancan_cents, 2);
        assert_eq!(res.canner_cents + res.driver_cents + res.vancan_cents, 10);
    }
}
