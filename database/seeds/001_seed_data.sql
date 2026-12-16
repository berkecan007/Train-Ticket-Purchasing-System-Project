--
-- PostgreSQL database dump
--

\restrict ZxexVDLpnXgjhyDQb7ZLbeSJjWHdu34nUbNWO0VKyYdVN67WmHtcGQwD3vrhoBK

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
-- Data for Name: occupancy_tiers; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.occupancy_tiers (tier_id, min_pct, max_pct, multiplier) VALUES (1, 0, 50, 1.00);
INSERT INTO public.occupancy_tiers (tier_id, min_pct, max_pct, multiplier) VALUES (2, 50, 75, 1.20);
INSERT INTO public.occupancy_tiers (tier_id, min_pct, max_pct, multiplier) VALUES (3, 75, 90, 1.50);
INSERT INTO public.occupancy_tiers (tier_id, min_pct, max_pct, multiplier) VALUES (4, 90, 101, 1.80);


--
-- Data for Name: routes; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.routes (route_id, name) VALUES (1, 'Gaziantep - Muğla');
INSERT INTO public.routes (route_id, name) VALUES (2, 'Muğla - Gaziantep');


--
-- Data for Name: stations; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.stations (station_id, name, province, station_type) VALUES (1, 'Gaziantep', 'Gaziantep', 'province');
INSERT INTO public.stations (station_id, name, province, station_type) VALUES (2, 'İslahiye', 'Gaziantep', 'district');
INSERT INTO public.stations (station_id, name, province, station_type) VALUES (3, 'Osmaniye', 'Osmaniye', 'province');
INSERT INTO public.stations (station_id, name, province, station_type) VALUES (4, 'Adana', 'Adana', 'province');
INSERT INTO public.stations (station_id, name, province, station_type) VALUES (5, 'Tarsus', 'Mersin', 'district');
INSERT INTO public.stations (station_id, name, province, station_type) VALUES (6, 'Mersin', 'Mersin', 'province');
INSERT INTO public.stations (station_id, name, province, station_type) VALUES (7, 'Tece', 'Mersin', 'district');
INSERT INTO public.stations (station_id, name, province, station_type) VALUES (8, 'Alanya', 'Antalya', 'district');
INSERT INTO public.stations (station_id, name, province, station_type) VALUES (9, 'Antalya', 'Antalya', 'province');
INSERT INTO public.stations (station_id, name, province, station_type) VALUES (10, 'Döşemealtı', 'Antalya', 'district');
INSERT INTO public.stations (station_id, name, province, station_type) VALUES (11, 'Kaş', 'Antalya', 'district');
INSERT INTO public.stations (station_id, name, province, station_type) VALUES (12, 'Muğla', 'Muğla', 'province');


--
-- Data for Name: route_stops; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.route_stops (route_id, stop_order, station_id, km_from_start) VALUES (1, 1, 1, 0.0);
INSERT INTO public.route_stops (route_id, stop_order, station_id, km_from_start) VALUES (1, 2, 2, 60.0);
INSERT INTO public.route_stops (route_id, stop_order, station_id, km_from_start) VALUES (1, 3, 3, 130.0);
INSERT INTO public.route_stops (route_id, stop_order, station_id, km_from_start) VALUES (1, 4, 4, 220.0);
INSERT INTO public.route_stops (route_id, stop_order, station_id, km_from_start) VALUES (1, 5, 5, 260.0);
INSERT INTO public.route_stops (route_id, stop_order, station_id, km_from_start) VALUES (1, 6, 6, 285.0);
INSERT INTO public.route_stops (route_id, stop_order, station_id, km_from_start) VALUES (1, 7, 7, 305.0);
INSERT INTO public.route_stops (route_id, stop_order, station_id, km_from_start) VALUES (1, 8, 8, 630.0);
INSERT INTO public.route_stops (route_id, stop_order, station_id, km_from_start) VALUES (1, 9, 9, 755.0);
INSERT INTO public.route_stops (route_id, stop_order, station_id, km_from_start) VALUES (1, 10, 10, 775.0);
INSERT INTO public.route_stops (route_id, stop_order, station_id, km_from_start) VALUES (1, 11, 11, 960.0);
INSERT INTO public.route_stops (route_id, stop_order, station_id, km_from_start) VALUES (1, 12, 12, 1175.0);
INSERT INTO public.route_stops (route_id, stop_order, station_id, km_from_start) VALUES (2, 12, 1, 1175.0);
INSERT INTO public.route_stops (route_id, stop_order, station_id, km_from_start) VALUES (2, 11, 2, 1115.0);
INSERT INTO public.route_stops (route_id, stop_order, station_id, km_from_start) VALUES (2, 10, 3, 1045.0);
INSERT INTO public.route_stops (route_id, stop_order, station_id, km_from_start) VALUES (2, 9, 4, 955.0);
INSERT INTO public.route_stops (route_id, stop_order, station_id, km_from_start) VALUES (2, 8, 5, 915.0);
INSERT INTO public.route_stops (route_id, stop_order, station_id, km_from_start) VALUES (2, 7, 6, 890.0);
INSERT INTO public.route_stops (route_id, stop_order, station_id, km_from_start) VALUES (2, 6, 7, 870.0);
INSERT INTO public.route_stops (route_id, stop_order, station_id, km_from_start) VALUES (2, 5, 8, 545.0);
INSERT INTO public.route_stops (route_id, stop_order, station_id, km_from_start) VALUES (2, 4, 9, 420.0);
INSERT INTO public.route_stops (route_id, stop_order, station_id, km_from_start) VALUES (2, 3, 10, 400.0);
INSERT INTO public.route_stops (route_id, stop_order, station_id, km_from_start) VALUES (2, 2, 11, 215.0);
INSERT INTO public.route_stops (route_id, stop_order, station_id, km_from_start) VALUES (2, 1, 12, 0.0);


