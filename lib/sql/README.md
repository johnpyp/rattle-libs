# rattle_sql

Build a parameterized query once. [SQLite](../sqlite/README.md) and
[PostgreSQL](../postgres/README.md) choose their own placeholders.
The builder needs no connection.

```rattle
#![dialect(Rust)]
use rattle_sql::{DbResult, Dialect, Query, sql};

fn books<'a>(shelf: &'a str, ids: &[i64]) -> DbResult<Query<'a>> {
    let mut q = sql!("SELECT title FROM books WHERE shelf = " {shelf});
    if ids.is_empty() {
        q.push(" AND 1 = 0");
    } else {
        q.push(" AND id IN ").bind_list(ids)?;
    }
    q.push(" ORDER BY id");
    Ok(q)
}

fn main() -> DbResult<()> {
    let q = books("children's fiction", &[2, 9])?;
    println!("{}", q.sql(Dialect::Sqlite));
    println!("{}", q.sql(Dialect::Postgres));
    assert_eq!(q.params().len(), 3);
    assert_eq!(books("fiction", &[])?.params().len(), 1);
    Ok(())
}
```

```sql
SELECT title FROM books WHERE shelf = ? AND id IN (?, ?) ORDER BY id
SELECT title FROM books WHERE shelf = $1 AND id IN ($2, $3) ORDER BY id
```

Add `//lib/sql:rattle_sql` and `@rattle//library/std` to your program's
`deps`. The example prints only SQL syntax. Apostrophes and other characters
in the shelf name remain in the first binding.

`sql!` alternates trusted literal fragments and expressions in braces.
Each expression becomes one parameter. `bind_list` adds the parentheses and
one binding per item. It rejects an empty iterator before changing the
query. Decide whether an empty selection means all rows or no rows before
adding the `IN` clause. This example returns no rows.

## Reuse a filter and choose a column

A parameter can represent a value. Choosing a table, column or SQL operator
requires choosing syntax. Restrict sort keys to the columns you intend to
expose, then quote the selected identifier.

```rattle
#![dialect(Rust)]
use rattle_sql::{DbResult, Dialect, Query, sql};

fn report<'a>(team: &'a str, after: i64, sort: &str) -> DbResult<Query<'a>> {
    let column = match sort {
        "date" => "created_at",
        "title" => "title",
        _ => return Err("Choose date or title.".into()),
    };
    let visible = sql!("team = " {team} " AND deleted_at IS NULL");
    let mut q = sql!("SELECT id, title FROM notes WHERE id > " {after});
    q.push(" AND ").append(&visible);
    q.push(" ORDER BY ").identifier(column)?.push(", id");
    Ok(q)
}

fn main() -> DbResult<()> {
    let q = report("design", 40, "date")?;
    assert!(q.sql(Dialect::Postgres).contains("id > $1 AND team = $2"));
    assert!(report("design", 40, "other").is_err());
    Ok(())
}
```

`append` copies the fragment and its bindings, renumbering only the recorded
parameter positions. `identifier` quotes one name, including any dots in it.
For a qualified name use `q.identifier("books")?.push(".").identifier("id")?`.
A misspelled double-quoted column can be interpreted as a string literal in
SQLite, so an allowlist also catches spelling errors.

## Execute the query

Add the selected driver to `deps` and use `cc_deps = []` on the hosted
executable. This complete example uses `//lib/sqlite:rattle_sqlite`.
The function `titles` works with the PostgreSQL driver's `Db` too.

```rattle
#![dialect(Rust)]
use rattle_sql::{DbResult, sql};
use rattle_sqlite::Db;

fn titles(db: &Db, shelf: &str) -> DbResult<Vec<String>> {
    let q = sql!("SELECT title FROM books WHERE shelf = " {shelf} " ORDER BY title");
    db.bind(&q).query(|row| row.text(0))
}

fn main() -> DbResult<()> {
    let db = Db::open(":memory:")?;
    db.exec("CREATE TABLE books(shelf TEXT, title TEXT)", &[])?;
    let add = sql!("INSERT INTO books VALUES (" {"history"} ", " {"Longitude"} ")");
    db.bind(&add).exec()?;
    assert_eq!(titles(&db, "history")?, vec!["Longitude".to_owned()]);
    Ok(())
}
```

Both drivers re-export `Query`, `sql!`, `Bind` and `DbResult`. Use `exec`
for writes without a result set, `query_one` for zero or one row, `query`
to collect rows and `visit` for early stopping. Keep row callbacks free of
side effects. A driver can discover a second row after mapping the first.
For another driver, pass `q.sql(dialect)` and `q.params()` separately.

Run `bazelisk test //lib/sql/... //lib/sqlite/... //lib/postgres/...`.

## Caveats / Unsupported

- `Dialect` changes placeholder syntax only. The builder does not validate SQL or translate database-specific functions, operators or types.
- `Query::new` and `push` copy SQL verbatim. Keep user data in bindings. Handwritten placeholders are neither tracked nor renumbered.
- Text and blobs stay borrowed. Keep their owners alive through execution. Bindings also accept booleans, common integer types and floats. Drivers enforce their own type and conversion rules.
- `bind_list` uses one parameter per item. It does not split large lists to fit driver limits.
- Binding `None::<i64>` or `Bind::Null` produces SQL NULL. Use `IS NULL` to match missing values. The builder leaves `=` comparisons unchanged.
