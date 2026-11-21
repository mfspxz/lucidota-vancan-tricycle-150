/// Payout logic for VanCan.
/// Config: VANCAN_SPLIT = { canner: 69, driver: 21, vancan: 10 }
/// Rules:
/// 1. Use integer cents only. No floats.
/// 2. Canner = floor(total * 69 / 100)
/// 3. Driver = floor(total * 21 / 100)
/// 4. VanCan = total - canner - driver (captures all remainders)
/// 5. Total must always sum to the redeemed amount.

#[derive(Debug, PartialEq, Eq)]
pub struct Payout {
    pub canner_cents: u64,
    pub driver_cents: u64,
    pub vancan_cents: u64,
    pub total_cents: u64,
}

pub fn split_payout(total_cents: u64) -> Payout {
    let canner_cents = (total_cents * 69) / 100;
    let driver_cents = (total_cents * 21) / 100;
    let vancan_cents = total_cents - canner_cents - driver_cents;

    Payout {
        canner_cents,
        driver_cents,
        vancan_cents,
        total_cents,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_split_payout_exact() {
        // 1000c: 690, 210, 100
        let res = split_payout(1000);
        assert_eq!(res.canner_cents, 690);
        assert_eq!(res.driver_cents, 210);
        assert_eq!(res.vancan_cents, 100);
        assert_eq!(res.total_cents, 1000);
    }

    #[test]
    fn test_split_payout_with_remainders() {
        // 480c
        // canner: floor(480 * 69 / 100) = floor(331.2) = 331
        // driver: floor(480 * 21 / 100) = floor(100.8) = 100
        // vancan: 480 - 331 - 100 = 49
        let res = split_payout(480);
        assert_eq!(res.canner_cents, 331);
        assert_eq!(res.driver_cents, 100);
        assert_eq!(res.vancan_cents, 49);
        assert_eq!(res.total_cents, 480);
    }

    #[test]
    fn test_split_payout_small() {
        // 10c
        // canner: floor(6.9) = 6
        // driver: floor(2.1) = 2
        // vancan: 10 - 6 - 2 = 2
        let res = split_payout(10);
        assert_eq!(res.canner_cents, 6);
        assert_eq!(res.driver_cents, 2);
        assert_eq!(res.vancan_cents, 2);
        assert_eq!(res.total_cents, 10);
    }

    #[test]
    fn test_split_payout_zero() {
        let res = split_payout(0);
        assert_eq!(res.canner_cents, 0);
        assert_eq!(res.driver_cents, 0);
        assert_eq!(res.vancan_cents, 0);
        assert_eq!(res.total_cents, 0);
    }
}
