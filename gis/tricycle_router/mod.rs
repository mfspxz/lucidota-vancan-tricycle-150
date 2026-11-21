// Tricycle GIS Router Module
// This module handles the deterministic routing logic for Tricycle GIS.
// No VanCan code, no payout logic, and no external oracle crates.

pub mod router;
pub mod zones;

#[cfg(test)]
mod tests {
    use super::*;
    // Unit tests for routing logic will be implemented in router.rs
}
