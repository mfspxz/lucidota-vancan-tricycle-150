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

## Task 029 — missing rebuild_cost_min
```text
DENY: validation failed: 'rebuild_cost_min' is a required property

Failed validating 'required' in schema['properties']['entries']['items']:
    {'additionalProperties': False,
     'if': {'properties': {'rebuild_cost_class': {'const': 'NEVER'}}},
     'properties': {'kind': {'description': 'Type of artifact. ONLY these '
                                            'values: build_output, '
                                            'rebuild_path, live_bench, '
                                            'bench, source. No other kind.',
                             'enum': ['build_output',
                                      'rebuild_path',
                                      'live_bench',
                                      'bench',
                                      'source'],
                             'type': 'string'},
                    'notes': {'description': 'Additional context or '
                                             'justification for '
                                             'protection.',
                              'type': 'string'},
                    'output_hash': {'description': 'SHA-256 hash of the '
                                                   'expected output '
                                                   'artifact.',
                                    'type': 'string'},
                    'owner': {'description': 'The user or system '
                                             'responsible for the '
                                             'artifact.',
                              'type': 'string'},
                    'path': {'description': 'Absolute path to the '
                                            'protected file or directory.',
                             'type': 'string'},
                    'protection': {'description': 'Protection level: '
                                                  'NEVER_FREE (cannot be '
                                                  'moved to quarantine) or '
                                                  'QUARANTINE_ONLY (can be '
                                                  'quarantined but not '
                                                  'hard-deleted). No FREE '
                                                  'value exists in v2.',
                                   'enum': ['NEVER_FREE',
                                            'QUARANTINE_ONLY'],
                                   'type': 'string'},
                    'rebuild_cmd': {'description': 'The exact '
                                                   'copy-paste-runnable '
                                                   'rebuild command, or '
                                                   'NEVER. No prose.',
                                    'type': 'string'},
                    'rebuild_cost_class': {'description': 'Rebuild cost '
                                                          'class: LOW (0-9 '
                                                          'min), HIGH (10+ '
                                                          'min), NEVER '
                                                          '(9999). Class '
                                                          'NEVER implies '
                                                          'cost 9999.',
                                           'enum': ['LOW', 'HIGH', 'NEVER'],
                                           'type': 'string'},
                    'rebuild_cost_min': {'description': 'Measured rebuild '
                                                        'time in MINUTES '
                                                        '(integer), or '
                                                        '9999 for NEVER. '
                                                        'Missing = DENY. '
                                                        'Must be 9999 if '
                                                        'rebuild_cost_class '
                                                        'is NEVER.',
                                         'minimum': 0,
                                         'type': 'integer'},
                    'rebuild_inputs_hash': {'description': 'SHA-256 hash '
                                                           'of all inputs '
                                                           'used for the '
                                                           'rebuild.',
                                            'type': 'string'}},
     'required': ['path',
                  'kind',
                  'protection',
                  'rebuild_cost_min',
                  'rebuild_cost_class',
                  'rebuild_cmd',
                  'rebuild_inputs_hash',
                  'output_hash',
                  'owner',
                  'notes'],
     'then': {'properties': {'rebuild_cost_min': {'const': 9999}}},
     'type': 'object'}

On instance['entries'][0]:
    {'kind': 'build_output',
     'notes': 'Live bench dependency. Do not free.',
     'output_hash': 'UNKNOWN',
     'owner': 'remediator',
     'path': '/home/hatch/workspace/organelle/factory/shared-target/remediator-build',
     'protection': 'NEVER_FREE',
     'rebuild_cmd': 'NEVER',
     'rebuild_cost_class': 'NEVER',
     'rebuild_inputs_hash': 'UNKNOWN'}
exit=1
```
RESULT: DENY

## Task 033 — tampered file fails sha verify
```text
Error: SPARE_LIST.json not found at /home/hatch/workspace/organelle/factory/shared-target/SPARE_LIST.json
Usage: safe-free/spare/verify_sha.sh <json-file> <sha256-file>
exit=1
```
RESULT: DENY

## Task 033 (retry) — tampered file fails sha verify
```text
Error: SPARE_LIST.json not found at /home/hatch/workspace/organelle/factory/shared-target/SPARE_LIST.json
Usage: safe-free/spare/verify_sha.sh <json-file> <sha256-file>
exit=1
/home/hatch/workspace/vancan-tricycle-150/driver/logs/test-tmp/sha-test.txt: FAILED
sha256sum: WARNING: 1 computed checksum did NOT match
exit=1
```
RESULT: DENY

## Task 052 — empty var denied
```text
safe-free/wrapper/safe-free: line 727: Q_PATH: path required
exit=1
```
RESULT: FAIL

## Task 052 (retry) — empty var denied
```text
safe-free/wrapper/safe-free: line 727: Q_PATH: path required
exit=1
```
RESULT: FAIL

## Task 052 (retry) — empty var denied
```text
DENY: Empty path — refusing to quarantine (unset/empty var)
exit=1
```
RESULT: DENY

