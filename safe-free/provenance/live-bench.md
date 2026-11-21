# Live Bench Provenance Documentation

## Bench Setup and Rebuildability
The "live bench" refers to the physical/virtual hardware environment used for real-time testing of the organelle factory. 

### Rebuildability Status
The live bench consists of specific hardware configurations and stateful environment setups that cannot be reproduced via a script or automated build command.

- **Rebuild Cost Class**: `NEVER`
- **Rebuild Command**: `NEVER`

### Inputs
- Hardware specifications (CPU, RAM, Disk).
- OS Image / Base Installation.
- Network configuration.
- Physical connectivity to target devices.

### Outputs
- Real-time telemetry.
- Hardware-in-the-loop (HIL) test results.
- Physical state changes on target devices.

## Provenance Tracking
Because the live bench is marked as `NEVER` for rebuilds, any data derived from it must be treated as a primary source of truth for that specific window of time, and cannot be regenerated. All results produced by the live bench must be recorded in the provenance ledger using `record_provenance.py` with the `rebuild-cmd` set to `NEVER`.
