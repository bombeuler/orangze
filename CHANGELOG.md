# Changelog

All notable changes to **Orangze** will be documented in this file.

## [1.2.1] - 2026-12-23

### Changed
- Migrated Android Gradle configuration to AGP 9.x Built-in Kotlin (`android.builtInKotlin=true`), eliminating Kotlin Gradle Plugin deprecation warnings during debug and release builds.
- Upgraded direct dependencies: `file_picker` (`^13.6.3`), `go_router` (`^18.2.1`), `archive` (`^4.8.0`), and `cupertino_icons` (`^2.0.0`), adapting backup export/import to the new `FilePicker.saveFile` / `FilePicker.pickFile` static APIs.
- Cleaned up all non-Material-migration analyzer lints (including async `BuildContext` mounted guards) and removed the unused legacy `suites_list_screen.dart`.

## [1.2.0] - 2026-12-23

### Added
- **Focused Home Dashboard**: Clickable search bar, collapsible Today's Focus cards (today's packing bag + expiry alerts), horizontal Frequent Items strip, and primary `+ Add Item` FAB.
- **Dual Browsing Views in Spaces**: Toggle between **By Category** and **By Location** visual card grids with location drill-down and prefilled location on item creation.
- **Continuous Capture & 0-Stock Support**: Added **Save & Continue** in item creation (preserving location/category/identity with isolated photo drafts) and enabled `0` quantity out-of-stock status with dedicated badges and filters.
- **Upgraded Item Detail**: Inline `- / +` quantity stepper, quick action chips (Move / Remind / Add to Today's Bag), full `Space > Location` card, real `⋮` overflow menu (Duplicate / Add to Today / Move / Remind / Delete), and linked reminders section.
- **Daily Packing Checklist**: Upgraded daily carry bags into interactive checklists with packing progress bar, checkboxes with packed strikethrough state, one-tap **Copy Yesterday** and **Reset Checks**, swipe/menu removal protection, Home dashboard sync, and backward-compatible Hive + `.orangze` backup support (`@HiveField(7) checkedItemIds`).
- **Quick Item Filters**: One-tap chips for Frequent, Expiring Soon, Expired, Out of Stock, and No Photo, plus full `Space > Location` path subtitles and monogram fallback thumbnails.

### Fixed
- Fixed light-mode status bar icon contrast via `AnnotatedRegion`.
- Removed duplicate identity switcher on the Profile tab and fixed suite detail navigation route from Item Detail.

## [1.1.3] - 2026-12-23

### Fixed & Optimized
- Cleaned up stale suite memberships when an item switches identity and removed space/location photos on space deletion.
- Resolved async race condition when moving suite members across locations and surfaced error SnackBars on space/location failures.
- Eliminated N+1 item image lookups, pre-indexed search, unified repository DI, and moved `.orangze` ZIP compression/decompression off the main isolate.
- Upgraded Android build toolchain for Flutter 3.50 (`Gradle 9.5.0`, `AGP 9.3.1`, `Kotlin 2.4.20`).

## [1.0.0] - 2026-03-08

### Added
- Initial release of Orangze with Space → Location → Item inventory management, categories, tags, suites, reminders, multi-identity themes, bilingual Chinese/English UI, and `.orangze` backup/restore.