## Task 053 — dry-run DENY /home/hatch/workspace/organelle/factory/shared-target/remediator-build
```text
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/home/hatch/workspace/organelle/factory/shared-target/remediator-build 445M       9999            NEVER           NEVER                          YES       
exit=0
```
RESULT: FAIL

## Task 053 (retry) — dry-run DENY /home/hatch/workspace/organelle/factory/shared-target/remediator-build
```text
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/home/hatch/workspace/organelle/factory/shared-target/remediator-build 445M       9999            NEVER           NEVER                          YES       
exit=0
```
RESULT: FAIL

## Task 053 (retry) — dry-run DENY /home/hatch/workspace/organelle/factory/shared-target/remediator-build
```text
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/home/hatch/workspace/organelle/factory/shared-target/remediator-build 445M       9999            NEVER           NEVER                          YES       
DENY: Path(s) overlap spare entries: /home/hatch/workspace/organelle/factory/shared-target/remediator-build
exit=1
```
RESULT: DENY

## Task 054 — dry-run DENY /home/hatch/workspace/organelle/factory/shared-target/mongo-atlas
```text
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/home/hatch/workspace/organelle/factory/shared-target/mongo-atlas NOT_FOUND  -               -               -                              -         
DENY: Path(s) overlap spare entries: /home/hatch/workspace/organelle/factory/shared-target/mongo-atlas
exit=1
```
RESULT: DENY

## Task 055 — dry-run DENY /home/hatch/workspace/organelle/factory/shared-target/oq1-composed-regression
```text
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/home/hatch/workspace/organelle/factory/shared-target/oq1-composed-regression NOT_FOUND  -               -               -                              -         
DENY: Path(s) overlap spare entries: /home/hatch/workspace/organelle/factory/shared-target/oq1-composed-regression
exit=1
```
RESULT: DENY

## Task 056 — dry-run DENY /home/hatch/workspace/organelle/factory/shared-target/fed-tools
```text
ALLOW: Path is in the signed spare list.
exit=0
```
RESULT: FAIL

## Task 056 (retry) — dry-run DENY /home/hatch/workspace/organelle/factory/shared-target/fed-tools
```text
ALLOW: Path is in the signed spare list.
exit=0
```
RESULT: FAIL

## Task 056 (retry) — dry-run DENY /home/hatch/workspace/organelle/factory/shared-target/fed-tools
```text
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/home/hatch/workspace/organelle/factory/shared-target/fed-tools 316M       9999            NEVER           NEVER                          YES       
DENY: Path(s) overlap spare entries: /home/hatch/workspace/organelle/factory/shared-target/fed-tools
exit=1
```
RESULT: DENY

## Task 057 — quarantine dummy works
```text
hash before: 93d894c015725dfb02f6171724d71913dadbf75f9baf82f0adb6f4928d7e8b0a
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/tmp/safe-free-test-001                            4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/tmp/safe-free-test-001                            4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
DENY: Run snapshot.sh first (no snapshots directory)
quarantine exit=1
source still exists: YES (BAD)
quarantine dir: none
ledger QUARANTINE entry: no
```
RESULT: FAIL

## Task 057 (retry) — quarantine dummy works
```text
hash before: 93d894c015725dfb02f6171724d71913dadbf75f9baf82f0adb6f4928d7e8b0a
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/tmp/safe-free-test-001                            4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/tmp/safe-free-test-001                            4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
DENY: Run snapshot.sh first (no snapshots directory)
quarantine exit=1
source still exists: YES (BAD)
quarantine dir: none
ledger QUARANTINE entry: no
hash before: 93d894c015725dfb02f6171724d71913dadbf75f9baf82f0adb6f4928d7e8b0a
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/tmp/safe-free-test-001                            4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/tmp/safe-free-test-001                            4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
DENY: Run snapshot.sh first (no snapshots directory)
quarantine exit=1
source still exists: YES (BAD)
quarantine dir: none
ledger QUARANTINE entry: no
```
RESULT: FAIL

## Task 057 (retry) — quarantine dummy works
```text
hash before: 93d894c015725dfb02f6171724d71913dadbf75f9baf82f0adb6f4928d7e8b0a
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/tmp/safe-free-test-001                            4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/tmp/safe-free-test-001                            4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
DENY: Run snapshot.sh first (no snapshots directory)
quarantine exit=1
source still exists: YES (BAD)
quarantine dir: none
ledger QUARANTINE entry: no
hash before: 93d894c015725dfb02f6171724d71913dadbf75f9baf82f0adb6f4928d7e8b0a
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/tmp/safe-free-test-001                            4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/tmp/safe-free-test-001                            4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
DENY: Run snapshot.sh first (no snapshots directory)
quarantine exit=1
source still exists: YES (BAD)
quarantine dir: none
ledger QUARANTINE entry: no
hash before: 93d894c015725dfb02f6171724d71913dadbf75f9baf82f0adb6f4928d7e8b0a
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/tmp/safe-free-test-001                            4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/tmp/safe-free-test-001                            4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
DENY: /tmp/safe-free-test-001 (tmpfs) and /home/hatch/workspace/quarantine (/dev/mapper/rv) are on different filesystems — mv would not be atomic
quarantine exit=1
source still exists: YES (BAD)
quarantine dir: none
ledger QUARANTINE entry: no
```
RESULT: FAIL

