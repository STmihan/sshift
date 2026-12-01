# Database and update channels

The database must survive switching between the `stable` and `dev` channels in both directions. A dev build may have a
newer schema than a later stable build (for example a stable hotfix without the unreleased changes), so a build can open a
database written by a build with a newer schema.

## Rules for schema changes

Since schema v5 (release 1.0.8):

1. **Only add.** New tables, new nullable columns or new columns with an SQL default. Never rename, remove or change an
   existing column, and do not recreate tables with `alterTable`: an older build must be able to read and write them.
2. **Migration steps can be repeated.** When an older build opens a newer database, drift lowers `user_version`, and the
   next newer build runs its steps again. Add columns with `_addColumnIfMissing`; never overwrite data in a step that
   users could have changed since.
3. **Never edit a schema version that was shipped in any channel**, dev included. Use the next version number.
4. **Stored values stay readable.** A new enum value or a new meaning of an existing value must not break an older build.
5. **A stable hotfix starts from a commit that contains the downgrade handling below** (1.0.9-dev.2 or newer).

`test/drift/app_database/additive_schema_test.dart` checks rule 1 on the schema snapshots, and
`channel_switch_test.dart` opens a newer database and repeats the steps after a round trip.

## How it works

`AppDatabase.migration` ignores a downgrade (`from > to`) and opens the database as is; drift would throw and the app would
not start. Unknown columns and tables stay untouched, because writes name their columns.

Builds before 1.0.9-dev.2 cannot open a newer database. Android does not install them over a newer build, because the
`versionCode` always grows. A backup restored with the "replace" mode by an older build does not contain the newer fields.
