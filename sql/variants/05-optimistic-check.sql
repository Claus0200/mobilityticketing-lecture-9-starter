-- Optimistic booking implementation.
-- Reads the current count and updates only if it has not changed.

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
    v_observed integer;
    v_booking_id bigint;
BEGIN
    -- Read the current seat count.
    SELECT reserved_seats
    INTO v_observed
    FROM lab09.trips
    WHERE id = p_trip_id
      AND status = 'Scheduled';

    IF NOT FOUND THEN
        RETURN NULL;
    END IF;

    -- Update only if the count is still what we observed.
    UPDATE lab09.trips
    SET reserved_seats = reserved_seats + 1
    WHERE id = p_trip_id
      AND status = 'Scheduled'
      AND reserved_seats = v_observed
      AND reserved_seats < capacity
    RETURNING id INTO v_trip_id;

    IF NOT FOUND THEN
        RETURN NULL;
    END IF;

    -- Insert only after the optimistic check succeeds.
    INSERT INTO lab09.bookings (request_id, passenger_id, trip_id)
    VALUES (p_request_id, p_passenger_id, p_trip_id)
    RETURNING id INTO v_booking_id;

    RETURN v_booking_id;
END;
$$;