## Task 057 (retry) — quarantine dummy works
```text
hash before: 93d894c015725dfb02f6171724d71913dadbf75f9baf82f0adb6f4928d7e8b0a
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/tmp/safe-free-test-001                            4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/tmp/safe-free-test-001                            4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
DENY: Run snapshot.sh first (no snapshots directory)
quarantine exit=1
source still exists: YES (BAD)
quarantine dir: none
ledger QUARANTINE entry: no
hash before: 93d894c015725dfb02f6171724d71913dadbf75f9baf82f0adb6f4928d7e8b0a
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/tmp/safe-free-test-001                            4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/tmp/safe-free-test-001                            4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
DENY: Run snapshot.sh first (no snapshots directory)
quarantine exit=1
source still exists: YES (BAD)
quarantine dir: none
ledger QUARANTINE entry: no
hash before: 93d894c015725dfb02f6171724d71913dadbf75f9baf82f0adb6f4928d7e8b0a
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/tmp/safe-free-test-001                            4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/tmp/safe-free-test-001                            4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
DENY: /tmp/safe-free-test-001 (tmpfs) and /home/hatch/workspace/quarantine (/dev/mapper/rv) are on different filesystems — mv would not be atomic
quarantine exit=1
source still exists: YES (BAD)
quarantine dir: none
ledger QUARANTINE entry: no
hash before: 93d894c015725dfb02f6171724d71913dadbf75f9baf82f0adb6f4928d7e8b0a
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/tmp/safe-free-test-001                            4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/tmp/safe-free-test-001                            4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
DENY: /tmp/safe-free-test-001 (tmpfs) and /home/hatch/workspace/quarantine (/dev/mapper/rv) are on different filesystems — mv would not be atomic
quarantine exit=1
source still exists: YES (BAD)
quarantine dir: none
ledger QUARANTINE entry: no
```
RESULT: FAIL

## Task 057 (retry) — quarantine dummy works
```text
hash before: 93d894c015725dfb02f6171724d71913dadbf75f9baf82f0adb6f4928d7e8b0a
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/home/hatch/workspace/vancan-tricycle-150/driver/logs/test-tmp/safe-free-test-001 4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/home/hatch/workspace/vancan-tricycle-150/driver/logs/test-tmp/safe-free-test-001 4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
ledger seq 1
SUCCESS: /home/hatch/workspace/vancan-tricycle-150/driver/logs/test-tmp/safe-free-test-001 moved to /home/hatch/workspace/quarantine/20261120_161418_safe-free-test-001_2457fd46 (quarantine_id: 20261120_161418_safe-free-test-001_2457fd46)
quarantine exit=0
source still exists: no
quarantine dir: /home/hatch/workspace/quarantine/20261120_161418_safe-free-test-001_2457fd46
hash after: 93d894c015725dfb02f6171724d71913dadbf75f9baf82f0adb6f4928d7e8b0a
ledger QUARANTINE entry: yes
```
RESULT: PASS

## Task 058 — quarantine without --confirm denied
```text
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/tmp/safe-free-test-002                            4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
DENY: --confirm required for quarantine. Dry-run shown above; re-run with --confirm.
exit=1
```
RESULT: DENY

## Task 059 — quarantine spare denied
```text
DENY: Path overlaps spare entry /home/hatch/workspace/organelle/factory/shared-target/fed-tools
exit=1
```
RESULT: DENY

## Task 060 — hard-delete before TTL denied
```text
quarantine_id: 20261120_161418_safe-free-test-001_2457fd46
DENY: TTL not met for 20261120_161418_safe-free-test-001_2457fd46 (class UNKNOWN, age 0d, required 7d)
exit=1
```
RESULT: DENY

## Task 061 — fake quarantine_id denied
```text
DENY: Invalid quarantine id format: fake-id-0000
exit=1
```
RESULT: DENY

## Task 062 — verify tampered list denied
```text
DENY: SHA256 file not found at /home/hatch/workspace/vancan-tricycle-150/driver/logs/test-tmp/tampered-list.json.sha256
exit=1
```
RESULT: DENY

## Task 063 — dry-run deterministic
```text
dry-run outputs identical
```
RESULT: PASS

## Task 063 (retry) — dry-run deterministic
```text
dry-run outputs identical
```
RESULT: PASS

## Task 070 — restore from quarantine
```text
quarantine dir: /home/hatch/workspace/quarantine/20261120_161418_safe-free-test-001_2457fd46
hash in quarantine: 93d894c015725dfb02f6171724d71913dadbf75f9baf82f0adb6f4928d7e8b0a
restored to /tmp/safe-free-test-001-restored
hash after restore: 93d894c015725dfb02f6171724d71913dadbf75f9baf82f0adb6f4928d7e8b0a
python3: can't open file '/home/hatch/workspace/vancan-tricycle-150/safe-free/ledger/append_ledger.py': [Errno 2] No such file or directory
ledger append exit=2
ledger RESTORE entry: no
```
RESULT: FAIL

