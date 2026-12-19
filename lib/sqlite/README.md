# rattle_sqlite

Open a file or an isolated in-memory database. Bind data separately from SQL and return owned values from each row.

```rattle
#![dialect(Rust)]

use rattle_sqlite::{Bind, Db, DbResult};

fn main() -> DbResult<()> {
    let db = Db::open(":memory:")?;
    db.exec("CREATE TABLE sensors(name TEXT, active INTEGER, volts REAL)", &[])?;
    db.transaction(|tx| {
        tx.exec(
            "INSERT INTO sensors VALUES (?, ?, ?)",
            &[Bind::Text("inlet"), Bind::Bool(true), Bind::Float(3.25)],
        )
    })?;
    let reading = db.query_one(
        "SELECT volts FROM sensors WHERE name=? AND active",
        &[Bind::Text("inlet")],
        |row| row.float(0),
    )?;
    assert_eq!(reading, Some(3.25));
    Ok(())
}
```

`Db::open(path)` creates missing files and uses WAL, full synchronization, foreign keys and a five-second busy timeout. Use `Db::open_read_only(path)` to inspect an existing file. See the [guide](guide.md) for open options, schema checks, transaction modes and composing filters with [rattle_sql](../sql/README.md).

| Method | Use |
| --- | --- |
| `exec` | Run one statement without result columns. Returns the direct count of changed rows. |
| `query_one` | Expect zero or one row. Multiple rows are an error. |
| `query` | Collect mapped rows into a vector. |
| `visit` | Step through a read-only query. Return `Ok(false)` to stop before the next row. |

## Roll back a rejected batch

A transaction can reject the whole batch after an earlier update succeeded.
Here the second item has insufficient stock, so the first item stays available.

```rattle
#![dialect(Rust)]
use rattle_sqlite::{Db, DbResult, sql};

fn reserve(db: &Db, items: &[(&str, i64)]) -> DbResult<()> {
    db.transaction(|tx| {
        for &(sku, count) in items {
            if count <= 0 {
                return Err("A reservation needs a positive quantity.".into());
            }
            let q = sql!("UPDATE stock SET units = units - " {count}
                         " WHERE sku = " {sku} " AND units >= " {count});
            if tx.bind(&q).exec()? != 1 {
                return Err("An item is unavailable.".into());
            }
        }
        Ok(())
    })
}

fn main() -> DbResult<()> {
    let db = Db::open(":memory:")?;
    db.exec("CREATE TABLE stock(sku TEXT PRIMARY KEY, units INTEGER)", &[])?;
    db.exec("INSERT INTO stock VALUES ('pen', 10), ('pad', 0)", &[])?;
    let result = reserve(&db, &[("pen", 2), ("pad", 1)]);
    assert_eq!(result.err().as_deref(), Some("An item is unavailable."));
    let left = db.query_one("SELECT units FROM stock WHERE sku='pen'", &[], |r| r.int(0))?;
    assert_eq!(left, Some(10));
    Ok(())
}
```

The driver re-exports the [query builder](../sql/README.md). A writable
transaction begins with `BEGIN IMMEDIATE`. The callback's `Err` or a failed
commit triggers rollback. Keep external work outside that transaction.

## Inspect an existing database

Supply a database path as the first argument. Opening read-only fails if the
file is missing. This schema browser reads at most five table names into memory.

```rattle
#![dialect(Rust)]
use rattle_sqlite::{Db, DbResult};

fn main() -> DbResult<()> {
    let path = std::env::args().nth(1).ok_or("Pass a SQLite database path.")?;
    let db = Db::open_read_only(&path)?;
    let mut names = Vec::new();
    db.visit(
        "SELECT name FROM sqlite_schema WHERE type='table' ORDER BY name",
        &[],
        |row| {
            names.push(row.text(row.column_index("name")?)?);
            Ok(names.len() < 5)
        },
    )?;
    for name in names {
        println!("{name}");
    }
    Ok(())
}
```

A row belongs to the callback. Its text and blob getters return owned data.
Use `row.is_null(i)?` before reading a nullable column. `column_index`
requires a unique, case-sensitive label. Alias duplicate names in joins.

## Build and test

Install thread-safe SQLite 3.37 or newer with its development library. Add `//lib/sqlite:rattle_sqlite` and `@rattle//library/std` to the executable’s `deps` with `cc_deps = []` and `proved = False`. The library supplies `-lsqlite3`.

```sh
bazelisk test //lib/sqlite:rattle_sqlite_test
```

## Caveats / Unsupported

- Use a local filename or `:memory:`. The driver rejects `file:` URIs and symlinks. Each in-memory connection has its own database.
- Calls are synchronous and accept one statement at a time. `visit` rejects writes, including writes with `RETURNING`.
- `query_one` runs the callback before checking for a second row. Keep callbacks free of side effects. Wrap writes with `RETURNING` in a transaction if a mapping or row-count error must roll them back.
- Getters check the stored type. `boolean` accepts only integer 0 or 1, and `float` requires REAL. Binding NaN returns an error.
