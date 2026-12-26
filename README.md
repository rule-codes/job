# job

A ledger of jobs: who took one, what was reported, what was asked and answered, over any ISO 9075 database.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/job", branch: "main")`
- `.product(name: "Job", package: "job")`
- `.product(name: "Job Schema", package: "job")`
- `.product(name: "Job Store", package: "job")`
- `.product(name: "Job API", package: "job")`
- `.product(name: "Job Test Support", package: "job")`

Module `Async` here has the same name as the one of vapor/core; to use both, write:

`.product(name: "Async", package: "core", moduleAliases: ["Async": "VaporAsync"])`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `HTTP` here has the same name as the one of Zewo/zewo, and no alias is known to build both into one app.

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Path` here has the same name as the one of mxcl/path.swift; to use both, write:

`.product(name: "Path", package: "path.swift", moduleAliases: ["Path": "MXPath"])`

Module `Path` here has the same name as the one of mxcl/swift-sh, and no alias is known to build both into one app.

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Job` (library)
- `Job Schema` (library)
- `Job Store` (library)
- `Job API` (library)
- `Job Test Support` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Job

- `Job` (struct)
- `Job.Amendment` (struct)
- `Job.Amendment.Number` (typealias)
- `Job.Amendment.Row` (struct)
- `Job.Claim` (struct)
- `Job.Claim.Number` (typealias)
- `Job.Later` (enum)
- `Job.Ledger` (struct)
- `Job.Ledger.Interface` (protocol)
- `Job.Line` (struct)
- `Job.Measure` (struct)
- `Job.Measure.Row` (struct)
- `Job.Measure.Value` (typealias)
- `Job.Number` (typealias)
- `Job.Question` (struct)
- `Job.Question.Answer` (struct)
- `Job.Question.Ending` (struct)
- `Job.Question.Number` (typealias)
- `Job.Question.Row` (struct)
- `Job.Question.Settled` (enum)
- `Job.Question.Verdict` (enum)
- `Job.Question.Waiting` (struct)
- `Job.Refusal` (enum)
- `Job.Refusal.Coder` (struct)
- `Job.Report` (struct)
- `Job.Report.Number` (typealias)
- `Job.Report.Outcome` (enum)
- `Job.Report.Row` (struct)
- `Job.Report.Waits` (enum)
- `Job.Standing` (enum)
- `Job.Status` (struct)
- `Job.Wanted` (struct)

### Job_Schema

- `Job.Schema` (enum)

### Job_Store

- `Job.Read` (enum)
- `Job.Store` (struct)
- `Job.Write` (enum)

### Job_Test_Support

- `Job.Laws` (enum)
- `Job.Laws.Clock` (class)
- `Job.Laws.Fixture` (struct)
- `Job.Laws.Found` (struct)
- `Job.Laws.Law` (typealias)

## Operations

### `Job.Ledger`

- `add(jobs:)`
- `amend(job:by:text:)`
- `claim(job:by:minutes:)`
- `release(job:by:)`
- `report(job:by:outcome:summary:body:measures:waits:)`
- `ask(subject:by:text:jobs:)`
- `name(question:jobs:)`
- `answer(question:by:text:approved:)`
- `end(question:by:)`
- `restate(question:text:)`
- `status(job:)`
- `jobs(numbers:standings:before:limit:)`
- `amendments(job:after:limit:)`
- `claims(job:after:limit:)`
- `reports(job:after:limit:)`
- `question(number:)`
- `questions(open:after:limit:)`

## Left out

- A meaning for `by`, the text of who wrote a row: a product gives it one.
- What a product knows about a job besides what the ledger holds: that is a table of the product's own, keyed by the job's number. Every table of the ledger has a name that starts with `ledger`.
- Deleting: the ledger has no operation that deletes what was written.
- A time of adding for a job that has none: a read as it stood at a moment counts such a job as already there.