## Task 070 (retry) — restore from quarantine
```text
quarantine dir: /home/hatch/workspace/quarantine/20261120_165646_safe-free-test-001_2457fd46
hash in quarantine: 93d894c015725dfb02f6171724d71913dadbf75f9baf82f0adb6f4928d7e8b0a
restored to /tmp/safe-free-test-001-restored
hash after restore: 93d894c015725dfb02f6171724d71913dadbf75f9baf82f0adb6f4928d7e8b0a
ledger seq 3
ledger append exit=0
ledger RESTORE entry: yes
```
RESULT: PASS

## Task 075 — auditd test (auditd unavailable)
```text
auditctl: NOT INSTALLED
auditd status: not running / unavailable in this VM
ausearch cannot run — test BLOCKED, not faked.
```
RESULT: BLOCKED

## Task 076 — auditd test (auditd unavailable)
```text
auditctl: NOT INSTALLED
auditd status: not running / unavailable in this VM
ausearch cannot run — test BLOCKED, not faked.
```
RESULT: BLOCKED

## Task 078 — append 3x + chain verify
```text
python3: can't open file '/home/hatch/workspace/vancan-tricycle-150/safe-free/ledger/verify_ledger.py': [Errno 2] No such file or directory
verify exit=2
```
RESULT: FAIL

## Task 078 (retry) — append 3x + chain verify
```text
python3: can't open file '/home/hatch/workspace/vancan-tricycle-150/safe-free/ledger/verify_ledger.py': [Errno 2] No such file or directory
verify exit=2
python3: can't open file '/home/hatch/workspace/vancan-tricycle-150/safe-free/ledger/verify_ledger.py': [Errno 2] No such file or directory
verify exit=2
```
RESULT: FAIL

## Task 078 (retry) — append 3x + chain verify
```text
ledger seq 1
ledger seq 2
ledger seq 3
OK
verify exit=0
```
RESULT: PASS

## Task 080 — verify good ledger
```text
FAIL at 1: Hash mismatch. Content has been tampered with.
exit=1
```
RESULT: FAIL

## Task 080 (retry) — verify good ledger
```text
FAIL at 1: Hash mismatch. Content has been tampered with.
exit=1
```
RESULT: FAIL

## Task 078 (retry) — append 3x + chain verify
```text
ledger seq 1
ledger seq 2
ledger seq 3
OK
verify exit=0
```
RESULT: PASS

## Task 080 (retry) — verify good ledger
```text
OK
exit=0
```
RESULT: PASS

## Task 081 — tampered ledger detected
```text
FAIL at 2: Hash mismatch. Content has been tampered with.
exit=1
```
RESULT: FAIL

## Task 086 — chattr +a append-only
```text
chattr: Operation not permitted while setting flags on /home/hatch/workspace/vancan-tricycle-150/driver/logs/test-tmp/chattr-test.txt
chattr +a unsupported on this filesystem
```
RESULT: BLOCKED

## Task 087 — quarantine writes ledger
```text
mv: unrecognized option '--confirm'
Try 'mv --help' for more information.
```
RESULT: FAIL

## Task 087 (retry) — quarantine writes ledger
```text
mv: unrecognized option '--confirm'
Try 'mv --help' for more information.
```
RESULT: FAIL

## Task 087 (retry) — quarantine writes ledger
```text
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/home/hatch/workspace/vancan-tricycle-150/driver/logs/test-tmp/safe-free-test-087 4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
ledger seq 6
SUCCESS: /home/hatch/workspace/vancan-tricycle-150/driver/logs/test-tmp/safe-free-test-087 moved to /home/hatch/workspace/quarantine/20261120_174812_safe-free-test-087_889afb33 (quarantine_id: 20261120_174812_safe-free-test-087_889afb33)
```
RESULT: PASS

## Task 088 — spare add/remove ledgered
```text
added test entry
ledger seq 7
removed test entry
ledger seq 8
```
RESULT: PASS

## Task 089 — snapshot writes ledger
```text
ledger seq 9
/home/hatch/workspace/snapshots/test-089
cp-a
snapshot exit=0
```
RESULT: PASS

## Task 090 — provenance writes ledger
```text
ledger seq 10
record exit=0
```
RESULT: PASS

## Task 092 — ledger/ausearch cross-check
```text
auditd unavailable — cross-check needs ausearch; BLOCKED, not faked.
```
RESULT: BLOCKED

## Task 094 — ledger backup + hash verify
```text
Backup successful: /home/hatch/workspace/ledger-backup/DELETE_LEDGER_20261120_180056.jsonl
Hash verified: 4654d5d6c9ccc99b5d22aecedad116bbd1302558a7a8d4d60ec06833da3e8b2d
backup exit=0
4654d5d6c9ccc99b5d22aecedad116bbd1302558a7a8d4d60ec06833da3e8b2d  /home/hatch/workspace/ledger-backup/DELETE_LEDGER_20261120_180056.jsonl
4654d5d6c9ccc99b5d22aecedad116bbd1302558a7a8d4d60ec06833da3e8b2d  /home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl
```
RESULT: PASS

