/// Payout logic for VanCan.
/// Config VANCAN_SPLIT = { canner: 69, driver: 21, vancan: 10 }
/// All money handled in integer cents. No floats.

#[derive(Debug, PartialEq, Eq)]
pub struct Payout {
    pub canner_cents: i64,
    pub driver_cents: i64,
    pub vancan_cents: i64,
    pub total_redeemed: i64,
}

#[derive(Debug, PartialEq, Eq)]
pub enum PayoutError {
    InvalidCannerPercentage,
    NegativeAmount,
    SumMismatch,
}

/// split_payout calculates the distribution of redeemed deposits.
/// This function implements the deterministic payout rules.
/// 
/// Rule: Canner always receives exactly 69% of total redeemed.
/// Rule: Any negative payout result is a DENY.
/// Rule: Canner percent != 69 is a DENY (Oracle Gate).
pub fn split_payout(total_redeemed: i64, canner_pct: u8) -> Result<Payout, PayoutError> {
    // Oracle Gate: canner percent != 69 = DENY
    // This is a new pure function implementation, NOT the pt-oracle crate.
    if canner_pct != 69 {
        return Err(PayoutError::InvalidCannerPercentage);
    }

    if total_redeemed < 0 {
        return Err(PayoutError::NegativeAmount);
    }

    // Integer math for split: 69%, 21%, 10%
    // We calculate the canner share first, then driver, then vancan gets the remainder
    // to ensure the total always sums to total_redeemed exactly.
    
    let canner_cents = (total_redeemed * 69) / 100;
    let driver_cents = (total_redeemed * 21) / 100;
    let vancan_cents = total_redeemed - canner_cents - driver_cents;

    // Oracle Gate: Any payout negative = DENY
    if canner_cents < 0 || driver_cents < 0 || vancan_cents < 0 {
        return Err(PayoutError::NegativeAmount);
    }

    // Final audit: sum must equal total
    if canner_cents + driver_cents + vancan_cents != total_redeemed {
        return Err(PayoutError::SumMismatch);
    }

    Ok(Payout {
        canner_cents,
        driver_cents,
        vancan_cents,
        total_redeemed,
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_valid_payout() {
        // 480c * 0.69 = 331.2 -> 331c
        // 480c * 0.21 = 100.8 -> 100c
        // 480 - 331 - 100 = 49c
        let res = split_payout(480, 69).unwrap();
        assert_eq!(res.canner_cents, 331);
        assert_eq!(res.driver_cents, 100);
        assert_eq!(res.vancan_cents, 49);
        assert_eq!(res.total_redeemed, 480);
    }

    #[test]
    fn test_100x10c() {
        // Task 041: 100 x 10c = 1000c -> canner 690, driver 210, vancan 100
        let total = 100 * 10;
        let res = split_payout(total, 69).unwrap();
        assert_eq!(res.canner_cents, 690);
        assert_eq!(res.driver_cents, 210);
        assert_eq!(res.vancan_cents, 100);
        assert_eq!(res.total_redeemed, 1000);
    }

    #[test]
    fn test_invalid_percentage_gate() {
        // Canner percent != 69 must DENY
        let res = split_payout(1000, 70);
        assert_eq!(res, Err(PayoutError::InvalidCannerPercentage));
        
        let res2 = split_payout(1000, 68);
        assert_eq!(res2, Err(PayoutError::InvalidCannerPercentage));
    }

    #[test]
    fn test_negative_amount_gate() {
        // Negative total must DENY
        let res = split_payout(-100, 69);
        assert_eq!(res, Err(PayoutError::NegativeAmount));
    }

    #[test]
    #[test]
    fn test_zero_cans() {
        // Task 042: 0 cans -> 0,0,0. No crash.
        let total = 0 * 10;
        let res = split_payout(total, 69).unwrap();
        assert_eq!(res.canner_cents, 0);
        assert_eq!(res.driver_cents, 0);
        assert_eq!(res.vancan_cents, 0);
        assert_eq!(res.total_redeemed, 0);
    }

    fn test_zero_amount() {
        let res = split_payout(0, 69).unwrap();
        assert_eq!(res.canner_cents, 0);
        assert_eq!(res.driver_cents, 0);
        assert_eq!(res.vancan_cents, 0);
    }
}
