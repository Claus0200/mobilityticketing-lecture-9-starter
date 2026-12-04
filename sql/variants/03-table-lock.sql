-- Table-lock booking implementation.
-- Locks the entire trips table before checking availability.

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
BEGIN
    LOCK TABLE lab09.trips IN EXCLUSIVE MODE;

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