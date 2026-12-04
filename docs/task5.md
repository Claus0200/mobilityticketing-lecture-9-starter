## Task 5 – Compare Isolation Levels

Tested the unsafe read-then-write booking sequence using `REPEATABLE READ` and `SERIALIZABLE`.

- REPEATABLE READ: Both sessions read the same initial seat count. After A committed, B's stale update resulted in a serialization failure (`40001`).
- SERIALIZABLE: Repeated the experiment at serializable isolation. PostgreSQL also detected the conflicting transactions and required the failed transaction to be retried.
- Retry: After a `40001` error, the entire transaction must be rolled back and restarted. All availability reads and writes must be repeated using fresh data. Retrying only the failed statement with the old value is insufficient.
- Comparison: Both isolation levels can prevent this particular race, but SERIALIZABLE provides stronger guarantees. REPEATABLE READ can still allow write skew, where concurrent transactions make decisions based on the same snapshot and violate a multi-row business rule.
- Application handling: Retry the entire transaction on `40001`, with a limited number of attempts (e.g. 3). If all attempts fail, inform the passenger that the booking could not be completed and ask them to try again.
- External payments: Payments should not be performed directly inside the retry loop because repeating a transaction could charge the passenger multiple times. Use idempotent payment operations or a separate payment workflow.

**Conclusion:** Higher isolation levels help prevent concurrency anomalies, but protecting one shared counter does not guarantee that every multi-row business rule is safe.