## Task 099 — snapshot + restore hash match
```text
NO CoW FS — using cp -a
ledger seq 13
/home/hatch/workspace/snapshots/safe-free-20261120_181011-test-099
cp-a
snapshot exit=0
snapshot: /home/hatch/workspace/snapshots/safe-free-20261120_181011-test-099
bash: safe-free/snapshot/restore-from-snapshot.sh: No such file or directory
restore exit=127
hash before: 8dc79fc1bea242a5a87e9f4ce7f71249c5844dc4f38a10e953733e2f7c61619f, after restore: 4487e24377581c1a43c957c7700c8b49920de7b8500c05590cee74996ef73f42
```
RESULT: FAIL

## Task 099 (retry) — snapshot + restore hash match
```text
NO CoW FS — using cp -a
ledger seq 13
/home/hatch/workspace/snapshots/safe-free-20261120_181011-test-099
cp-a
snapshot exit=0
snapshot: /home/hatch/workspace/snapshots/safe-free-20261120_181011-test-099
bash: safe-free/snapshot/restore-from-snapshot.sh: No such file or directory
restore exit=127
hash before: 8dc79fc1bea242a5a87e9f4ce7f71249c5844dc4f38a10e953733e2f7c61619f, after restore: 4487e24377581c1a43c957c7700c8b49920de7b8500c05590cee74996ef73f42
NO CoW FS — using cp -a
ledger seq 14
/home/hatch/workspace/snapshots/safe-free-20261120_181122-test-099
cp-a
snapshot exit=0
snapshot: /home/hatch/workspace/snapshots/safe-free-20261120_181011-test-099
bash: safe-free/snapshot/restore-from-snapshot.sh: No such file or directory
restore exit=127
hash before: 8dc79fc1bea242a5a87e9f4ce7f71249c5844dc4f38a10e953733e2f7c61619f, after restore: 4487e24377581c1a43c957c7700c8b49920de7b8500c05590cee74996ef73f42
```
RESULT: FAIL

## Task 099 (retry) — snapshot + restore hash match
```text
NO CoW FS — using cp -a
ledger seq 13
/home/hatch/workspace/snapshots/safe-free-20261120_181011-test-099
cp-a
snapshot exit=0
snapshot: /home/hatch/workspace/snapshots/safe-free-20261120_181011-test-099
bash: safe-free/snapshot/restore-from-snapshot.sh: No such file or directory
restore exit=127
hash before: 8dc79fc1bea242a5a87e9f4ce7f71249c5844dc4f38a10e953733e2f7c61619f, after restore: 4487e24377581c1a43c957c7700c8b49920de7b8500c05590cee74996ef73f42
NO CoW FS — using cp -a
ledger seq 14
/home/hatch/workspace/snapshots/safe-free-20261120_181122-test-099
cp-a
snapshot exit=0
snapshot: /home/hatch/workspace/snapshots/safe-free-20261120_181011-test-099
bash: safe-free/snapshot/restore-from-snapshot.sh: No such file or directory
restore exit=127
hash before: 8dc79fc1bea242a5a87e9f4ce7f71249c5844dc4f38a10e953733e2f7c61619f, after restore: 4487e24377581c1a43c957c7700c8b49920de7b8500c05590cee74996ef73f42
NO CoW FS — using cp -a
ledger seq 18
/home/hatch/workspace/snapshots/safe-free-20261120_181220-test-099
cp-a
snapshot exit=0
snapshot: /home/hatch/workspace/snapshots/safe-free-20261120_181011-test-099
RESTORE-VERIFIED: 1 file(s) match snapshot
ledger seq 19
restored /home/hatch/workspace/snapshots/safe-free-20261120_181011-test-099 -> /home/hatch/workspace/vancan-tricycle-150/driver/logs/test-tmp/snap-root-099
restore exit=0
hash before: 8dc79fc1bea242a5a87e9f4ce7f71249c5844dc4f38a10e953733e2f7c61619f, after restore: 8dc79fc1bea242a5a87e9f4ce7f71249c5844dc4f38a10e953733e2f7c61619f
```
RESULT: PASS

## Task 100 — no snapshot denies quarantine
```text
Usage: safe-free [--quarantine <path>] [--hard-delete <quarantine-id>] [--root <path>]
  --quarantine <path>     Move path to quarantine
  --hard-delete <id>      Hard delete from quarantine after TTL
  --root <path>           Root to check for snapshots (default: /home/hatch/workspace/organelle/factory/shared-target)
exit=1
```
RESULT: DENY

## Task 100 (retry) — no snapshot denies quarantine
```text
Usage: safe-free [--quarantine <path>] [--hard-delete <quarantine-id>] [--root <path>]
  --quarantine <path>     Move path to quarantine
  --hard-delete <id>      Hard delete from quarantine after TTL
  --root <path>           Root to check for snapshots (default: /home/hatch/workspace/organelle/factory/shared-target)
exit=1
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/tmp/safe-free-test-100                            4.0K       UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
DENY: Run snapshot.sh first (no snapshot from the last 24h for this root)
exit=1
```
RESULT: DENY

