Code source of the original project: https://github.com/georchestra/analytics

See https://docs.georchestra.org/analytics/technical_guides/installation/ for the documentation.

## TimescaleDB extension upgrades

Changing `timescaledb.image.tag` updates the files in the container image but
does not update the extension installed in an existing database on the PVC.
The installed and image-provided versions can be compared with:

```sql
SELECT extversion
FROM pg_extension
WHERE extname = 'timescaledb';

SELECT default_version
FROM pg_available_extensions
WHERE name = 'timescaledb';
```

For the built-in TimescaleDB instance, the chart can update the extension before
the replacement database pod becomes Ready:

```yaml
timescaledb:
  image:
    tag: 2.30.2-pg18
  extensionUpdate:
    enabled: true
```

The blocking `postStart` hook waits for PostgreSQL initialization, then runs
`ALTER EXTENSION timescaledb UPDATE` in fresh `psql -X` sessions for both the
configured application database and `template1`. It verifies that the installed
version matches the version provided by the image. A failure keeps the pod from
becoming Ready and is reported as a failed lifecycle hook in the pod events.

This option is disabled by default. Back up the PVC before enabling it.
Extension downgrades are not supported. Changing the PostgreSQL major image
suffix, for example from `-pg17` to `-pg18`, is not an extension upgrade and
requires a separate `pg_upgrade` or dump/restore procedure.

`timescaledb.extensionUpdate.enabled` cannot be combined with a custom
`timescaledb.lifecycle`. The automatic updater applies only to the built-in
TimescaleDB deployment; external databases must be upgraded independently.
