## 2a. Use a conditional update

     id      |  status   | capacity | reserved_seats | booking_count | counts_agree 
-------------+-----------+----------+----------------+---------------+--------------
 T-CANCELLED | Cancelled |        1 |              0 |             0 | t
 T-LAST      | Scheduled |        1 |              1 |             1 | t
 T-OTHER     | Scheduled |        2 |              0 |             0 | t
 T-TWO       | Scheduled |        2 |              0 |             0 | t
(4 rows)

 id | request_id | passenger_id | trip_id 
----+------------+--------------+---------
  1 | unsafe-A   | passenger-A  | T-LAST
(1 row)


The final database state showed:
- Capacity: 1
- Reserved seats: 1
- Booking rows: 1
- Counts agree: true

The update failed with check_violation. Session B transaction was aborted, so its booking insert was not executed. Session B was rolled back.


## 2b. competing booking

The booking function was implemented using a conditional update:

'UPDATE lab09.trips
SET reserved_seats = reserved_seats + 1
WHERE id = p_trip_id
  AND status = 'Scheduled'
  AND reserved_seats < capacity
RETURNING id INTO v_trip_id;'


### Session A commits

     id      |  status   | capacity | reserved_seats | booking_count | counts_agree 
-------------+-----------+----------+----------------+---------------+--------------
 T-CANCELLED | Cancelled |        1 |              0 |             0 | t
 T-LAST      | Scheduled |        1 |              1 |             1 | t
 T-OTHER     | Scheduled |        2 |              0 |             0 | t
 T-TWO       | Scheduled |        2 |              0 |             0 | t
(4 rows)

 id | request_id | passenger_id | trip_id 
----+------------+--------------+---------
  1 | request-A  | passenger-A  | T-LAST
(1 row)

The final database state showed:
- Capacity: 1
- Reserved seats: 1
- Booking rows: 1
- Existing booking: request-A
- Counts agree: true

### Session A rolls back


     id      |  status   | capacity | reserved_seats | booking_count | counts_agree 
-------------+-----------+----------+----------------+---------------+--------------
 T-CANCELLED | Cancelled |        1 |              0 |             0 | t
 T-LAST      | Scheduled |        1 |              1 |             1 | t
 T-OTHER     | Scheduled |        2 |              0 |             0 | t
 T-TWO       | Scheduled |        2 |              0 |             0 | t
(4 rows)

 id | request_id | passenger_id | trip_id 
----+------------+--------------+---------
  2 | request-B  | passenger-B  | T-LAST
(1 row)


The final database state showed:
- Capacity: 1
- Reserved seats: 1
- Booking rows: 1
- Existing booking: request-B
- Counts agree: true

### Explanation

The conditional UPDATE makes the capacity decision. The database checks that the trip is scheduled and that reserved_seats is less than capacity as part of the same statement that increments the counter.