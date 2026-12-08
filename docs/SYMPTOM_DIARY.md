# Symptom diary

Local-only symptom entry, onset, subjective severity and notes, with individual deletion. Separate SwiftData store preserves existing meal schema; CloudKit disabled and parent directory excluded from backup. No causal interpretation. Verify simulator build, persistence across relaunch, deletion, backup exclusion and device file protection before release. Separate stores are not an atomic delete-all solution. No new dependencies.
