# Changelog

## v2.1.0 (June 29, 2026)

### Added
* Watchdog system with automatic bot restart and exponential backoff
* Enhanced start.bat with integrated GUI and web dashboard options
* Alternative Facebook monitoring using RSS/API approach
* Stealth mode Facebook scraping with enhanced anti-detection
* Comprehensive troubleshooting and maintenance tools
* Separate logging for watchdog operations

### Changed
* Improved browser session management with better error recovery
* Enhanced configuration handling for missing Facebook sources
* Better process management and lock file handling
* More robust Facebook monitoring with graceful degradation

### Fixed
* Duplicate send_security_reminder method causing conflicts
* Browser session crashes and connection issues
* Lock file permission errors and stale file cleanup
* Facebook monitoring stability and error handling

## v2.0.0 (June 28, 2026)

### Added
* Security reminder system with automated periodic messages
* Unified launcher script (start.bat) with interactive menu
* Integrated watchdog functionality within dashboard
* Organized folder structure for better maintainability

### Changed
* Reorganized project structure into logical folders (src/, config/, docker/)
* Merged all batch files into single start.bat launcher
* Consolidated watchdog functionality into dashboard.py
* Updated all import paths to work with new structure
* Streamlined process management and conflict detection

### Removed
* Redundant service.py module
* Individual batch files (run.bat, run_dashboard.bat, run_watchdog.bat, setup.bat, _env.bat)
* Duplicate BY-BOTS subfolder and its contents
* Unnecessary documentation files and deployment guides

### Fixed
* Railway.app token conflicts with local bot instances
* Stale lock file cleanup and process detection
* Facebook monitoring scheduler initialization order
* Security reminder channel resolution and error handling

## v1.9.0 (Previous Release)

### Added
* Multi-channel keyword routing system
* Custom embed colors per route
* Author filtering for Facebook posts
* Webhook delivery support
* Live stream detection and special handling

### Changed
* Enhanced Facebook scraping with better error handling
* Improved Discord embed formatting and engagement metrics
* Better cookie persistence for Facebook sessions

### Fixed
* Facebook login wall dismissal
* Post content expansion and cleaning
* Image gallery handling for multiple attachments