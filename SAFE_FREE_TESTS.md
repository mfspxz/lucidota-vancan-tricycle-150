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

## Task 026 — tampered list + old sha
```text
DENY: SHA256 mismatch: expected dd2e046936974dcfa82787526a8b4c040318e3e367bb6e7fb87cdbdf08f1afaf, got f5775971ab8fdfac3ae9f4f5f5dd326a130dd1ba743ebd0eb3ed74e3f06d163b
exit=1
```
RESULT: DENY

## Task 027 — wrong signature
```text
DENY: signature verification failed: 
exit=1
```
RESULT: DENY

## Task 028 — protection FREE
```text
DENY: validation failed: 'FREE' is not one of ['NEVER_FREE', 'QUARANTINE_ONLY']

Failed validating 'enum' in schema['properties']['entries']['items']['properties']['protection']:
    {'description': 'Protection level: NEVER_FREE (cannot be moved to '
                    'quarantine) or QUARANTINE_ONLY (can be quarantined '
                    'but not hard-deleted). No FREE value exists in v2.',
     'enum': ['NEVER_FREE', 'QUARANTINE_ONLY'],
     'type': 'string'}

On instance['entries'][0]['protection']:
    'FREE'
exit=1
```
RESULT: DENY

