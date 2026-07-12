# fgu_2e_to_5e

Fantasy Grounds Unity extensions that bridge AD&D 2E content into 5E, by
Kerry Harrison (sirkerry).

Each extension lives in its own folder under `extensions/`, fully
self-contained with its own workflow scripts (`backup.sh`/`deploy.sh`/
`sync-to-repo.sh`/`restore.sh`/`build-ext.sh`) and README — see
[[feedback_live_first_no_symlinks]]: all FGU dev happens live at
`~/.smiteworks/fgdata/extensions/<name>/`, never via symlink; these repo
folders are git-tracked backups synced with `sync-to-repo.sh`.

## Extensions

- **[2e-to-5e](extensions/2e-to-5e/README.md)** — 2E to 5E Quick Converter.
  Converts AD&D 2E NPCs and Encounters into 5E using Wizards' own published
  "quick conversion" formula (AC/attack-bonus/save-DC from Hit Dice), plus
  a 2E-XP-to-5E-CR estimator and deterministic speed conversion from a
  community conversion guide. Drag-and-drop, mirroring the `FG BX to OSE`
  extension's architecture. 5E ruleset only.
