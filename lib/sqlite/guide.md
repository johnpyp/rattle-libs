# SQLite guide

## Open an existing file

Use `Db::open_read_only(path)` for a reader. Use `OpenMode::ReadWrite` for a writer that must fail if the file is missing. This example also checks the schema version before opening the database for writes.

```rattle
#![dialect(Rust)]

use rattle_sqlite::{Db, DbResult, JournalMode, OpenMode, OpenOptions};
use std::time::Duration;

fn open_catalog(path: &str) -> DbResult<Db> {
    let options = OpenOptions {
        mode: OpenMode::ReadWrite,
        journal_mode: JournalMode::Preserve,
        busy_timeout: Duration::from_millis(250),
        ..OpenOptions::default()
    };
    options.open_checked(path, |db| {
        if db.query_one("PRAGMA user_version", &[], |r| r.int(0))? != Some(3) {
            return Err("Expected catalog version 3.".into());
        }
        Ok(())
    })
}
```

`Db::open` and `Db::open_checked` use `OpenOptions::default()`. A connection can move between threads and has one owner at a time.

| Option | Default | Other choices |
| --- | --- | --- |
| `mode` | `OpenMode::ReadWriteCreate` | `ReadOnly` and `ReadWrite` require an existing file |
| `journal_mode` | `JournalMode::Wal` | `Delete` selects a rollback journal. `Preserve` leaves the current mode in place. |
| `synchronous` | `Synchronous::Full` | `Normal` or `Extra` |
| `busy_timeout` | Five seconds | Whole milliseconds up to 2,147,483,647. Zero returns busy immediately. |
| `foreign_keys` | `true` | `false` disables foreign key enforcement on this connection |

Use a local filename. The driver refuses `file:` URIs and symlinks, sets `trusted_schema=OFF` and checks that SQLite granted the requested access. Use a writable directory for a database and its WAL files. Each `:memory:` database is isolated, requires `ReadWriteCreate` and keeps its memory journal.

The inspection callback runs with `query_only` enabled before the journal changes, including on a new file. Return an error to reject it. Recheck the schema inside a migration transaction. Read-only handles leave journal and sync settings alone and keep `query_only` enabled. `db.is_read_only()` reports the file access mode independently of that pragma.

## Compose a search

Add `//lib/sql:rattle_sql` to use the [query builder](../sql/README.md). Pass trusted SQL as literal fragments. Bind the title and list entries as data.

```rattle
#![dialect(Rust)]

use rattle_sql::sql;
use rattle_sqlite::{Db, DbResult};

fn search(db: &Db, title: &str) -> DbResult<Vec<i64>> {
    let mut q = sql!("SELECT id FROM catalog WHERE title = " {title} " AND active = " {true});
    q.push(" AND id IN ").bind_list([1, 2, 3])?;
    db.bind(&q).query(|row| row.int(0))
}
```

For direct statements, bind positional `?` parameters or reuse numbered positions such as `?1`. The driver checks the parameter count and result shape before execution. Errors omit SQL and values.

## Map rows

Indices start at zero. Use `row.column_count()` and `row.column_name(i)?` for metadata. Look up an exact alias with `row.text(row.column_index("title")?)?`. Missing and duplicate labels are errors. Use indices for repeated reads of a known projection.

| Binding | SQLite value | Getter |
| --- | --- | --- |
| `Bind::Text(&str)` | TEXT | `text(i)` checks UTF-8 |
| `Bind::Blob(&[u8])` | BLOB | `blob(i)` preserves empty blobs |
| `Bind::Int(i64)` | INTEGER | `int(i)` |
| `Bind::Bool(bool)` | INTEGER | `boolean(i)` accepts only 0 and 1 |
| `Bind::Float(f64)` | REAL | `float(i)` |
| `Bind::Null` | NULL | `is_null(i)` |

Getters check the actual storage class. Use `CAST(value AS REAL)` to read integers as floats. Binding NaN returns an error because SQLite would silently store NULL.

## Transactions and scans

`db.transaction(callback)` starts `BEGIN IMMEDIATE` on writable connections and `BEGIN DEFERRED` on read-only connections. To choose explicitly, call `db.transaction_with(TransactionMode::Deferred, callback)`. The other modes are `Immediate` and `Exclusive`.

Leave transaction control to the driver. Propagate errors with `?` to roll back. A failed commit also rolls back. Keep network and process work outside the transaction.

`query` and `query_one` support writes with `RETURNING`. Wrap them in a transaction when decoding or row-count checks must succeed for a write to commit. For large reads use `visit` with a stable `ORDER BY`. Both `try_visit` and `transaction` accept custom errors implementing `From<String>`.
