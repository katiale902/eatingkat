# Diary file protection

The native app explicitly requests iOS Data Protection class completeUntilFirstUserAuthentication for its diary directory and existing regular files, before and after opening SwiftData. This includes existing SQLite sidecars in that directory. Errors propagate to the existing unavailable-diary screen rather than silently ignoring protection setup errors. No schema migration, network service or new dependency.

This class protects files before the first device unlock after reboot; it does not make files inaccessible on every subsequent screen lock. It is not app-level encryption or a substitute for a device passcode. Verify actual protection attributes for newly created and recreated SQLite sidecars, simulator compatibility, locked-device behavior, and backup exclusion on physical iPhone before release. Nested files and OS backups are not covered by this explicit file pass. The stronger complete class requires separate lifecycle testing before adoption.
