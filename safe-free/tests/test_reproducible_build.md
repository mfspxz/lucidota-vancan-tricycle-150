# Test: Reproducible Build Verification

This test verifies that the build process for the dummy target is reproducible. 
Reproducibility is required for provenance verification to prevent "silent" changes 
during rebuilds.

## Test Setup
- Target: Dummy project in `shared-target`
- Toolchain: Fixed version (as defined in provenance)
- Environment: `SOURCE_DATE_EPOCH` must be set to ensure timestamp consistency.

## Execution Steps
1. Clean build environment.
2. Run build command once: `make dummy`
3. Record hash of output: `sha256sum dummy_output > hash1.txt`
4. Clean build environment.
5. Run build command again: `make dummy`
6. Record hash of output: `sha256sum dummy_output > hash2.txt`
7. Compare `hash1.txt` and `hash2.txt`.

## Expected Result
The two hashes must be identical. If they differ, the build is not reproducible. 
Common causes include:
- Embedded timestamps (Fix: Use `SOURCE_DATE_EPOCH`).
- Non-deterministic compiler optimizations (Fix: Use `-frandom-seed`).
- Absolute paths in debug symbols (Fix: Use `-fdebug-prefix-map`).

## Test output (driver-appended)