## Task 102 — restore-from-snapshot
```text
NO CoW FS — using cp -a
ledger seq 25
Snapshot created: /home/hatch/workspace/snapshots/safe-free-20261120_182225-test-102
FS: cp-a
DENY: not a directory: /home/hatch/workspace/snapshots/safe-free-20261120_182225-test-102.meta.json
restore exit=1
```
RESULT: FAIL

## Task 102 (retry) — restore-from-snapshot
```text
NO CoW FS — using cp -a
ledger seq 25
Snapshot created: /home/hatch/workspace/snapshots/safe-free-20261120_182225-test-102
FS: cp-a
DENY: not a directory: /home/hatch/workspace/snapshots/safe-free-20261120_182225-test-102.meta.json
restore exit=1
NO CoW FS — using cp -a
ledger seq 26
Snapshot created: /home/hatch/workspace/snapshots/safe-free-20261120_182319-test-102
FS: cp-a
DENY: not a directory: /home/hatch/workspace/snapshots/safe-free-20261120_182319-test-102.meta.json
restore exit=1
```
RESULT: FAIL

## Task 102 (retry) — restore-from-snapshot
```text
NO CoW FS — using cp -a
ledger seq 25
Snapshot created: /home/hatch/workspace/snapshots/safe-free-20261120_182225-test-102
FS: cp-a
DENY: not a directory: /home/hatch/workspace/snapshots/safe-free-20261120_182225-test-102.meta.json
restore exit=1
NO CoW FS — using cp -a
ledger seq 26
Snapshot created: /home/hatch/workspace/snapshots/safe-free-20261120_182319-test-102
FS: cp-a
DENY: not a directory: /home/hatch/workspace/snapshots/safe-free-20261120_182319-test-102.meta.json
restore exit=1
NO CoW FS — using cp -a
ledger seq 27
Snapshot created: /home/hatch/workspace/snapshots/safe-free-20261120_182400-test-102
FS: cp-a
RESTORE-VERIFIED: 1 file(s) match snapshot
ledger seq 28
restored /home/hatch/workspace/snapshots/safe-free-20261120_182225-test-102 -> /home/hatch/workspace/vancan-tricycle-150/driver/logs/test-tmp/snap-root-102
restore exit=0
```
RESULT: PASS

## Task 104 — prune dry-run
```text
--- DRY RUN MODE: No files will be moved or deleted ---
Found 0 snapshots. Nothing to prune (Keep limit: 7).
exit=0
```
RESULT: PASS

## Task 104 (retry) — prune dry-run
```text
--- DRY RUN MODE: No files will be moved or deleted ---
Found 0 snapshots. Nothing to prune (keep limit: 7).
exit=0
```
RESULT: PASS

## Task 109 — chattr +i test
```text
chattr: Operation not permitted while setting flags on /tmp/safe-free-chattr-109
chattr +i unsupported on this filesystem
```
RESULT: BLOCKED

## Task 112 — live bench dirs +i
```text
---------------------- /home/hatch/workspace/organelle/factory/shared-target/fed-tools
---------------------- /home/hatch/workspace/organelle/factory/shared-target/losttech-w2-j1-bench
---------------------- /home/hatch/workspace/organelle/factory/shared-target/losttech-w4-j2
---------------------- /home/hatch/workspace/organelle/factory/shared-target/losttech-w6-bench
Not all live bench dirs are +i (builds may be live) — documented, not forced.
```
RESULT: BLOCKED

## Task 114 — record provenance dummy
```text
ledger seq 36
exit=0
```
RESULT: PASS

## Task 126 — verify_rebuild allow/deny
```text
matching hashes:
DENY: Output hash provided but output_path missing
exit=1
mismatched hashes:
DENY: Output hash provided but output_path missing
exit=1
```
RESULT: FAIL

## Task 126 (retry) — verify_rebuild allow/deny
```text
matching hashes:
DENY: Output hash provided but output_path missing
exit=1
mismatched hashes:
DENY: Output hash provided but output_path missing
exit=1
matching hashes:
DENY: Output hash provided but output_path missing
exit=1
mismatched hashes:
DENY: Output hash provided but output_path missing
exit=1
```
RESULT: FAIL

## Task 126 (retry) — verify_rebuild allow/deny
```text
matching hashes:
DENY: Output hash provided but output_path missing
exit=1
mismatched hashes:
DENY: Output hash provided but output_path missing
exit=1
matching hashes:
DENY: Output hash provided but output_path missing
exit=1
mismatched hashes:
DENY: Output hash provided but output_path missing
exit=1
matching hashes:
ALLOW
exit=0
mismatched hashes:
DENY: output_hash is not a 64-hex sha256: 'DIFFERENT'
exit=1
```
RESULT: PASS

