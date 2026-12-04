# Task 3 – Explicit Locks

I tested all three locking methods:

- Row lock (SELECT FOR UPDATE): A second booking for the same trip waited. Different trips could be booked concurrently. Both commit and rollback tests passed.

- Table lock (LOCK TABLE ... IN EXCLUSIVE MODE): Booking transactions waited even when requesting different trips. Both commit and rollback tests passed.

- Advisory lock (pg_advisory_xact_lock): Bookings for the same trip waited, while different trips proceeded concurrently. Both commit and rollback tests passed.

- Unsafe path: A direct update without acquiring the advisory lock still encountered the row lock. After A committed, B failed with a capacity check violation (23514).

**Conclusion**: Row and advisory locks allow better concurrency than table locks. Advisory locks only work when all relevant code paths follow the same locking convention.