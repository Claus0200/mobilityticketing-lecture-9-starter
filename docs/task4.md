## Task 4 – Optimistic Check

I implemented an optimistic booking method that reads `reserved_seats` and updates the trip only if the value is still unchanged and capacity is available.

- T-TWO: Both sessions read the same seat count. A committed first, causing B's optimistic check to affect zero rows. B rolled back, read the updated count in a new transaction, and retried.
- T-LAST: Repeated the test with A committing and rolling back to observe how B behaves in both cases.
- Comparison: Unlike the conditional-update version, the optimistic check detects stale reads and may require a retry. It can still wait for row locks when updating a row another transaction has locked.
- Limitation: Comparing only the seat count can miss changes if the count changes and later returns to its original value (the ABA problem). A version column incremented on every relevant change would detect this because the version would no longer match.

**Conclusion:** Optimistic checks detect stale reads, but a failed check does not necessarily mean the trip is full. Another transaction may simply have changed the count.