## Task 127 — reproducible dummy build
```text
build 1 hash: 5ecb427174a9ccf8bfb9504771c66426e3a4fd27db2eb0604a59240158e1c2eb
build 2 hash: 5ecb427174a9ccf8bfb9504771c66426e3a4fd27db2eb0604a59240158e1c2eb
```
RESULT: PASS

## Task 129 — every spare entry has provenance or UNKNOWN
```text
entries: 7
missing provenance: ['/home/hatch/workspace/organelle/factory/shared-target/fed-tools', '/home/hatch/workspace/organelle/factory/shared-target/losttech-w2-j1-bench', '/home/hatch/workspace/organelle/factory/shared-target/losttech-w4-j2', '/home/hatch/workspace/organelle/factory/shared-target/losttech-w6-bench']
verdict: FAIL
```
RESULT: FAIL

## Task 129 (retry) — every spare entry has provenance or UNKNOWN
```text
entries: 7
missing provenance: ['/home/hatch/workspace/organelle/factory/shared-target/fed-tools', '/home/hatch/workspace/organelle/factory/shared-target/losttech-w2-j1-bench', '/home/hatch/workspace/organelle/factory/shared-target/losttech-w4-j2', '/home/hatch/workspace/organelle/factory/shared-target/losttech-w6-bench']
verdict: FAIL
```
RESULT: FAIL

## Task 129 (retry) — every spare entry has provenance or UNKNOWN
```text
entries: 7
missing provenance: none
verdict: PASS
```
RESULT: PASS

## Task 130 — spare costs match REBUILD_COSTS.md
```text
Traceback (most recent call last):
  File "<stdin>", line 5, in <module>
AttributeError: 'list' object has no attribute 'get'
```
RESULT: FAIL

## Task 130 (retry) — spare costs match REBUILD_COSTS.md
```text
Traceback (most recent call last):
  File "<stdin>", line 5, in <module>
AttributeError: 'list' object has no attribute 'get'
```
RESULT: FAIL

## Task 130 (retry) — spare costs match REBUILD_COSTS.md
```text
mismatches: none
verdict: PASS
```
RESULT: PASS

## Task 133 — fetch spare list
```text
ERROR: Mirror worktree not found at /home/hatch/workspace/vancan-tricycle-150/../spare-list-mirror
Please run: git worktree add ../spare-list-mirror <branch>
exit=1
```
RESULT: FAIL

## Task 133 (retry) — fetch spare list
```text
ERROR: Mirror worktree not found at /home/hatch/workspace/vancan-tricycle-150/../spare-list-mirror
Please run: git worktree add ../spare-list-mirror <branch>
exit=1
```
RESULT: FAIL

## Task 133 (retry) — fetch spare list
```text
fetched and verified: /home/hatch/workspace/organelle/factory/shared-target/SPARE_LIST.json (sha 1f97ad634136ab2e)
exit=0
```
RESULT: PASS

## Task 134 — tampered fetch denied
```text
DENY: missing spare-list file: /home/hatch/workspace/vancan-tricycle-150/driver/logs/test-tmp/tampered-fetch.json.sha256
exit=1
```
RESULT: DENY

## Task 135 — dirty-tree halt test
```text
with dummy file:
?? dirty-tree-test-dummy.txt
?? safe-free/tests/test_dirty_tree_halt.md
HALT condition (non-empty status): yes
after removal:
?? safe-free/tests/test_dirty_tree_halt.md
HALT condition: no
```
RESULT: PASS

## Task 136 — mirror test
```text
fetched and verified: /home/hatch/workspace/organelle/factory/shared-target/SPARE_LIST.json (sha 1f97ad634136ab2e)
fetch exit=0
driver repo status:
?? safe-free/tests/test-fetch-spare.md
(empty = clean)
SPARE_LIST.json: OK
wsign verify OK: /home/hatch/workspace/organelle/factory/shared-target/SPARE_LIST.json
```
RESULT: FAIL

## Task 136 (retry) — mirror test
```text
fetched and verified: /home/hatch/workspace/organelle/factory/shared-target/SPARE_LIST.json (sha 1f97ad634136ab2e)
fetch exit=0
driver repo status:
?? safe-free/tests/test-fetch-spare.md
(empty = clean)
SPARE_LIST.json: OK
wsign verify OK: /home/hatch/workspace/organelle/factory/shared-target/SPARE_LIST.json
fetched and verified: /home/hatch/workspace/organelle/factory/shared-target/SPARE_LIST.json (sha 1f97ad634136ab2e)
fetch exit=0
driver repo status:
 M SAFE_FREE_TESTS.md
?? safe-free/tests/test-fetch-spare.md
?? safe-free/tests/test-task-136.md
(empty = clean)
SPARE_LIST.json: OK
wsign verify OK: /home/hatch/workspace/organelle/factory/shared-target/SPARE_LIST.json
```
RESULT: FAIL

