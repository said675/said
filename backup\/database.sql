--
-- PostgreSQL database dump
--

-- Dumped from database version 16.15
-- Dumped by pg_dump version 16.15

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: service_center; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA IF NOT EXISTS service_center;

ALTER SCHEMA service_center OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: clients; Type: TABLE; Schema: service_center; Owner: postgres
--

CREATE TABLE service_center.clients (
    id integer NOT NULL,
    name character varying(200) NOT NULL,
    contact_phone character varying(32) NOT NULL,
    email character varying(200),
    registered_at timestamp with time zone DEFAULT now()
);

ALTER TABLE service_center.clients OWNER TO postgres;

--
-- Name: clients_id_seq; Type: SEQUENCE; Schema: service_center; Owner: postgres
--

CREATE SEQUENCE service_center.clients_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER TABLE service_center.clients_id_seq OWNER TO postgres;

ALTER SEQUENCE service_center.clients_id_seq OWNED BY service_center.clients.id;

--
-- Name: gadget; Type: TABLE; Schema: service_center; Owner: postgres
--

CREATE TABLE service_center.gadget (
    id integer NOT NULL,
    kind character varying(80) NOT NULL,
    maker character varying(80),
    mark character varying(80),
    unit_serial character varying(80) NOT NULL,
    client_id integer
);

ALTER TABLE service_center.gadget OWNER TO postgres;

--
-- Name: gadget_id_seq; Type: SEQUENCE; Schema: service_center; Owner: postgres
--

CREATE SEQUENCE service_center.gadget_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER TABLE service_center.gadget_id_seq OWNER TO postgres;

ALTER SEQUENCE service_center.gadget_id_seq OWNED BY service_center.gadget.id;

--
-- Name: order; Type: TABLE; Schema: service_center; Owner: postgres
--

CREATE TABLE service_center."order" (
    id integer NOT NULL,
    gadget_id integer,
    tech_id integer,
    received_on date NOT NULL,
    due_on date,
    finished_on date,
    logged_at timestamp with time zone DEFAULT now(),
    CONSTRAINT chk_order_dates CHECK (((due_on IS NULL) OR (due_on >= received_on))),
    CONSTRAINT chk_order_finished CHECK (((finished_on IS NULL) OR (finished_on >= received_on)))
);

ALTER TABLE service_center."order" OWNER TO postgres;

--
-- Name: order_id_seq; Type: SEQUENCE; Schema: service_center; Owner: postgres
--

CREATE SEQUENCE service_center.order_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER TABLE service_center.order_id_seq OWNER TO postgres;

ALTER SEQUENCE service_center.order_id_seq OWNED BY service_center."order".id;

--
-- Name: order_line; Type: TABLE; Schema: service_center; Owner: postgres
--

CREATE TABLE service_center.order_line (
    id integer NOT NULL,
    order_id integer NOT NULL,
    work_id integer NOT NULL,
    amount smallint NOT NULL,
    charged_rate numeric(10,2) NOT NULL,
    CONSTRAINT order_line_amount_check CHECK ((amount > 0)),
    CONSTRAINT order_line_charged_rate_check CHECK ((charged_rate >= (0)::numeric))
);

ALTER TABLE service_center.order_line OWNER TO postgres;

--
-- Name: order_line_id_seq; Type: SEQUENCE; Schema: service_center; Owner: postgres
--

CREATE SEQUENCE service_center.order_line_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER TABLE service_center.order_line_id_seq OWNER TO postgres;

ALTER SEQUENCE service_center.order_line_id_seq OWNED BY service_center.order_line.id;

--
-- Name: technician; Type: TABLE; Schema: service_center; Owner: postgres
--

CREATE TABLE service_center.technician (
    id integer NOT NULL,
    full_name character varying(200) NOT NULL,
    position character varying(80) NOT NULL
);

ALTER TABLE service_center.technician OWNER TO postgres;

--
-- Name: technician_id_seq; Type: SEQUENCE; Schema: service_center; Owner: postgres
--

CREATE SEQUENCE service_center.technician_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER TABLE service_center.technician_id_seq OWNER TO postgres;

