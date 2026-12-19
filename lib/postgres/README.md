# rattle_postgres

Each `Db` owns one synchronous PostgreSQL session. Set `EXAMPLE_DATABASE_URL`
to a [libpq URI or key/value string](https://www.postgresql.org/docs/18/libpq-connect.html#LIBPQ-CONNSTRING)
for a development database. This first program uses a bound expression and
needs no tables.

```rattle
#![dialect(Rust)]
use rattle_postgres::{Bind, Db, DbResult};

fn main() -> DbResult<()> {
    let dsn = std::env::var("EXAMPLE_DATABASE_URL").map_err(|_| "Set EXAMPLE_DATABASE_URL.")?;
    let db = Db::open(&dsn)?;
    let next = db.query_one(
        "SELECT $1::bigint + 1 AS next_id",
        &[Bind::Int(41)],
        |row| row.int(row.column_index("next_id")?),
    )?;
    println!("Next ID is {}", next.ok_or("Expected one row.")?);
    Ok(())
}
```

Install thread-safe libpq with its development library. Add
`//lib/postgres:rattle_postgres` and `@rattle//library/std` to your binary's
`deps`. Set `cc_deps = []` and `proved = False`. The library supplies `-lpq`.

`Db::open` requests UTF-8 and defaults to a five-second connection timeout.
Keep the connection string out of logs. The driver omits SQL, values,
connection details and free-form server messages from errors. It includes
SQLSTATE when available. Use the [session guide](guide.md#configure-a-session)
for timeouts and prepared statement policy.

## Commit only after decoding a result

This program creates a temporary table for the current session. It needs
permission to create temporary tables. A duplicate ID returns no row, and
the caller sees an application error. If the returned row cannot be decoded,
`?` propagates the error through the transaction and the driver rolls back.

```rattle
#![dialect(Rust)]
use rattle_postgres::{Bind, Db, DbResult};

fn insert(db: &Db, id: i64, body: &str) -> DbResult<i64> {
    db.transaction(|tx| {
        let row = tx.query_one(
            "INSERT INTO pg_temp.notes(id, body) VALUES ($1, $2)
             ON CONFLICT (id) DO NOTHING RETURNING id",
            &[Bind::Int(id), Bind::Text(body)],
            |r| r.int(0),
        )?;
        row.ok_or_else(|| "Note ID already used.".to_owned())
    })
}

fn main() -> DbResult<()> {
    let dsn = std::env::var("EXAMPLE_DATABASE_URL").map_err(|_| "Set EXAMPLE_DATABASE_URL.")?;
    let db = Db::open(&dsn)?;
    db.exec("CREATE TEMP TABLE notes(id bigint PRIMARY KEY, body text)", &[])?;
    assert_eq!(insert(&db, 7, "first draft")?, 7);
    assert_eq!(insert(&db, 7, "revision").err().as_deref(), Some("Note ID already used."));
    Ok(())
}
```

## Stop a scan early

Use `visit_paged` to bound the number of rows held per fetch. Here the
query builder binds an upper bound. The callback keeps the first three
multiples of 17, then tells the cursor to stop. The driver re-exports
[the shared query builder](../sql/README.md).

```rattle
#![dialect(Rust)]
use rattle_postgres::{Db, DbResult, sql};

fn main() -> DbResult<()> {
    let dsn = std::env::var("EXAMPLE_DATABASE_URL").map_err(|_| "Set EXAMPLE_DATABASE_URL.")?;
    let db = Db::open(&dsn)?;
    let upper = 1000i64;
    let q = sql!("SELECT n FROM generate_series(1::bigint, " {upper} ") AS s(n) ORDER BY n");
    let mut selected = Vec::new();
    db.bind(&q).visit_paged(16, |row| {
        let n = row.int(0)?;
        if n % 17 == 0 {
            selected.push(n);
        }
        Ok(selected.len() < 3)
    })?;
    assert_eq!(selected, vec![17, 34, 51]);
    Ok(())
}
```

A cursor runs in the current transaction or starts a read-only one. If
several reads must agree on a snapshot, choose
[repeatable read](guide.md#choose-transaction-isolation). See the guide for
[bind types and getters](guide.md#bind-and-read).

| Method | Use |
| --- | --- |
| `exec` | Run one statement without result columns and get the affected-row count. |
| `query_one` | Expect zero or one row. Multiple rows are an error. |
| `query` | Collect mapped rows into a vector. |
| `visit_paged` | Scan 1–256 rows per fetch. Return `Ok(false)` to stop. |
| `visit` | Fetch one row at a time. |

## Test without an external server

Run `bazelisk test //lib/postgres:rattle_postgres_test` as an unprivileged
user with PostgreSQL server utilities installed. The test starts a disposable
cluster on a private Unix socket with TCP disabled.

## Caveats / Unsupported

- Each call accepts one statement with up to 65,535 parameters. `COPY` and nested transactions are unsupported. There is no built-in connection pool. A lost session stays failed. Verify the outcome of the last write and reacquire any advisory locks before resuming on a new connection.
- The session caches up to 256 named statements by default. SQL text and parameter types determine reuse. Values stay out of the cache.
- `query` and `query_one` buffer the entire result. Stopping a cursor early skips future fetches, but the server may already have evaluated the rest of the current page.
- Cast values such as `uuid`, `numeric`, `jsonb` and arrays to `text` to read their string representation. Use `Bind::Blob` for bytes containing NUL and `row.is_null(i)?` before reading a nullable column.
- Keep row callbacks free of side effects. `query_one` may discover a second row after decoding the first.
