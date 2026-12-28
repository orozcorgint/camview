# Changelog

All notable changes to this project are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Security

- The secret scanner also checks the camera passwords and hosts from the local
  configuration, scans every commit being pushed and never prints a match.
- Added `pre-commit` and `pre-push` hooks in `scripts/hooks`.

## [0.2.3] - 2026-12-27

Toolchain and UI framework upgrade.

### Changed

- Rust 1.96, the version Debian 13 ships as `rustc-web`, and edition 2024.
- `eframe`/`egui` 0.38.1. Periodic work runs in `App::logic`, which `eframe`
  also calls while the window is hidden.
- CI runs clippy with warnings as errors and builds with the Debian 13
  toolchain packages.

### Fixed

- Camera names in the bottom bar and the Cameras window were drawn in black on
  the dark background.

### Security

- The unmaintained `ttf-parser` crate is no longer used (RUSTSEC-2026-0192).

## [0.2.2] - 2026-12-27

### Security

- Updated `url` to 2.5.9 (RUSTSEC-2026-0592, stack overflow in `Url::origin()`;
  CamView does not call that function).
- Replaced yanked releases in `Cargo.lock` (`serde`, `pin-project-lite`,
  `owned_ttf_parser`).
- CI audits `Cargo.lock` for advisories and yanked crates.
- The secret scanner reads private patterns from the untracked
  `.secret-patterns` file.

### Changed

- Local timestamps now come from the C library, which removes the unmaintained
  `chrono` dependency. File and folder names are unchanged.
- Refreshed `Cargo.lock` with Rust 1.85 compatible releases at least one week
  old, including `toml` 1.2.3.
- Dependabot waits one week before proposing new releases.

## [0.2.1] - 2026-11-22

### Added

- Debian binary package (`make deb`) with desktop entry, icon, AppStream
  metadata, manual page, copyright, changelog and automatic shared-library
  dependency detection.
- `Package` GitHub Actions workflow that builds the `.deb` on pull requests and
  attaches it to published releases.
- English man page and AppStream metadata for desktop integration.

### Changed

- Refreshed `Cargo.lock` with the latest dependencies compatible with Rust
  1.85.
- Dependabot ignores minor/major `eframe`/`egui` updates until the separate
  Rust 1.95 toolchain migration is benchmarked.
- Corrected the remaining Spanish diagnostics in the self-test and direct
  connection output.

## [0.2.0] - 2026-11-16

### Added

- Continuous recording with a global, configurable storage limit (1 GB by
  default) and automatic removal of the oldest finished clips.
- Recording intent that resumes after a camera reconnect.
- Fullscreen digital zoom (pinch, mouse/touchpad, drag-to-pan and keyboard
  shortcuts) with an aspect-correct FBO and shader UV cropping.
- Unit tests for storage pruning, legacy config defaults and zoom math.
- English documentation, AI-agent instructions, security policy and CI.
- Unit tests for URL building, credential redaction and TOML round-trips.

### Changed

- Updated `url` to 2.5.8.
- Updated `toml` to 1.2 and refreshed the lockfile.
- Dependabot now checks monthly with a two-PR limit.

### Known limitations

- The storage cap has one segment of headroom; the clip currently being
  written can finish above the limit.
- Digital zoom is limited by the decoded stream resolution.
- Recording from the grid captures the substream; use fullscreen before
  starting a recording to capture the main stream.

## [0.1.0] - 2026-11-13

### Added

- Native Rust/egui viewer for RTSP and RTSPS cameras.
- Multi-camera grid (1/4/9 tiles, pages) and fullscreen main-stream view.
- One `libmpv` session per camera with VA-API hardware decoding.
- App-managed local `socat` TLS tunnels bound to `127.0.0.1`.
- Camera add/edit/test/remove UI with automatic substream detection.
- Stream-copy recording to Matroska via mpv `stream-record`.
- Record/stop per camera and record-all controls.
- Snapshots and per-camera audio monitoring.
- Eco/Balanced profiles, render FPS cap, live-tile limit and RAM watchdog.
- Selectable recording folder with a free-space guard.
- Autostart, single-instance lock, rotating logs and `0600` config.
- Clean shutdown/SIGTERM recording finalization.
- Read-only import from a legacy M3U playlist.

### Known limitations

- No PTZ/ONVIF, motion detection, schedules, notifications or retention.
- The application must be running to record.
- Spanish UI localization is planned for a future release.