ALTER SEQUENCE service_center.technician_id_seq OWNED BY service_center.technician.id;

--
-- Name: work; Type: TABLE; Schema: service_center; Owner: postgres
--

CREATE TABLE service_center.work (
    id integer NOT NULL,
    title character varying(200) NOT NULL,
    rate numeric(10,2) NOT NULL,
    CONSTRAINT work_rate_check CHECK ((rate >= (0)::numeric))
);

ALTER TABLE service_center.work OWNER TO postgres;

--
-- Name: work_id_seq; Type: SEQUENCE; Schema: service_center; Owner: postgres
--

CREATE SEQUENCE service_center.work_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER TABLE service_center.work_id_seq OWNER TO postgres;

ALTER SEQUENCE service_center.work_id_seq OWNED BY service_center.work.id;

--
-- Name: clients id; Type: DEFAULT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.clients ALTER COLUMN id SET DEFAULT nextval('service_center.clients_id_seq'::regclass);

--
-- Name: gadget id; Type: DEFAULT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.gadget ALTER COLUMN id SET DEFAULT nextval('service_center.gadget_id_seq'::regclass);

--
-- Name: order id; Type: DEFAULT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center."order" ALTER COLUMN id SET DEFAULT nextval('service_center.order_id_seq'::regclass);

--
-- Name: order_line id; Type: DEFAULT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.order_line ALTER COLUMN id SET DEFAULT nextval('service_center.order_line_id_seq'::regclass);

--
-- Name: technician id; Type: DEFAULT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.technician ALTER COLUMN id SET DEFAULT nextval('service_center.technician_id_seq'::regclass);

--
-- Name: work id; Type: DEFAULT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.work ALTER COLUMN id SET DEFAULT nextval('service_center.work_id_seq'::regclass);

--
-- Data for Name: clients; Type: TABLE DATA; Schema: service_center; Owner: postgres
--

COPY service_center.clients (id, name, contact_phone, email, registered_at) FROM stdin;
1	Иванов И.И.	+79000000001	ivanov@example.com	2026-12-11 10:00:00+03
2	Петров П.П.	+79000000002	petrov@example.com	2026-12-11 10:00:00+03
3	Сидорова А.А.	+79000000003	sidorova@example.com	2026-12-11 10:00:00+03
\.

--
-- Data for Name: gadget; Type: TABLE DATA; Schema: service_center; Owner: postgres
--

COPY service_center.gadget (id, kind, maker, mark, unit_serial, client_id) FROM stdin;
1	Смартфон	Samsung	Galaxy S21	SN-0001	1
2	Ноутбук	Lenovo	IdeaPad 5	SN-0002	1
3	Планшет	Apple	iPad 9	SN-0003	2
\.

--
-- Data for Name: work; Type: TABLE DATA; Schema: service_center; Owner: postgres
--

COPY service_center.work (id, title, rate) FROM stdin;
1	Диагностика	500.00
2	Замена экрана	4500.00
3	Чистка от пыли	1200.00
4	Переустановка ОС	2000.00
\.

--
-- Data for Name: technician; Type: TABLE DATA; Schema: service_center; Owner: postgres
--

COPY service_center.technician (id, full_name, position) FROM stdin;
1	Эркаев Саид	Мастер
2	Ахмедов Али	Инженер
3	Ким Дмитрий	Мастер
\.

--
-- Data for Name: order; Type: TABLE DATA; Schema: service_center; Owner: postgres
--

COPY service_center."order" (id, gadget_id, tech_id, received_on, due_on, finished_on, logged_at) FROM stdin;
1	1	1	2026-12-01	2026-12-05	2026-12-04	2026-12-11 10:00:00+03
2	2	2	2026-12-02	2026-12-07	\N	2026-12-11 10:00:00+03
3	3	3	2026-12-03	2026-12-06	2026-12-06	2026-12-11 10:00:00+03
\.

--
-- Data for Name: order_line; Type: TABLE DATA; Schema: service_center; Owner: postgres
--