--
-- Data for Name: seat_classes; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.seat_classes (seat_class_id, name, price_multiplier, seat_area_factor, has_minibar) VALUES (1, 'Economy', 1.00, 1.0, false);
INSERT INTO public.seat_classes (seat_class_id, name, price_multiplier, seat_area_factor, has_minibar) VALUES (2, 'Business', 1.80, 3.0, true);


--
-- Data for Name: train_types; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.train_types (train_type_id, name, base_fare, price_per_km, avg_speed_kmh) VALUES (1, 'Fast', 40.00, 2.00, 120);
INSERT INTO public.train_types (train_type_id, name, base_fare, price_per_km, avg_speed_kmh) VALUES (2, 'Normal', 25.00, 1.00, 70);


--
-- Data for Name: trains; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.trains (train_id, code, train_type_id) VALUES (1, 'F-202', 1);
INSERT INTO public.trains (train_id, code, train_type_id) VALUES (2, 'F-201', 1);
INSERT INTO public.trains (train_id, code, train_type_id) VALUES (3, 'F-102', 1);
INSERT INTO public.trains (train_id, code, train_type_id) VALUES (4, 'F-101', 1);
INSERT INTO public.trains (train_id, code, train_type_id) VALUES (5, 'N-204', 2);
INSERT INTO public.trains (train_id, code, train_type_id) VALUES (6, 'N-203', 2);
INSERT INTO public.trains (train_id, code, train_type_id) VALUES (7, 'N-104', 2);
INSERT INTO public.trains (train_id, code, train_type_id) VALUES (8, 'N-103', 2);


--
-- Data for Name: wagons; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (1, 1, 4, 1);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (2, 1, 3, 1);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (3, 1, 2, 1);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (4, 1, 1, 2);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (5, 2, 4, 1);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (6, 2, 3, 1);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (7, 2, 2, 1);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (8, 2, 1, 2);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (9, 3, 4, 1);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (10, 3, 3, 1);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (11, 3, 2, 1);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (12, 3, 1, 2);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (13, 4, 4, 1);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (14, 4, 3, 1);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (15, 4, 2, 1);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (16, 4, 1, 2);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (17, 5, 4, 1);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (18, 5, 3, 1);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (19, 5, 2, 1);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (20, 5, 1, 2);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (21, 6, 4, 1);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (22, 6, 3, 1);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (23, 6, 2, 1);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (24, 6, 1, 2);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (25, 7, 4, 1);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (26, 7, 3, 1);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (27, 7, 2, 1);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (28, 7, 1, 2);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (29, 8, 4, 1);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (30, 8, 3, 1);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (31, 8, 2, 1);
INSERT INTO public.wagons (wagon_id, train_id, wagon_no, seat_class_id) VALUES (32, 8, 1, 2);


