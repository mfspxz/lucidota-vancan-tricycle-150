/// This module implements a deterministic comparison between car and tricycle ETAs.
/// It calculates the difference and logs the results for each scenario.
/// 
/// All time measurements are in seconds.

#[derive(Debug, PartialEq)]
pub struct EtaComparison {
    pub scenario_id: u32,
    pub car_eta_sec: u32,
    pub tricycle_eta_sec: u32,
    pub difference_sec: i32,
}

/// Pure function to compare ETAs for a specific scenario.
/// Returns a Comparison result and a log string.
pub fn compare_etas(scenario_id: u32, car_eta: u32, tricycle_eta: u32) -> EtaComparison {
    let diff = (car_eta as i32) - (tricycle_eta as i32);
    
    EtaComparison {
        scenario_id,
        car_eta_sec: car_eta,
        tricycle_eta_sec: tricycle_eta,
        difference_sec: diff,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_eta_comparison_car_faster() {
        // Scenario: Car is faster (e.g. highway)
        let result = compare_etas(1, 300, 600);
        assert_eq!(result.scenario_id, 1);
        assert_eq!(result.car_eta_sec, 300);
        assert_eq!(result.tricycle_eta_sec, 600);
        assert_eq!(result.difference_sec, -300);
    }

    #[test]
    fn test_eta_comparison_tricycle_faster() {
        // Scenario: Tricycle is faster (e.g. narrow alley)
        let result = compare_etas(2, 1200, 600);
        assert_eq!(result.scenario_id, 2);
        assert_eq!(result.car_eta_sec, 1200);
        assert_eq!(result.tricycle_eta_sec, 600);
        assert_eq!(result.difference_sec, 600);
    }

    #[test]
    fn test_eta_comparison_equal() {
        let result = compare_etas(3, 450, 450);
        assert_eq!(result.difference_sec, 0);
    }
}
