# PostgreSQL guide

## Configure a session

Use `Db::open(dsn)` for defaults, or set the timeout and the number of named [prepared statements](https://www.postgresql.org/docs/18/sql-prepare.html) a session can issue.

```rattle
#![dialect(Rust)]

use rattle_postgres::{Db, DbResult, OpenOptions};

fn connect(dsn: &str) -> DbResult<Db> {
    OpenOptions {
        connect_timeout_secs: 3,
        max_prepared_statements: 64,
    }.open(dsn)
}
```

A `connect_timeout` in the [libpq string](https://www.postgresql.org/docs/18/libpq-connect.html#LIBPQ-CONNSTRING) takes precedence. Configure authentication, TLS, a trusted schema search path and server timeouts for your application. A connection can move between threads. Use separate connections for concurrent owners.

The cache key combines SQL text and parameter types. Bound values stay out of the cache. The driver caches short parameterized queries with up to 128 parameters and 8,192 bytes of SQL. The default limit of 256 counts issued names, including invalidated statements. Set `max_prepared_statements` to zero for unnamed statements only. The driver still checks the result shape before execution, so a mistaken `exec` cannot launch a write with `RETURNING`.

Errors include recovery guidance and SQLSTATE when available. The driver suppresses notices and omits SQL, values, connection settings and free-form server messages. A connection loss ends the session and its advisory locks. Verify the last write before retrying.

## Compose and scan

Add `//lib/sql:rattle_sql` to use the [query builder](../sql/README.md). This search binds a title and a list of IDs, then fetches ordered prices in small pages.

```rattle
#![dialect(Rust)]

use rattle_postgres::{Db, DbResult};
use rattle_sql::sql;

fn prices(db: &Db, title: &str) -> DbResult<Vec<(i64, f64)>> {
    let mut q = sql!("SELECT id, price FROM catalog WHERE title = " {title});
    q.push(" AND id IN ").bind_list([1, 2, 3])?.push(" ORDER BY id");
    let mut prices = Vec::new();
    db.bind(&q).visit_paged(2, |row| {
        prices.push((row.int(0)?, row.float(1)?));
        Ok(true)
    })?;
    Ok(prices)
}
```

A [cursor](https://www.postgresql.org/docs/18/sql-declare.html) allows nested reads. It uses the caller’s transaction or starts a read-only one. `Ok(false)` stops callbacks and future fetches. The server may already have evaluated later rows in the current page. Use `visit` to request one row per fetch. Use `try_visit` or `try_visit_paged` for custom errors implementing `From<String>`.

## Bind and read

Pass one trusted statement per call. Bind data separately and reuse numbered placeholders such as `$1`. Cast ambiguous nulls explicitly, as in `$1::text`. Cast unsupported types in SQL. COPY requires a separate client.

| Binding | Wire type | Getter |
| --- | --- | --- |
| `Bind::Int(i64)` | bigint | `int(i)` accepts smallint, integer, bigint or boolean (0 or 1) |
| `Bind::Bool(bool)` | boolean | `boolean(i)` accepts boolean |
| `Bind::Float(f64)` | double precision | `float(i)` accepts real or double precision |
| `Bind::Text(&str)` | text without NUL | `text(i)` accepts text, varchar, bpchar, name or JSON |
| `Bind::Blob(&[u8])` | bytea | `blob(i)` preserves empty bytes |
| `Bind::Null` | SQL NULL | `is_null(i)` distinguishes NULL from empty data |

Indices start at zero. Getters check bounds and type, then return owned data. Inspect a result with `row.column_count()` and `row.column_name(i)?`. Look up an exact alias with `row.text(row.column_index("title")?)?`. Missing and duplicate names are errors. Use indices for repeated reads of a known projection.

## Choose transaction isolation

`db.transaction(callback)` inherits the session defaults. Use `transaction_with` for a consistent snapshot across reads.

```rattle
#![dialect(Rust)]

use rattle_postgres::{AccessMode, Db, DbResult, IsolationLevel, TransactionOptions};

fn count_notes(db: &Db) -> DbResult<Option<i64>> {
    let snapshot = TransactionOptions {
        isolation: Some(IsolationLevel::RepeatableRead),
        access: Some(AccessMode::ReadOnly),
    };
    db.transaction_with(snapshot, |tx| {
        tx.query_one("SELECT count(*) FROM notes", &[], |r| r.int(0))
    })
}
```

Isolation choices are `ReadCommitted`, `RepeatableRead` and `Serializable`. Access can be `ReadOnly` or `ReadWrite`. Either field can be `None` to keep the session default.

Leave transaction control to the driver. Both methods accept custom errors implementing `From<String>`. Propagate failures with `?` to roll back. A rejected commit also triggers rollback. Use a transaction around `RETURNING` when row-count checks or decoding must succeed before commit.
