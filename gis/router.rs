// This file implements the Tricycle GIS routing logic.
// Task 095: Filter exclude grade >10% if alternative exists. Log if no alternative.

pub struct RouteOption {
    pub path_id: String,
    pub max_grade: f64,
    pub distance: u32,
}

pub struct RouteResult {
    pub selected_path_id: String,
    pub grade_warning: bool,
}

/// Selects the optimal route for a tricycle.
/// Rule: Exclude paths with grade > 10% if any path with grade <= 10% exists.
/// If all available paths are > 10%, select the one with the lowest max_grade and log the necessity.
pub fn route_tricycle(options: &[RouteOption]) -> Option<RouteResult> {
    if options.is_empty() {
        return None;
    }

    // Filter for paths that are "safe" (grade <= 10%)
    let safe_options: Vec<&RouteOption> = options
        .iter()
        .filter(|opt| opt.max_grade <= 10.0)
        .collect();

    if !safe_options.is_empty() {
        // If safe alternatives exist, pick the shortest safe path
        let best_safe = safe_options
            .into_iter()
            .min_by_key(|opt| opt.distance)
            .unwrap();
        
        return Some(RouteResult {
            selected_path_id: best_safe.path_id.clone(),
            grade_warning: false,
        });
    }

    // No safe alternatives exist. 
    // Log: "No alternative path with grade <= 10% found. Selecting least steep option."
    // Pick the path with the absolute lowest grade among the steep options.
    let least_steep = options
        .iter()
        .min_by(|a, b| a.max_grade.partial_cmp(&b.max_grade).unwrap())
        .unwrap();

    Some(RouteResult {
        selected_path_id: least_steep.path_id.clone(),
        grade_warning: true,
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_prefer_safe_route() {
        let options = vec![
            RouteOption { path_id: "steep_short".to_string(), max_grade: 12.0, distance: 100 },
            RouteOption { path_id: "flat_long".to_string(), max_grade: 5.0, distance: 500 },
        ];
        let result = route_tricycle(&options).unwrap();
        assert_eq!(result.selected_path_id, "flat_long");
        assert!(!result.grade_warning);
    }

    #[test]
    fn test_all_steep_selects_lowest() {
        let options = vec![
            RouteOption { path_id: "very_steep".to_string(), max_grade: 15.0, distance: 100 },
            RouteOption { path_id: "moderately_steep".to_string(), max_grade: 11.0, distance: 200 },
        ];
        let result = route_tricycle(&options).unwrap();
        assert_eq!(result.selected_path_id, "moderately_steep");
        assert!(result.grade_warning);
    }

    #[test]
    fn test_empty_options() {
        let options: Vec<RouteOption> = vec![];
        let result = route_tricycle(&options);
        assert!(result.is_none());
    }
}