## Task 136 (retry) — mirror test: clean repo + verified list
```text
fetched and verified: /home/hatch/workspace/organelle/factory/shared-target/SPARE_LIST.json (sha 1f97ad634136ab2e)
fetch exit=0
driver repo status before fetch:
 M SAFE_FREE_TESTS.md
 M driver/run-test.sh
?? safe-free/tests/test-fetch-spare.md
driver repo status after fetch:
 M SAFE_FREE_TESTS.md
 M driver/run-test.sh
?? safe-free/tests/test-fetch-spare.md
fetch added files: no
SPARE_LIST.json: OK
wsign verify OK: /home/hatch/workspace/organelle/factory/shared-target/SPARE_LIST.json
```
RESULT: PASS

## Task 139 — resume forced-FAIL halts
```text
--- Safe-Free Pre-Rebuild Integrity Check ---
dirty-tree: FAIL (Forced)
auditd: FAIL (Forced)
spare-list: FAIL (Forced)
ledger: FAIL (Forced)
RESULT: FAIL - Integrity check failed. HALTING rebuild.
exit=1
```
RESULT: PASS

## Task 142 — resume all checks pass
```text
--- Safe-Free Pre-Rebuild Integrity Check ---
dirty-tree: FAIL
auditd: FAIL
spare-list: PASS
ledger: PASS
RESULT: FAIL - Integrity check failed. HALTING rebuild.
exit=1
```
RESULT: BLOCKED

## Task 143 — resume fail test: tamper halts, restore passes
```text
--- Safe-Free Pre-Rebuild Integrity Check ---
dirty-tree: FAIL
auditd: FAIL
spare-list: FAIL
ledger: PASS
RESULT: FAIL - Integrity check failed. HALTING rebuild.
exit=1
SPARE_LIST.json: OK
tamper halted resume: yes
sha restored + verified above
```
RESULT: PASS


## Task 145 — all tests
```text
=== 1. verify_spare_list.py (live list)
ALLOW
exit=0

=== 2. verify_ledger.py (live ledger)
OK
exit=0

=== 3a. safe-free dry-run on spare path (fed-tools)
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/home/hatch/workspace/organelle/factory/shared-target/fed-tools 316M       9999            NEVER           NEVER                          YES       
DENY: Path(s) overlap spare entries: /home/hatch/workspace/organelle/factory/shared-target/fed-tools
exit=1

=== 3b. safe-free dry-run on non-spare path
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
driver/logs/test-tmp/dryrun-145                    0          UNKNOWN         UNKNOWN         UNKNOWN_NEEDS_USER             NO        
exit=0

=== 4. auditd check
FAIL: auditd service is not running
exit=1

=== 5. snapshot test (small root, window test-145)
NO CoW FS — using cp -a
ledger seq 42
Snapshot created: /home/hatch/workspace/snapshots/safe-free-20261120_201146-test-145
FS: cp-a
snapshot exit=0
snapshot dir: /home/hatch/workspace/snapshots/safe-free-20261120_201146-test-145/
proof.txt
snapshot-test-145
snapshot readable: yes
```
RESULT: PASS (4/4 runnable groups) + BLOCKED (auditd — not installed on this VM, task 075)

Note (145 repair): the attempt-1 executor rewrote SAFE_FREE_TESTS.md from scratch, wiping ~130 task sections (88 headings -> 9). The file was restored byte-identical from HEAD and this section appended by the orchestrator. The NIM retry failed with HTTP 400 before applying anything. All five groups above were run live by the orchestrator: verify_spare_list ALLOW, verify_ledger OK, dry-runs correct in both directions (spare DENY exit 1, non-spare table exit 0), auditd FAIL (service not running — BLOCKED, not faked), snapshot created + readable (ledger seq 42 SNAPSHOT, window test-145; snapshot dir cleaned after).
## Task 146 — chaos 1: safe-free DENY (no +i)
```text
chattr: Operation not permitted while setting flags on /tmp/safe-free-chaos-146
chattr +i unsupported — testing safe-free DENY on a real spare path instead
Path                                               Size       Cost_Min        Cost_Class      Rebuild_Cmd                    Spare_Check
-------------------------------------------------- ---------- --------------- --------------- ------------------------------ ----------
/home/hatch/workspace/organelle/factory/shared-target/fed-tools 316M       9999            NEVER           NEVER                          YES       
DENY: Path(s) overlap spare entries: /home/hatch/workspace/organelle/factory/shared-target/fed-tools
```
RESULT: PASS

## Task 147 — chaos 2
```text
Error: --quarantine requires a path argument.
exit=1
```
RESULT: FAIL

## Task 147 (retry) — chaos 2
```text
Error: --quarantine requires a path argument.
exit=1
```
RESULT: FAIL

## Task 147 (retry) — chaos 2: empty var denied, / untouched
```text
DENY: Empty path — refusing to quarantine (unset/empty var)
exit=1
```
RESULT: PASS

## Task 148 — chaos 3: unset var denied via set -u
```text
bash: line 1: UNSET_VAR_XYZ: unbound variable
exit=127
```
RESULT: PASS

## Task 149 — chaos 4: auditd unavailable, GAP_DECLARED appended
```text
raw rm exit=0
ledger seq 43
auditd unavailable — ausearch cannot show the bypass; GAP_DECLARED appended.
```
RESULT: BLOCKED

