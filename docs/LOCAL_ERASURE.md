# Local diary erasure

The Today screen provides **Erase my diary**, with explicit destructive confirmation. The operation attempts to delete every stored meal and symptom entry, including the records underlying nutrition and timeline views, verifies the current stores contain no remaining records and clears the optional preferred nickname on success. This does not delete the app's first-run preference, Apple's OS-level backups or any future registered account. There is currently no remote diary or remote account to delete.

The meal and symptom records live in **two separate SwiftData stores**. The writes are not atomic across databases: a storage error between saves can leave one store erased and the other intact. The UI warns of incomplete deletion, never shows success in that case, and permits retry. Local file deletion is not a guarantee of forensic erasure of solid-state storage. Verify native SwiftData error paths, restart and device behavior before release.

The UI test adds a synthetic symptom, erases the diary, and verifies emptiness after relaunch. Future work: robust batch delete using a single transaction/store migration, backup preferences review, associated account deletion and export.
