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

CREATE SCHEMA IF NOT EXISTS service_center;
ALTER SCHEMA service_center OWNER TO postgres;

SET default_tablespace = '';
SET default_table_access_method = heap;

CREATE TABLE service_center.clients (
    id integer NOT NULL,
    name character varying(200) NOT NULL,
    contact_phone character varying(32) NOT NULL,
    email character varying(200),
    registered_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE SEQUENCE service_center.clients_id_seq
    AS integer START WITH 1 INCREMENT BY 1 NO MINVALUE NO MAXVALUE CACHE 1;

ALTER SEQUENCE service_center.clients_id_seq OWNED BY service_center.clients.id;

CREATE TABLE service_center.gadget (
    id integer NOT NULL,
    kind character varying(80) NOT NULL,
    maker character varying(80),
    mark character varying(80),
    unit_serial character varying(80) NOT NULL,
    client_id integer NOT NULL
);

CREATE SEQUENCE service_center.gadget_id_seq
    AS integer START WITH 1 INCREMENT BY 1 NO MINVALUE NO MAXVALUE CACHE 1;

ALTER SEQUENCE service_center.gadget_id_seq OWNED BY service_center.gadget.id;

CREATE TABLE service_center.work (
    id integer NOT NULL,
    title character varying(200) NOT NULL,
    rate numeric(10,2) NOT NULL
);

CREATE SEQUENCE service_center.work_id_seq
    AS integer START WITH 1 INCREMENT BY 1 NO MINVALUE NO MAXVALUE CACHE 1;

ALTER SEQUENCE service_center.work_id_seq OWNED BY service_center.work.id;

CREATE TABLE service_center.technician (
    id integer NOT NULL,
    full_name character varying(200) NOT NULL,
    position character varying(80) NOT NULL
);

CREATE SEQUENCE service_center.technician_id_seq
    AS integer START WITH 1 INCREMENT BY 1 NO MINVALUE NO MAXVALUE CACHE 1;

ALTER SEQUENCE service_center.technician_id_seq OWNED BY service_center.technician.id;

CREATE TABLE service_center."order" (
    id integer NOT NULL,
    gadget_id integer NOT NULL,
    tech_id integer NOT NULL,
    received_on date NOT NULL,
    due_on date,
    finished_on date,
    status character varying(20) NOT NULL,
    logged_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE SEQUENCE service_center.order_id_seq
    AS integer START WITH 1 INCREMENT BY 1 NO MINVALUE NO MAXVALUE CACHE 1;

ALTER SEQUENCE service_center.order_id_seq OWNED BY service_center."order".id;

CREATE TABLE service_center.order_line (
    id integer NOT NULL,
    order_id integer NOT NULL,
    work_id integer NOT NULL,
    amount smallint NOT NULL,
    charged_rate numeric(10,2) NOT NULL
);

CREATE SEQUENCE service_center.order_line_id_seq
    AS integer START WITH 1 INCREMENT BY 1 NO MINVALUE NO MAXVALUE CACHE 1;

ALTER SEQUENCE service_center.order_line_id_seq OWNED BY service_center.order_line.id;

ALTER TABLE ONLY service_center.clients ALTER COLUMN id SET DEFAULT nextval('service_center.clients_id_seq'::regclass);
ALTER TABLE ONLY service_center.gadget ALTER COLUMN id SET DEFAULT nextval('service_center.gadget_id_seq'::regclass);
ALTER TABLE ONLY service_center.work ALTER COLUMN id SET DEFAULT nextval('service_center.work_id_seq'::regclass);
ALTER TABLE ONLY service_center.technician ALTER COLUMN id SET DEFAULT nextval('service_center.technician_id_seq'::regclass);
ALTER TABLE ONLY service_center."order" ALTER COLUMN id SET DEFAULT nextval('service_center.order_id_seq'::regclass);
ALTER TABLE ONLY service_center.order_line ALTER COLUMN id SET DEFAULT nextval('service_center.order_line_id_seq'::regclass);

-- 20 клиентов
COPY service_center.clients (id, name, contact_phone, email, registered_at) FROM stdin;
1	Клиент 1	+79000000001	client1@example.com	2026-12-14 10:00:00+03
2	Клиент 2	+79000000002	client2@example.com	2026-12-14 10:00:00+03
3	Клиент 3	+79000000003	client3@example.com	2026-12-14 10:00:00+03
4	Клиент 4	+79000000004	client4@example.com	2026-12-14 10:00:00+03
5	Клиент 5	+79000000005	client5@example.com	2026-12-14 10:00:00+03
6	Клиент 6	+79000000006	client6@example.com	2026-12-14 10:00:00+03
7	Клиент 7	+79000000007	client7@example.com	2026-12-14 10:00:00+03
8	Клиент 8	+79000000008	client8@example.com	2026-12-14 10:00:00+03
9	Клиент 9	+79000000009	client9@example.com	2026-12-14 10:00:00+03
10	Клиент 10	+79000000010	client10@example.com	2026-12-14 10:00:00+03
11	Клиент 11	+79000000011	client11@example.com	2026-12-14 10:00:00+03
12	Клиент 12	+79000000012	client12@example.com	2026-12-14 10:00:00+03
13	Клиент 13	+79000000013	client13@example.com	2026-12-14 10:00:00+03
14	Клиент 14	+79000000014	client14@example.com	2026-12-14 10:00:00+03
15	Клиент 15	+79000000015	client15@example.com	2026-12-14 10:00:00+03
16	Клиент 16	+79000000016	client16@example.com	2026-12-14 10:00:00+03
17	Клиент 17	+79000000017	client17@example.com	2026-12-14 10:00:00+03
18	Клиент 18	+79000000018	client18@example.com	2026-12-14 10:00:00+03
19	Клиент 19	+79000000019	client19@example.com	2026-12-14 10:00:00+03
20	Клиент 20	+79000000020	client20@example.com	2026-12-14 10:00:00+03
\.

-- 30 устройств
COPY service_center.gadget (id, kind, maker, mark, unit_serial, client_id) FROM stdin;
1	Смартфон	Brand1	Model1	SN-00001	1
2	Ноутбук	Brand2	Model2	SN-00002	2
3	Планшет	Brand3	Model3	SN-00003	3
4	Смартфон	Brand4	Model4	SN-00004	4
5	Ноутбук	Brand5	Model5	SN-00005	5
6	Планшет	Brand6	Model6	SN-00006	6
7	Смартфон	Brand7	Model7	SN-00007	7
8	Ноутбук	Brand8	Model8	SN-00008	8
9	Планшет	Brand9	Model9	SN-00009	9
10	Смартфон	Brand10	Model10	SN-00010	10
11	Ноутбук	Brand11	Model11	SN-00011	11
12	Планшет	Brand12	Model12	SN-00012	12
13	Смартфон	Brand13	Model13	SN-00013	13
14	Ноутбук	Brand14	Model14	SN-00014	14
15	Планшет	Brand15	Model15	SN-00015	15
16	Смартфон	Brand16	Model16	SN-00016	16
17	Ноутбук	Brand17	Model17	SN-00017	17
18	Планшет	Brand18	Model18	SN-00018	18
19	Смартфон	Brand19	Model19	SN-00019	19
20	Ноутбук	Brand20	Model20	SN-00020	20
21	Планшет	Brand21	Model21	SN-00021	1
22	Смартфон	Brand22	Model22	SN-00022	2
23	Ноутбук	Brand23	Model23	SN-00023	3
24	Планшет	Brand24	Model24	SN-00024	4
25	Смартфон	Brand25	Model25	SN-00025	5
26	Ноутбук	Brand26	Model26	SN-00026	6
27	Планшет	Brand27	Model27	SN-00027	7
28	Смартфон	Brand28	Model28	SN-00028	8
29	Ноутбук	Brand29	Model29	SN-00029	9
30	Планшет	Brand30	Model30	SN-00030	10
\.

-- 5 техников
COPY service_center.technician (id, full_name, position) FROM stdin;
1	Иванов Алексей	Мастер
2	Петров Дмитрий	Инженер
3	Сидорова Анна	Мастер
4	Кузнецов Игорь	Техник
5	Морозова Елена	Менеджер
\.

-- 10 работ
COPY service_center.work (id, title, rate) FROM stdin;
1	Диагностика	500.00
2	Замена экрана	4500.00
3	Чистка от пыли	1200.00
4	Переустановка ОС	2000.00
5	Замена АКБ	2500.00
6	Замена разъёма питания	1800.00
7	Восстановление данных	4000.00
8	Пайка микросхем	3500.00
9	Замена клавиатуры	3000.00
10	Настройка ПО	900.00
\.

-- 50 заказов
COPY service_center."order" (id, gadget_id, tech_id, received_on, due_on, finished_on, status, logged_at) FROM stdin;
1	1	1	2026-01-01	2026-01-08	2026-01-04	completed	2026-12-14 10:00:00+03
2	2	2	2026-01-02	2026-01-09	\N	in_progress	2026-12-14 10:00:00+03
3	3	3	2026-01-03	2026-01-10	\N	accepted	2026-12-14 10:00:00+03
4	4	4	2026-01-04	2026-01-11	\N	cancelled	2026-12-14 10:00:00+03
5	5	5	2026-01-05	2026-01-12	2026-01-08	completed	2026-12-14 10:00:00+03
6	6	1	2026-01-06	2026-01-13	\N	in_progress	2026-12-14 10:00:00+03
7	7	2	2026-01-07	2026-01-14	\N	accepted	2026-12-14 10:00:00+03
8	8	3	2026-01-08	2026-01-15	\N	cancelled	2026-12-14 10:00:00+03
9	9	4	2026-01-09	2026-01-16	2026-01-12	completed	2026-12-14 10:00:00+03
10	10	5	2026-01-10	2026-01-17	\N	in_progress	2026-12-14 10:00:00+03
11	11	1	2026-01-11	2026-01-18	\N	accepted	2026-12-14 10:00:00+03
12	12	2	2026-01-12	2026-01-19	\N	cancelled	2026-12-14 10:00:00+03
13	13	3	2026-01-13	2026-01-20	2026-01-16	completed	2026-12-14 10:00:00+03
14	14	4	2026-01-14	2026-01-21	\N	in_progress	2026-12-14 10:00:00+03
15	15	5	2026-01-15	2026-01-22	\N	accepted	2026-12-14 10:00:00+03
16	16	1	2026-01-16	2026-01-23	\N	cancelled	2026-12-14 10:00:00+03
17	17	2	2026-01-17	2026-01-24	2026-01-20	completed	2026-12-14 10:00:00+03
18	18	3	2026-01-18	2026-01-25	\N	in_progress	2026-12-14 10:00:00+03
19	19	4	2026-01-19	2026-01-26	\N	accepted	2026-12-14 10:00:00+03
20	20	5	2026-01-20	2026-01-27	\N	cancelled	2026-12-14 10:00:00+03
21	21	1	2026-01-21	2026-01-28	2026-01-24	completed	2026-12-14 10:00:00+03
22	22	2	2026-01-22	2026-01-29	\N	in_progress	2026-12-14 10:00:00+03
23	23	3	2026-01-23	2026-01-30	\N	accepted	2026-12-14 10:00:00+03
24	24	4	2026-01-24	2026-01-31	\N	cancelled	2026-12-14 10:00:00+03
25	25	5	2026-01-25	2026-02-01	2026-01-28	completed	2026-12-14 10:00:00+03
26	26	1	2026-01-26	2026-02-02	\N	in_progress	2026-12-14 10:00:00+03
27	27	2	2026-01-27	2026-02-03	\N	accepted	2026-12-14 10:00:00+03
28	28	3	2026-01-28	2026-02-04	\N	cancelled	2026-12-14 10:00:00+03
29	29	4	2026-01-29	2026-02-05	2026-02-01	completed	2026-12-14 10:00:00+03
30	30	5	2026-01-30	2026-02-06	\N	in_progress	2026-12-14 10:00:00+03
31	1	1	2026-01-31	2026-02-07	\N	accepted	2026-12-14 10:00:00+03
32	2	2	2026-02-01	2026-02-08	\N	cancelled	2026-12-14 10:00:00+03
33	3	3	2026-02-02	2026-02-09	2026-02-05	completed	2026-12-14 10:00:00+03
34	4	4	2026-02-03	2026-02-10	\N	in_progress	2026-12-14 10:00:00+03
35	5	5	2026-02-04	2026-02-11	\N	accepted	2026-12-14 10:00:00+03
36	6	1	2026-02-05	2026-02-12	\N	cancelled	2026-12-14 10:00:00+03
37	7	2	2026-02-06	2026-02-13	2026-02-09	completed	2026-12-14 10:00:00+03
38	8	3	2026-02-07	2026-02-14	\N	in_progress	2026-12-14 10:00:00+03
39	9	4	2026-02-08	2026-02-15	\N	accepted	2026-12-14 10:00:00+03
40	10	5	2026-02-09	2026-02-16	\N	cancelled	2026-12-14 10:00:00+03
41	11	1	2026-02-10	2026-02-17	2026-02-13	completed	2026-12-14 10:00:00+03
42	12	2	2026-02-11	2026-02-18	\N	in_progress	2026-12-14 10:00:00+03
43	13	3	2026-02-12	2026-02-19	\N	accepted	2026-12-14 10:00:00+03
44	14	4	2026-02-13	2026-02-20	\N	cancelled	2026-12-14 10:00:00+03
45	15	5	2026-02-14	2026-02-21	2026-02-17	completed	2026-12-14 10:00:00+03
46	16	1	2026-02-15	2026-02-22	\N	in_progress	2026-12-14 10:00:00+03
47	17	2	2026-02-16	2026-02-23	\N	accepted	2026-12-14 10:00:00+03
48	18	3	2026-02-17	2026-02-24	\N	cancelled	2026-12-14 10:00:00+03
49	19	4	2026-02-18	2026-02-25	2026-02-21	completed	2026-12-14 10:00:00+03
50	20	5	2026-02-19	2026-02-26	\N	in_progress	2026-12-14 10:00:00+03
\.

-- 100 позиций
COPY service_center.order_line (id, order_id, work_id, amount, charged_rate) FROM stdin;
1	1	1	1	500.00
2	1	2	1	4500.00
3	2	1	1	500.00
4	2	2	1	4500.00
5	3	1	1	500.00
6	3	2	1	4500.00
7	4	1	1	500.00
8	4	2	1	4500.00
9	5	1	1	500.00
10	5	2	1	4500.00
11	6	1	1	500.00
12	6	2	1	4500.00
13	7	1	1	500.00
14	7	2	1	4500.00
15	8	1	1	500.00
16	8	2	1	4500.00
17	9	1	1	500.00
18	9	2	1	4500.00
19	10	1	1	500.00
20	10	2	1	4500.00
21	11	1	1	500.00
22	11	2	1	4500.00
23	12	1	1	500.00
24	12	2	1	4500.00
25	13	1	1	500.00
26	13	2	1	4500.00
27	14	1	1	500.00
28	14	2	1	4500.00
29	15	1	1	500.00
30	15	2	1	4500.00
31	16	1	1	500.00
32	16	2	1	4500.00
33	17	1	1	500.00
34	17	2	1	4500.00
35	18	1	1	500.00
36	18	2	1	4500.00
37	19	1	1	500.00
38	19	2	1	4500.00
39	20	1	1	500.00
40	20	2	1	4500.00
41	21	1	1	500.00
42	21	2	1	4500.00
43	22	1	1	500.00
44	22	2	1	4500.00
45	23	1	1	500.00
46	23	2	1	4500.00
47	24	1	1	500.00
48	24	2	1	4500.00
49	25	1	1	500.00
50	25	2	1	4500.00
51	26	1	1	500.00
52	26	2	1	4500.00
53	27	1	1	500.00
54	27	2	1	4500.00
55	28	1	1	500.00
56	28	2	1	4500.00
57	29	1	1	500.00
58	29	2	1	4500.00
59	30	1	1	500.00
60	30	2	1	4500.00
61	31	1	1	500.00
62	31	2	1	4500.00
63	32	1	1	500.00
64	32	2	1	4500.00
65	33	1	1	500.00
66	33	2	1	4500.00
67	34	1	1	500.00
68	34	2	1	4500.00
69	35	1	1	500.00
70	35	2	1	4500.00
71	36	1	1	500.00
72	36	2	1	4500.00
73	37	1	1	500.00
74	37	2	1	4500.00
75	38	1	1	500.00
76	38	2	1	4500.00
77	39	1	1	500.00
78	39	2	1	4500.00
79	40	1	1	500.00
80	40	2	1	4500.00
81	41	1	1	500.00
82	41	2	1	4500.00
83	42	1	1	500.00
84	42	2	1	4500.00
85	43	1	1	500.00
86	43	2	1	4500.00
87	44	1	1	500.00
88	44	2	1	4500.00
89	45	1	1	500.00
90	45	2	1	4500.00
91	46	1	1	500.00
92	46	2	1	4500.00
93	47	1	1	500.00
94	47	2	1	4500.00
95	48	1	1	500.00
96	48	2	1	4500.00
97	49	1	1	500.00
98	49	2	1	4500.00
99	50	1	1	500.00
100	50	2	1	4500.00
\.

SELECT pg_catalog.setval('service_center.clients_id_seq', 20, true);
SELECT pg_catalog.setval('service_center.gadget_id_seq', 30, true);
SELECT pg_catalog.setval('service_center.work_id_seq', 10, true);
SELECT pg_catalog.setval('service_center.technician_id_seq', 5, true);
SELECT pg_catalog.setval('service_center.order_id_seq', 50, true);
SELECT pg_catalog.setval('service_center.order_line_id_seq', 100, true);

ALTER TABLE ONLY service_center.clients ADD CONSTRAINT clients_pkey PRIMARY KEY (id);
ALTER TABLE ONLY service_center.clients ADD CONSTRAINT clients_contact_phone_key UNIQUE (contact_phone);
ALTER TABLE ONLY service_center.gadget ADD CONSTRAINT gadget_pkey PRIMARY KEY (id);
ALTER TABLE ONLY service_center.gadget ADD CONSTRAINT gadget_unit_serial_key UNIQUE (unit_serial);
ALTER TABLE ONLY service_center.work ADD CONSTRAINT work_pkey PRIMARY KEY (id);
ALTER TABLE ONLY service_center.work ADD CONSTRAINT work_rate_check CHECK (rate >= 0);
ALTER TABLE ONLY service_center.technician ADD CONSTRAINT technician_pkey PRIMARY KEY (id);
ALTER TABLE ONLY service_center."order" ADD CONSTRAINT order_pkey PRIMARY KEY (id);
ALTER TABLE ONLY service_center.order_line ADD CONSTRAINT order_line_pkey PRIMARY KEY (id);
ALTER TABLE ONLY service_center.order_line ADD CONSTRAINT order_line_amount_check CHECK (amount > 0);
ALTER TABLE ONLY service_center.order_line ADD CONSTRAINT order_line_charged_rate_check CHECK (charged_rate >= 0);

ALTER TABLE ONLY service_center.gadget ADD CONSTRAINT gadget_client_id_fkey FOREIGN KEY (client_id) REFERENCES service_center.clients(id) ON DELETE RESTRICT;
ALTER TABLE ONLY service_center."order" ADD CONSTRAINT order_gadget_id_fkey FOREIGN KEY (gadget_id) REFERENCES service_center.gadget(id) ON DELETE RESTRICT;
ALTER TABLE ONLY service_center."order" ADD CONSTRAINT order_tech_id_fkey FOREIGN KEY (tech_id) REFERENCES service_center.technician(id) ON DELETE RESTRICT;
ALTER TABLE ONLY service_center.order_line ADD CONSTRAINT order_line_order_id_fkey FOREIGN KEY (order_id) REFERENCES service_center."order"(id) ON DELETE CASCADE;
ALTER TABLE ONLY service_center.order_line ADD CONSTRAINT order_line_work_id_fkey FOREIGN KEY (work_id) REFERENCES service_center.work(id) ON DELETE RESTRICT;

ALTER TABLE ONLY service_center."order" ADD CONSTRAINT orders_status_check CHECK (status IN ('accepted','in_progress','completed','cancelled'));
ALTER TABLE ONLY service_center."order" ADD CONSTRAINT chk_order_dates CHECK (due_on IS NULL OR due_on >= received_on);
ALTER TABLE ONLY service_center."order" ADD CONSTRAINT chk_order_finished CHECK (finished_on IS NULL OR finished_on >= received_on);
ALTER TABLE ONLY service_center."order" ADD CONSTRAINT chk_order_completed CHECK (
    (status = 'completed' AND finished_on IS NOT NULL) OR
    (status <> 'completed' AND finished_on IS NULL)
);

CREATE INDEX idx_order_line_order_id ON service_center.order_line (order_id);
CREATE INDEX idx_order_received_on ON service_center."order" (received_on);
CREATE INDEX idx_order_status_received ON service_center."order" (status, received_on);
