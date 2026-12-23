# job

A ledger of jobs over any ISO 9075 database. A job is one piece of work with a number and a text. Someone takes it with
a claim that ends by itself. Whoever holds it reports on it. Its text changes only by an amendment, and the earlier texts
stay. A question holds the jobs it names until the owner answers it or ends it. Nothing written is deleted.

Who wrote a row is one text, `by`, that the package gives no meaning. What a product knows about a job besides this is a
table of its own, keyed by the job's number.

| Target | What it holds |
|---|---|
| `Job` | The values and tables: `Job`, `Job.Amendment`, `Job.Claim`, `Job.Report` with its `Outcome`, `Waits` and `Job.Measure`, `Job.Question` with its answer, and `Job.Refusal`. The conditions a product's reads join in SQL: `live(at:)` for a claim, `newest(at:)` for the newest report of each job, `standing(at:)` and `stands(_:at:)` for how a job stands, `open(at:)` for a question, `made(at:)`, `held(at:)`, `text(at:)`, `questioned(at:)`, and of a job's newest report `latest(at:)`, `holder(at:)`, `outcome(at:)`, `summary(at:)` and `reported(at:)`. The interface `Job.Ledger`. |
| `Job Schema` | `Job.Schema.migrations`, for a product's migrator to register in its own sequence, and `Job.Schema.migrator` of the ledger alone. Every table's name starts with `ledger`. `Migrations.lock` holds each migration's hash. |
| `Job Store` | `Job.Write` and `Job.Read`: every write and read as a function over a borrowed connection, `at:` a moment, `on:` a connection. `Job.Store(database, now:)` answers `Job.Ledger` with one transaction around each. |
| `Job Test Support` | `Job.Laws.violations(of:)`: the laws J1 to J23, one function over any database. |

## One transaction

Each function of `Job.Write` holds the row its decision rests on before it decides: the job's row, the question's row,
or, for a new number, the row it adds. A product that writes rows of its own beside a job calls these functions inside
its own transaction, and a refusal it throws after them rolls everything back. Two who claim one job at the same moment
leave one holder.

```swift
try await database.write(lifting: Job.Refusal.self) { connection throws(Job.Refusal) in
    let claim = try Job.Write.claim(number, by: name, minutes: nil, at: now, on: connection)
    // The product's own row, keyed by the job's number and the claim's number.
}
```

## Reads

`Job.Ledger` reads one job as it stands (`Job.Status`: its latest text, its standing, its holder, its latest report and
what holds it), and its amendments, claims and reports, and the questions, open or all. `jobs` lists jobs newest first,
for some numbers or all and in some standings or all, as `Job.Line`: the holder and the newest report's outcome, summary
and moment, without its body. Every list takes a bound and an `after` (for jobs, a `before`) and answers an `SQL.Page`,
which says whether more follow. A statement that joins its own tables by job number selects `Job.Line.columns(of:at:)`. A read as it stood at a moment counts a job without a
time of adding as already there.

## Laws

`Job.Laws.violations(of:)` runs each law on a fresh database that its argument makes, and answers the violations per
rule. The tests run it on SQLite, and on PostgreSQL when `POSTGRES_HOST` is set.
