--
-- PostgreSQL database dump
--

\restrict sJA30tIV8uY0D2yZLJIkXM2VmRfH711CykBUdSmeozNWDlE1SiPMWnSVcV3FVMv

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: class_occupancy_pct(integer, integer, integer, integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.class_occupancy_pct(p_trip_id integer, p_seat_class_id integer, p_from_stop integer, p_to_stop integer) RETURNS numeric
    LANGUAGE sql STABLE
    AS $$
    WITH cap AS (
        SELECT count(*) AS total
        FROM trips t
        JOIN wagons w ON w.train_id = t.train_id
        JOIN seats  s ON s.wagon_id = w.wagon_id
        WHERE t.trip_id = p_trip_id
          AND w.seat_class_id = p_seat_class_id
    ),
    occ AS (
        SELECT ts.segment_no, count(*) AS taken
        FROM ticket_segments ts
        JOIN seats  s ON s.seat_id  = ts.seat_id
        JOIN wagons w ON w.wagon_id = s.wagon_id
        WHERE ts.trip_id = p_trip_id
          AND w.seat_class_id = p_seat_class_id
          AND ts.segment_no BETWEEN p_from_stop AND p_to_stop - 1
        GROUP BY ts.segment_no
    )
    SELECT round(
        COALESCE((SELECT max(taken) FROM occ), 0) * 100.0
        / NULLIF((SELECT total FROM cap), 0), 2)
$$;


--
-- Name: price_quote(integer, integer, integer, integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.price_quote(p_trip_id integer, p_seat_class_id integer, p_from_stop integer, p_to_stop integer) RETURNS TABLE(distance_km numeric, base_fare_tl numeric, per_km_tl numeric, class_mult numeric, occupancy_pct numeric, occupancy_mult numeric, price_tl numeric)
    LANGUAGE plpgsql STABLE
    AS $$
DECLARE
    v_route     integer;
    v_type      integer;
    v_max_stop  integer;
    v_km        numeric;
    v_base      numeric;
    v_perkm     numeric;
    v_class     numeric;
    v_occ       numeric;
    v_occm      numeric;
BEGIN
    SELECT t.route_id, tr.train_type_id
      INTO v_route, v_type
      FROM trips t
      JOIN trains tr ON tr.train_id = t.train_id
     WHERE t.trip_id = p_trip_id;
    IF v_route IS NULL THEN
        RAISE EXCEPTION 'Sefer bulunamadi: %', p_trip_id;
    END IF;

    SELECT max(stop_order) INTO v_max_stop
      FROM route_stops WHERE route_id = v_route;
    IF p_from_stop < 1 OR p_to_stop > v_max_stop OR p_from_stop >= p_to_stop THEN
        RAISE EXCEPTION 'Gecersiz durak araligi: % -> % (hatta 1..% durak var)',
                        p_from_stop, p_to_stop, v_max_stop;
    END IF;

    SELECT e.km_from_start - b.km_from_start
      INTO v_km
      FROM route_stops b, route_stops e
     WHERE b.route_id = v_route AND b.stop_order = p_from_stop
       AND e.route_id = v_route AND e.stop_order = p_to_stop;

    SELECT tt.base_fare, tt.price_per_km
      INTO v_base, v_perkm
      FROM train_types tt
     WHERE tt.train_type_id = v_type;

    SELECT sc.price_multiplier INTO v_class
      FROM seat_classes sc
     WHERE sc.seat_class_id = p_seat_class_id;
    IF v_class IS NULL THEN
        RAISE EXCEPTION 'Koltuk sinifi bulunamadi: %', p_seat_class_id;
    END IF;

    v_occ := class_occupancy_pct(p_trip_id, p_seat_class_id, p_from_stop, p_to_stop);
    IF v_occ IS NULL THEN
        RAISE EXCEPTION 'Bu seferde bu siniftan koltuk yok (sefer %, sinif %)',
                        p_trip_id, p_seat_class_id;
    END IF;

    SELECT ot.multiplier INTO v_occm
      FROM occupancy_tiers ot
     WHERE v_occ >= ot.min_pct AND v_occ < ot.max_pct;

    RETURN QUERY SELECT
        v_km, v_base, v_perkm, v_class, v_occ, v_occm,
        round((v_base + v_km * v_perkm) * v_class * v_occm, 2);
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: occupancy_tiers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.occupancy_tiers (
    tier_id integer NOT NULL,
    min_pct integer NOT NULL,
    max_pct integer NOT NULL,
    multiplier numeric(4,2) NOT NULL,
    CONSTRAINT occupancy_tiers_check CHECK ((min_pct < max_pct)),
    CONSTRAINT occupancy_tiers_max_pct_check CHECK ((max_pct <= 101)),
    CONSTRAINT occupancy_tiers_min_pct_check CHECK ((min_pct >= 0)),
    CONSTRAINT occupancy_tiers_multiplier_check CHECK ((multiplier > (0)::numeric))
);


--
-- Name: occupancy_tiers_tier_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.occupancy_tiers_tier_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: occupancy_tiers_tier_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.occupancy_tiers_tier_id_seq OWNED BY public.occupancy_tiers.tier_id;


--
-- Name: route_stops; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.route_stops (
    route_id integer NOT NULL,
    stop_order integer NOT NULL,
    station_id integer NOT NULL,
    km_from_start numeric(7,1) NOT NULL,
    CONSTRAINT route_stops_km_from_start_check CHECK ((km_from_start >= (0)::numeric)),
    CONSTRAINT route_stops_stop_order_check CHECK ((stop_order >= 1))
);


--
-- Name: routes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.routes (
    route_id integer NOT NULL,
    name character varying(100) NOT NULL
);


--
-- Name: routes_route_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.routes_route_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: routes_route_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.routes_route_id_seq OWNED BY public.routes.route_id;


--
-- Name: seat_classes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.seat_classes (
    seat_class_id integer NOT NULL,
    name character varying(20) NOT NULL,
    price_multiplier numeric(4,2) NOT NULL,
    seat_area_factor numeric(3,1) DEFAULT 1.0 NOT NULL,
    has_minibar boolean DEFAULT false NOT NULL,
    CONSTRAINT seat_classes_price_multiplier_check CHECK ((price_multiplier > (0)::numeric)),
    CONSTRAINT seat_classes_seat_area_factor_check CHECK ((seat_area_factor > (0)::numeric))
);


--
-- Name: seat_classes_seat_class_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seat_classes_seat_class_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seat_classes_seat_class_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.seat_classes_seat_class_id_seq OWNED BY public.seat_classes.seat_class_id;


--
-- Name: seats; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.seats (
    seat_id integer NOT NULL,
    wagon_id integer NOT NULL,
    row_no integer NOT NULL,
    col_letter character(1) NOT NULL,
    CONSTRAINT seats_col_letter_check CHECK ((col_letter = ANY (ARRAY['A'::bpchar, 'B'::bpchar, 'C'::bpchar, 'D'::bpchar]))),
    CONSTRAINT seats_row_no_check CHECK ((row_no >= 1))
);


--
-- Name: seats_seat_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seats_seat_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seats_seat_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.seats_seat_id_seq OWNED BY public.seats.seat_id;


--
-- Name: stations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.stations (
    station_id integer NOT NULL,
    name character varying(50) NOT NULL,
    province character varying(50) NOT NULL,
    station_type character varying(10) NOT NULL,
    CONSTRAINT stations_station_type_check CHECK (((station_type)::text = ANY ((ARRAY['province'::character varying, 'district'::character varying])::text[])))
);


--
-- Name: stations_station_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.stations_station_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: stations_station_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.stations_station_id_seq OWNED BY public.stations.station_id;


--
-- Name: ticket_segments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ticket_segments (
    trip_id integer NOT NULL,
    seat_id integer NOT NULL,
    segment_no integer NOT NULL,
    ticket_id integer NOT NULL,
    CONSTRAINT ticket_segments_segment_no_check CHECK ((segment_no >= 1))
);


--
-- Name: tickets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tickets (
    ticket_id integer NOT NULL,
    trip_id integer NOT NULL,
    seat_id integer NOT NULL,
    from_stop_order integer NOT NULL,
    to_stop_order integer NOT NULL,
    passenger_name character varying(100) NOT NULL,
    price numeric(8,2) NOT NULL,
    status character varying(15) DEFAULT 'booked'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT tickets_check CHECK ((from_stop_order < to_stop_order)),
    CONSTRAINT tickets_from_stop_order_check CHECK ((from_stop_order >= 1)),
    CONSTRAINT tickets_price_check CHECK ((price >= (0)::numeric)),
    CONSTRAINT tickets_status_check CHECK (((status)::text = ANY ((ARRAY['booked'::character varying, 'cancelled'::character varying])::text[])))
);


--
-- Name: tickets_ticket_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tickets_ticket_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tickets_ticket_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tickets_ticket_id_seq OWNED BY public.tickets.ticket_id;


--
-- Name: train_types; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.train_types (
    train_type_id integer NOT NULL,
    name character varying(20) NOT NULL,
    base_fare numeric(6,2) NOT NULL,
    price_per_km numeric(6,2) NOT NULL,
    avg_speed_kmh integer NOT NULL,
    CONSTRAINT train_types_avg_speed_kmh_check CHECK ((avg_speed_kmh > 0)),
    CONSTRAINT train_types_base_fare_check CHECK ((base_fare >= (0)::numeric)),
    CONSTRAINT train_types_price_per_km_check CHECK ((price_per_km > (0)::numeric))
);


--
-- Name: train_types_train_type_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.train_types_train_type_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: train_types_train_type_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.train_types_train_type_id_seq OWNED BY public.train_types.train_type_id;


--
-- Name: trains; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.trains (
    train_id integer NOT NULL,
    code character varying(20) NOT NULL,
    train_type_id integer NOT NULL
);


--
-- Name: trains_train_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.trains_train_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: trains_train_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.trains_train_id_seq OWNED BY public.trains.train_id;


--
-- Name: trips; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.trips (
    trip_id integer NOT NULL,
    train_id integer NOT NULL,
    route_id integer NOT NULL,
    departure_time timestamp without time zone NOT NULL
);


--
-- Name: trips_trip_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.trips_trip_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: trips_trip_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.trips_trip_id_seq OWNED BY public.trips.trip_id;


--
-- Name: wagons; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.wagons (
    wagon_id integer NOT NULL,
    train_id integer NOT NULL,
    wagon_no integer NOT NULL,
    seat_class_id integer NOT NULL,
    CONSTRAINT wagons_wagon_no_check CHECK ((wagon_no >= 1))
);


--
-- Name: wagons_wagon_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.wagons_wagon_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: wagons_wagon_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.wagons_wagon_id_seq OWNED BY public.wagons.wagon_id;


--
-- Name: occupancy_tiers tier_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.occupancy_tiers ALTER COLUMN tier_id SET DEFAULT nextval('public.occupancy_tiers_tier_id_seq'::regclass);


--
-- Name: routes route_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.routes ALTER COLUMN route_id SET DEFAULT nextval('public.routes_route_id_seq'::regclass);


--
-- Name: seat_classes seat_class_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.seat_classes ALTER COLUMN seat_class_id SET DEFAULT nextval('public.seat_classes_seat_class_id_seq'::regclass);


--
-- Name: seats seat_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.seats ALTER COLUMN seat_id SET DEFAULT nextval('public.seats_seat_id_seq'::regclass);


--
-- Name: stations station_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stations ALTER COLUMN station_id SET DEFAULT nextval('public.stations_station_id_seq'::regclass);


--
-- Name: tickets ticket_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tickets ALTER COLUMN ticket_id SET DEFAULT nextval('public.tickets_ticket_id_seq'::regclass);


--
-- Name: train_types train_type_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.train_types ALTER COLUMN train_type_id SET DEFAULT nextval('public.train_types_train_type_id_seq'::regclass);


--
-- Name: trains train_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trains ALTER COLUMN train_id SET DEFAULT nextval('public.trains_train_id_seq'::regclass);


--
-- Name: trips trip_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trips ALTER COLUMN trip_id SET DEFAULT nextval('public.trips_trip_id_seq'::regclass);


--
-- Name: wagons wagon_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wagons ALTER COLUMN wagon_id SET DEFAULT nextval('public.wagons_wagon_id_seq'::regclass);


--
-- Name: occupancy_tiers occupancy_tiers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.occupancy_tiers
    ADD CONSTRAINT occupancy_tiers_pkey PRIMARY KEY (tier_id);


--
-- Name: route_stops route_stops_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.route_stops
    ADD CONSTRAINT route_stops_pkey PRIMARY KEY (route_id, stop_order);


--
-- Name: route_stops route_stops_route_id_station_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.route_stops
    ADD CONSTRAINT route_stops_route_id_station_id_key UNIQUE (route_id, station_id);


--
-- Name: routes routes_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.routes
    ADD CONSTRAINT routes_name_key UNIQUE (name);


--
-- Name: routes routes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.routes
    ADD CONSTRAINT routes_pkey PRIMARY KEY (route_id);


--
-- Name: seat_classes seat_classes_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.seat_classes
    ADD CONSTRAINT seat_classes_name_key UNIQUE (name);


--
-- Name: seat_classes seat_classes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.seat_classes
    ADD CONSTRAINT seat_classes_pkey PRIMARY KEY (seat_class_id);


--
-- Name: seats seats_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.seats
    ADD CONSTRAINT seats_pkey PRIMARY KEY (seat_id);


--
-- Name: seats seats_wagon_id_row_no_col_letter_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.seats
    ADD CONSTRAINT seats_wagon_id_row_no_col_letter_key UNIQUE (wagon_id, row_no, col_letter);


--
-- Name: stations stations_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stations
    ADD CONSTRAINT stations_name_key UNIQUE (name);


--
-- Name: stations stations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stations
    ADD CONSTRAINT stations_pkey PRIMARY KEY (station_id);


--
-- Name: ticket_segments ticket_segments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ticket_segments
    ADD CONSTRAINT ticket_segments_pkey PRIMARY KEY (trip_id, seat_id, segment_no);


--
-- Name: tickets tickets_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tickets
    ADD CONSTRAINT tickets_pkey PRIMARY KEY (ticket_id);


--
-- Name: tickets tickets_ticket_id_trip_id_seat_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tickets
    ADD CONSTRAINT tickets_ticket_id_trip_id_seat_id_key UNIQUE (ticket_id, trip_id, seat_id);


--
-- Name: train_types train_types_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.train_types
    ADD CONSTRAINT train_types_name_key UNIQUE (name);


--
-- Name: train_types train_types_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.train_types
    ADD CONSTRAINT train_types_pkey PRIMARY KEY (train_type_id);


--
-- Name: trains trains_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trains
    ADD CONSTRAINT trains_code_key UNIQUE (code);


--
-- Name: trains trains_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trains
    ADD CONSTRAINT trains_pkey PRIMARY KEY (train_id);


--
-- Name: trips trips_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trips
    ADD CONSTRAINT trips_pkey PRIMARY KEY (trip_id);


--
-- Name: wagons wagons_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wagons
    ADD CONSTRAINT wagons_pkey PRIMARY KEY (wagon_id);


--
-- Name: wagons wagons_train_id_wagon_no_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wagons
    ADD CONSTRAINT wagons_train_id_wagon_no_key UNIQUE (train_id, wagon_no);


--
-- Name: idx_seats_wagon; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_seats_wagon ON public.seats USING btree (wagon_id);


--
-- Name: idx_ticket_segments_ticket; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ticket_segments_ticket ON public.ticket_segments USING btree (ticket_id);


--
-- Name: idx_tickets_trip; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tickets_trip ON public.tickets USING btree (trip_id);


--
-- Name: idx_trips_route_departure; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_trips_route_departure ON public.trips USING btree (route_id, departure_time);


--
-- Name: route_stops route_stops_route_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.route_stops
    ADD CONSTRAINT route_stops_route_id_fkey FOREIGN KEY (route_id) REFERENCES public.routes(route_id) ON DELETE CASCADE;


--
-- Name: route_stops route_stops_station_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.route_stops
    ADD CONSTRAINT route_stops_station_id_fkey FOREIGN KEY (station_id) REFERENCES public.stations(station_id);


--
-- Name: seats seats_wagon_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.seats
    ADD CONSTRAINT seats_wagon_id_fkey FOREIGN KEY (wagon_id) REFERENCES public.wagons(wagon_id) ON DELETE CASCADE;


--
-- Name: ticket_segments ticket_segments_seat_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ticket_segments
    ADD CONSTRAINT ticket_segments_seat_id_fkey FOREIGN KEY (seat_id) REFERENCES public.seats(seat_id);


--
-- Name: ticket_segments ticket_segments_ticket_id_trip_id_seat_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ticket_segments
    ADD CONSTRAINT ticket_segments_ticket_id_trip_id_seat_id_fkey FOREIGN KEY (ticket_id, trip_id, seat_id) REFERENCES public.tickets(ticket_id, trip_id, seat_id) ON DELETE CASCADE;


--
-- Name: ticket_segments ticket_segments_trip_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ticket_segments
    ADD CONSTRAINT ticket_segments_trip_id_fkey FOREIGN KEY (trip_id) REFERENCES public.trips(trip_id);


--
-- Name: tickets tickets_seat_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tickets
    ADD CONSTRAINT tickets_seat_id_fkey FOREIGN KEY (seat_id) REFERENCES public.seats(seat_id);


--
-- Name: tickets tickets_trip_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tickets
    ADD CONSTRAINT tickets_trip_id_fkey FOREIGN KEY (trip_id) REFERENCES public.trips(trip_id);


--
-- Name: trains trains_train_type_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trains
    ADD CONSTRAINT trains_train_type_id_fkey FOREIGN KEY (train_type_id) REFERENCES public.train_types(train_type_id);


--
-- Name: trips trips_route_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trips
    ADD CONSTRAINT trips_route_id_fkey FOREIGN KEY (route_id) REFERENCES public.routes(route_id);


--
-- Name: trips trips_train_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trips
    ADD CONSTRAINT trips_train_id_fkey FOREIGN KEY (train_id) REFERENCES public.trains(train_id);


--
-- Name: wagons wagons_seat_class_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wagons
    ADD CONSTRAINT wagons_seat_class_id_fkey FOREIGN KEY (seat_class_id) REFERENCES public.seat_classes(seat_class_id);


--
-- Name: wagons wagons_train_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wagons
    ADD CONSTRAINT wagons_train_id_fkey FOREIGN KEY (train_id) REFERENCES public.trains(train_id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict sJA30tIV8uY0D2yZLJIkXM2VmRfH711CykBUdSmeozNWDlE1SiPMWnSVcV3FVMv

