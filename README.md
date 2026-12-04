# MobilityTicketing: Lecture 9 starter

## Work and evidence

### Lecture 5 - https://github.com/Claus0200/mobilityticketing-lecture-5-starter

Journey-search document model and queries [link](https://github.com/Claus0200/mobilityticketing-lecture-5-starter/tree/main/database/mongodb/lecture05)

Evidence [link](https://github.com/Claus0200/mobilityticketing-lecture-5-starter/tree/main/docs)

### Lecture 6 - https://github.com/Claus0200/mobilityticketing-lecture-6-starter

Redis cache implementation [link](https://github.com/Claus0200/mobilityticketing-lecture-6-starter/tree/main/database/redis/lecture06/CacheLab)

Evidence [link](https://github.com/Claus0200/mobilityticketing-lecture-6-starter/tree/main/docs/lecture6)

### Lecture 7 - https://github.com/Claus0200/mobilityticketing-lecture-7-starter

Implementation [link](https://github.com/Claus0200/mobilityticketing-lecture-7-starter/tree/main/src/MobilityTicketing.Lecture07)
Design [link](https://github.com/Claus0200/mobilityticketing-lecture-7-starter/blob/main/docs/design.md)

Evidence [link](https://github.com/Claus0200/mobilityticketing-lecture-7-starter/blob/main/docs/evidence/lecture07/results.md)

### Lecture 8 - https://github.com/Claus0200/mobilityticketing-lecture-8-starter

Candidate.sql [link](https://github.com/Claus0200/mobilityticketing-lecture-8-starter/blob/main/queries/candidate.sql)
Indexes.sql [link](https://github.com/Claus0200/mobilityticketing-lecture-8-starter/blob/main/queries/indexes.sql)

Evidence [link](https://github.com/Claus0200/mobilityticketing-lecture-8-starter/blob/main/docs/evidence.md)

### Lecture 9 - https://github.com/Claus0200/mobilityticketing-lecture-9-starter

Different variants [link](https://github.com/Claus0200/mobilityticketing-lecture-9-starter/tree/main/sql/variants)
Book.sql [link](https://github.com/Claus0200/mobilityticketing-lecture-9-starter/blob/main/sql/book.sql)

Evidence [link](https://github.com/Claus0200/mobilityticketing-lecture-9-starter/tree/main/docs)


## Two decisions worth discussing

### Decision 1 Indexing and query performance - Lecture 8

I chose to use indexes to improve query performance for frequently executed queries, such as searching for departures and retrieving ticket validation history. However, indexes also introduce additional storage requirements and make INSERT, UPDATE and DELETE operations more expensive. Therefore, indexes should be selected based on actual query patterns and execution plans rather than added everywhere. Evidence [link](https://github.com/Claus0200/mobilityticketing-lecture-8-starter/blob/main/docs/evidence.md)

### Decision 2 Cache invalidation and data consistency - Lecture 6

I chose to invalidate the cached departure search results when a trip is cancelled in MongoDB. This ensures that users do not continue seeing cancelled departures from outdated cached data. I tested this by cancelling the LAB05-T-OK departure and comparing the cached and uncached search results. I found that deleting the relevant cache key forced the next search to retrieve the updated data from MongoDB.

The trade-off is that cache invalidation introduces additional complexity. If the cache is not invalidated correctly, users may receive stale information. Evidence [link](https://github.com/Claus0200/mobilityticketing-lecture-6-starter/blob/main/database/redis/lecture06/CacheLab/CachedJourneySearch.cs)

### One limitation or open question - Lecture 6

One limitation of using Redis caching is that cached data can become outdated when the underlying MongoDB data changes. Although cache invalidation and TTL reduce this problem, there can still be a short period where users receive stale information. An open question is how to guarantee that important changes, such as trip cancellations, are reflected immediately across all cached results without significantly reducing the performance benefits of caching.


# Setup for lecture 9

PostgreSQL 17 environment, fixture data, SQL scripts and a booking-function stub.
Requires Docker with Compose. Run shell commands from this repository's root.

## Start

```sh
docker compose up -d --wait postgres
docker compose exec -T postgres bash /lab/run.sh reset
```

The database is `mobility_l09`, with user and password `mobility`. It runs inside
the container. No host port or local PostgreSQL installation is required.

## Commands

```sh
docker compose exec -T postgres bash /lab/run.sh load
docker compose exec -T postgres bash /lab/run.sh inspect
docker compose exec -T postgres bash /lab/run.sh check
```

| Command | Effect |
| --- | --- |
| `reset` | Recreates `lab09`, restores fixture data and loads `sql/book.sql`. |
| `load` | Loads `sql/book.sql` without resetting data. |
| `inspect` | Prints trip counters and booking counts. |
| `check` | Runs the supplied checks. Temporary fixture changes are rolled back. |

`reset` does not change files on your computer. End open database transactions
before resetting or running checks. The checks fail while `sql/book.sql` contains
the initial stub.

## Open a database session

```sh
docker compose exec postgres psql -X -U mobility -d mobility_l09 -v ON_ERROR_STOP=1 -v VERBOSITY=verbose
```

Run this command in each terminal when multiple sessions are needed. At the
`psql` prompt:

```sql
\pset pager off
```

Use `\i /lab/sql/filename.sql` to run a SQL file. Files in this repository are
mounted at `/lab` inside the container. Use `\q` to exit. After an error inside a
transaction, run `ROLLBACK;` before starting another transaction.

## Files

| Path | Contents |
| --- | --- |
| `compose.yaml` | PostgreSQL container and persistent data volume. |
| `database/setup.sql` | Schema and fixture data. |
| `sql/book.sql` | Booking-function stub loaded by `reset` and `load`. |
| `sql/unsafe-read.sql` | Reads fixture data into psql variables. |
| `sql/unsafe-write.sql` | Uses variables populated by the read script. |
| `sql/inspect.sql` | Database inspection query. |
| `sql/check.sql` | Supplied function checks. |
| `sql/variants/` | Empty directory for additional SQL files. |
| `docs/evidence.md` | Empty notes file. |

The unsafe scripts require psql variables named `trip_id`, `request_id` and
`passenger_id`. Set them with `\set variable_name value`. Run the read script
before the write script in the same session. They do not begin or end a transaction.

The function signature is:

```sql
lab09.book(p_request_id text, p_passenger_id text, p_trip_id text) RETURNS bigint
```

## Save output

From a shell:

```sh
docker compose exec -T postgres bash /lab/run.sh inspect > docs/result.txt
```

## Stop and troubleshoot

```sh
docker compose stop
docker compose logs postgres
```

Stopping preserves the database volume. If a query waits, check for an unfinished
transaction in another session. The supplied checks use a five-second lock timeout.
