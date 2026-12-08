# Design resource intake — 2026-12-08

Scope: repository metadata, tree inventory and selected entry-point instructions/manifest/installer excerpts. All five repositories declare MIT at repository level; individual assets and downstream licenses are not verified. This is not a complete vulnerability audit. No upstream code was executed or installed.

- [nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill/tree/a3cceff753ff78e86908584bf1c36e4fbfb4365b) — design guidance only.
- [twostraws/SwiftUI-Agent-Skill](https://github.com/twostraws/SwiftUI-Agent-Skill/tree/f2920b63995263f57b3e198674e89a602efba6d2) — review guidance only.
- [AvdLee/SwiftUI-Agent-Skill](https://github.com/AvdLee/SwiftUI-Agent-Skill/tree/62bd760f005093d1e2e4de5db156e456a5f96400) — review guidance only; no profiling scripts.
- [EmergeTools/Pow](https://github.com/EmergeTools/Pow/tree/1b4b1dda28c50b95f0872927ee2226fe8b58950e) — deferred; native animation first.
- [podo/design-agent-skills](https://github.com/podo/design-agent-skills/tree/3da90b34c5d342a60a6e41e3ba931ddf9824fd27) — catalogue only; no installers.

## Findings
UI/UX Pro Max includes Python search and asset-related scripts; only design principles are adopted. SwiftUI Pro includes version-specific platform claims that must be checked against our actual SDK. SwiftUI Expert includes device trace capture and analysis scripts; excluded from adoption. Pow declares SnapshotPreviews-iOS even with previews disabled; dependency resolution and transitive review are pending. Design Agent Skills includes a shell installer targeting user/project agent directories and catalogue stubs pointing to other packages, sometimes latest; do not execute or bulk install. The Apple HIG stub is not the full skill. No claim of malware or vulnerability is made based on these observations.

## Approved implementation
Original project-local text guidance in `.agents/skills/eating-kat-design/SKILL.md`, referenced by AGENTS.md, CLAUDE.md and Copilot instructions. Native animation instead of Pow for now. No dependency or global configuration changes. Future upstream adoption requires full file and license review, pinned revisions, sandboxed tests and approval. Agent discovery varies by client; automatic loading is not verified.
