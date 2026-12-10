# Build status — 0.9.0

| Component | Status | Evidence / limitation |
|---|---|---|
| Drawing extraction | Existing; AI proposal only | Requires review gate |
| Drawing review gate | Implemented in Dart | Flutter tests not executed in this environment |
| FreeCAD macro adapter | Implemented in Dart | Emits a macro from a validated turning profile |
| FreeCAD / OCCT kernel | External dependency | Not bundled or embedded |
| FCStd / STEP macro output | Macro generation implemented | Macro not executed here; no kernel result verified |
| Turning CAM | Existing limited implementation | Not expanded in this release |
| Haas DS-30Y post | Preserved | No new machine validation claimed |
| Victor Vturn A26Y / Fanuc 0i-TF post | Preserved | No new machine validation claimed |
| Milling / 4-axis / 5-axis CAM | Not implemented | Explicitly out of scope for 0.9.0 |

## Environment checks

- `flutter` and `dart` availability must be checked before claiming Dart tests passed.
- FreeCAD availability must be checked before claiming macro execution or B-rep validation.
- C++ native core tests are independent of the FreeCAD bridge.
