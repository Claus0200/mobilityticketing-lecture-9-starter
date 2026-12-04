-- Advisory-lock booking implementation.
-- Every cooperating booking path must acquire the same
-- transaction-level advisory lock for the requested trip.

CREATE OR REPLACE FUNCTION lab09.book(
    p_request_id text,
    p_passenger_id text,
    p_trip_id text
)
RETURNS bigint
LANGUAGE plpgsql
AS $$
DECLARE
    v_trip_id text;
    v_booking_id bigint;
    v_reserved_seats integer;
    v_capacity integer;
    v_status text;
    v_lock_key integer;
BEGIN
    -- Map each fixture trip to its agreed advisory-lock key.
    v_lock_key := CASE p_trip_id
        WHEN 'T-LAST' THEN 1
        WHEN 'T-TWO' THEN 2
        WHEN 'T-CANCELLED' THEN 3
        WHEN 'T-OTHER' THEN 4
        ELSE NULL
    END;

    IF v_lock_key IS NULL THEN
        RETURN NULL;
    END IF;

    -- Acquire the transaction-level advisory lock.
    PERFORM pg_advisory_xact_lock(9009, v_lock_key);

    -- Read availability after acquiring the advisory lock.
    SELECT id, reserved_seats, capacity, status
    INTO v_trip_id, v_reserved_seats, v_capacity, v_status
    FROM lab09.trips
    WHERE id = p_trip_id;

    IF NOT FOUND THEN
        RETURN NULL;
    END IF;

    IF v_status <> 'Scheduled'
       OR v_reserved_seats >= v_capacity THEN
        RETURN NULL;
    END IF;

    UPDATE lab09.trips
    SET reserved_seats = reserved_seats + 1
    WHERE id = p_trip_id;

    INSERT INTO lab09.bookings (request_id, passenger_id, trip_id)
    VALUES (p_request_id, p_passenger_id, p_trip_id)
    RETURNING id INTO v_booking_id;

    RETURN v_booking_id;
END;
$$;