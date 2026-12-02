# Database and update channels

`AppDatabase.migration` ignores a downgrade (`from > to`) and opens the database as is; drift would throw and the app would
not start. Unknown columns and tables stay untouched, because writes name their columns.

Builds before 1.0.9-dev.2 cannot open a newer database. Android does not install them over a newer build, because the
`versionCode` always grows. A backup restored with the "replace" mode by an older build does not contain the newer fields.