COPY service_center.order_line (id, order_id, work_id, amount, charged_rate) FROM stdin;
1	1	1	1	500.00
2	1	2	1	4500.00
3	2	3	1	1200.00
4	2	4	1	2000.00
5	3	1	1	500.00
\.

--
-- Name: clients_id_seq; Type: SEQUENCE SET; Schema: service_center; Owner: postgres
--

SELECT pg_catalog.setval('service_center.clients_id_seq', 3, true);

--
-- Name: gadget_id_seq; Type: SEQUENCE SET; Schema: service_center; Owner: postgres
--

SELECT pg_catalog.setval('service_center.gadget_id_seq', 3, true);

--
-- Name: order_id_seq; Type: SEQUENCE SET; Schema: service_center; Owner: postgres
--

SELECT pg_catalog.setval('service_center.order_id_seq', 3, true);

--
-- Name: order_line_id_seq; Type: SEQUENCE SET; Schema: service_center; Owner: postgres
--

SELECT pg_catalog.setval('service_center.order_line_id_seq', 5, true);

--
-- Name: technician_id_seq; Type: SEQUENCE SET; Schema: service_center; Owner: postgres
--

SELECT pg_catalog.setval('service_center.technician_id_seq', 3, true);

--
-- Name: work_id_seq; Type: SEQUENCE SET; Schema: service_center; Owner: postgres
--

SELECT pg_catalog.setval('service_center.work_id_seq', 4, true);

--
-- Name: clients clients_pkey; Type: CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.clients
    ADD CONSTRAINT clients_pkey PRIMARY KEY (id);

--
-- Name: clients clients_contact_phone_key; Type: CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.clients
    ADD CONSTRAINT clients_contact_phone_key UNIQUE (contact_phone);

--
-- Name: gadget gadget_pkey; Type: CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.gadget
    ADD CONSTRAINT gadget_pkey PRIMARY KEY (id);

--
-- Name: gadget gadget_unit_serial_key; Type: CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.gadget
    ADD CONSTRAINT gadget_unit_serial_key UNIQUE (unit_serial);

--
-- Name: order order_pkey; Type: CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center."order"
    ADD CONSTRAINT order_pkey PRIMARY KEY (id);

--
-- Name: order_line order_line_pkey; Type: CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.order_line
    ADD CONSTRAINT order_line_pkey PRIMARY KEY (id);

--
-- Name: technician technician_pkey; Type: CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.technician
    ADD CONSTRAINT technician_pkey PRIMARY KEY (id);

--
-- Name: work work_pkey; Type: CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.work
    ADD CONSTRAINT work_pkey PRIMARY KEY (id);

--
-- Name: idx_order_finished_received; Type: INDEX; Schema: service_center; Owner: postgres
--

CREATE INDEX idx_order_finished_received ON service_center."order" USING btree (finished_on, received_on);

--
-- Name: gadget gadget_client_id_fkey; Type: FK CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.gadget
    ADD CONSTRAINT gadget_client_id_fkey FOREIGN KEY (client_id) REFERENCES service_center.clients(id) ON DELETE SET NULL;

--
-- Name: order_line order_line_order_id_fkey; Type: FK CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.order_line
    ADD CONSTRAINT order_line_order_id_fkey FOREIGN KEY (order_id) REFERENCES service_center."order"(id) ON DELETE CASCADE;

--
-- Name: order_line order_line_work_id_fkey; Type: FK CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.order_line
    ADD CONSTRAINT order_line_work_id_fkey FOREIGN KEY (work_id) REFERENCES service_center.work(id) ON DELETE RESTRICT;

--
-- Name: order order_gadget_id_fkey; Type: FK CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center."order"
    ADD CONSTRAINT order_gadget_id_fkey FOREIGN KEY (gadget_id) REFERENCES service_center.gadget(id) ON DELETE CASCADE;

--
-- Name: order order_tech_id_fkey; Type: FK CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center."order"
    ADD CONSTRAINT order_tech_id_fkey FOREIGN KEY (tech_id) REFERENCES service_center.technician(id) ON DELETE SET NULL;

--
-- PostgreSQL database dump complete
--