---
name: frosted_ui_kit-upgrade
description: Upgrade frosted_ui_kit to a newer version, or move an app from floating_kit to frosted_ui_kit. Use when changing the frosted_ui_kit version or replacing Floating widgets.
---

# Upgrade or migrate

1. Read the installed version in `pubspec.lock`.
2. Open the package's `doc/MIGRATION_GUIDE.md`. Read every section between that version and the new
   one. Apply each row that matches the app.
3. From `floating_kit`, follow `doc/MIGRATING_FROM_FLOATING_KIT.md`. Move only pieces marked ready.
   Both packages can stay installed.
4. Run `flutter analyze` and the app's tests. Replace deprecated names that the analyzer reports.
5. Tell the user which screens to look at, using the "Then" column of the rows you applied.

Never remove `floating_kit` from the app while something still imports it.
