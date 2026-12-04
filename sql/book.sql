-- Your implementation goes here. Run `bash /lab/run.sh load` after editing.
-- The function runs in the caller's transaction; do not COMMIT inside it.

CREATE OR REPLACE FUNCTION lab09.book(
    p_request_id text,
    p_passenger_id text,
    p_trip_id text
)
RETURNS bigint
LANGUAGE plpgsql
AS $$
DECLARE
    v_booking_id bigint;
    v_existing_passenger text;
    v_existing_trip text;
    v_trip_id text;
BEGIN
    -- First check whether this request has already succeeded.
    SELECT id, passenger_id, trip_id
    INTO v_booking_id, v_existing_passenger, v_existing_trip
    FROM lab09.bookings
    WHERE request_id = p_request_id;

    IF FOUND THEN
        IF v_existing_passenger = p_passenger_id
           AND v_existing_trip = p_trip_id THEN
            -- Same request and same details: return original ID.
            RETURN v_booking_id;
        ELSE
            RAISE EXCEPTION
                'Request ID % has already been used with different details',
                p_request_id;
        END IF;
    END IF;

    -- Keep the capacity update and booking insert together
    -- in a subtransaction so a duplicate insert rolls back
    -- the counter update as well.
    BEGIN
        UPDATE lab09.trips
        SET reserved_seats = reserved_seats + 1
        WHERE id = p_trip_id
          AND status = 'Scheduled'
          AND reserved_seats < capacity
        RETURNING id INTO v_trip_id;

        IF NOT FOUND THEN
            RETURN NULL;
        END IF;

        INSERT INTO lab09.bookings (
            request_id,
            passenger_id,
            trip_id
        )
        VALUES (
            p_request_id,
            p_passenger_id,
            p_trip_id
        )
        RETURNING id INTO v_booking_id;

        RETURN v_booking_id;

    EXCEPTION WHEN unique_violation THEN
        -- Another transaction may have inserted this request
        -- while this transaction was waiting.
        SELECT id, passenger_id, trip_id
        INTO v_booking_id, v_existing_passenger, v_existing_trip
        FROM lab09.bookings
        WHERE request_id = p_request_id;

        IF NOT FOUND THEN
            RAISE;
        END IF;

        IF v_existing_passenger = p_passenger_id
           AND v_existing_trip = p_trip_id THEN
            RETURN v_booking_id;
        ELSE
            RAISE EXCEPTION
                'Request ID % has already been used with different details',
                p_request_id;
        END IF;
    END;
END;
$$;
