## 1. Reproduce the double booking


 id      |  status   | capacity | reserved_seats | booking_count | counts_agree 
-------------+-----------+----------+----------------+---------------+--------------
 T-CANCELLED | Cancelled |        1 |              0 |             0 | t
 T-LAST      | Scheduled |        1 |              1 |             2 | f
 T-OTHER     | Scheduled |        2 |              0 |             0 | t
 T-TWO       | Scheduled |        2 |              0 |             0 | t
(4 rows)

 id | request_id | passenger_id | trip_id 
----+------------+--------------+---------
  1 | unsafe-A   | passenger-A  | T-LAST
  2 | unsafe-B   | passenger-B  | T-LAST
(2 rows)

The final database state showed:

- Capacity: 1
- Reserved seats: 1
- Booking rows: 2
- Counts agree: false

Two passengers successfully booked a trip with only one available seat.