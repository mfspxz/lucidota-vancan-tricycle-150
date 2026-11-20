# SAFE_FREE_TESTS.md — driver-appended real test output

All output below was produced by driver/run-test.sh running the real
commands. No executor-pasted output is accepted.

## Task 014 — protection FREE rejected
```text
protection enum: ['NEVER_FREE', 'QUARANTINE_ONLY']
FREE in enum: False
verdict: DENY (FREE rejected)
```
RESULT: DENY

## Task 015 — class NEVER implies cost 9999
```text
schema rule check: class NEVER must imply rebuild_cost_min 9999
9999 mentions: 1
conditional present: yes
NEVER class present: yes
```
RESULT: DENY

## Task 015 (retry) — class NEVER implies cost 9999
```text
schema rule check: class NEVER must imply rebuild_cost_min 9999
9999 mentions: 2
conditional present: yes
NEVER class present: yes
```
RESULT: DENY

## Task 025 — valid list verifies
```text
ALLOW
exit=0
```
RESULT: ALLOW