--
-- Data for Name: seats; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1, 4, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (2, 4, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (3, 8, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (4, 8, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (5, 12, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (6, 12, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (7, 16, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (8, 16, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (9, 20, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (10, 20, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (11, 24, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (12, 24, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (13, 28, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (14, 28, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (15, 32, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (16, 32, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (17, 4, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (18, 4, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (19, 8, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (20, 8, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (21, 12, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (22, 12, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (23, 16, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (24, 16, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (25, 20, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (26, 20, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (27, 24, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (28, 24, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (29, 28, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (30, 28, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (31, 32, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (32, 32, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (33, 4, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (34, 4, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (35, 8, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (36, 8, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (37, 12, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (38, 12, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (39, 16, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (40, 16, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (41, 20, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (42, 20, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (43, 24, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (44, 24, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (45, 28, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (46, 28, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (47, 32, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (48, 32, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (49, 4, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (50, 4, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (51, 8, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (52, 8, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (53, 12, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (54, 12, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (55, 16, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (56, 16, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (57, 20, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (58, 20, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (59, 24, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (60, 24, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (61, 28, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (62, 28, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (63, 32, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (64, 32, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (65, 4, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (66, 4, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (67, 8, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (68, 8, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (69, 12, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (70, 12, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (71, 16, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (72, 16, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (73, 20, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (74, 20, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (75, 24, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (76, 24, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (77, 28, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (78, 28, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (79, 32, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (80, 32, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (81, 1, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (82, 2, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (83, 3, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (84, 5, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (85, 6, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (86, 7, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (87, 9, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (88, 10, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (89, 11, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (90, 13, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (91, 14, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (92, 15, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (93, 17, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (94, 18, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (95, 19, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (96, 21, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (97, 22, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (98, 23, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (99, 25, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (100, 26, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (101, 27, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (102, 29, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (103, 30, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (104, 31, 1, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (105, 1, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (106, 2, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (107, 3, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (108, 5, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (109, 6, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (110, 7, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (111, 9, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (112, 10, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (113, 11, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (114, 13, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (115, 14, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (116, 15, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (117, 17, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (118, 18, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (119, 19, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (120, 21, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (121, 22, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (122, 23, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (123, 25, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (124, 26, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (125, 27, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (126, 29, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (127, 30, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (128, 31, 1, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (129, 1, 1, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (130, 2, 1, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (131, 3, 1, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (132, 5, 1, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (133, 6, 1, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (134, 7, 1, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (135, 9, 1, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (136, 10, 1, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (137, 11, 1, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (138, 13, 1, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (139, 14, 1, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (140, 15, 1, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (141, 17, 1, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (142, 18, 1, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (143, 19, 1, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (144, 21, 1, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (145, 22, 1, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (146, 23, 1, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (147, 25, 1, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (148, 26, 1, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (149, 27, 1, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (150, 29, 1, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (151, 30, 1, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (152, 31, 1, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (153, 1, 1, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (154, 2, 1, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (155, 3, 1, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (156, 5, 1, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (157, 6, 1, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (158, 7, 1, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (159, 9, 1, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (160, 10, 1, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (161, 11, 1, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (162, 13, 1, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (163, 14, 1, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (164, 15, 1, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (165, 17, 1, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (166, 18, 1, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (167, 19, 1, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (168, 21, 1, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (169, 22, 1, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (170, 23, 1, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (171, 25, 1, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (172, 26, 1, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (173, 27, 1, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (174, 29, 1, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (175, 30, 1, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (176, 31, 1, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (177, 1, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (178, 2, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (179, 3, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (180, 5, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (181, 6, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (182, 7, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (183, 9, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (184, 10, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (185, 11, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (186, 13, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (187, 14, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (188, 15, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (189, 17, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (190, 18, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (191, 19, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (192, 21, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (193, 22, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (194, 23, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (195, 25, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (196, 26, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (197, 27, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (198, 29, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (199, 30, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (200, 31, 2, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (201, 1, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (202, 2, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (203, 3, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (204, 5, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (205, 6, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (206, 7, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (207, 9, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (208, 10, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (209, 11, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (210, 13, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (211, 14, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (212, 15, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (213, 17, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (214, 18, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (215, 19, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (216, 21, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (217, 22, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (218, 23, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (219, 25, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (220, 26, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (221, 27, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (222, 29, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (223, 30, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (224, 31, 2, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (225, 1, 2, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (226, 2, 2, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (227, 3, 2, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (228, 5, 2, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (229, 6, 2, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (230, 7, 2, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (231, 9, 2, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (232, 10, 2, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (233, 11, 2, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (234, 13, 2, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (235, 14, 2, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (236, 15, 2, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (237, 17, 2, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (238, 18, 2, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (239, 19, 2, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (240, 21, 2, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (241, 22, 2, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (242, 23, 2, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (243, 25, 2, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (244, 26, 2, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (245, 27, 2, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (246, 29, 2, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (247, 30, 2, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (248, 31, 2, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (249, 1, 2, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (250, 2, 2, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (251, 3, 2, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (252, 5, 2, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (253, 6, 2, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (254, 7, 2, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (255, 9, 2, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (256, 10, 2, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (257, 11, 2, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (258, 13, 2, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (259, 14, 2, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (260, 15, 2, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (261, 17, 2, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (262, 18, 2, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (263, 19, 2, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (264, 21, 2, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (265, 22, 2, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (266, 23, 2, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (267, 25, 2, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (268, 26, 2, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (269, 27, 2, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (270, 29, 2, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (271, 30, 2, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (272, 31, 2, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (273, 1, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (274, 2, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (275, 3, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (276, 5, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (277, 6, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (278, 7, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (279, 9, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (280, 10, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (281, 11, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (282, 13, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (283, 14, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (284, 15, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (285, 17, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (286, 18, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (287, 19, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (288, 21, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (289, 22, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (290, 23, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (291, 25, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (292, 26, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (293, 27, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (294, 29, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (295, 30, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (296, 31, 3, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (297, 1, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (298, 2, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (299, 3, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (300, 5, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (301, 6, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (302, 7, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (303, 9, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (304, 10, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (305, 11, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (306, 13, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (307, 14, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (308, 15, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (309, 17, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (310, 18, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (311, 19, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (312, 21, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (313, 22, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (314, 23, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (315, 25, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (316, 26, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (317, 27, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (318, 29, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (319, 30, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (320, 31, 3, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (321, 1, 3, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (322, 2, 3, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (323, 3, 3, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (324, 5, 3, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (325, 6, 3, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (326, 7, 3, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (327, 9, 3, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (328, 10, 3, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (329, 11, 3, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (330, 13, 3, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (331, 14, 3, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (332, 15, 3, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (333, 17, 3, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (334, 18, 3, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (335, 19, 3, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (336, 21, 3, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (337, 22, 3, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (338, 23, 3, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (339, 25, 3, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (340, 26, 3, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (341, 27, 3, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (342, 29, 3, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (343, 30, 3, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (344, 31, 3, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (345, 1, 3, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (346, 2, 3, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (347, 3, 3, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (348, 5, 3, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (349, 6, 3, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (350, 7, 3, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (351, 9, 3, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (352, 10, 3, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (353, 11, 3, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (354, 13, 3, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (355, 14, 3, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (356, 15, 3, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (357, 17, 3, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (358, 18, 3, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (359, 19, 3, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (360, 21, 3, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (361, 22, 3, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (362, 23, 3, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (363, 25, 3, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (364, 26, 3, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (365, 27, 3, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (366, 29, 3, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (367, 30, 3, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (368, 31, 3, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (369, 1, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (370, 2, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (371, 3, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (372, 5, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (373, 6, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (374, 7, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (375, 9, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (376, 10, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (377, 11, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (378, 13, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (379, 14, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (380, 15, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (381, 17, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (382, 18, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (383, 19, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (384, 21, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (385, 22, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (386, 23, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (387, 25, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (388, 26, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (389, 27, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (390, 29, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (391, 30, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (392, 31, 4, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (393, 1, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (394, 2, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (395, 3, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (396, 5, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (397, 6, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (398, 7, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (399, 9, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (400, 10, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (401, 11, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (402, 13, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (403, 14, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (404, 15, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (405, 17, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (406, 18, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (407, 19, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (408, 21, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (409, 22, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (410, 23, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (411, 25, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (412, 26, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (413, 27, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (414, 29, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (415, 30, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (416, 31, 4, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (417, 1, 4, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (418, 2, 4, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (419, 3, 4, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (420, 5, 4, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (421, 6, 4, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (422, 7, 4, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (423, 9, 4, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (424, 10, 4, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (425, 11, 4, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (426, 13, 4, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (427, 14, 4, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (428, 15, 4, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (429, 17, 4, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (430, 18, 4, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (431, 19, 4, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (432, 21, 4, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (433, 22, 4, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (434, 23, 4, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (435, 25, 4, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (436, 26, 4, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (437, 27, 4, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (438, 29, 4, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (439, 30, 4, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (440, 31, 4, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (441, 1, 4, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (442, 2, 4, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (443, 3, 4, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (444, 5, 4, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (445, 6, 4, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (446, 7, 4, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (447, 9, 4, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (448, 10, 4, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (449, 11, 4, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (450, 13, 4, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (451, 14, 4, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (452, 15, 4, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (453, 17, 4, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (454, 18, 4, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (455, 19, 4, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (456, 21, 4, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (457, 22, 4, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (458, 23, 4, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (459, 25, 4, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (460, 26, 4, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (461, 27, 4, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (462, 29, 4, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (463, 30, 4, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (464, 31, 4, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (465, 1, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (466, 2, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (467, 3, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (468, 5, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (469, 6, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (470, 7, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (471, 9, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (472, 10, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (473, 11, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (474, 13, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (475, 14, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (476, 15, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (477, 17, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (478, 18, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (479, 19, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (480, 21, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (481, 22, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (482, 23, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (483, 25, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (484, 26, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (485, 27, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (486, 29, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (487, 30, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (488, 31, 5, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (489, 1, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (490, 2, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (491, 3, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (492, 5, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (493, 6, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (494, 7, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (495, 9, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (496, 10, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (497, 11, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (498, 13, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (499, 14, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (500, 15, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (501, 17, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (502, 18, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (503, 19, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (504, 21, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (505, 22, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (506, 23, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (507, 25, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (508, 26, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (509, 27, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (510, 29, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (511, 30, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (512, 31, 5, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (513, 1, 5, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (514, 2, 5, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (515, 3, 5, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (516, 5, 5, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (517, 6, 5, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (518, 7, 5, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (519, 9, 5, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (520, 10, 5, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (521, 11, 5, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (522, 13, 5, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (523, 14, 5, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (524, 15, 5, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (525, 17, 5, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (526, 18, 5, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (527, 19, 5, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (528, 21, 5, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (529, 22, 5, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (530, 23, 5, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (531, 25, 5, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (532, 26, 5, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (533, 27, 5, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (534, 29, 5, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (535, 30, 5, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (536, 31, 5, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (537, 1, 5, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (538, 2, 5, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (539, 3, 5, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (540, 5, 5, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (541, 6, 5, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (542, 7, 5, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (543, 9, 5, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (544, 10, 5, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (545, 11, 5, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (546, 13, 5, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (547, 14, 5, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (548, 15, 5, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (549, 17, 5, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (550, 18, 5, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (551, 19, 5, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (552, 21, 5, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (553, 22, 5, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (554, 23, 5, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (555, 25, 5, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (556, 26, 5, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (557, 27, 5, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (558, 29, 5, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (559, 30, 5, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (560, 31, 5, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (561, 1, 6, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (562, 2, 6, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (563, 3, 6, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (564, 5, 6, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (565, 6, 6, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (566, 7, 6, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (567, 9, 6, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (568, 10, 6, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (569, 11, 6, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (570, 13, 6, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (571, 14, 6, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (572, 15, 6, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (573, 17, 6, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (574, 18, 6, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (575, 19, 6, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (576, 21, 6, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (577, 22, 6, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (578, 23, 6, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (579, 25, 6, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (580, 26, 6, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (581, 27, 6, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (582, 29, 6, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (583, 30, 6, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (584, 31, 6, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (585, 1, 6, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (586, 2, 6, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (587, 3, 6, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (588, 5, 6, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (589, 6, 6, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (590, 7, 6, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (591, 9, 6, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (592, 10, 6, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (593, 11, 6, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (594, 13, 6, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (595, 14, 6, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (596, 15, 6, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (597, 17, 6, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (598, 18, 6, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (599, 19, 6, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (600, 21, 6, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (601, 22, 6, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (602, 23, 6, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (603, 25, 6, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (604, 26, 6, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (605, 27, 6, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (606, 29, 6, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (607, 30, 6, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (608, 31, 6, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (609, 1, 6, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (610, 2, 6, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (611, 3, 6, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (612, 5, 6, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (613, 6, 6, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (614, 7, 6, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (615, 9, 6, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (616, 10, 6, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (617, 11, 6, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (618, 13, 6, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (619, 14, 6, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (620, 15, 6, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (621, 17, 6, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (622, 18, 6, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (623, 19, 6, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (624, 21, 6, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (625, 22, 6, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (626, 23, 6, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (627, 25, 6, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (628, 26, 6, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (629, 27, 6, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (630, 29, 6, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (631, 30, 6, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (632, 31, 6, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (633, 1, 6, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (634, 2, 6, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (635, 3, 6, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (636, 5, 6, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (637, 6, 6, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (638, 7, 6, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (639, 9, 6, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (640, 10, 6, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (641, 11, 6, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (642, 13, 6, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (643, 14, 6, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (644, 15, 6, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (645, 17, 6, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (646, 18, 6, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (647, 19, 6, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (648, 21, 6, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (649, 22, 6, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (650, 23, 6, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (651, 25, 6, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (652, 26, 6, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (653, 27, 6, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (654, 29, 6, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (655, 30, 6, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (656, 31, 6, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (657, 1, 7, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (658, 2, 7, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (659, 3, 7, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (660, 5, 7, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (661, 6, 7, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (662, 7, 7, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (663, 9, 7, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (664, 10, 7, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (665, 11, 7, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (666, 13, 7, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (667, 14, 7, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (668, 15, 7, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (669, 17, 7, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (670, 18, 7, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (671, 19, 7, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (672, 21, 7, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (673, 22, 7, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (674, 23, 7, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (675, 25, 7, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (676, 26, 7, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (677, 27, 7, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (678, 29, 7, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (679, 30, 7, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (680, 31, 7, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (681, 1, 7, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (682, 2, 7, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (683, 3, 7, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (684, 5, 7, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (685, 6, 7, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (686, 7, 7, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (687, 9, 7, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (688, 10, 7, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (689, 11, 7, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (690, 13, 7, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (691, 14, 7, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (692, 15, 7, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (693, 17, 7, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (694, 18, 7, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (695, 19, 7, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (696, 21, 7, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (697, 22, 7, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (698, 23, 7, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (699, 25, 7, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (700, 26, 7, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (701, 27, 7, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (702, 29, 7, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (703, 30, 7, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (704, 31, 7, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (705, 1, 7, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (706, 2, 7, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (707, 3, 7, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (708, 5, 7, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (709, 6, 7, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (710, 7, 7, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (711, 9, 7, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (712, 10, 7, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (713, 11, 7, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (714, 13, 7, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (715, 14, 7, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (716, 15, 7, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (717, 17, 7, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (718, 18, 7, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (719, 19, 7, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (720, 21, 7, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (721, 22, 7, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (722, 23, 7, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (723, 25, 7, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (724, 26, 7, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (725, 27, 7, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (726, 29, 7, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (727, 30, 7, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (728, 31, 7, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (729, 1, 7, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (730, 2, 7, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (731, 3, 7, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (732, 5, 7, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (733, 6, 7, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (734, 7, 7, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (735, 9, 7, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (736, 10, 7, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (737, 11, 7, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (738, 13, 7, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (739, 14, 7, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (740, 15, 7, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (741, 17, 7, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (742, 18, 7, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (743, 19, 7, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (744, 21, 7, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (745, 22, 7, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (746, 23, 7, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (747, 25, 7, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (748, 26, 7, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (749, 27, 7, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (750, 29, 7, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (751, 30, 7, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (752, 31, 7, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (753, 1, 8, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (754, 2, 8, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (755, 3, 8, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (756, 5, 8, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (757, 6, 8, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (758, 7, 8, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (759, 9, 8, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (760, 10, 8, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (761, 11, 8, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (762, 13, 8, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (763, 14, 8, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (764, 15, 8, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (765, 17, 8, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (766, 18, 8, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (767, 19, 8, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (768, 21, 8, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (769, 22, 8, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (770, 23, 8, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (771, 25, 8, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (772, 26, 8, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (773, 27, 8, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (774, 29, 8, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (775, 30, 8, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (776, 31, 8, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (777, 1, 8, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (778, 2, 8, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (779, 3, 8, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (780, 5, 8, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (781, 6, 8, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (782, 7, 8, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (783, 9, 8, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (784, 10, 8, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (785, 11, 8, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (786, 13, 8, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (787, 14, 8, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (788, 15, 8, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (789, 17, 8, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (790, 18, 8, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (791, 19, 8, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (792, 21, 8, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (793, 22, 8, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (794, 23, 8, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (795, 25, 8, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (796, 26, 8, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (797, 27, 8, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (798, 29, 8, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (799, 30, 8, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (800, 31, 8, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (801, 1, 8, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (802, 2, 8, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (803, 3, 8, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (804, 5, 8, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (805, 6, 8, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (806, 7, 8, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (807, 9, 8, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (808, 10, 8, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (809, 11, 8, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (810, 13, 8, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (811, 14, 8, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (812, 15, 8, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (813, 17, 8, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (814, 18, 8, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (815, 19, 8, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (816, 21, 8, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (817, 22, 8, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (818, 23, 8, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (819, 25, 8, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (820, 26, 8, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (821, 27, 8, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (822, 29, 8, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (823, 30, 8, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (824, 31, 8, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (825, 1, 8, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (826, 2, 8, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (827, 3, 8, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (828, 5, 8, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (829, 6, 8, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (830, 7, 8, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (831, 9, 8, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (832, 10, 8, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (833, 11, 8, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (834, 13, 8, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (835, 14, 8, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (836, 15, 8, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (837, 17, 8, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (838, 18, 8, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (839, 19, 8, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (840, 21, 8, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (841, 22, 8, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (842, 23, 8, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (843, 25, 8, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (844, 26, 8, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (845, 27, 8, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (846, 29, 8, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (847, 30, 8, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (848, 31, 8, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (849, 1, 9, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (850, 2, 9, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (851, 3, 9, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (852, 5, 9, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (853, 6, 9, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (854, 7, 9, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (855, 9, 9, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (856, 10, 9, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (857, 11, 9, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (858, 13, 9, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (859, 14, 9, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (860, 15, 9, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (861, 17, 9, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (862, 18, 9, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (863, 19, 9, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (864, 21, 9, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (865, 22, 9, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (866, 23, 9, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (867, 25, 9, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (868, 26, 9, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (869, 27, 9, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (870, 29, 9, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (871, 30, 9, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (872, 31, 9, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (873, 1, 9, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (874, 2, 9, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (875, 3, 9, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (876, 5, 9, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (877, 6, 9, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (878, 7, 9, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (879, 9, 9, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (880, 10, 9, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (881, 11, 9, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (882, 13, 9, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (883, 14, 9, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (884, 15, 9, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (885, 17, 9, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (886, 18, 9, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (887, 19, 9, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (888, 21, 9, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (889, 22, 9, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (890, 23, 9, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (891, 25, 9, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (892, 26, 9, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (893, 27, 9, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (894, 29, 9, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (895, 30, 9, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (896, 31, 9, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (897, 1, 9, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (898, 2, 9, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (899, 3, 9, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (900, 5, 9, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (901, 6, 9, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (902, 7, 9, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (903, 9, 9, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (904, 10, 9, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (905, 11, 9, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (906, 13, 9, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (907, 14, 9, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (908, 15, 9, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (909, 17, 9, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (910, 18, 9, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (911, 19, 9, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (912, 21, 9, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (913, 22, 9, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (914, 23, 9, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (915, 25, 9, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (916, 26, 9, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (917, 27, 9, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (918, 29, 9, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (919, 30, 9, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (920, 31, 9, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (921, 1, 9, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (922, 2, 9, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (923, 3, 9, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (924, 5, 9, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (925, 6, 9, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (926, 7, 9, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (927, 9, 9, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (928, 10, 9, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (929, 11, 9, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (930, 13, 9, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (931, 14, 9, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (932, 15, 9, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (933, 17, 9, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (934, 18, 9, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (935, 19, 9, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (936, 21, 9, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (937, 22, 9, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (938, 23, 9, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (939, 25, 9, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (940, 26, 9, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (941, 27, 9, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (942, 29, 9, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (943, 30, 9, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (944, 31, 9, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (945, 1, 10, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (946, 2, 10, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (947, 3, 10, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (948, 5, 10, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (949, 6, 10, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (950, 7, 10, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (951, 9, 10, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (952, 10, 10, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (953, 11, 10, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (954, 13, 10, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (955, 14, 10, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (956, 15, 10, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (957, 17, 10, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (958, 18, 10, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (959, 19, 10, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (960, 21, 10, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (961, 22, 10, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (962, 23, 10, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (963, 25, 10, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (964, 26, 10, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (965, 27, 10, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (966, 29, 10, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (967, 30, 10, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (968, 31, 10, 'A');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (969, 1, 10, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (970, 2, 10, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (971, 3, 10, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (972, 5, 10, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (973, 6, 10, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (974, 7, 10, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (975, 9, 10, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (976, 10, 10, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (977, 11, 10, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (978, 13, 10, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (979, 14, 10, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (980, 15, 10, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (981, 17, 10, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (982, 18, 10, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (983, 19, 10, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (984, 21, 10, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (985, 22, 10, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (986, 23, 10, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (987, 25, 10, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (988, 26, 10, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (989, 27, 10, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (990, 29, 10, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (991, 30, 10, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (992, 31, 10, 'B');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (993, 1, 10, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (994, 2, 10, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (995, 3, 10, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (996, 5, 10, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (997, 6, 10, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (998, 7, 10, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (999, 9, 10, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1000, 10, 10, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1001, 11, 10, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1002, 13, 10, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1003, 14, 10, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1004, 15, 10, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1005, 17, 10, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1006, 18, 10, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1007, 19, 10, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1008, 21, 10, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1009, 22, 10, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1010, 23, 10, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1011, 25, 10, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1012, 26, 10, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1013, 27, 10, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1014, 29, 10, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1015, 30, 10, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1016, 31, 10, 'C');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1017, 1, 10, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1018, 2, 10, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1019, 3, 10, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1020, 5, 10, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1021, 6, 10, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1022, 7, 10, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1023, 9, 10, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1024, 10, 10, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1025, 11, 10, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1026, 13, 10, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1027, 14, 10, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1028, 15, 10, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1029, 17, 10, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1030, 18, 10, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1031, 19, 10, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1032, 21, 10, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1033, 22, 10, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1034, 23, 10, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1035, 25, 10, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1036, 26, 10, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1037, 27, 10, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1038, 29, 10, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1039, 30, 10, 'D');
INSERT INTO public.seats (seat_id, wagon_id, row_no, col_letter) VALUES (1040, 31, 10, 'D');


--
-- Data for Name: trips; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (1, 1, 2, '2026-11-12 16:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (2, 2, 2, '2026-11-12 08:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (3, 3, 1, '2026-11-12 16:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (4, 4, 1, '2026-11-12 08:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (5, 5, 2, '2026-11-12 19:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (6, 6, 2, '2026-11-12 07:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (7, 7, 1, '2026-11-12 19:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (8, 8, 1, '2026-11-12 07:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (9, 1, 2, '2026-11-13 16:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (10, 2, 2, '2026-11-13 08:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (11, 3, 1, '2026-11-13 16:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (12, 4, 1, '2026-11-13 08:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (13, 5, 2, '2026-11-13 19:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (14, 6, 2, '2026-11-13 07:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (15, 7, 1, '2026-11-13 19:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (16, 8, 1, '2026-11-13 07:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (17, 1, 2, '2026-11-14 16:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (18, 2, 2, '2026-11-14 08:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (19, 3, 1, '2026-11-14 16:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (20, 4, 1, '2026-11-14 08:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (21, 5, 2, '2026-11-14 19:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (22, 6, 2, '2026-11-14 07:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (23, 7, 1, '2026-11-14 19:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (24, 8, 1, '2026-11-14 07:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (25, 1, 2, '2026-11-15 16:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (26, 2, 2, '2026-11-15 08:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (27, 3, 1, '2026-11-15 16:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (28, 4, 1, '2026-11-15 08:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (29, 5, 2, '2026-11-15 19:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (30, 6, 2, '2026-11-15 07:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (31, 7, 1, '2026-11-15 19:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (32, 8, 1, '2026-11-15 07:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (33, 1, 2, '2026-11-16 16:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (34, 2, 2, '2026-11-16 08:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (35, 3, 1, '2026-11-16 16:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (36, 4, 1, '2026-11-16 08:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (37, 5, 2, '2026-11-16 19:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (38, 6, 2, '2026-11-16 07:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (39, 7, 1, '2026-11-16 19:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (40, 8, 1, '2026-11-16 07:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (41, 1, 2, '2026-11-17 16:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (42, 2, 2, '2026-11-17 08:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (43, 3, 1, '2026-11-17 16:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (44, 4, 1, '2026-11-17 08:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (45, 5, 2, '2026-11-17 19:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (46, 6, 2, '2026-11-17 07:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (47, 7, 1, '2026-11-17 19:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (48, 8, 1, '2026-11-17 07:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (49, 1, 2, '2026-11-18 16:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (50, 2, 2, '2026-11-18 08:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (51, 3, 1, '2026-11-18 16:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (52, 4, 1, '2026-11-18 08:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (53, 5, 2, '2026-11-18 19:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (54, 6, 2, '2026-11-18 07:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (55, 7, 1, '2026-11-18 19:00:00');
INSERT INTO public.trips (trip_id, train_id, route_id, departure_time) VALUES (56, 8, 1, '2026-11-18 07:00:00');


--
-- Name: occupancy_tiers_tier_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.occupancy_tiers_tier_id_seq', 4, true);


--
-- Name: routes_route_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.routes_route_id_seq', 2, true);


--
-- Name: seat_classes_seat_class_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.seat_classes_seat_class_id_seq', 2, true);


--
-- Name: seats_seat_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.seats_seat_id_seq', 1040, true);


--
-- Name: stations_station_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.stations_station_id_seq', 12, true);


--
-- Name: tickets_ticket_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.tickets_ticket_id_seq', 1, false);


--
-- Name: train_types_train_type_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.train_types_train_type_id_seq', 2, true);


--
-- Name: trains_train_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.trains_train_id_seq', 8, true);


--
-- Name: trips_trip_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.trips_trip_id_seq', 56, true);


--
-- Name: wagons_wagon_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.wagons_wagon_id_seq', 32, true);


--
-- PostgreSQL database dump complete
--

\unrestrict ZxexVDLpnXgjhyDQb7ZLbeSJjWHdu34nUbNWO0VKyYdVN67WmHtcGQwD3vrhoBK

