--
-- PostgreSQL database dump
--

\restrict RHYC8GNcqDyQIFVp5gK2BLpfvoMyqzVrZdeDwwkUdxaV0xHhHeMugA653LyboKl

-- Dumped from database version 18.1
-- Dumped by pg_dump version 18.1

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: counters; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.counters (
    counter_id integer NOT NULL,
    counter_number integer NOT NULL,
    counter_name character varying(100) NOT NULL,
    status character varying(20) DEFAULT 'available'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT counters_status_check CHECK (((status)::text = ANY ((ARRAY['available'::character varying, 'busy'::character varying, 'offline'::character varying])::text[])))
);


ALTER TABLE public.counters OWNER TO postgres;

--
-- Name: customers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.customers (
    customer_id integer NOT NULL,
    full_name character varying(100) NOT NULL,
    phone_number character varying(20),
    email character varying(100),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.customers OWNER TO postgres;

--
-- Name: service_records; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.service_records (
    service_record_id integer NOT NULL,
    ticket_id integer NOT NULL,
    counter_id integer NOT NULL,
    staff_id integer NOT NULL,
    started_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    completed_at timestamp without time zone,
    service_notes text,
    CONSTRAINT service_records_check CHECK (((completed_at IS NULL) OR (completed_at >= started_at)))
);


ALTER TABLE public.service_records OWNER TO postgres;

--
-- Name: services; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.services (
    service_id integer NOT NULL,
    service_name character varying(100) NOT NULL,
    description text,
    priority_level integer DEFAULT 1 NOT NULL,
    status character varying(20) DEFAULT 'active'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT services_priority_level_check CHECK ((priority_level >= 1)),
    CONSTRAINT services_status_check CHECK (((status)::text = ANY ((ARRAY['active'::character varying, 'inactive'::character varying])::text[])))
);


ALTER TABLE public.services OWNER TO postgres;

--
-- Name: tickets; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tickets (
    ticket_id integer NOT NULL,
    ticket_number character varying(20) NOT NULL,
    customer_id integer NOT NULL,
    service_id integer NOT NULL,
    priority integer DEFAULT 1 NOT NULL,
    status character varying(20) DEFAULT 'waiting'::character varying NOT NULL,
    issued_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    called_at timestamp without time zone,
    service_started_at timestamp without time zone,
    completed_at timestamp without time zone,
    business_date date DEFAULT CURRENT_DATE NOT NULL,
    display_number integer NOT NULL,
    CONSTRAINT tickets_priority_check CHECK ((priority >= 1)),
    CONSTRAINT tickets_status_check CHECK (((status)::text = ANY ((ARRAY['waiting'::character varying, 'called'::character varying, 'serving'::character varying, 'completed'::character varying, 'skipped'::character varying, 'cancelled'::character varying])::text[])))
);


ALTER TABLE public.tickets OWNER TO postgres;

--
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    user_id integer NOT NULL,
    full_name character varying(100) NOT NULL,
    username character varying(50) NOT NULL,
    password_hash character varying(255) NOT NULL,
    role_id integer NOT NULL,
    phone_number character varying(20),
    email character varying(100),
    status character varying(20) DEFAULT 'active'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_users_status CHECK (((status)::text = ANY ((ARRAY['pending'::character varying, 'active'::character varying, 'inactive'::character varying])::text[])))
);


ALTER TABLE public.users OWNER TO postgres;

--
-- Name: active_queue_view; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.active_queue_view AS
 SELECT t.ticket_id,
    t.ticket_number,
    c.full_name AS customer_name,
    s.service_name,
    t.status,
    co.counter_number,
    co.counter_name,
    u.full_name AS staff_name,
    t.called_at,
    t.service_started_at
   FROM (((((public.tickets t
     JOIN public.customers c ON ((c.customer_id = t.customer_id)))
     JOIN public.services s ON ((s.service_id = t.service_id)))
     JOIN public.service_records sr ON ((sr.ticket_id = t.ticket_id)))
     JOIN public.counters co ON ((co.counter_id = sr.counter_id)))
     JOIN public.users u ON ((u.user_id = sr.staff_id)))
  WHERE ((t.status)::text = ANY ((ARRAY['called'::character varying, 'serving'::character varying])::text[]));


ALTER VIEW public.active_queue_view OWNER TO postgres;

--
-- Name: counter_services; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.counter_services (
    counter_id integer NOT NULL,
    service_id integer NOT NULL,
    status character varying(20) DEFAULT 'active'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT counter_services_status_check CHECK (((status)::text = ANY ((ARRAY['active'::character varying, 'inactive'::character varying])::text[])))
);


ALTER TABLE public.counter_services OWNER TO postgres;

--
-- Name: counters_counter_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.counters_counter_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.counters_counter_id_seq OWNER TO postgres;

--
-- Name: counters_counter_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.counters_counter_id_seq OWNED BY public.counters.counter_id;


--
-- Name: customers_customer_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.customers_customer_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.customers_customer_id_seq OWNER TO postgres;

--
-- Name: customers_customer_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.customers_customer_id_seq OWNED BY public.customers.customer_id;


--
-- Name: dashboard_summary_view; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.dashboard_summary_view AS
 SELECT count(*) FILTER (WHERE ((status)::text = 'waiting'::text)) AS waiting,
    count(*) FILTER (WHERE ((status)::text = 'called'::text)) AS called,
    count(*) FILTER (WHERE ((status)::text = 'serving'::text)) AS serving,
    count(*) FILTER (WHERE ((status)::text = 'completed'::text)) AS completed,
    count(*) FILTER (WHERE ((status)::text = 'skipped'::text)) AS skipped,
    count(*) FILTER (WHERE ((status)::text = 'cancelled'::text)) AS cancelled
   FROM public.tickets;


ALTER VIEW public.dashboard_summary_view OWNER TO postgres;

--
-- Name: feedback; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.feedback (
    feedback_id integer NOT NULL,
    ticket_id integer NOT NULL,
    rating integer NOT NULL,
    comments text,
    submitted_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT feedback_rating_check CHECK (((rating >= 1) AND (rating <= 5)))
);


ALTER TABLE public.feedback OWNER TO postgres;

--
-- Name: feedback_feedback_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.feedback_feedback_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.feedback_feedback_id_seq OWNER TO postgres;

--
-- Name: feedback_feedback_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.feedback_feedback_id_seq OWNED BY public.feedback.feedback_id;


--
-- Name: notifications; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.notifications (
    notification_id integer NOT NULL,
    ticket_id integer NOT NULL,
    notification_type character varying(30) NOT NULL,
    message text NOT NULL,
    is_read boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT notifications_notification_type_check CHECK (((notification_type)::text = ANY ((ARRAY['ticket_issued'::character varying, 'queue_update'::character varying, 'customer_called'::character varying, 'service_completed'::character varying])::text[])))
);


ALTER TABLE public.notifications OWNER TO postgres;

--
-- Name: notifications_notification_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.notifications_notification_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.notifications_notification_id_seq OWNER TO postgres;

--
-- Name: notifications_notification_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.notifications_notification_id_seq OWNED BY public.notifications.notification_id;


--
-- Name: queue_events; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.queue_events (
    event_id integer NOT NULL,
    ticket_id integer NOT NULL,
    user_id integer,
    event_type character varying(20) NOT NULL,
    event_time timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    notes text,
    CONSTRAINT queue_events_event_type_check CHECK (((event_type)::text = ANY ((ARRAY['issued'::character varying, 'called'::character varying, 'recalled'::character varying, 'serving'::character varying, 'skipped'::character varying, 'completed'::character varying, 'cancelled'::character varying])::text[])))
);


ALTER TABLE public.queue_events OWNER TO postgres;

--
-- Name: queue_events_event_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.queue_events_event_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.queue_events_event_id_seq OWNER TO postgres;

--
-- Name: queue_events_event_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.queue_events_event_id_seq OWNED BY public.queue_events.event_id;


--
-- Name: roles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.roles (
    role_id integer NOT NULL,
    role_name character varying(50) NOT NULL,
    description text
);


ALTER TABLE public.roles OWNER TO postgres;

--
-- Name: roles_role_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.roles_role_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.roles_role_id_seq OWNER TO postgres;

--
-- Name: roles_role_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.roles_role_id_seq OWNED BY public.roles.role_id;


--
-- Name: service_performance_view; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.service_performance_view AS
 SELECT s.service_id,
    s.service_name,
    count(sr.service_record_id) AS customers_served,
    round(avg((EXTRACT(epoch FROM (sr.completed_at - sr.started_at)) / (60)::numeric)), 2) AS average_service_minutes
   FROM ((public.services s
     LEFT JOIN public.tickets t ON ((t.service_id = s.service_id)))
     LEFT JOIN public.service_records sr ON (((sr.ticket_id = t.ticket_id) AND (sr.completed_at IS NOT NULL))))
  GROUP BY s.service_id, s.service_name;


ALTER VIEW public.service_performance_view OWNER TO postgres;

--
-- Name: service_records_service_record_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.service_records_service_record_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.service_records_service_record_id_seq OWNER TO postgres;

--
-- Name: service_records_service_record_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.service_records_service_record_id_seq OWNED BY public.service_records.service_record_id;


--
-- Name: services_service_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.services_service_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.services_service_id_seq OWNER TO postgres;

--
-- Name: services_service_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.services_service_id_seq OWNED BY public.services.service_id;


--
-- Name: system_settings; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_settings (
    setting_key character varying(80) NOT NULL,
    setting_value text NOT NULL,
    data_type character varying(20) DEFAULT 'text'::character varying NOT NULL,
    description character varying(255),
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT system_settings_data_type_check CHECK (((data_type)::text = ANY ((ARRAY['text'::character varying, 'integer'::character varying, 'boolean'::character varying, 'time'::character varying])::text[])))
);


ALTER TABLE public.system_settings OWNER TO postgres;

--
-- Name: tickets_ticket_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.tickets_ticket_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.tickets_ticket_id_seq OWNER TO postgres;

--
-- Name: tickets_ticket_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.tickets_ticket_id_seq OWNED BY public.tickets.ticket_id;


--
-- Name: users_user_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.users_user_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_user_id_seq OWNER TO postgres;

--
-- Name: users_user_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.users_user_id_seq OWNED BY public.users.user_id;


--
-- Name: waiting_queue_view; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.waiting_queue_view AS
 SELECT t.ticket_id,
    t.ticket_number,
    c.full_name AS customer_name,
    s.service_name,
    t.priority,
    t.status,
    t.issued_at
   FROM ((public.tickets t
     JOIN public.customers c ON ((c.customer_id = t.customer_id)))
     JOIN public.services s ON ((s.service_id = t.service_id)))
  WHERE ((t.status)::text = 'waiting'::text);


ALTER VIEW public.waiting_queue_view OWNER TO postgres;

--
-- Name: counters counter_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.counters ALTER COLUMN counter_id SET DEFAULT nextval('public.counters_counter_id_seq'::regclass);


--
-- Name: customers customer_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customers ALTER COLUMN customer_id SET DEFAULT nextval('public.customers_customer_id_seq'::regclass);


--
-- Name: feedback feedback_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.feedback ALTER COLUMN feedback_id SET DEFAULT nextval('public.feedback_feedback_id_seq'::regclass);


--
-- Name: notifications notification_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications ALTER COLUMN notification_id SET DEFAULT nextval('public.notifications_notification_id_seq'::regclass);


--
-- Name: queue_events event_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.queue_events ALTER COLUMN event_id SET DEFAULT nextval('public.queue_events_event_id_seq'::regclass);


--
-- Name: roles role_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles ALTER COLUMN role_id SET DEFAULT nextval('public.roles_role_id_seq'::regclass);


--
-- Name: service_records service_record_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_records ALTER COLUMN service_record_id SET DEFAULT nextval('public.service_records_service_record_id_seq'::regclass);


--
-- Name: services service_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.services ALTER COLUMN service_id SET DEFAULT nextval('public.services_service_id_seq'::regclass);


--
-- Name: tickets ticket_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tickets ALTER COLUMN ticket_id SET DEFAULT nextval('public.tickets_ticket_id_seq'::regclass);


--
-- Name: users user_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users ALTER COLUMN user_id SET DEFAULT nextval('public.users_user_id_seq'::regclass);


--
-- Data for Name: counter_services; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.counter_services (counter_id, service_id, status, created_at) FROM stdin;
5	1	active	2026-08-19 04:54:17.005072
1	1	active	2026-08-19 04:54:17.005072
2	2	active	2026-08-19 04:54:17.005072
5	2	active	2026-08-19 04:54:17.005072
5	3	active	2026-08-19 04:54:17.005072
3	3	active	2026-08-19 04:54:17.005072
4	4	active	2026-08-19 04:54:17.005072
5	4	active	2026-08-19 04:54:17.005072
2	5	active	2026-08-19 04:54:17.005072
5	5	active	2026-08-19 04:54:17.005072
5	6	active	2026-08-19 04:54:17.005072
1	6	active	2026-08-19 04:54:17.005072
1	2	active	2026-08-20 08:33:09.832043
3	2	active	2026-08-20 08:33:13.572493
4	6	active	2026-08-20 08:33:51.263644
4	3	active	2026-08-20 08:33:53.140665
1	4	active	2026-08-20 08:33:57.006148
\.


--
-- Data for Name: counters; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.counters (counter_id, counter_number, counter_name, status, created_at) FROM stdin;
2	2	Account Services Counter	available	2026-08-10 12:25:09.041226
1	1	Customer Support Counter	available	2026-08-10 12:25:09.041226
5	5	General Services Counter	available	2026-08-10 12:25:09.041226
3	3	Cash Services Counter	available	2026-08-10 12:25:09.041226
4	4	Loans Counter	available	2026-08-10 12:25:09.041226
\.


--
-- Data for Name: customers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.customers (customer_id, full_name, phone_number, email, created_at) FROM stdin;
1	Customer 001	0711000001	customer1@qms.local	2026-08-11 10:59:35.781585
2	Customer 002	0711000002	customer2@qms.local	2026-08-11 10:59:35.781585
3	Customer 003	0711000003	customer3@qms.local	2026-08-11 10:59:35.781585
4	Customer 004	0711000004	customer4@qms.local	2026-08-11 10:59:35.781585
5	Customer 005	0711000005	customer5@qms.local	2026-08-11 10:59:35.781585
6	Customer 006	0711000006	customer6@qms.local	2026-08-11 10:59:35.781585
7	Customer 007	0711000007	customer7@qms.local	2026-08-11 10:59:35.781585
8	Customer 008	0711000008	customer8@qms.local	2026-08-11 10:59:35.781585
9	Customer 009	0711000009	customer9@qms.local	2026-08-11 10:59:35.781585
10	Customer 010	0711000010	customer10@qms.local	2026-08-11 10:59:35.781585
11	Customer 011	0711000011	customer11@qms.local	2026-08-11 10:59:35.781585
12	Customer 012	0711000012	customer12@qms.local	2026-08-11 10:59:35.781585
13	Customer 013	0711000013	customer13@qms.local	2026-08-11 10:59:35.781585
14	Customer 014	0711000014	customer14@qms.local	2026-08-11 10:59:35.781585
15	Customer 015	0711000015	customer15@qms.local	2026-08-11 10:59:35.781585
16	Customer 016	0711000016	customer16@qms.local	2026-08-11 10:59:35.781585
17	Customer 017	0711000017	customer17@qms.local	2026-08-11 10:59:35.781585
18	Customer 018	0711000018	customer18@qms.local	2026-08-11 10:59:35.781585
19	Customer 019	0711000019	customer19@qms.local	2026-08-11 10:59:35.781585
20	Customer 020	0711000020	customer20@qms.local	2026-08-11 10:59:35.781585
21	Customer 021	0711000021	customer21@qms.local	2026-08-11 10:59:35.781585
22	Customer 022	0711000022	customer22@qms.local	2026-08-11 10:59:35.781585
23	Customer 023	0711000023	customer23@qms.local	2026-08-11 10:59:35.781585
24	Customer 024	0711000024	customer24@qms.local	2026-08-11 10:59:35.781585
25	Customer 025	0711000025	customer25@qms.local	2026-08-11 10:59:35.781585
26	Customer 026	0711000026	customer26@qms.local	2026-08-11 10:59:35.781585
27	Customer 027	0711000027	customer27@qms.local	2026-08-11 10:59:35.781585
28	Customer 028	0711000028	customer28@qms.local	2026-08-11 10:59:35.781585
29	Customer 029	0711000029	customer29@qms.local	2026-08-11 10:59:35.781585
30	Customer 030	0711000030	customer30@qms.local	2026-08-11 10:59:35.781585
31	Customer 031	0711000031	customer31@qms.local	2026-08-11 10:59:35.781585
32	Customer 032	0711000032	customer32@qms.local	2026-08-11 10:59:35.781585
33	Customer 033	0711000033	customer33@qms.local	2026-08-11 10:59:35.781585
34	Customer 034	0711000034	customer34@qms.local	2026-08-11 10:59:35.781585
35	Customer 035	0711000035	customer35@qms.local	2026-08-11 10:59:35.781585
36	Customer 036	0711000036	customer36@qms.local	2026-08-11 10:59:35.781585
37	Customer 037	0711000037	customer37@qms.local	2026-08-11 10:59:35.781585
38	Customer 038	0711000038	customer38@qms.local	2026-08-11 10:59:35.781585
39	Customer 039	0711000039	customer39@qms.local	2026-08-11 10:59:35.781585
40	Customer 040	0711000040	customer40@qms.local	2026-08-11 10:59:35.781585
41	Customer 041	0711000041	customer41@qms.local	2026-08-11 10:59:35.781585
42	Customer 042	0711000042	customer42@qms.local	2026-08-11 10:59:35.781585
43	Customer 043	0711000043	customer43@qms.local	2026-08-11 10:59:35.781585
44	Customer 044	0711000044	customer44@qms.local	2026-08-11 10:59:35.781585
45	Customer 045	0711000045	customer45@qms.local	2026-08-11 10:59:35.781585
46	Customer 046	0711000046	customer46@qms.local	2026-08-11 10:59:35.781585
47	Customer 047	0711000047	customer47@qms.local	2026-08-11 10:59:35.781585
48	Customer 048	0711000048	customer48@qms.local	2026-08-11 10:59:35.781585
49	Customer 049	0711000049	customer49@qms.local	2026-08-11 10:59:35.781585
50	Customer 050	0711000050	customer50@qms.local	2026-08-11 10:59:35.781585
51	Customer 051	0711000051	customer51@qms.local	2026-08-11 10:59:35.781585
52	Customer 052	0711000052	customer52@qms.local	2026-08-11 10:59:35.781585
53	Customer 053	0711000053	customer53@qms.local	2026-08-11 10:59:35.781585
54	Customer 054	0711000054	customer54@qms.local	2026-08-11 10:59:35.781585
55	Customer 055	0711000055	customer55@qms.local	2026-08-11 10:59:35.781585
56	Customer 056	0711000056	customer56@qms.local	2026-08-11 10:59:35.781585
57	Customer 057	0711000057	customer57@qms.local	2026-08-11 10:59:35.781585
58	Customer 058	0711000058	customer58@qms.local	2026-08-11 10:59:35.781585
59	Customer 059	0711000059	customer59@qms.local	2026-08-11 10:59:35.781585
60	Customer 060	0711000060	customer60@qms.local	2026-08-11 10:59:35.781585
61	Customer 061	0711000061	customer61@qms.local	2026-08-11 10:59:35.781585
62	Customer 062	0711000062	customer62@qms.local	2026-08-11 10:59:35.781585
63	Customer 063	0711000063	customer63@qms.local	2026-08-11 10:59:35.781585
64	Customer 064	0711000064	customer64@qms.local	2026-08-11 10:59:35.781585
65	Customer 065	0711000065	customer65@qms.local	2026-08-11 10:59:35.781585
66	Customer 066	0711000066	customer66@qms.local	2026-08-11 10:59:35.781585
67	Customer 067	0711000067	customer67@qms.local	2026-08-11 10:59:35.781585
68	Customer 068	0711000068	customer68@qms.local	2026-08-11 10:59:35.781585
69	Customer 069	0711000069	customer69@qms.local	2026-08-11 10:59:35.781585
70	Customer 070	0711000070	customer70@qms.local	2026-08-11 10:59:35.781585
71	Customer 071	0711000071	customer71@qms.local	2026-08-11 10:59:35.781585
72	Customer 072	0711000072	customer72@qms.local	2026-08-11 10:59:35.781585
73	Customer 073	0711000073	customer73@qms.local	2026-08-11 10:59:35.781585
74	Customer 074	0711000074	customer74@qms.local	2026-08-11 10:59:35.781585
75	Customer 075	0711000075	customer75@qms.local	2026-08-11 10:59:35.781585
76	Customer 076	0711000076	customer76@qms.local	2026-08-11 10:59:35.781585
77	Customer 077	0711000077	customer77@qms.local	2026-08-11 10:59:35.781585
78	Customer 078	0711000078	customer78@qms.local	2026-08-11 10:59:35.781585
79	Customer 079	0711000079	customer79@qms.local	2026-08-11 10:59:35.781585
80	Customer 080	0711000080	customer80@qms.local	2026-08-11 10:59:35.781585
81	Customer 081	0711000081	customer81@qms.local	2026-08-11 10:59:35.781585
82	Customer 082	0711000082	customer82@qms.local	2026-08-11 10:59:35.781585
83	Customer 083	0711000083	customer83@qms.local	2026-08-11 10:59:35.781585
84	Customer 084	0711000084	customer84@qms.local	2026-08-11 10:59:35.781585
85	Customer 085	0711000085	customer85@qms.local	2026-08-11 10:59:35.781585
86	Customer 086	0711000086	customer86@qms.local	2026-08-11 10:59:35.781585
87	Customer 087	0711000087	customer87@qms.local	2026-08-11 10:59:35.781585
88	Customer 088	0711000088	customer88@qms.local	2026-08-11 10:59:35.781585
89	Customer 089	0711000089	customer89@qms.local	2026-08-11 10:59:35.781585
90	Customer 090	0711000090	customer90@qms.local	2026-08-11 10:59:35.781585
91	Customer 091	0711000091	customer91@qms.local	2026-08-11 10:59:35.781585
92	Customer 092	0711000092	customer92@qms.local	2026-08-11 10:59:35.781585
93	Customer 093	0711000093	customer93@qms.local	2026-08-11 10:59:35.781585
94	Customer 094	0711000094	customer94@qms.local	2026-08-11 10:59:35.781585
95	Customer 095	0711000095	customer95@qms.local	2026-08-11 10:59:35.781585
96	Customer 096	0711000096	customer96@qms.local	2026-08-11 10:59:35.781585
97	Customer 097	0711000097	customer97@qms.local	2026-08-11 10:59:35.781585
98	Customer 098	0711000098	customer98@qms.local	2026-08-11 10:59:35.781585
99	Customer 099	0711000099	customer99@qms.local	2026-08-11 10:59:35.781585
100	Customer 100	0711000100	customer100@qms.local	2026-08-11 10:59:35.781585
101	seth	0715620230	waweruseth10@gmail.com	2026-08-19 02:04:03.48256
102	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-19 02:19:43.2233
103	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-19 02:19:53.519612
104	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-19 02:20:11.727673
105	Seth Waweru	0715620230	sethwaweru24@gmail.com	2026-08-19 02:20:20.398866
106	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-19 02:32:43.719612
107	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-19 02:33:21.93338
108	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-19 02:34:52.712474
109	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-19 02:38:46.989536
110	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-19 02:39:07.696022
111	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-19 02:39:53.016872
112	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-19 02:42:36.03426
113	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-19 03:29:45.353195
114	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-19 03:36:28.245072
115	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-19 04:05:15.802643
116	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-19 04:05:34.962947
117	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-19 04:05:53.250674
118	Seth Waweru	0715620230	sethwaweru24@gmail.com	2026-08-19 04:07:30.47405
119	james	0715620230	waweruseth10@gmail.com	2026-08-19 04:11:42.712875
120	peter	07000000	\N	2026-08-19 04:12:00.377667
121	mary	0754639546	\N	2026-08-19 04:12:22.937956
122	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-19 04:17:57.077637
123	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-19 05:04:25.378976
124	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-19 05:04:41.756306
125	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-19 05:05:06.675977
126	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-19 05:06:25.866846
127	Seth Waweru	0715620230	sethwaweru24@gmail.com	2026-08-19 05:07:58.683675
128	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-19 05:08:33.050206
129	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-19 05:10:10.081385
130	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-19 05:10:20.506272
131	Seth Waweru	0715620230	sethwaweru24@gmail.com	2026-08-19 05:10:29.481692
132	Seth Waweru	0715620230	sethwaweru24@gmail.com	2026-08-19 05:10:35.704998
133	Seth Waweru	0715620230	sethwaweru24@gmail.com	2026-08-19 05:10:43.057389
134	Seth Waweru	0715620230	sethwaweru24@gmail.com	2026-08-19 05:10:49.281339
135	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-19 05:10:56.192896
136	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-19 05:11:03.137257
137	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-19 05:11:09.207877
138	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-19 05:11:40.528719
139	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-19 05:11:46.344082
140	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-19 05:11:53.641289
141	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-19 08:09:39.905319
142	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-19 08:10:10.64799
143	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-19 10:23:09.165821
144	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-19 10:34:02.323177
145	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-20 08:31:19.911828
146	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-20 08:31:56.089
147	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-20 08:34:11.318681
148	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-20 08:34:41.118552
149	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-20 08:55:14.297485
150	Seth Waweru	0715620230	sethwaweru24@gmail.com	2026-08-20 08:55:39.042433
151	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-20 08:55:48.27407
152	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-20 08:55:54.666212
153	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-20 08:56:02.449067
154	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-20 08:56:14.985446
155	Seth Waweru	0715620230	sethwaweru24@gmail.com	2026-08-20 08:56:24.865666
156	Seth Waweru	0715620230	sethwaweru24@gmail.com	2026-08-20 08:56:32.713873
157	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-20 08:56:40.056787
158	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-20 08:56:51.529157
159	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-20 08:56:59.368899
160	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-20 09:01:52.942373
161	Seth Waweru	0715620230	sethwaweru24@gmail.com	2026-08-20 09:01:59.856394
162	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-20 09:02:11.063306
163	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-20 09:05:30.558104
164	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-20 09:08:23.124393
165	Seth Waweru	0715620230	sethwaweru24@gmail.com	2026-08-20 09:08:31.724823
166	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-21 01:18:13.613359
167	Seth Waweru	0715620230	sethwaweru24@gmail.com	2026-08-21 01:24:10.140851
168	Seth Waweru	0715620230	sethwaweru24@gmail.com	2026-08-21 02:11:33.049829
169	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-21 02:11:41.880983
170	Seth Waweru	0715620230	sethwaweru24@gmail.com	2026-08-21 02:11:52.610168
171	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-21 02:14:56.824708
172	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-21 02:19:43.751682
173	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-21 02:20:28.884744
174	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-21 02:22:54.037872
175	Seth Waweru	0715620230	sethwaweru24@gmail.com	2026-08-21 02:23:01.00479
176	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-21 02:23:07.172499
177	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-21 02:23:13.717433
178	Seth Waweru	0715620230	sethwaweru24@gmail.com	2026-08-21 02:23:21.127096
179	Seth Waweru	0715620230	sethwaweru24@gmail.com	2026-08-21 02:23:29.870187
180	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-21 02:28:12.292471
181	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-21 02:28:19.339955
182	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-21 02:28:25.459389
183	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-21 02:28:33.099121
184	Seth Waweru	0715620230	sethwaweru24@gmail.com	2026-08-21 02:28:40.566693
185	Seth Waweru	0715620230	sethwaweru24@gmail.com	2026-08-21 02:28:48.83538
186	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-21 02:28:54.170336
187	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-21 02:43:14.676798
188	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-21 02:43:20.700366
189	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-21 02:43:26.292669
190	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-21 02:43:31.556573
191	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-21 02:53:08.034476
192	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-21 03:03:44.951854
193	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-21 23:35:32.663415
194	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-22 01:00:04.328919
195	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-22 01:00:28.113287
196	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-22 01:00:38.359778
197	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-22 01:03:31.727133
198	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-22 01:03:40.303719
199	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-22 01:03:46.727449
200	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-22 01:04:03.934947
201	Seth Waigwa Waweru	0715620230	waweruseth10@gmail.com	2026-08-28 13:20:37.569004
202	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-28 13:20:50.320279
203	SETH WAWERU	0715620230	waweruseth10@gmail.com	2026-08-28 13:20:56.169841
204	Presentation Test Customer	0700000000	presentation@example.com	2026-08-28 13:21:57.676763
\.


--
-- Data for Name: feedback; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.feedback (feedback_id, ticket_id, rating, comments, submitted_at) FROM stdin;
1	1	3	The service was satisfactory.	2026-08-11 08:30:00
2	2	4	The waiting time was reasonable and staff were helpful.	2026-08-11 08:33:00
3	3	4	The waiting time was reasonable and staff were helpful.	2026-08-11 08:36:00
4	4	5	Excellent service and a well organized queue.	2026-08-11 08:39:00
5	5	5	Excellent service and a well organized queue.	2026-08-11 08:42:00
6	6	5	Excellent service and a well organized queue.	2026-08-11 08:45:00
7	7	2	The waiting time was longer than expected.	2026-08-11 08:48:00
8	8	4	Good service and clear queue instructions.	2026-08-11 08:51:00
9	9	4	Good service and clear queue instructions.	2026-08-11 08:54:00
10	10	3	The service was satisfactory.	2026-08-11 08:57:00
11	11	3	The service was satisfactory.	2026-08-11 09:00:00
12	12	4	The waiting time was reasonable and staff were helpful.	2026-08-11 09:03:00
13	13	4	The waiting time was reasonable and staff were helpful.	2026-08-11 09:06:00
14	14	5	Excellent service and a well organized queue.	2026-08-11 09:09:00
15	15	5	Excellent service and a well organized queue.	2026-08-11 09:12:00
16	16	5	Excellent service and a well organized queue.	2026-08-11 09:15:00
17	17	2	The waiting time was longer than expected.	2026-08-11 09:18:00
18	18	4	Good service and clear queue instructions.	2026-08-11 09:21:00
19	19	4	Good service and clear queue instructions.	2026-08-11 09:24:00
20	20	3	The service was satisfactory.	2026-08-11 09:27:00
21	21	3	The service was satisfactory.	2026-08-11 09:30:00
22	22	4	The waiting time was reasonable and staff were helpful.	2026-08-11 09:33:00
23	23	4	The waiting time was reasonable and staff were helpful.	2026-08-11 09:36:00
24	24	5	Excellent service and a well organized queue.	2026-08-11 09:39:00
25	25	5	Excellent service and a well organized queue.	2026-08-11 09:42:00
26	26	5	Excellent service and a well organized queue.	2026-08-11 09:45:00
27	27	2	The waiting time was longer than expected.	2026-08-11 09:48:00
28	28	4	Good service and clear queue instructions.	2026-08-11 09:51:00
29	29	4	Good service and clear queue instructions.	2026-08-11 09:54:00
30	30	3	The service was satisfactory.	2026-08-11 09:57:00
31	31	3	The service was satisfactory.	2026-08-11 10:00:00
32	32	4	The waiting time was reasonable and staff were helpful.	2026-08-11 10:03:00
33	33	4	The waiting time was reasonable and staff were helpful.	2026-08-11 10:06:00
34	34	5	Excellent service and a well organized queue.	2026-08-11 10:09:00
35	35	5	Excellent service and a well organized queue.	2026-08-11 10:12:00
36	36	5	Excellent service and a well organized queue.	2026-08-11 10:15:00
37	37	2	The waiting time was longer than expected.	2026-08-11 10:18:00
38	38	4	Good service and clear queue instructions.	2026-08-11 10:21:00
39	39	4	Good service and clear queue instructions.	2026-08-11 10:24:00
40	40	3	The service was satisfactory.	2026-08-11 10:27:00
41	41	3	The service was satisfactory.	2026-08-11 10:30:00
42	42	4	The waiting time was reasonable and staff were helpful.	2026-08-11 10:33:00
43	43	4	The waiting time was reasonable and staff were helpful.	2026-08-11 10:36:00
44	44	5	Excellent service and a well organized queue.	2026-08-11 10:39:00
45	45	5	Excellent service and a well organized queue.	2026-08-11 10:42:00
46	46	5	Excellent service and a well organized queue.	2026-08-11 10:45:00
47	47	2	The waiting time was longer than expected.	2026-08-11 10:48:00
48	48	4	Good service and clear queue instructions.	2026-08-11 10:51:00
49	49	4	Good service and clear queue instructions.	2026-08-11 10:54:00
50	50	3	The service was satisfactory.	2026-08-11 10:57:00
51	51	5	Milestone 4 endpoint verification	2026-08-19 02:31:43.217984
52	274	5	\N	2026-08-21 02:20:17.388659
53	275	5	\N	2026-08-21 02:20:39.878514
56	281	5	\N	2026-08-21 02:24:24.435202
59	288	5	\N	2026-08-21 02:29:50.008621
61	294	5	the service was really amazing	2026-08-21 03:25:30.972432
63	305	5	\N	2026-08-28 13:23:06.055079
\.


--
-- Data for Name: notifications; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.notifications (notification_id, ticket_id, notification_type, message, is_read, created_at) FROM stdin;
1	1	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 08:15:00
2	2	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 08:18:00
3	3	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 08:21:00
4	4	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 08:24:00
5	5	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 08:27:00
6	6	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 08:30:00
7	7	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 08:33:00
8	8	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 08:36:00
9	9	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 08:39:00
10	10	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 08:42:00
11	11	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 08:45:00
12	12	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 08:48:00
13	13	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 08:51:00
14	14	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 08:54:00
15	15	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 08:57:00
16	16	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 09:00:00
17	17	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 09:03:00
18	18	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 09:06:00
19	19	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 09:09:00
20	20	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 09:12:00
21	21	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 09:15:00
22	22	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 09:18:00
23	23	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 09:21:00
24	24	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 09:24:00
25	25	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 09:27:00
26	26	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 09:30:00
27	27	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 09:33:00
28	28	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 09:36:00
29	29	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 09:39:00
30	30	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 09:42:00
31	31	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 09:45:00
32	32	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 09:48:00
33	33	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 09:51:00
34	34	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 09:54:00
35	35	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 09:57:00
36	36	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 10:00:00
37	37	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 10:03:00
38	38	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 10:06:00
39	39	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 10:09:00
40	40	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 10:12:00
41	41	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 10:15:00
42	42	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 10:18:00
43	43	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 10:21:00
44	44	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 10:24:00
45	45	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 10:27:00
46	46	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 10:30:00
47	47	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 10:33:00
48	48	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 10:36:00
49	49	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 10:39:00
50	50	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 10:42:00
51	51	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 10:45:00
52	52	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 10:48:00
53	53	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 10:51:00
54	54	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 10:54:00
55	55	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 10:57:00
56	56	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 11:00:00
57	57	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 11:03:00
58	58	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 11:06:00
59	59	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 11:09:00
60	60	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 11:12:00
61	61	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 11:15:00
192	232	ticket_issued	Ticket A032 was issued successfully.	f	2026-08-19 05:10:20.51412
62	62	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 11:18:00
63	63	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 11:21:00
64	64	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 11:24:00
65	65	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 11:27:00
66	66	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 11:30:00
67	67	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 11:33:00
68	68	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 11:36:00
69	69	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 11:39:00
70	70	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 11:42:00
71	71	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 11:45:00
72	72	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 11:48:00
73	73	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 11:51:00
74	74	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 11:54:00
75	75	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 11:57:00
76	76	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 12:00:00
77	77	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 12:03:00
78	78	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 12:06:00
79	79	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 12:09:00
80	80	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 12:12:00
81	81	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 12:15:00
82	82	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 12:18:00
83	83	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 12:21:00
84	84	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 12:24:00
85	85	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 12:27:00
86	86	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 12:30:00
87	87	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 12:33:00
88	88	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 12:36:00
89	89	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 12:39:00
90	90	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 12:42:00
91	91	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 12:45:00
92	92	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 12:48:00
93	93	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 12:51:00
94	94	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 12:54:00
95	95	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 12:57:00
96	96	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 13:00:00
97	97	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 13:03:00
98	98	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 13:06:00
99	99	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 13:09:00
100	100	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 13:12:00
101	101	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 13:15:00
102	102	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 13:18:00
103	103	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 13:21:00
104	104	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 13:24:00
105	105	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 13:27:00
106	106	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 13:30:00
107	107	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 13:33:00
108	108	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 13:36:00
109	109	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 13:39:00
110	110	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 13:42:00
111	111	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 13:45:00
112	112	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 13:48:00
113	113	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 13:51:00
114	114	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 13:54:00
115	115	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 13:57:00
116	116	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 14:00:00
117	117	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 14:03:00
118	118	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 14:06:00
119	119	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 14:09:00
120	120	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 14:12:00
121	121	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 14:15:00
122	122	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 14:18:00
193	233	ticket_issued	Ticket A033 was issued successfully.	f	2026-08-19 05:10:29.486981
123	123	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 14:21:00
124	124	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 14:24:00
125	125	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 14:27:00
126	126	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 14:30:00
127	127	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 14:33:00
128	128	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 14:36:00
129	129	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 14:39:00
130	130	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 14:42:00
131	131	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 14:45:00
132	132	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 14:48:00
133	133	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 14:51:00
134	134	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 14:54:00
135	135	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 14:57:00
136	136	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 15:00:00
137	137	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 15:03:00
138	138	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 15:06:00
139	139	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 15:09:00
140	140	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 15:12:00
141	141	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 15:15:00
142	142	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 15:18:00
143	143	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 15:21:00
144	144	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 15:24:00
145	145	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 15:27:00
146	146	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 15:30:00
147	147	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 15:33:00
148	148	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 15:36:00
149	149	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 15:39:00
150	150	service_completed	Your service has been completed. Thank you for using our service.	t	2026-08-11 15:42:00
151	186	customer_called	Your ticket has been called. Please proceed to the service counter.	f	2026-08-11 17:15:00
152	187	customer_called	Your ticket has been called. Please proceed to the service counter.	f	2026-08-11 17:18:00
153	188	customer_called	Your ticket has been called. Please proceed to the service counter.	f	2026-08-11 17:21:00
154	189	customer_called	Your ticket has been called. Please proceed to the service counter.	f	2026-08-11 17:24:00
155	190	customer_called	Your ticket has been called. Please proceed to the service counter.	f	2026-08-11 17:27:00
156	191	customer_called	Your ticket has been called. Please proceed to the service counter.	f	2026-08-11 17:30:00
157	192	customer_called	Your ticket has been called. Please proceed to the service counter.	f	2026-08-11 17:33:00
158	193	customer_called	Your ticket has been called. Please proceed to the service counter.	f	2026-08-11 17:36:00
159	194	customer_called	Your ticket has been called. Please proceed to the service counter.	f	2026-08-11 17:39:00
160	195	customer_called	Your ticket has been called. Please proceed to the service counter.	f	2026-08-11 17:57:00
161	196	queue_update	Your ticket is currently waiting in the queue.	f	2026-08-11 18:00:00
162	197	queue_update	Your ticket is currently waiting in the queue.	f	2026-08-11 18:03:00
163	198	queue_update	Your ticket is currently waiting in the queue.	f	2026-08-11 18:06:00
164	199	queue_update	Your ticket is currently waiting in the queue.	f	2026-08-11 18:09:00
165	200	queue_update	Your ticket is currently waiting in the queue.	f	2026-08-11 18:12:00
166	206	ticket_issued	Ticket A206 was issued successfully.	f	2026-08-19 02:31:43.192489
167	207	ticket_issued	Ticket A207 was issued successfully.	f	2026-08-19 02:32:43.727658
168	208	ticket_issued	Ticket A208 was issued successfully.	f	2026-08-19 02:33:21.941377
169	209	ticket_issued	Ticket A209 was issued successfully.	f	2026-08-19 02:34:52.72025
170	210	ticket_issued	Ticket A210 was issued successfully.	f	2026-08-19 02:38:46.995597
171	211	ticket_issued	Ticket A211 was issued successfully.	f	2026-08-19 02:39:07.70328
172	212	ticket_issued	Ticket A212 was issued successfully.	f	2026-08-19 02:39:53.023815
173	213	ticket_issued	Ticket A213 was issued successfully.	f	2026-08-19 02:42:36.040385
174	214	ticket_issued	Ticket A214 was issued successfully.	f	2026-08-19 03:29:45.36128
175	215	ticket_issued	Ticket A215 was issued successfully.	f	2026-08-19 03:36:28.255899
176	216	ticket_issued	Ticket A216 was issued successfully.	f	2026-08-19 04:05:15.809402
177	217	ticket_issued	Ticket A217 was issued successfully.	f	2026-08-19 04:05:34.969731
178	218	ticket_issued	Ticket A218 was issued successfully.	f	2026-08-19 04:05:53.261817
179	219	ticket_issued	Ticket A219 was issued successfully.	f	2026-08-19 04:07:30.480641
180	220	ticket_issued	Ticket A220 was issued successfully.	f	2026-08-19 04:10:44.744374
181	221	ticket_issued	Ticket A221 was issued successfully.	f	2026-08-19 04:11:42.72262
182	222	ticket_issued	Ticket A222 was issued successfully.	f	2026-08-19 04:12:00.383685
183	223	ticket_issued	Ticket A223 was issued successfully.	f	2026-08-19 04:12:22.947046
184	224	ticket_issued	Ticket A224 was issued successfully.	f	2026-08-19 04:17:57.084441
185	225	ticket_issued	Ticket A025 was issued successfully.	f	2026-08-19 05:04:25.390847
186	226	ticket_issued	Ticket A026 was issued successfully.	f	2026-08-19 05:04:41.76477
187	227	ticket_issued	Ticket A027 was issued successfully.	f	2026-08-19 05:05:06.684474
188	228	ticket_issued	Ticket A028 was issued successfully.	f	2026-08-19 05:06:25.877791
189	229	ticket_issued	Ticket A029 was issued successfully.	f	2026-08-19 05:07:58.695765
190	230	ticket_issued	Ticket A030 was issued successfully.	f	2026-08-19 05:08:33.055794
191	231	ticket_issued	Ticket A031 was issued successfully.	f	2026-08-19 05:10:10.087504
194	234	ticket_issued	Ticket A034 was issued successfully.	f	2026-08-19 05:10:35.710321
195	235	ticket_issued	Ticket A035 was issued successfully.	f	2026-08-19 05:10:43.062907
196	236	ticket_issued	Ticket A036 was issued successfully.	f	2026-08-19 05:10:49.290221
197	237	ticket_issued	Ticket A037 was issued successfully.	f	2026-08-19 05:10:56.198003
198	238	ticket_issued	Ticket A038 was issued successfully.	f	2026-08-19 05:11:03.142343
199	239	ticket_issued	Ticket A039 was issued successfully.	f	2026-08-19 05:11:09.214642
200	240	ticket_issued	Ticket A040 was issued successfully.	f	2026-08-19 05:11:40.544274
201	241	ticket_issued	Ticket A041 was issued successfully.	f	2026-08-19 05:11:46.352055
202	242	ticket_issued	Ticket A042 was issued successfully.	f	2026-08-19 05:11:53.648618
203	243	ticket_issued	Ticket A043 was issued successfully.	f	2026-08-19 08:09:39.914549
204	244	ticket_issued	Ticket A044 was issued successfully.	f	2026-08-19 08:10:10.657478
205	245	ticket_issued	Ticket A045 was issued successfully.	f	2026-08-19 10:23:09.173485
206	246	ticket_issued	Ticket A046 was issued successfully.	f	2026-08-19 10:34:02.335612
207	247	ticket_issued	Ticket A001 was issued successfully.	f	2026-08-20 08:31:19.924344
208	248	ticket_issued	Ticket A002 was issued successfully.	f	2026-08-20 08:31:56.095301
209	249	ticket_issued	Ticket A003 was issued successfully.	f	2026-08-20 08:34:11.330984
210	250	ticket_issued	Ticket A004 was issued successfully.	f	2026-08-20 08:34:41.124174
211	251	ticket_issued	Ticket A005 was issued successfully.	f	2026-08-20 08:55:14.306292
212	252	ticket_issued	Ticket A006 was issued successfully.	f	2026-08-20 08:55:39.04866
213	253	ticket_issued	Ticket A007 was issued successfully.	f	2026-08-20 08:55:48.281513
214	254	ticket_issued	Ticket A008 was issued successfully.	f	2026-08-20 08:55:54.674536
215	255	ticket_issued	Ticket A009 was issued successfully.	f	2026-08-20 08:56:02.455091
216	256	ticket_issued	Ticket A010 was issued successfully.	f	2026-08-20 08:56:14.990909
217	257	ticket_issued	Ticket A011 was issued successfully.	f	2026-08-20 08:56:24.881531
218	258	ticket_issued	Ticket A012 was issued successfully.	f	2026-08-20 08:56:32.720282
219	259	ticket_issued	Ticket A013 was issued successfully.	f	2026-08-20 08:56:40.06188
220	260	ticket_issued	Ticket A014 was issued successfully.	f	2026-08-20 08:56:51.542374
221	261	ticket_issued	Ticket A015 was issued successfully.	f	2026-08-20 08:56:59.375727
222	262	ticket_issued	Ticket A016 was issued successfully.	f	2026-08-20 09:01:52.949042
223	263	ticket_issued	Ticket A017 was issued successfully.	f	2026-08-20 09:01:59.866137
224	264	ticket_issued	Ticket A018 was issued successfully.	f	2026-08-20 09:02:11.077443
225	265	ticket_issued	Ticket A019 was issued successfully.	f	2026-08-20 09:05:30.567767
226	266	ticket_issued	Ticket A020 was issued successfully.	f	2026-08-20 09:08:23.130562
227	267	ticket_issued	Ticket A021 was issued successfully.	f	2026-08-20 09:08:31.732168
228	268	ticket_issued	Ticket A001 was issued successfully.	f	2026-08-21 01:18:13.620937
229	269	ticket_issued	Ticket A002 was issued successfully.	f	2026-08-21 01:24:10.150872
230	270	ticket_issued	Ticket A003 was issued successfully.	f	2026-08-21 02:11:33.056606
231	271	ticket_issued	Ticket A004 was issued successfully.	f	2026-08-21 02:11:41.890239
232	272	ticket_issued	Ticket A005 was issued successfully.	f	2026-08-21 02:11:52.61855
233	273	ticket_issued	Ticket A006 was issued successfully.	f	2026-08-21 02:14:56.830349
234	274	ticket_issued	Ticket A007 was issued successfully.	f	2026-08-21 02:19:43.75779
235	275	ticket_issued	Ticket A008 was issued successfully.	f	2026-08-21 02:20:28.900357
236	276	ticket_issued	Ticket A009 was issued successfully.	f	2026-08-21 02:22:54.050601
237	277	ticket_issued	Ticket A010 was issued successfully.	f	2026-08-21 02:23:01.011613
238	278	ticket_issued	Ticket A011 was issued successfully.	f	2026-08-21 02:23:07.18678
239	279	ticket_issued	Ticket A012 was issued successfully.	f	2026-08-21 02:23:13.731608
240	280	ticket_issued	Ticket A013 was issued successfully.	f	2026-08-21 02:23:21.1333
241	281	ticket_issued	Ticket A014 was issued successfully.	f	2026-08-21 02:23:29.880598
242	282	ticket_issued	Ticket A015 was issued successfully.	f	2026-08-21 02:28:12.299178
243	283	ticket_issued	Ticket A016 was issued successfully.	f	2026-08-21 02:28:19.345359
244	284	ticket_issued	Ticket A017 was issued successfully.	f	2026-08-21 02:28:25.468739
245	285	ticket_issued	Ticket A018 was issued successfully.	f	2026-08-21 02:28:33.104634
246	286	ticket_issued	Ticket A019 was issued successfully.	f	2026-08-21 02:28:40.572518
247	287	ticket_issued	Ticket A020 was issued successfully.	f	2026-08-21 02:28:48.848857
248	288	ticket_issued	Ticket A021 was issued successfully.	f	2026-08-21 02:28:54.186193
249	289	ticket_issued	Ticket A022 was issued successfully.	f	2026-08-21 02:43:14.690168
250	290	ticket_issued	Ticket A023 was issued successfully.	f	2026-08-21 02:43:20.714841
251	291	ticket_issued	Ticket A024 was issued successfully.	f	2026-08-21 02:43:26.304315
252	292	ticket_issued	Ticket A025 was issued successfully.	f	2026-08-21 02:43:31.562025
253	293	ticket_issued	Ticket A026 was issued successfully.	f	2026-08-21 02:53:08.042435
254	294	ticket_issued	Ticket A027 was issued successfully.	f	2026-08-21 03:03:44.959085
255	295	ticket_issued	Ticket A028 was issued successfully.	f	2026-08-21 23:35:32.678002
256	296	ticket_issued	Ticket A001 was issued successfully.	f	2026-08-22 01:00:04.345045
257	297	ticket_issued	Ticket A002 was issued successfully.	f	2026-08-22 01:00:28.125519
258	298	ticket_issued	Ticket A003 was issued successfully.	f	2026-08-22 01:00:38.367164
259	299	ticket_issued	Ticket A004 was issued successfully.	f	2026-08-22 01:03:31.733787
260	300	ticket_issued	Ticket A005 was issued successfully.	f	2026-08-22 01:03:40.31876
261	301	ticket_issued	Ticket A006 was issued successfully.	f	2026-08-22 01:03:46.732488
262	302	ticket_issued	Ticket A007 was issued successfully.	f	2026-08-22 01:04:03.949488
263	303	ticket_issued	Ticket A001 was issued successfully.	f	2026-08-28 13:20:37.581396
264	304	ticket_issued	Ticket A002 was issued successfully.	f	2026-08-28 13:20:50.331184
265	305	ticket_issued	Ticket A003 was issued successfully.	f	2026-08-28 13:20:56.177708
266	306	ticket_issued	Ticket A004 was issued for presentation verification.	f	2026-08-28 13:21:57.676763
\.


--
-- Data for Name: queue_events; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.queue_events (event_id, ticket_id, user_id, event_type, event_time, notes) FROM stdin;
1	1	3	completed	2026-08-11 08:15:00	Customer service completed successfully
2	2	4	completed	2026-08-11 08:18:00	Customer service completed successfully
3	3	5	completed	2026-08-11 08:21:00	Customer service completed successfully
4	4	6	completed	2026-08-11 08:24:00	Customer service completed successfully
5	5	7	completed	2026-08-11 08:27:00	Customer service completed successfully
6	6	8	completed	2026-08-11 08:30:00	Customer service completed successfully
7	7	3	completed	2026-08-11 08:33:00	Customer service completed successfully
8	8	4	completed	2026-08-11 08:36:00	Customer service completed successfully
9	9	5	completed	2026-08-11 08:39:00	Customer service completed successfully
10	10	6	completed	2026-08-11 08:42:00	Customer service completed successfully
11	11	7	completed	2026-08-11 08:45:00	Customer service completed successfully
12	12	8	completed	2026-08-11 08:48:00	Customer service completed successfully
13	13	3	completed	2026-08-11 08:51:00	Customer service completed successfully
14	14	4	completed	2026-08-11 08:54:00	Customer service completed successfully
15	15	5	completed	2026-08-11 08:57:00	Customer service completed successfully
16	16	6	completed	2026-08-11 09:00:00	Customer service completed successfully
17	17	7	completed	2026-08-11 09:03:00	Customer service completed successfully
18	18	8	completed	2026-08-11 09:06:00	Customer service completed successfully
19	19	3	completed	2026-08-11 09:09:00	Customer service completed successfully
20	20	4	completed	2026-08-11 09:12:00	Customer service completed successfully
21	21	5	completed	2026-08-11 09:15:00	Customer service completed successfully
22	22	6	completed	2026-08-11 09:18:00	Customer service completed successfully
23	23	7	completed	2026-08-11 09:21:00	Customer service completed successfully
24	24	8	completed	2026-08-11 09:24:00	Customer service completed successfully
25	25	3	completed	2026-08-11 09:27:00	Customer service completed successfully
26	26	4	completed	2026-08-11 09:30:00	Customer service completed successfully
27	27	5	completed	2026-08-11 09:33:00	Customer service completed successfully
28	28	6	completed	2026-08-11 09:36:00	Customer service completed successfully
29	29	7	completed	2026-08-11 09:39:00	Customer service completed successfully
30	30	8	completed	2026-08-11 09:42:00	Customer service completed successfully
31	31	3	completed	2026-08-11 09:45:00	Customer service completed successfully
32	32	4	completed	2026-08-11 09:48:00	Customer service completed successfully
33	33	5	completed	2026-08-11 09:51:00	Customer service completed successfully
34	34	6	completed	2026-08-11 09:54:00	Customer service completed successfully
35	35	7	completed	2026-08-11 09:57:00	Customer service completed successfully
36	36	8	completed	2026-08-11 10:00:00	Customer service completed successfully
37	37	3	completed	2026-08-11 10:03:00	Customer service completed successfully
38	38	4	completed	2026-08-11 10:06:00	Customer service completed successfully
39	39	5	completed	2026-08-11 10:09:00	Customer service completed successfully
40	40	6	completed	2026-08-11 10:12:00	Customer service completed successfully
41	41	7	completed	2026-08-11 10:15:00	Customer service completed successfully
42	42	8	completed	2026-08-11 10:18:00	Customer service completed successfully
43	43	3	completed	2026-08-11 10:21:00	Customer service completed successfully
44	44	4	completed	2026-08-11 10:24:00	Customer service completed successfully
45	45	5	completed	2026-08-11 10:27:00	Customer service completed successfully
46	46	6	completed	2026-08-11 10:30:00	Customer service completed successfully
47	47	7	completed	2026-08-11 10:33:00	Customer service completed successfully
48	48	8	completed	2026-08-11 10:36:00	Customer service completed successfully
49	49	3	completed	2026-08-11 10:39:00	Customer service completed successfully
50	50	4	completed	2026-08-11 10:42:00	Customer service completed successfully
51	51	5	completed	2026-08-11 10:45:00	Customer service completed successfully
52	52	6	completed	2026-08-11 10:48:00	Customer service completed successfully
53	53	7	completed	2026-08-11 10:51:00	Customer service completed successfully
54	54	8	completed	2026-08-11 10:54:00	Customer service completed successfully
55	55	3	completed	2026-08-11 10:57:00	Customer service completed successfully
56	56	4	completed	2026-08-11 11:00:00	Customer service completed successfully
57	57	5	completed	2026-08-11 11:03:00	Customer service completed successfully
58	58	6	completed	2026-08-11 11:06:00	Customer service completed successfully
59	59	7	completed	2026-08-11 11:09:00	Customer service completed successfully
60	60	8	completed	2026-08-11 11:12:00	Customer service completed successfully
61	61	3	completed	2026-08-11 11:15:00	Customer service completed successfully
62	62	4	completed	2026-08-11 11:18:00	Customer service completed successfully
63	63	5	completed	2026-08-11 11:21:00	Customer service completed successfully
64	64	6	completed	2026-08-11 11:24:00	Customer service completed successfully
65	65	7	completed	2026-08-11 11:27:00	Customer service completed successfully
66	66	8	completed	2026-08-11 11:30:00	Customer service completed successfully
67	67	3	completed	2026-08-11 11:33:00	Customer service completed successfully
68	68	4	completed	2026-08-11 11:36:00	Customer service completed successfully
69	69	5	completed	2026-08-11 11:39:00	Customer service completed successfully
70	70	6	completed	2026-08-11 11:42:00	Customer service completed successfully
71	71	7	completed	2026-08-11 11:45:00	Customer service completed successfully
72	72	8	completed	2026-08-11 11:48:00	Customer service completed successfully
73	73	3	completed	2026-08-11 11:51:00	Customer service completed successfully
74	74	4	completed	2026-08-11 11:54:00	Customer service completed successfully
75	75	5	completed	2026-08-11 11:57:00	Customer service completed successfully
76	76	6	completed	2026-08-11 12:00:00	Customer service completed successfully
77	77	7	completed	2026-08-11 12:03:00	Customer service completed successfully
78	78	8	completed	2026-08-11 12:06:00	Customer service completed successfully
79	79	3	completed	2026-08-11 12:09:00	Customer service completed successfully
80	80	4	completed	2026-08-11 12:12:00	Customer service completed successfully
81	81	5	completed	2026-08-11 12:15:00	Customer service completed successfully
82	82	6	completed	2026-08-11 12:18:00	Customer service completed successfully
83	83	7	completed	2026-08-11 12:21:00	Customer service completed successfully
84	84	8	completed	2026-08-11 12:24:00	Customer service completed successfully
85	85	3	completed	2026-08-11 12:27:00	Customer service completed successfully
86	86	4	completed	2026-08-11 12:30:00	Customer service completed successfully
87	87	5	completed	2026-08-11 12:33:00	Customer service completed successfully
88	88	6	completed	2026-08-11 12:36:00	Customer service completed successfully
89	89	7	completed	2026-08-11 12:39:00	Customer service completed successfully
90	90	8	completed	2026-08-11 12:42:00	Customer service completed successfully
91	91	3	completed	2026-08-11 12:45:00	Customer service completed successfully
92	92	4	completed	2026-08-11 12:48:00	Customer service completed successfully
93	93	5	completed	2026-08-11 12:51:00	Customer service completed successfully
94	94	6	completed	2026-08-11 12:54:00	Customer service completed successfully
95	95	7	completed	2026-08-11 12:57:00	Customer service completed successfully
96	96	8	completed	2026-08-11 13:00:00	Customer service completed successfully
97	97	3	completed	2026-08-11 13:03:00	Customer service completed successfully
98	98	4	completed	2026-08-11 13:06:00	Customer service completed successfully
99	99	5	completed	2026-08-11 13:09:00	Customer service completed successfully
100	100	6	completed	2026-08-11 13:12:00	Customer service completed successfully
101	101	7	completed	2026-08-11 13:15:00	Customer service completed successfully
102	102	8	completed	2026-08-11 13:18:00	Customer service completed successfully
103	103	3	completed	2026-08-11 13:21:00	Customer service completed successfully
104	104	4	completed	2026-08-11 13:24:00	Customer service completed successfully
105	105	5	completed	2026-08-11 13:27:00	Customer service completed successfully
106	106	6	completed	2026-08-11 13:30:00	Customer service completed successfully
107	107	7	completed	2026-08-11 13:33:00	Customer service completed successfully
108	108	8	completed	2026-08-11 13:36:00	Customer service completed successfully
109	109	3	completed	2026-08-11 13:39:00	Customer service completed successfully
110	110	4	completed	2026-08-11 13:42:00	Customer service completed successfully
111	111	5	completed	2026-08-11 13:45:00	Customer service completed successfully
112	112	6	completed	2026-08-11 13:48:00	Customer service completed successfully
113	113	7	completed	2026-08-11 13:51:00	Customer service completed successfully
114	114	8	completed	2026-08-11 13:54:00	Customer service completed successfully
115	115	3	completed	2026-08-11 13:57:00	Customer service completed successfully
116	116	4	completed	2026-08-11 14:00:00	Customer service completed successfully
117	117	5	completed	2026-08-11 14:03:00	Customer service completed successfully
118	118	6	completed	2026-08-11 14:06:00	Customer service completed successfully
119	119	7	completed	2026-08-11 14:09:00	Customer service completed successfully
120	120	8	completed	2026-08-11 14:12:00	Customer service completed successfully
121	121	3	completed	2026-08-11 14:15:00	Customer service completed successfully
122	122	4	completed	2026-08-11 14:18:00	Customer service completed successfully
123	123	5	completed	2026-08-11 14:21:00	Customer service completed successfully
124	124	6	completed	2026-08-11 14:24:00	Customer service completed successfully
125	125	7	completed	2026-08-11 14:27:00	Customer service completed successfully
126	126	8	completed	2026-08-11 14:30:00	Customer service completed successfully
127	127	3	completed	2026-08-11 14:33:00	Customer service completed successfully
128	128	4	completed	2026-08-11 14:36:00	Customer service completed successfully
129	129	5	completed	2026-08-11 14:39:00	Customer service completed successfully
130	130	6	completed	2026-08-11 14:42:00	Customer service completed successfully
131	131	7	completed	2026-08-11 14:45:00	Customer service completed successfully
132	132	8	completed	2026-08-11 14:48:00	Customer service completed successfully
133	133	3	completed	2026-08-11 14:51:00	Customer service completed successfully
134	134	4	completed	2026-08-11 14:54:00	Customer service completed successfully
135	135	5	completed	2026-08-11 14:57:00	Customer service completed successfully
136	136	6	completed	2026-08-11 15:00:00	Customer service completed successfully
137	137	7	completed	2026-08-11 15:03:00	Customer service completed successfully
138	138	8	completed	2026-08-11 15:06:00	Customer service completed successfully
139	139	3	completed	2026-08-11 15:09:00	Customer service completed successfully
140	140	4	completed	2026-08-11 15:12:00	Customer service completed successfully
141	141	5	completed	2026-08-11 15:15:00	Customer service completed successfully
142	142	6	completed	2026-08-11 15:18:00	Customer service completed successfully
143	143	7	completed	2026-08-11 15:21:00	Customer service completed successfully
144	144	8	completed	2026-08-11 15:24:00	Customer service completed successfully
145	145	3	completed	2026-08-11 15:27:00	Customer service completed successfully
146	146	4	completed	2026-08-11 15:30:00	Customer service completed successfully
147	147	5	completed	2026-08-11 15:33:00	Customer service completed successfully
148	148	6	completed	2026-08-11 15:36:00	Customer service completed successfully
149	149	7	completed	2026-08-11 15:39:00	Customer service completed successfully
150	150	8	completed	2026-08-11 15:42:00	Customer service completed successfully
151	151	3	skipped	2026-08-11 15:45:00	Customer did not respond when called
152	152	4	skipped	2026-08-11 15:48:00	Customer did not respond when called
153	153	5	skipped	2026-08-11 15:51:00	Customer did not respond when called
154	154	6	skipped	2026-08-11 15:54:00	Customer did not respond when called
155	155	7	skipped	2026-08-11 15:57:00	Customer did not respond when called
156	156	8	skipped	2026-08-11 16:00:00	Customer did not respond when called
157	157	3	skipped	2026-08-11 16:03:00	Customer did not respond when called
158	158	4	skipped	2026-08-11 16:06:00	Customer did not respond when called
159	159	5	skipped	2026-08-11 16:09:00	Customer did not respond when called
160	160	6	skipped	2026-08-11 16:12:00	Customer did not respond when called
161	161	7	skipped	2026-08-11 16:15:00	Customer did not respond when called
162	162	8	skipped	2026-08-11 16:18:00	Customer did not respond when called
163	163	3	skipped	2026-08-11 16:21:00	Customer did not respond when called
164	164	4	skipped	2026-08-11 16:24:00	Customer did not respond when called
165	165	5	skipped	2026-08-11 16:27:00	Customer did not respond when called
166	166	6	skipped	2026-08-11 16:30:00	Customer did not respond when called
167	167	7	skipped	2026-08-11 16:33:00	Customer did not respond when called
168	168	8	skipped	2026-08-11 16:36:00	Customer did not respond when called
169	169	3	skipped	2026-08-11 16:39:00	Customer did not respond when called
170	170	4	skipped	2026-08-11 16:42:00	Customer did not respond when called
171	171	5	cancelled	2026-08-11 16:30:00	Ticket cancelled
172	172	6	cancelled	2026-08-11 16:33:00	Ticket cancelled
173	173	7	cancelled	2026-08-11 16:36:00	Ticket cancelled
174	174	8	cancelled	2026-08-11 16:39:00	Ticket cancelled
175	175	3	cancelled	2026-08-11 16:42:00	Ticket cancelled
176	176	4	cancelled	2026-08-11 16:45:00	Ticket cancelled
177	177	5	cancelled	2026-08-11 16:48:00	Ticket cancelled
178	178	6	cancelled	2026-08-11 16:51:00	Ticket cancelled
179	179	7	cancelled	2026-08-11 16:54:00	Ticket cancelled
180	180	8	cancelled	2026-08-11 16:57:00	Ticket cancelled
181	181	3	cancelled	2026-08-11 17:00:00	Ticket cancelled
182	182	4	cancelled	2026-08-11 17:03:00	Ticket cancelled
183	183	5	cancelled	2026-08-11 17:06:00	Ticket cancelled
184	184	6	cancelled	2026-08-11 17:09:00	Ticket cancelled
185	185	7	cancelled	2026-08-11 17:12:00	Ticket cancelled
186	186	8	called	2026-08-11 17:15:00	Customer called to service counter
187	187	3	called	2026-08-11 17:18:00	Customer called to service counter
188	188	4	called	2026-08-11 17:21:00	Customer called to service counter
189	189	5	called	2026-08-11 17:24:00	Customer called to service counter
190	190	6	called	2026-08-11 17:27:00	Customer called to service counter
191	191	7	called	2026-08-11 17:30:00	Customer called to service counter
192	192	8	called	2026-08-11 17:33:00	Customer called to service counter
193	193	3	called	2026-08-11 17:36:00	Customer called to service counter
194	194	4	called	2026-08-11 17:39:00	Customer called to service counter
195	195	5	called	2026-08-11 17:57:00	Customer called to service counter
196	196	\N	issued	2026-08-11 18:00:00	Ticket issued and customer joined the queue
197	197	\N	issued	2026-08-11 18:03:00	Ticket issued and customer joined the queue
198	198	\N	issued	2026-08-11 18:06:00	Ticket issued and customer joined the queue
199	199	\N	issued	2026-08-11 18:09:00	Ticket issued and customer joined the queue
200	200	\N	issued	2026-08-11 18:12:00	Ticket issued and customer joined the queue
201	200	7	called	2026-08-19 02:13:19.813111	Customer called to service counter
203	200	7	serving	2026-08-19 02:13:54.270155	Ticket start action completed
205	200	7	completed	2026-08-19 02:14:26.891015	Ticket complete action completed
206	196	7	called	2026-08-19 02:14:26.914531	Customer called to service counter
207	196	7	recalled	2026-08-19 02:14:26.93069	Ticket recall action completed
208	196	7	skipped	2026-08-19 02:14:26.936219	Ticket skip action completed
209	206	\N	issued	2026-08-19 02:31:43.192489	Ticket issued and customer joined the queue
210	207	\N	issued	2026-08-19 02:32:43.727658	Ticket issued and customer joined the queue
211	208	\N	issued	2026-08-19 02:33:21.941377	Ticket issued and customer joined the queue
212	209	\N	issued	2026-08-19 02:34:52.72025	Ticket issued and customer joined the queue
213	210	\N	issued	2026-08-19 02:38:46.995597	Ticket issued and customer joined the queue
214	211	\N	issued	2026-08-19 02:39:07.70328	Ticket issued and customer joined the queue
215	212	\N	issued	2026-08-19 02:39:53.023815	Ticket issued and customer joined the queue
216	213	\N	issued	2026-08-19 02:42:36.040385	Ticket issued and customer joined the queue
217	214	\N	issued	2026-08-19 03:29:45.36128	Ticket issued and customer joined the queue
218	207	8	called	2026-08-19 03:35:13.756909	Customer called to service counter
219	207	8	serving	2026-08-19 03:35:20.10906	Ticket start action completed
220	207	8	completed	2026-08-19 03:35:22.756681	Ticket complete action completed
221	215	\N	issued	2026-08-19 03:36:28.255899	Ticket issued and customer joined the queue
222	208	4	called	2026-08-19 03:36:43.173982	Customer called to service counter
223	208	4	serving	2026-08-19 03:36:48.611747	Ticket start action completed
224	208	4	completed	2026-08-19 03:36:54.988528	Ticket complete action completed
225	197	4	called	2026-08-19 03:57:38.014221	Customer called to service counter
226	197	4	serving	2026-08-19 03:57:40.604597	Ticket start action completed
227	197	4	completed	2026-08-19 03:57:41.40391	Ticket complete action completed
228	198	7	called	2026-08-19 04:02:10.288624	Customer called to service counter
229	199	6	called	2026-08-19 04:02:10.306642	Customer called to service counter
230	201	8	called	2026-08-19 04:02:10.315887	Customer called to service counter
231	202	4	called	2026-08-19 04:02:10.325724	Customer called to service counter
232	203	3	called	2026-08-19 04:02:10.336132	Customer called to service counter
233	199	6	serving	2026-08-19 04:03:46.441901	Ticket start action completed
234	199	6	completed	2026-08-19 04:03:47.793785	Ticket complete action completed
235	201	8	serving	2026-08-19 04:03:50.70551	Ticket start action completed
236	201	8	completed	2026-08-19 04:03:51.665163	Ticket complete action completed
237	198	7	serving	2026-08-19 04:03:55.930004	Ticket start action completed
238	198	7	completed	2026-08-19 04:03:57.201847	Ticket complete action completed
239	203	3	serving	2026-08-19 04:04:02.089892	Ticket start action completed
240	203	3	completed	2026-08-19 04:04:02.993538	Ticket complete action completed
241	204	3	called	2026-08-19 04:04:07.306198	Customer called to service counter
242	202	4	serving	2026-08-19 04:04:12.634658	Ticket start action completed
243	202	4	completed	2026-08-19 04:04:13.385449	Ticket complete action completed
244	205	8	called	2026-08-19 04:04:16.713445	Customer called to service counter
245	206	5	called	2026-08-19 04:04:24.001156	Customer called to service counter
246	209	7	called	2026-08-19 04:04:33.129308	Customer called to service counter
247	210	6	called	2026-08-19 04:04:37.455948	Customer called to service counter
248	209	7	serving	2026-08-19 04:04:42.18597	Ticket start action completed
249	209	7	completed	2026-08-19 04:04:47.969072	Ticket complete action completed
250	210	6	serving	2026-08-19 04:04:51.096757	Ticket start action completed
256	217	\N	issued	2026-08-19 04:05:34.969731	Ticket issued and customer joined the queue
259	210	6	completed	2026-08-19 04:06:04.704753	Ticket complete action completed
263	213	3	called	2026-08-19 04:06:13.760708	Customer called to service counter
267	206	5	serving	2026-08-19 04:06:24.104504	Ticket start action completed
275	213	3	serving	2026-08-19 04:06:44.816635	Ticket start action completed
278	219	6	called	2026-08-19 04:07:38.456206	Customer called to service counter
251	211	4	called	2026-08-19 04:04:56.480404	Customer called to service counter
260	218	6	called	2026-08-19 04:06:06.808434	Customer called to service counter
264	205	8	serving	2026-08-19 04:06:15.976689	Ticket start action completed
272	218	6	serving	2026-08-19 04:06:37.416469	Ticket start action completed
276	213	3	completed	2026-08-19 04:06:45.424438	Ticket complete action completed
252	204	3	serving	2026-08-19 04:04:58.769583	Ticket start action completed
255	216	\N	issued	2026-08-19 04:05:15.809402	Ticket issued and customer joined the queue
253	204	3	completed	2026-08-19 04:04:59.776986	Ticket complete action completed
258	211	4	serving	2026-08-19 04:06:03.616775	Ticket start action completed
262	212	3	completed	2026-08-19 04:06:10.320097	Ticket complete action completed
268	206	5	completed	2026-08-19 04:06:24.801218	Ticket complete action completed
271	216	4	called	2026-08-19 04:06:35.880061	Customer called to service counter
254	212	3	called	2026-08-19 04:05:05.904881	Customer called to service counter
261	212	3	serving	2026-08-19 04:06:09.6648	Ticket start action completed
265	205	8	completed	2026-08-19 04:06:16.768562	Ticket complete action completed
270	211	4	completed	2026-08-19 04:06:32.792368	Ticket complete action completed
274	217	8	called	2026-08-19 04:06:41.064325	Customer called to service counter
277	219	\N	issued	2026-08-19 04:07:30.480641	Ticket issued and customer joined the queue
257	218	\N	issued	2026-08-19 04:05:53.261817	Ticket issued and customer joined the queue
266	214	7	called	2026-08-19 04:06:21.31233	Customer called to service counter
269	215	5	called	2026-08-19 04:06:29.127457	Customer called to service counter
273	218	6	completed	2026-08-19 04:06:38.168388	Ticket complete action completed
279	219	6	skipped	2026-08-19 04:10:23.004116	Ticket skip action completed
280	220	\N	issued	2026-08-19 04:10:44.744374	Ticket issued and customer joined the queue
281	220	6	called	2026-08-19 04:10:44.840752	Customer called to service counter
282	221	\N	issued	2026-08-19 04:11:42.72262	Ticket issued and customer joined the queue
283	222	\N	issued	2026-08-19 04:12:00.383685	Ticket issued and customer joined the queue
284	223	\N	issued	2026-08-19 04:12:22.947046	Ticket issued and customer joined the queue
285	220	6	serving	2026-08-19 04:12:32.438411	Ticket start action completed
286	220	6	completed	2026-08-19 04:12:34.05498	Ticket complete action completed
287	221	3	called	2026-08-19 04:12:35.470489	Customer called to service counter
288	214	7	serving	2026-08-19 04:12:36.734219	Ticket start action completed
289	214	7	completed	2026-08-19 04:12:37.398229	Ticket complete action completed
290	222	6	called	2026-08-19 04:12:41.982139	Customer called to service counter
291	215	5	serving	2026-08-19 04:12:43.741754	Ticket start action completed
292	216	4	serving	2026-08-19 04:12:44.735234	Ticket start action completed
293	217	8	serving	2026-08-19 04:12:45.797633	Ticket start action completed
294	221	3	serving	2026-08-19 04:12:47.902176	Ticket start action completed
295	222	6	serving	2026-08-19 04:12:48.76634	Ticket start action completed
296	221	3	completed	2026-08-19 04:12:50.310306	Ticket complete action completed
297	216	4	completed	2026-08-19 04:12:51.846233	Ticket complete action completed
298	217	8	completed	2026-08-19 04:12:52.766298	Ticket complete action completed
299	215	5	completed	2026-08-19 04:12:53.894116	Ticket complete action completed
300	223	5	called	2026-08-19 04:12:55.623008	Customer called to service counter
301	224	\N	issued	2026-08-19 04:17:57.084441	Ticket issued and customer joined the queue
302	222	6	completed	2026-08-19 04:18:09.004308	Ticket complete action completed
303	224	7	called	2026-08-19 04:18:10.092257	Customer called to service counter
304	223	5	serving	2026-08-19 04:18:47.947861	Ticket start action completed
305	223	5	completed	2026-08-19 04:18:48.779858	Ticket complete action completed
306	225	\N	issued	2026-08-19 05:04:25.390847	Ticket issued and customer joined the queue
307	226	\N	issued	2026-08-19 05:04:41.76477	Ticket issued and customer joined the queue
308	227	\N	issued	2026-08-19 05:05:06.684474	Ticket issued and customer joined the queue
309	228	\N	issued	2026-08-19 05:06:25.877791	Ticket issued and customer joined the queue
310	229	\N	issued	2026-08-19 05:07:58.695765	Ticket issued and customer joined the queue
311	230	\N	issued	2026-08-19 05:08:33.055794	Ticket issued and customer joined the queue
312	227	11	called	2026-08-19 05:09:08.09717	Customer called to service counter
313	227	11	serving	2026-08-19 05:09:09.633461	Ticket start action completed
314	228	12	called	2026-08-19 05:09:11.870827	Customer called to service counter
315	228	12	skipped	2026-08-19 05:09:12.712999	Ticket skip action completed
316	225	12	called	2026-08-19 05:09:20.080442	Customer called to service counter
317	225	12	serving	2026-08-19 05:09:21.536171	Ticket start action completed
318	230	5	called	2026-08-19 05:09:22.647668	Customer called to service counter
319	230	5	serving	2026-08-19 05:09:23.568601	Ticket start action completed
320	224	7	serving	2026-08-19 05:09:28.855885	Ticket start action completed
321	224	7	completed	2026-08-19 05:09:29.672438	Ticket complete action completed
322	227	11	completed	2026-08-19 05:09:32.935634	Ticket complete action completed
323	226	11	called	2026-08-19 05:09:33.630699	Customer called to service counter
324	226	11	serving	2026-08-19 05:09:34.816379	Ticket start action completed
325	226	11	completed	2026-08-19 05:09:35.744954	Ticket complete action completed
326	229	11	called	2026-08-19 05:09:36.392471	Customer called to service counter
327	230	5	completed	2026-08-19 05:09:46.368237	Ticket complete action completed
328	225	12	completed	2026-08-19 05:09:49.232615	Ticket complete action completed
329	229	11	serving	2026-08-19 05:09:55.50337	Ticket start action completed
330	229	11	completed	2026-08-19 05:09:56.280131	Ticket complete action completed
331	231	\N	issued	2026-08-19 05:10:10.087504	Ticket issued and customer joined the queue
332	232	\N	issued	2026-08-19 05:10:20.51412	Ticket issued and customer joined the queue
333	233	\N	issued	2026-08-19 05:10:29.486981	Ticket issued and customer joined the queue
334	234	\N	issued	2026-08-19 05:10:35.710321	Ticket issued and customer joined the queue
335	235	\N	issued	2026-08-19 05:10:43.062907	Ticket issued and customer joined the queue
336	236	\N	issued	2026-08-19 05:10:49.290221	Ticket issued and customer joined the queue
337	237	\N	issued	2026-08-19 05:10:56.198003	Ticket issued and customer joined the queue
338	238	\N	issued	2026-08-19 05:11:03.142343	Ticket issued and customer joined the queue
339	239	\N	issued	2026-08-19 05:11:09.214642	Ticket issued and customer joined the queue
340	231	12	called	2026-08-19 05:11:15.599131	Customer called to service counter
341	236	11	called	2026-08-19 05:11:17.190293	Customer called to service counter
342	238	5	called	2026-08-19 05:11:25.374392	Customer called to service counter
343	235	8	called	2026-08-19 05:11:27.623504	Customer called to service counter
344	240	\N	issued	2026-08-19 05:11:40.544274	Ticket issued and customer joined the queue
345	241	\N	issued	2026-08-19 05:11:46.352055	Ticket issued and customer joined the queue
346	242	\N	issued	2026-08-19 05:11:53.648618	Ticket issued and customer joined the queue
347	231	12	serving	2026-08-19 05:12:05.520001	Ticket start action completed
348	241	3	called	2026-08-19 05:12:09.678941	Customer called to service counter
349	241	3	serving	2026-08-19 05:12:10.999667	Ticket start action completed
350	241	3	completed	2026-08-19 05:12:11.759879	Ticket complete action completed
351	236	11	serving	2026-08-19 05:12:14.695172	Ticket start action completed
352	231	12	completed	2026-08-19 05:12:16.574792	Ticket complete action completed
353	238	5	serving	2026-08-19 05:12:17.567075	Ticket start action completed
354	238	5	completed	2026-08-19 05:12:17.975388	Ticket complete action completed
355	235	8	serving	2026-08-19 05:12:21.33522	Ticket start action completed
356	235	8	completed	2026-08-19 05:12:22.311428	Ticket complete action completed
357	233	12	called	2026-08-19 05:24:32.395911	Customer called to service counter
358	242	4	called	2026-08-19 05:24:33.489539	Customer called to service counter
359	243	\N	issued	2026-08-19 08:09:39.914549	Ticket issued and customer joined the queue
360	244	\N	issued	2026-08-19 08:10:10.657478	Ticket issued and customer joined the queue
361	233	12	serving	2026-08-19 08:20:23.811961	Ticket start action completed
362	242	4	serving	2026-08-19 08:20:33.131186	Ticket start action completed
363	233	12	completed	2026-08-19 08:20:33.996435	Ticket complete action completed
364	236	11	completed	2026-08-19 08:20:38.970266	Ticket complete action completed
365	232	12	called	2026-08-19 08:20:40.258179	Customer called to service counter
366	232	12	serving	2026-08-19 08:20:41.161874	Ticket start action completed
367	232	12	completed	2026-08-19 08:20:41.778159	Ticket complete action completed
368	234	11	called	2026-08-19 08:20:44.512847	Customer called to service counter
369	245	\N	issued	2026-08-19 10:23:09.173485	Ticket issued and customer joined the queue
370	246	\N	issued	2026-08-19 10:34:02.335612	Ticket issued and customer joined the queue
371	239	12	called	2026-08-19 10:35:02.391597	Customer called to service counter
372	239	12	serving	2026-08-19 10:35:07.753068	Ticket start action completed
373	239	12	completed	2026-08-19 10:35:11.487509	Ticket complete action completed
374	246	12	called	2026-08-19 10:35:15.296192	Customer called to service counter
375	246	12	serving	2026-08-19 10:35:21.560014	Ticket start action completed
376	246	12	completed	2026-08-19 10:35:24.791463	Ticket complete action completed
377	242	4	completed	2026-08-19 10:35:33.194364	Ticket complete action completed
378	237	12	called	2026-08-19 10:35:34.40721	Customer called to service counter
379	237	12	serving	2026-08-19 10:35:38.559937	Ticket start action completed
380	234	11	serving	2026-08-19 10:35:41.008911	Ticket start action completed
381	234	11	completed	2026-08-19 10:35:41.639135	Ticket complete action completed
382	240	11	called	2026-08-19 10:35:42.800286	Customer called to service counter
383	240	11	serving	2026-08-20 08:25:45.553708	Ticket start action completed
384	237	12	completed	2026-08-20 08:25:49.82478	Ticket complete action completed
385	243	12	called	2026-08-20 08:25:53.257	Customer called to service counter
386	244	5	called	2026-08-20 08:25:54.247554	Customer called to service counter
387	244	5	skipped	2026-08-20 08:26:53.208648	Ticket skip action completed
388	247	\N	issued	2026-08-20 08:31:19.924344	Ticket issued and customer joined the queue
389	248	\N	issued	2026-08-20 08:31:56.095301	Ticket issued and customer joined the queue
390	240	11	completed	2026-08-20 08:32:29.366683	Ticket complete action completed
391	248	11	called	2026-08-20 08:32:30.198303	Customer called to service counter
392	247	5	called	2026-08-20 08:32:33.380614	Customer called to service counter
393	249	\N	issued	2026-08-20 08:34:11.330984	Ticket issued and customer joined the queue
394	250	\N	issued	2026-08-20 08:34:41.124174	Ticket issued and customer joined the queue
395	243	12	serving	2026-08-20 08:35:12.48464	Ticket start action completed
396	243	12	completed	2026-08-20 08:35:13.957093	Ticket complete action completed
397	245	12	called	2026-08-20 08:35:14.813369	Customer called to service counter
398	245	12	serving	2026-08-20 08:35:15.669053	Ticket start action completed
399	245	12	completed	2026-08-20 08:35:16.429303	Ticket complete action completed
400	249	12	called	2026-08-20 08:35:17.331411	Customer called to service counter
401	251	\N	issued	2026-08-20 08:55:14.306292	Ticket issued and customer joined the queue
402	251	6	called	2026-08-20 08:55:21.775603	Customer called to service counter
403	251	6	serving	2026-08-20 08:55:24.232575	Ticket start action completed
404	251	6	completed	2026-08-20 08:55:25.465288	Ticket complete action completed
405	252	\N	issued	2026-08-20 08:55:39.04866	Ticket issued and customer joined the queue
406	253	\N	issued	2026-08-20 08:55:48.281513	Ticket issued and customer joined the queue
407	254	\N	issued	2026-08-20 08:55:54.674536	Ticket issued and customer joined the queue
408	255	\N	issued	2026-08-20 08:56:02.455091	Ticket issued and customer joined the queue
409	256	\N	issued	2026-08-20 08:56:14.990909	Ticket issued and customer joined the queue
410	257	\N	issued	2026-08-20 08:56:24.881531	Ticket issued and customer joined the queue
411	258	\N	issued	2026-08-20 08:56:32.720282	Ticket issued and customer joined the queue
412	259	\N	issued	2026-08-20 08:56:40.06188	Ticket issued and customer joined the queue
413	260	\N	issued	2026-08-20 08:56:51.542374	Ticket issued and customer joined the queue
414	261	\N	issued	2026-08-20 08:56:59.375727	Ticket issued and customer joined the queue
415	253	7	called	2026-08-20 08:57:03.441389	Customer called to service counter
416	253	7	serving	2026-08-20 08:57:07.222897	Ticket start action completed
417	253	7	completed	2026-08-20 08:57:08.14316	Ticket complete action completed
418	259	8	called	2026-08-20 08:57:09.422934	Customer called to service counter
419	259	8	recalled	2026-08-20 08:57:10.231341	Ticket recall action completed
420	259	8	recalled	2026-08-20 08:57:10.782548	Ticket recall action completed
421	259	8	recalled	2026-08-20 08:57:10.989952	Ticket recall action completed
422	259	8	recalled	2026-08-20 08:57:11.421844	Ticket recall action completed
423	259	8	recalled	2026-08-20 08:57:11.630067	Ticket recall action completed
424	259	8	recalled	2026-08-20 08:57:11.87004	Ticket recall action completed
425	259	8	serving	2026-08-20 08:57:12.343322	Ticket start action completed
426	259	8	completed	2026-08-20 08:57:12.53568	Ticket complete action completed
427	248	11	recalled	2026-08-20 08:57:14.895757	Ticket recall action completed
428	248	11	recalled	2026-08-20 08:57:15.086323	Ticket recall action completed
429	248	11	recalled	2026-08-20 08:57:15.270109	Ticket recall action completed
430	247	5	recalled	2026-08-20 08:57:27.52763	Ticket recall action completed
431	247	5	recalled	2026-08-20 08:57:28.101919	Ticket recall action completed
432	247	5	recalled	2026-08-20 08:57:28.301941	Ticket recall action completed
433	247	5	recalled	2026-08-20 08:57:28.501875	Ticket recall action completed
434	247	5	recalled	2026-08-20 08:57:29.669961	Ticket recall action completed
435	247	5	recalled	2026-08-20 08:57:36.063476	Ticket recall action completed
436	247	5	skipped	2026-08-20 08:57:38.96884	Ticket skip action completed
437	262	\N	issued	2026-08-20 09:01:52.949042	Ticket issued and customer joined the queue
438	263	\N	issued	2026-08-20 09:01:59.866137	Ticket issued and customer joined the queue
439	264	\N	issued	2026-08-20 09:02:11.077443	Ticket issued and customer joined the queue
440	250	5	called	2026-08-20 09:02:21.07903	Customer called to service counter
441	250	5	serving	2026-08-20 09:02:23.550885	Ticket start action completed
442	248	11	serving	2026-08-20 09:02:24.957722	Ticket start action completed
443	248	11	completed	2026-08-20 09:02:25.941227	Ticket complete action completed
444	250	5	completed	2026-08-20 09:03:48.620833	Ticket complete action completed
445	255	11	called	2026-08-20 09:03:49.644631	Customer called to service counter
446	255	11	serving	2026-08-20 09:03:51.316562	Ticket start action completed
447	255	11	completed	2026-08-20 09:03:56.414188	Ticket complete action completed
448	256	11	called	2026-08-20 09:03:57.51645	Customer called to service counter
449	261	3	called	2026-08-20 09:04:48.389205	Customer called to service counter
450	261	3	serving	2026-08-20 09:04:50.828291	Ticket start action completed
451	265	\N	issued	2026-08-20 09:05:30.567767	Ticket issued and customer joined the queue
452	254	4	called	2026-08-20 09:05:38.587914	Customer called to service counter
453	254	4	serving	2026-08-20 09:05:40.620666	Ticket start action completed
454	254	4	completed	2026-08-20 09:05:42.83587	Ticket complete action completed
455	257	5	called	2026-08-20 09:05:43.755858	Customer called to service counter
456	263	6	called	2026-08-20 09:05:46.523183	Customer called to service counter
457	261	3	completed	2026-08-20 09:05:48.516946	Ticket complete action completed
458	252	7	called	2026-08-20 09:05:49.244844	Customer called to service counter
459	266	\N	issued	2026-08-20 09:08:23.130562	Ticket issued and customer joined the queue
460	267	\N	issued	2026-08-20 09:08:31.732168	Ticket issued and customer joined the queue
461	252	7	serving	2026-08-20 09:08:36.980078	Ticket start action completed
462	252	7	completed	2026-08-20 09:08:37.994662	Ticket complete action completed
463	267	8	called	2026-08-20 09:08:38.787825	Customer called to service counter
464	249	12	serving	2026-08-20 09:10:03.02726	Ticket start action completed
465	249	12	completed	2026-08-20 09:10:04.659161	Ticket complete action completed
466	258	12	called	2026-08-20 09:10:05.507387	Customer called to service counter
467	257	5	serving	2026-08-20 09:10:21.762124	Ticket start action completed
468	257	5	completed	2026-08-20 09:10:22.419115	Ticket complete action completed
469	256	11	serving	2026-08-20 09:10:28.164325	Ticket start action completed
470	258	12	serving	2026-08-20 09:10:37.970442	Ticket start action completed
471	264	3	called	2026-08-20 09:10:47.018593	Customer called to service counter
472	264	3	serving	2026-08-20 09:10:55.523028	Ticket start action completed
473	268	\N	issued	2026-08-21 01:18:13.620937	Ticket issued and customer joined the queue
474	264	3	completed	2026-08-21 01:18:24.039537	Ticket complete action completed
475	256	11	completed	2026-08-21 01:18:42.130712	Ticket complete action completed
476	258	12	completed	2026-08-21 01:18:43.045205	Ticket complete action completed
477	267	8	serving	2026-08-21 01:18:49.117328	Ticket start action completed
478	263	6	serving	2026-08-21 01:18:50.153101	Ticket start action completed
479	263	6	completed	2026-08-21 01:18:51.137054	Ticket complete action completed
480	267	8	completed	2026-08-21 01:18:53.380984	Ticket complete action completed
481	265	11	called	2026-08-21 01:18:54.281408	Customer called to service counter
482	260	12	called	2026-08-21 01:18:58.891658	Customer called to service counter
483	269	\N	issued	2026-08-21 01:24:10.150872	Ticket issued and customer joined the queue
484	260	12	serving	2026-08-21 01:41:21.805216	Ticket start action completed
485	260	12	completed	2026-08-21 01:41:23.436805	Ticket complete action completed
486	265	11	serving	2026-08-21 01:41:26.398243	Ticket start action completed
487	265	11	completed	2026-08-21 01:41:27.412511	Ticket complete action completed
488	270	\N	issued	2026-08-21 02:11:33.056606	Ticket issued and customer joined the queue
489	271	\N	issued	2026-08-21 02:11:41.890239	Ticket issued and customer joined the queue
490	272	\N	issued	2026-08-21 02:11:52.61855	Ticket issued and customer joined the queue
491	270	11	called	2026-08-21 02:12:10.175321	Customer called to service counter
492	262	12	called	2026-08-21 02:12:40.582074	Customer called to service counter
493	262	12	serving	2026-08-21 02:14:25.784629	Ticket start action completed
494	262	12	completed	2026-08-21 02:14:26.551097	Ticket complete action completed
495	266	12	called	2026-08-21 02:14:27.423121	Customer called to service counter
496	266	12	serving	2026-08-21 02:14:28.150722	Ticket start action completed
497	266	12	completed	2026-08-21 02:14:28.903051	Ticket complete action completed
498	268	12	called	2026-08-21 02:14:29.582202	Customer called to service counter
499	268	12	serving	2026-08-21 02:14:30.198691	Ticket start action completed
500	268	12	completed	2026-08-21 02:14:30.934642	Ticket complete action completed
501	269	12	called	2026-08-21 02:14:31.613215	Customer called to service counter
502	269	12	serving	2026-08-21 02:14:32.454405	Ticket start action completed
503	269	12	completed	2026-08-21 02:14:33.166346	Ticket complete action completed
504	271	12	called	2026-08-21 02:14:33.998827	Customer called to service counter
505	271	12	serving	2026-08-21 02:14:38.815352	Ticket start action completed
506	271	12	completed	2026-08-21 02:14:39.446395	Ticket complete action completed
507	270	11	serving	2026-08-21 02:14:41.9666	Ticket start action completed
508	270	11	completed	2026-08-21 02:14:42.750653	Ticket complete action completed
509	272	11	called	2026-08-21 02:14:43.591193	Customer called to service counter
510	272	11	serving	2026-08-21 02:14:44.782174	Ticket start action completed
511	272	11	completed	2026-08-21 02:14:45.735704	Ticket complete action completed
512	273	\N	issued	2026-08-21 02:14:56.830349	Ticket issued and customer joined the queue
513	273	11	called	2026-08-21 02:15:07.574455	Customer called to service counter
514	273	11	serving	2026-08-21 02:15:11.574938	Ticket start action completed
515	273	11	completed	2026-08-21 02:15:12.510269	Ticket complete action completed
516	274	\N	issued	2026-08-21 02:19:43.75779	Ticket issued and customer joined the queue
517	274	11	called	2026-08-21 02:19:53.707375	Customer called to service counter
518	274	11	serving	2026-08-21 02:19:55.429196	Ticket start action completed
519	274	11	completed	2026-08-21 02:19:56.605323	Ticket complete action completed
520	275	\N	issued	2026-08-21 02:20:28.900357	Ticket issued and customer joined the queue
521	275	11	called	2026-08-21 02:20:33.892415	Customer called to service counter
522	275	11	serving	2026-08-21 02:20:35.693214	Ticket start action completed
523	275	11	completed	2026-08-21 02:20:36.476819	Ticket complete action completed
524	276	\N	issued	2026-08-21 02:22:54.050601	Ticket issued and customer joined the queue
525	277	\N	issued	2026-08-21 02:23:01.011613	Ticket issued and customer joined the queue
526	278	\N	issued	2026-08-21 02:23:07.18678	Ticket issued and customer joined the queue
527	279	\N	issued	2026-08-21 02:23:13.731608	Ticket issued and customer joined the queue
528	280	\N	issued	2026-08-21 02:23:21.1333	Ticket issued and customer joined the queue
529	281	\N	issued	2026-08-21 02:23:29.880598	Ticket issued and customer joined the queue
530	278	11	called	2026-08-21 02:23:36.709415	Customer called to service counter
531	279	12	called	2026-08-21 02:23:37.873665	Customer called to service counter
532	280	4	called	2026-08-21 02:23:39.39413	Customer called to service counter
533	281	5	called	2026-08-21 02:23:40.138463	Customer called to service counter
534	277	6	called	2026-08-21 02:23:41.02629	Customer called to service counter
535	278	11	recalled	2026-08-21 02:23:46.651995	Ticket recall action completed
536	278	11	recalled	2026-08-21 02:23:55.011343	Ticket recall action completed
537	278	11	serving	2026-08-21 02:23:56.587639	Ticket start action completed
538	279	12	serving	2026-08-21 02:23:57.675761	Ticket start action completed
539	280	4	serving	2026-08-21 02:23:59.803394	Ticket start action completed
540	281	5	serving	2026-08-21 02:24:00.859122	Ticket start action completed
541	277	6	serving	2026-08-21 02:24:02.067459	Ticket start action completed
542	278	11	completed	2026-08-21 02:24:03.859382	Ticket complete action completed
543	279	12	completed	2026-08-21 02:24:04.610496	Ticket complete action completed
544	281	5	completed	2026-08-21 02:24:11.787997	Ticket complete action completed
545	280	4	completed	2026-08-21 02:24:12.771568	Ticket complete action completed
546	277	6	completed	2026-08-21 02:24:14.715269	Ticket complete action completed
547	276	11	called	2026-08-21 02:24:16.33133	Customer called to service counter
548	276	11	serving	2026-08-21 02:24:19.091113	Ticket start action completed
549	276	11	completed	2026-08-21 02:24:22.099107	Ticket complete action completed
550	282	\N	issued	2026-08-21 02:28:12.299178	Ticket issued and customer joined the queue
551	283	\N	issued	2026-08-21 02:28:19.345359	Ticket issued and customer joined the queue
552	284	\N	issued	2026-08-21 02:28:25.468739	Ticket issued and customer joined the queue
553	285	\N	issued	2026-08-21 02:28:33.104634	Ticket issued and customer joined the queue
554	286	\N	issued	2026-08-21 02:28:40.572518	Ticket issued and customer joined the queue
555	287	\N	issued	2026-08-21 02:28:48.848857	Ticket issued and customer joined the queue
556	288	\N	issued	2026-08-21 02:28:54.186193	Ticket issued and customer joined the queue
557	288	11	called	2026-08-21 02:28:59.721855	Customer called to service counter
558	285	12	called	2026-08-21 02:29:00.663463	Customer called to service counter
559	282	7	called	2026-08-21 02:29:01.487695	Customer called to service counter
560	287	8	called	2026-08-21 02:29:02.288941	Customer called to service counter
561	287	8	serving	2026-08-21 02:29:04.945282	Ticket start action completed
562	282	7	serving	2026-08-21 02:29:05.801232	Ticket start action completed
563	285	12	serving	2026-08-21 02:29:09.282579	Ticket start action completed
564	285	12	completed	2026-08-21 02:29:13.115068	Ticket complete action completed
565	288	11	serving	2026-08-21 02:29:14.201485	Ticket start action completed
566	288	11	completed	2026-08-21 02:29:15.11258	Ticket complete action completed
567	287	8	completed	2026-08-21 02:29:16.849188	Ticket complete action completed
568	282	7	completed	2026-08-21 02:29:18.025119	Ticket complete action completed
569	283	11	called	2026-08-21 02:29:21.304834	Customer called to service counter
570	283	11	serving	2026-08-21 02:29:24.969107	Ticket start action completed
571	283	11	completed	2026-08-21 02:29:27.265107	Ticket complete action completed
572	284	11	called	2026-08-21 02:29:30.983401	Customer called to service counter
573	284	11	serving	2026-08-21 02:29:32.57777	Ticket start action completed
574	284	11	completed	2026-08-21 02:29:33.368913	Ticket complete action completed
575	286	12	called	2026-08-21 02:29:34.375427	Customer called to service counter
576	286	12	serving	2026-08-21 02:29:35.249186	Ticket start action completed
577	286	12	completed	2026-08-21 02:29:41.656369	Ticket complete action completed
578	289	\N	issued	2026-08-21 02:43:14.690168	Ticket issued and customer joined the queue
579	290	\N	issued	2026-08-21 02:43:20.714841	Ticket issued and customer joined the queue
580	291	\N	issued	2026-08-21 02:43:26.304315	Ticket issued and customer joined the queue
581	292	\N	issued	2026-08-21 02:43:31.562025	Ticket issued and customer joined the queue
582	293	\N	issued	2026-08-21 02:53:08.042435	Ticket issued and customer joined the queue
583	289	11	called	2026-08-21 02:53:29.464407	Customer called to service counter
584	291	12	called	2026-08-21 02:53:30.606734	Customer called to service counter
585	291	12	skipped	2026-08-21 02:53:36.024306	Ticket skip action completed
586	289	11	skipped	2026-08-21 02:53:38.439966	Ticket skip action completed
587	290	11	called	2026-08-21 02:53:41.559948	Customer called to service counter
588	293	12	called	2026-08-21 02:53:43.047775	Customer called to service counter
589	292	3	called	2026-08-21 02:53:43.719372	Customer called to service counter
590	292	3	skipped	2026-08-21 02:53:47.665246	Ticket skip action completed
591	293	12	skipped	2026-08-21 02:53:48.583765	Ticket skip action completed
592	290	11	skipped	2026-08-21 02:53:49.839245	Ticket skip action completed
593	294	\N	issued	2026-08-21 03:03:44.959085	Ticket issued and customer joined the queue
594	294	11	called	2026-08-21 03:03:49.42081	Customer called to service counter
595	294	11	serving	2026-08-21 03:03:50.435349	Ticket start action completed
596	294	11	completed	2026-08-21 03:03:52.059329	Ticket complete action completed
597	295	\N	issued	2026-08-21 23:35:32.678002	Ticket issued and customer joined the queue
598	296	\N	issued	2026-08-22 01:00:04.345045	Ticket issued and customer joined the queue
599	297	\N	issued	2026-08-22 01:00:28.125519	Ticket issued and customer joined the queue
600	298	\N	issued	2026-08-22 01:00:38.367164	Ticket issued and customer joined the queue
601	297	12	called	2026-08-22 01:00:58.126881	Customer called to service counter
602	298	11	called	2026-08-22 01:00:59.42285	Customer called to service counter
603	296	3	called	2026-08-22 01:01:01.869581	Customer called to service counter
604	295	4	called	2026-08-22 01:01:02.614202	Customer called to service counter
605	296	3	serving	2026-08-22 01:01:09.615045	Ticket start action completed
606	295	4	serving	2026-08-22 01:01:12.558546	Ticket start action completed
607	297	12	serving	2026-08-22 01:01:14.783594	Ticket start action completed
608	296	3	completed	2026-08-22 01:03:23.421894	Ticket complete action completed
609	299	\N	issued	2026-08-22 01:03:31.733787	Ticket issued and customer joined the queue
610	300	\N	issued	2026-08-22 01:03:40.31876	Ticket issued and customer joined the queue
611	301	\N	issued	2026-08-22 01:03:46.732488	Ticket issued and customer joined the queue
612	302	\N	issued	2026-08-22 01:04:03.949488	Ticket issued and customer joined the queue
613	297	12	completed	2026-08-22 01:07:49.43029	Ticket complete action completed
614	298	11	serving	2026-08-22 01:07:50.269862	Ticket start action completed
615	298	11	completed	2026-08-22 01:07:51.021761	Ticket complete action completed
616	301	12	called	2026-08-22 01:07:51.718451	Customer called to service counter
617	302	11	called	2026-08-22 01:07:52.517773	Customer called to service counter
618	299	5	called	2026-08-22 01:07:54.005032	Customer called to service counter
619	295	4	completed	2026-08-22 01:07:56.141665	Ticket complete action completed
620	299	5	serving	2026-08-22 01:07:57.045674	Ticket start action completed
621	299	5	completed	2026-08-22 01:07:57.629624	Ticket complete action completed
622	301	12	serving	2026-08-22 01:08:00.1982	Ticket start action completed
623	301	12	completed	2026-08-22 01:08:00.773637	Ticket complete action completed
624	302	11	serving	2026-08-22 01:08:01.693668	Ticket start action completed
625	302	11	completed	2026-08-22 01:08:02.229773	Ticket complete action completed
626	300	12	called	2026-08-22 01:08:02.884706	Customer called to service counter
627	300	12	serving	2026-08-22 01:08:04.797757	Ticket start action completed
628	300	12	completed	2026-08-22 01:08:05.494563	Ticket complete action completed
629	303	\N	issued	2026-08-28 13:20:37.581396	Ticket issued and customer joined the queue
630	304	\N	issued	2026-08-28 13:20:50.331184	Ticket issued and customer joined the queue
631	305	\N	issued	2026-08-28 13:20:56.177708	Ticket issued and customer joined the queue
632	186	\N	cancelled	2026-08-28 13:21:57.676763	Stale academic demonstration ticket cleaned before presentation
633	187	\N	cancelled	2026-08-28 13:21:57.676763	Stale academic demonstration ticket cleaned before presentation
634	188	\N	cancelled	2026-08-28 13:21:57.676763	Stale academic demonstration ticket cleaned before presentation
635	189	\N	cancelled	2026-08-28 13:21:57.676763	Stale academic demonstration ticket cleaned before presentation
636	190	\N	cancelled	2026-08-28 13:21:57.676763	Stale academic demonstration ticket cleaned before presentation
637	191	\N	cancelled	2026-08-28 13:21:57.676763	Stale academic demonstration ticket cleaned before presentation
638	192	\N	cancelled	2026-08-28 13:21:57.676763	Stale academic demonstration ticket cleaned before presentation
639	193	\N	cancelled	2026-08-28 13:21:57.676763	Stale academic demonstration ticket cleaned before presentation
640	194	\N	cancelled	2026-08-28 13:21:57.676763	Stale academic demonstration ticket cleaned before presentation
641	195	\N	cancelled	2026-08-28 13:21:57.676763	Stale academic demonstration ticket cleaned before presentation
642	306	\N	issued	2026-08-28 13:21:57.676763	Presentation verification ticket issued
643	305	11	called	2026-08-28 13:22:44.038443	Customer called to service counter
644	304	12	called	2026-08-28 13:22:45.821101	Customer called to service counter
645	303	6	called	2026-08-28 13:22:47.660881	Customer called to service counter
646	305	11	serving	2026-08-28 13:22:53.677965	Ticket start action completed
647	305	11	completed	2026-08-28 13:22:54.694479	Ticket complete action completed
648	304	12	serving	2026-08-28 13:22:55.669773	Ticket start action completed
649	304	12	completed	2026-08-28 13:22:57.03777	Ticket complete action completed
650	303	6	serving	2026-08-28 13:22:58.677936	Ticket start action completed
651	303	6	completed	2026-08-28 13:22:59.389484	Ticket complete action completed
\.


--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.roles (role_id, role_name, description) FROM stdin;
1	Administrator	Manages the Queue Management System and system settings
2	Staff	Serves customers and manages queue tickets
\.


--
-- Data for Name: service_records; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.service_records (service_record_id, ticket_id, counter_id, staff_id, started_at, completed_at, service_notes) FROM stdin;
1	1	1	3	2026-08-11 08:18:00	2026-08-11 08:25:00	Customer enquiry handled
2	2	2	4	2026-08-11 08:21:00	2026-08-11 08:28:00	Account opening service completed
3	3	3	5	2026-08-11 08:24:00	2026-08-11 08:31:00	Cash service completed
4	4	4	6	2026-08-11 08:27:00	2026-08-11 08:34:00	Loan application processed
5	5	5	7	2026-08-11 08:30:00	2026-08-11 08:37:00	Customer documents verified
6	6	1	8	2026-08-11 08:33:00	2026-08-11 08:40:00	Complaint or feedback handled
7	7	2	3	2026-08-11 08:36:00	2026-08-11 08:43:00	Customer enquiry handled
8	8	3	4	2026-08-11 08:39:00	2026-08-11 08:46:00	Account opening service completed
9	9	4	5	2026-08-11 08:42:00	2026-08-11 08:49:00	Cash service completed
10	10	5	6	2026-08-11 08:45:00	2026-08-11 08:52:00	Loan application processed
11	11	1	7	2026-08-11 08:48:00	2026-08-11 08:55:00	Customer documents verified
12	12	2	8	2026-08-11 08:51:00	2026-08-11 08:58:00	Complaint or feedback handled
13	13	3	3	2026-08-11 08:54:00	2026-08-11 09:01:00	Customer enquiry handled
14	14	4	4	2026-08-11 08:57:00	2026-08-11 09:04:00	Account opening service completed
15	15	5	5	2026-08-11 09:00:00	2026-08-11 09:07:00	Cash service completed
16	16	1	6	2026-08-11 09:03:00	2026-08-11 09:10:00	Loan application processed
17	17	2	7	2026-08-11 09:06:00	2026-08-11 09:13:00	Customer documents verified
18	18	3	8	2026-08-11 09:09:00	2026-08-11 09:16:00	Complaint or feedback handled
19	19	4	3	2026-08-11 09:12:00	2026-08-11 09:19:00	Customer enquiry handled
20	20	5	4	2026-08-11 09:15:00	2026-08-11 09:22:00	Account opening service completed
21	21	1	5	2026-08-11 09:18:00	2026-08-11 09:25:00	Cash service completed
22	22	2	6	2026-08-11 09:21:00	2026-08-11 09:28:00	Loan application processed
23	23	3	7	2026-08-11 09:24:00	2026-08-11 09:31:00	Customer documents verified
24	24	4	8	2026-08-11 09:27:00	2026-08-11 09:34:00	Complaint or feedback handled
25	25	5	3	2026-08-11 09:30:00	2026-08-11 09:37:00	Customer enquiry handled
26	26	1	4	2026-08-11 09:33:00	2026-08-11 09:40:00	Account opening service completed
27	27	2	5	2026-08-11 09:36:00	2026-08-11 09:43:00	Cash service completed
28	28	3	6	2026-08-11 09:39:00	2026-08-11 09:46:00	Loan application processed
29	29	4	7	2026-08-11 09:42:00	2026-08-11 09:49:00	Customer documents verified
30	30	5	8	2026-08-11 09:45:00	2026-08-11 09:52:00	Complaint or feedback handled
31	31	1	3	2026-08-11 09:48:00	2026-08-11 09:55:00	Customer enquiry handled
32	32	2	4	2026-08-11 09:51:00	2026-08-11 09:58:00	Account opening service completed
33	33	3	5	2026-08-11 09:54:00	2026-08-11 10:01:00	Cash service completed
34	34	4	6	2026-08-11 09:57:00	2026-08-11 10:04:00	Loan application processed
35	35	5	7	2026-08-11 10:00:00	2026-08-11 10:07:00	Customer documents verified
36	36	1	8	2026-08-11 10:03:00	2026-08-11 10:10:00	Complaint or feedback handled
37	37	2	3	2026-08-11 10:06:00	2026-08-11 10:13:00	Customer enquiry handled
38	38	3	4	2026-08-11 10:09:00	2026-08-11 10:16:00	Account opening service completed
39	39	4	5	2026-08-11 10:12:00	2026-08-11 10:19:00	Cash service completed
40	40	5	6	2026-08-11 10:15:00	2026-08-11 10:22:00	Loan application processed
41	41	1	7	2026-08-11 10:18:00	2026-08-11 10:25:00	Customer documents verified
42	42	2	8	2026-08-11 10:21:00	2026-08-11 10:28:00	Complaint or feedback handled
43	43	3	3	2026-08-11 10:24:00	2026-08-11 10:31:00	Customer enquiry handled
44	44	4	4	2026-08-11 10:27:00	2026-08-11 10:34:00	Account opening service completed
45	45	5	5	2026-08-11 10:30:00	2026-08-11 10:37:00	Cash service completed
46	46	1	6	2026-08-11 10:33:00	2026-08-11 10:40:00	Loan application processed
47	47	2	7	2026-08-11 10:36:00	2026-08-11 10:43:00	Customer documents verified
48	48	3	8	2026-08-11 10:39:00	2026-08-11 10:46:00	Complaint or feedback handled
49	49	4	3	2026-08-11 10:42:00	2026-08-11 10:49:00	Customer enquiry handled
50	50	5	4	2026-08-11 10:45:00	2026-08-11 10:52:00	Account opening service completed
51	51	1	5	2026-08-11 10:48:00	2026-08-11 10:55:00	Cash service completed
52	52	2	6	2026-08-11 10:51:00	2026-08-11 10:58:00	Loan application processed
53	53	3	7	2026-08-11 10:54:00	2026-08-11 11:01:00	Customer documents verified
54	54	4	8	2026-08-11 10:57:00	2026-08-11 11:04:00	Complaint or feedback handled
55	55	5	3	2026-08-11 11:00:00	2026-08-11 11:07:00	Customer enquiry handled
56	56	1	4	2026-08-11 11:03:00	2026-08-11 11:10:00	Account opening service completed
57	57	2	5	2026-08-11 11:06:00	2026-08-11 11:13:00	Cash service completed
58	58	3	6	2026-08-11 11:09:00	2026-08-11 11:16:00	Loan application processed
59	59	4	7	2026-08-11 11:12:00	2026-08-11 11:19:00	Customer documents verified
60	60	5	8	2026-08-11 11:15:00	2026-08-11 11:22:00	Complaint or feedback handled
61	61	1	3	2026-08-11 11:18:00	2026-08-11 11:25:00	Customer enquiry handled
62	62	2	4	2026-08-11 11:21:00	2026-08-11 11:28:00	Account opening service completed
63	63	3	5	2026-08-11 11:24:00	2026-08-11 11:31:00	Cash service completed
64	64	4	6	2026-08-11 11:27:00	2026-08-11 11:34:00	Loan application processed
65	65	5	7	2026-08-11 11:30:00	2026-08-11 11:37:00	Customer documents verified
66	66	1	8	2026-08-11 11:33:00	2026-08-11 11:40:00	Complaint or feedback handled
67	67	2	3	2026-08-11 11:36:00	2026-08-11 11:43:00	Customer enquiry handled
68	68	3	4	2026-08-11 11:39:00	2026-08-11 11:46:00	Account opening service completed
69	69	4	5	2026-08-11 11:42:00	2026-08-11 11:49:00	Cash service completed
70	70	5	6	2026-08-11 11:45:00	2026-08-11 11:52:00	Loan application processed
71	71	1	7	2026-08-11 11:48:00	2026-08-11 11:55:00	Customer documents verified
72	72	2	8	2026-08-11 11:51:00	2026-08-11 11:58:00	Complaint or feedback handled
73	73	3	3	2026-08-11 11:54:00	2026-08-11 12:01:00	Customer enquiry handled
74	74	4	4	2026-08-11 11:57:00	2026-08-11 12:04:00	Account opening service completed
75	75	5	5	2026-08-11 12:00:00	2026-08-11 12:07:00	Cash service completed
76	76	1	6	2026-08-11 12:03:00	2026-08-11 12:10:00	Loan application processed
77	77	2	7	2026-08-11 12:06:00	2026-08-11 12:13:00	Customer documents verified
78	78	3	8	2026-08-11 12:09:00	2026-08-11 12:16:00	Complaint or feedback handled
79	79	4	3	2026-08-11 12:12:00	2026-08-11 12:19:00	Customer enquiry handled
80	80	5	4	2026-08-11 12:15:00	2026-08-11 12:22:00	Account opening service completed
81	81	1	5	2026-08-11 12:18:00	2026-08-11 12:25:00	Cash service completed
82	82	2	6	2026-08-11 12:21:00	2026-08-11 12:28:00	Loan application processed
83	83	3	7	2026-08-11 12:24:00	2026-08-11 12:31:00	Customer documents verified
84	84	4	8	2026-08-11 12:27:00	2026-08-11 12:34:00	Complaint or feedback handled
85	85	5	3	2026-08-11 12:30:00	2026-08-11 12:37:00	Customer enquiry handled
86	86	1	4	2026-08-11 12:33:00	2026-08-11 12:40:00	Account opening service completed
87	87	2	5	2026-08-11 12:36:00	2026-08-11 12:43:00	Cash service completed
88	88	3	6	2026-08-11 12:39:00	2026-08-11 12:46:00	Loan application processed
89	89	4	7	2026-08-11 12:42:00	2026-08-11 12:49:00	Customer documents verified
90	90	5	8	2026-08-11 12:45:00	2026-08-11 12:52:00	Complaint or feedback handled
91	91	1	3	2026-08-11 12:48:00	2026-08-11 12:55:00	Customer enquiry handled
92	92	2	4	2026-08-11 12:51:00	2026-08-11 12:58:00	Account opening service completed
93	93	3	5	2026-08-11 12:54:00	2026-08-11 13:01:00	Cash service completed
94	94	4	6	2026-08-11 12:57:00	2026-08-11 13:04:00	Loan application processed
95	95	5	7	2026-08-11 13:00:00	2026-08-11 13:07:00	Customer documents verified
96	96	1	8	2026-08-11 13:03:00	2026-08-11 13:10:00	Complaint or feedback handled
97	97	2	3	2026-08-11 13:06:00	2026-08-11 13:13:00	Customer enquiry handled
98	98	3	4	2026-08-11 13:09:00	2026-08-11 13:16:00	Account opening service completed
99	99	4	5	2026-08-11 13:12:00	2026-08-11 13:19:00	Cash service completed
100	100	5	6	2026-08-11 13:15:00	2026-08-11 13:22:00	Loan application processed
101	101	1	7	2026-08-11 13:18:00	2026-08-11 13:25:00	Customer documents verified
102	102	2	8	2026-08-11 13:21:00	2026-08-11 13:28:00	Complaint or feedback handled
103	103	3	3	2026-08-11 13:24:00	2026-08-11 13:31:00	Customer enquiry handled
104	104	4	4	2026-08-11 13:27:00	2026-08-11 13:34:00	Account opening service completed
105	105	5	5	2026-08-11 13:30:00	2026-08-11 13:37:00	Cash service completed
106	106	1	6	2026-08-11 13:33:00	2026-08-11 13:40:00	Loan application processed
107	107	2	7	2026-08-11 13:36:00	2026-08-11 13:43:00	Customer documents verified
108	108	3	8	2026-08-11 13:39:00	2026-08-11 13:46:00	Complaint or feedback handled
109	109	4	3	2026-08-11 13:42:00	2026-08-11 13:49:00	Customer enquiry handled
110	110	5	4	2026-08-11 13:45:00	2026-08-11 13:52:00	Account opening service completed
111	111	1	5	2026-08-11 13:48:00	2026-08-11 13:55:00	Cash service completed
112	112	2	6	2026-08-11 13:51:00	2026-08-11 13:58:00	Loan application processed
113	113	3	7	2026-08-11 13:54:00	2026-08-11 14:01:00	Customer documents verified
114	114	4	8	2026-08-11 13:57:00	2026-08-11 14:04:00	Complaint or feedback handled
115	115	5	3	2026-08-11 14:00:00	2026-08-11 14:07:00	Customer enquiry handled
116	116	1	4	2026-08-11 14:03:00	2026-08-11 14:10:00	Account opening service completed
117	117	2	5	2026-08-11 14:06:00	2026-08-11 14:13:00	Cash service completed
118	118	3	6	2026-08-11 14:09:00	2026-08-11 14:16:00	Loan application processed
119	119	4	7	2026-08-11 14:12:00	2026-08-11 14:19:00	Customer documents verified
120	120	5	8	2026-08-11 14:15:00	2026-08-11 14:22:00	Complaint or feedback handled
121	121	1	3	2026-08-11 14:18:00	2026-08-11 14:25:00	Customer enquiry handled
122	122	2	4	2026-08-11 14:21:00	2026-08-11 14:28:00	Account opening service completed
123	123	3	5	2026-08-11 14:24:00	2026-08-11 14:31:00	Cash service completed
124	124	4	6	2026-08-11 14:27:00	2026-08-11 14:34:00	Loan application processed
125	125	5	7	2026-08-11 14:30:00	2026-08-11 14:37:00	Customer documents verified
126	126	1	8	2026-08-11 14:33:00	2026-08-11 14:40:00	Complaint or feedback handled
127	127	2	3	2026-08-11 14:36:00	2026-08-11 14:43:00	Customer enquiry handled
128	128	3	4	2026-08-11 14:39:00	2026-08-11 14:46:00	Account opening service completed
129	129	4	5	2026-08-11 14:42:00	2026-08-11 14:49:00	Cash service completed
130	130	5	6	2026-08-11 14:45:00	2026-08-11 14:52:00	Loan application processed
131	131	1	7	2026-08-11 14:48:00	2026-08-11 14:55:00	Customer documents verified
132	132	2	8	2026-08-11 14:51:00	2026-08-11 14:58:00	Complaint or feedback handled
133	133	3	3	2026-08-11 14:54:00	2026-08-11 15:01:00	Customer enquiry handled
134	134	4	4	2026-08-11 14:57:00	2026-08-11 15:04:00	Account opening service completed
135	135	5	5	2026-08-11 15:00:00	2026-08-11 15:07:00	Cash service completed
136	136	1	6	2026-08-11 15:03:00	2026-08-11 15:10:00	Loan application processed
137	137	2	7	2026-08-11 15:06:00	2026-08-11 15:13:00	Customer documents verified
138	138	3	8	2026-08-11 15:09:00	2026-08-11 15:16:00	Complaint or feedback handled
139	139	4	3	2026-08-11 15:12:00	2026-08-11 15:19:00	Customer enquiry handled
140	140	5	4	2026-08-11 15:15:00	2026-08-11 15:22:00	Account opening service completed
141	141	1	5	2026-08-11 15:18:00	2026-08-11 15:25:00	Cash service completed
142	142	2	6	2026-08-11 15:21:00	2026-08-11 15:28:00	Loan application processed
143	143	3	7	2026-08-11 15:24:00	2026-08-11 15:31:00	Customer documents verified
144	144	4	8	2026-08-11 15:27:00	2026-08-11 15:34:00	Complaint or feedback handled
145	145	5	3	2026-08-11 15:30:00	2026-08-11 15:37:00	Customer enquiry handled
146	146	1	4	2026-08-11 15:33:00	2026-08-11 15:40:00	Account opening service completed
147	147	2	5	2026-08-11 15:36:00	2026-08-11 15:43:00	Cash service completed
148	148	3	6	2026-08-11 15:39:00	2026-08-11 15:46:00	Loan application processed
149	149	4	7	2026-08-11 15:42:00	2026-08-11 15:49:00	Customer documents verified
150	150	5	8	2026-08-11 15:45:00	2026-08-11 15:52:00	Complaint or feedback handled
160	202	4	4	2026-08-19 04:04:12.634658	2026-08-19 04:04:13.385449	\N
152	200	1	7	2026-08-19 02:13:54.270155	2026-08-19 02:14:26.891015	\N
154	207	2	8	2026-08-19 03:35:20.10906	2026-08-19 03:35:22.756681	\N
155	208	3	4	2026-08-19 03:36:48.611747	2026-08-19 03:36:54.988528	\N
156	197	3	4	2026-08-19 03:57:40.604597	2026-08-19 03:57:41.40391	\N
163	205	4	8	2026-08-19 04:06:15.976689	2026-08-19 04:06:16.768562	\N
158	199	2	6	2026-08-19 04:03:46.441901	2026-08-19 04:03:47.793785	\N
165	209	2	7	2026-08-19 04:04:42.18597	2026-08-19 04:04:47.969072	\N
159	201	3	8	2026-08-19 04:03:50.70551	2026-08-19 04:03:51.665163	\N
157	198	1	7	2026-08-19 04:03:55.930004	2026-08-19 04:03:57.201847	\N
161	203	5	3	2026-08-19 04:04:02.089892	2026-08-19 04:04:02.993538	\N
164	206	1	5	2026-08-19 04:06:24.104504	2026-08-19 04:06:24.801218	\N
162	204	5	3	2026-08-19 04:04:58.769583	2026-08-19 04:04:59.776986	\N
170	213	5	3	2026-08-19 04:06:44.816635	2026-08-19 04:06:45.424438	\N
166	210	3	6	2026-08-19 04:04:51.096757	2026-08-19 04:06:04.704753	\N
168	212	5	3	2026-08-19 04:06:09.6648	2026-08-19 04:06:10.320097	\N
167	211	2	4	2026-08-19 04:06:03.616775	2026-08-19 04:06:32.792368	\N
169	218	3	6	2026-08-19 04:06:37.416469	2026-08-19 04:06:38.168388	\N
176	220	5	6	2026-08-19 04:12:32.438411	2026-08-19 04:12:34.05498	\N
171	214	4	7	2026-08-19 04:12:36.734219	2026-08-19 04:12:37.398229	\N
172	215	1	5	2026-08-19 04:12:43.741754	2026-08-19 04:12:53.894116	\N
178	222	4	6	2026-08-19 04:12:48.76634	2026-08-19 04:18:09.004308	\N
173	216	2	4	2026-08-19 04:12:44.735234	2026-08-19 04:12:51.846233	\N
177	221	5	3	2026-08-19 04:12:47.902176	2026-08-19 04:12:50.310306	\N
174	217	3	8	2026-08-19 04:12:45.797633	2026-08-19 04:12:52.766298	\N
179	223	2	5	2026-08-19 04:18:47.947861	2026-08-19 04:18:48.779858	\N
183	225	3	12	2026-08-19 05:09:21.536171	2026-08-19 05:09:49.232615	\N
181	227	5	11	2026-08-19 05:09:09.633461	2026-08-19 05:09:32.935634	\N
180	224	4	7	2026-08-19 05:09:28.855885	2026-08-19 05:09:29.672438	\N
185	226	5	11	2026-08-19 05:09:34.816379	2026-08-19 05:09:35.744954	\N
184	230	1	5	2026-08-19 05:09:23.568601	2026-08-19 05:09:46.368237	\N
186	229	5	11	2026-08-19 05:09:55.50337	2026-08-19 05:09:56.280131	\N
191	241	4	3	2026-08-19 05:12:10.999667	2026-08-19 05:12:11.759879	\N
187	231	2	12	2026-08-19 05:12:05.520001	2026-08-19 05:12:16.574792	\N
189	238	1	5	2026-08-19 05:12:17.567075	2026-08-19 05:12:17.975388	\N
190	235	3	8	2026-08-19 05:12:21.33522	2026-08-19 05:12:22.311428	\N
188	236	5	11	2026-08-19 05:12:14.695172	2026-08-19 08:20:38.970266	\N
192	233	2	12	2026-08-19 08:20:23.811961	2026-08-19 08:20:33.996435	\N
194	232	5	12	2026-08-19 08:20:41.161874	2026-08-19 08:20:41.778159	\N
196	239	2	12	2026-08-19 10:35:07.753068	2026-08-19 10:35:11.487509	\N
197	246	3	12	2026-08-19 10:35:21.560014	2026-08-19 10:35:24.791463	\N
193	242	1	4	2026-08-19 08:20:33.131186	2026-08-19 10:35:33.194364	\N
195	234	5	11	2026-08-19 10:35:41.008911	2026-08-19 10:35:41.639135	\N
239	285	4	12	2026-08-21 02:29:09.282579	2026-08-21 02:29:13.115068	\N
198	237	1	12	2026-08-19 10:35:38.559937	2026-08-20 08:25:49.82478	\N
199	240	5	11	2026-08-20 08:25:45.553708	2026-08-20 08:32:29.366683	\N
238	288	5	11	2026-08-21 02:29:14.201485	2026-08-21 02:29:15.11258	\N
241	287	2	8	2026-08-21 02:29:04.945282	2026-08-21 02:29:16.849188	\N
200	243	1	12	2026-08-20 08:35:12.48464	2026-08-20 08:35:13.957093	\N
240	282	1	7	2026-08-21 02:29:05.801232	2026-08-21 02:29:18.025119	\N
204	245	1	12	2026-08-20 08:35:15.669053	2026-08-20 08:35:16.429303	\N
206	251	4	6	2026-08-20 08:55:24.232575	2026-08-20 08:55:25.465288	\N
207	253	4	7	2026-08-20 08:57:07.222897	2026-08-20 08:57:08.14316	\N
242	283	5	11	2026-08-21 02:29:24.969107	2026-08-21 02:29:27.265107	\N
208	259	4	8	2026-08-20 08:57:12.343322	2026-08-20 08:57:12.53568	\N
202	248	5	11	2026-08-20 09:02:24.957722	2026-08-20 09:02:25.941227	\N
209	250	2	5	2026-08-20 09:02:23.550885	2026-08-20 09:03:48.620833	\N
243	284	1	11	2026-08-21 02:29:32.57777	2026-08-21 02:29:33.368913	\N
210	255	2	11	2026-08-20 09:03:51.316562	2026-08-20 09:03:56.414188	\N
213	254	3	4	2026-08-20 09:05:40.620666	2026-08-20 09:05:42.83587	\N
212	261	5	3	2026-08-20 09:04:50.828291	2026-08-20 09:05:48.516946	\N
244	286	1	12	2026-08-21 02:29:35.249186	2026-08-21 02:29:41.656369	\N
216	252	5	7	2026-08-20 09:08:36.980078	2026-08-20 09:08:37.994662	\N
205	249	1	12	2026-08-20 09:10:03.02726	2026-08-20 09:10:04.659161	\N
214	257	3	5	2026-08-20 09:10:21.762124	2026-08-20 09:10:22.419115	\N
219	264	3	3	2026-08-20 09:10:55.523028	2026-08-21 01:18:24.039537	\N
211	256	2	11	2026-08-20 09:10:28.164325	2026-08-21 01:18:42.130712	\N
218	258	1	12	2026-08-20 09:10:37.970442	2026-08-21 01:18:43.045205	\N
215	263	4	6	2026-08-21 01:18:50.153101	2026-08-21 01:18:51.137054	\N
217	267	5	8	2026-08-21 01:18:49.117328	2026-08-21 01:18:53.380984	\N
250	294	5	11	2026-08-21 03:03:50.435349	2026-08-21 03:03:52.059329	\N
221	260	5	12	2026-08-21 01:41:21.805216	2026-08-21 01:41:23.436805	\N
220	265	4	11	2026-08-21 01:41:26.398243	2026-08-21 01:41:27.412511	\N
223	262	1	12	2026-08-21 02:14:25.784629	2026-08-21 02:14:26.551097	\N
224	266	1	12	2026-08-21 02:14:28.150722	2026-08-21 02:14:28.903051	\N
225	268	1	12	2026-08-21 02:14:30.198691	2026-08-21 02:14:30.934642	\N
226	269	1	12	2026-08-21 02:14:32.454405	2026-08-21 02:14:33.166346	\N
227	271	1	12	2026-08-21 02:14:38.815352	2026-08-21 02:14:39.446395	\N
222	270	5	11	2026-08-21 02:14:41.9666	2026-08-21 02:14:42.750653	\N
253	296	1	3	2026-08-22 01:01:09.615045	2026-08-22 01:03:23.421894	\N
228	272	5	11	2026-08-21 02:14:44.782174	2026-08-21 02:14:45.735704	\N
251	297	5	12	2026-08-22 01:01:14.783594	2026-08-22 01:07:49.43029	\N
229	273	1	11	2026-08-21 02:15:11.574938	2026-08-21 02:15:12.510269	\N
230	274	3	11	2026-08-21 02:19:55.429196	2026-08-21 02:19:56.605323	\N
252	298	4	11	2026-08-22 01:07:50.269862	2026-08-22 01:07:51.021761	\N
231	275	4	11	2026-08-21 02:20:35.693214	2026-08-21 02:20:36.476819	\N
254	295	3	4	2026-08-22 01:01:12.558546	2026-08-22 01:07:56.141665	\N
232	278	5	11	2026-08-21 02:23:56.587639	2026-08-21 02:24:03.859382	\N
233	279	4	12	2026-08-21 02:23:57.675761	2026-08-21 02:24:04.610496	\N
235	281	2	5	2026-08-21 02:24:00.859122	2026-08-21 02:24:11.787997	\N
234	280	1	4	2026-08-21 02:23:59.803394	2026-08-21 02:24:12.771568	\N
236	277	3	6	2026-08-21 02:24:02.067459	2026-08-21 02:24:14.715269	\N
257	299	1	5	2026-08-22 01:07:57.045674	2026-08-22 01:07:57.629624	\N
237	276	5	11	2026-08-21 02:24:19.091113	2026-08-21 02:24:22.099107	\N
255	301	5	12	2026-08-22 01:08:00.1982	2026-08-22 01:08:00.773637	\N
256	302	4	11	2026-08-22 01:08:01.693668	2026-08-22 01:08:02.229773	\N
258	300	5	12	2026-08-22 01:08:04.797757	2026-08-22 01:08:05.494563	\N
259	305	2	11	2026-08-28 13:22:53.677965	2026-08-28 13:22:54.694479	\N
260	304	1	12	2026-08-28 13:22:55.669773	2026-08-28 13:22:57.03777	\N
261	303	5	6	2026-08-28 13:22:58.677936	2026-08-28 13:22:59.389484	\N
\.


--
-- Data for Name: services; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.services (service_id, service_name, description, priority_level, status, created_at) FROM stdin;
1	Customer Support	General customer enquiries and assistance	1	active	2026-08-10 12:24:47.417442
2	Account Opening	Opening and registration of new customer accounts	1	active	2026-08-10 12:24:47.417442
3	Cash Services	Cash deposits, withdrawals and related services	1	active	2026-08-10 12:24:47.417442
4	Loan Application	Loan applications and loan-related enquiries	2	active	2026-08-10 12:24:47.417442
5	Document Verification	Verification and processing of customer documents	1	active	2026-08-10 12:24:47.417442
6	Complaints and Feedback	Handling customer complaints and service feedback	2	active	2026-08-10 12:24:47.417442
\.


--
-- Data for Name: system_settings; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_settings (setting_key, setting_value, data_type, description, updated_at) FROM stdin;
organisation_name	QueueFlow Bank	text	Name printed on tickets and reports	2026-08-19 04:54:17.005072
ticket_prefix	A	text	Prefix used for daily ticket numbers	2026-08-19 04:54:17.005072
recall_seconds	30	integer	Seconds before a called ticket can be recalled	2026-08-19 04:54:17.005072
max_recall_attempts	2	integer	Recalls allowed before no-show	2026-08-19 04:54:17.005072
display_refresh_seconds	5	integer	Fallback display refresh period	2026-08-19 04:54:17.005072
opening_time	08:00	time	Daily opening time	2026-08-19 04:54:17.005072
closing_time	17:00	time	Daily closing time	2026-08-19 04:54:17.005072
priority_enabled	true	boolean	Whether priority affects queue order	2026-08-19 04:54:17.005072
default_service_minutes	7	integer	Expected minutes per customer	2026-08-20 09:03:34.162074
\.


--
-- Data for Name: tickets; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tickets (ticket_id, ticket_number, customer_id, service_id, priority, status, issued_at, called_at, service_started_at, completed_at, business_date, display_number) FROM stdin;
254	A008	152	3	1	completed	2026-08-20 08:55:54.674536	2026-08-20 09:05:38.587914	2026-08-20 09:05:40.620666	2026-08-20 09:05:42.83587	2026-08-20	8
294	A027	192	6	2	completed	2026-08-21 03:03:44.959085	2026-08-21 03:03:49.42081	2026-08-21 03:03:50.435349	2026-08-21 03:03:52.059329	2026-08-21	27
227	A027	125	6	2	completed	2026-08-19 05:05:06.684474	2026-08-19 05:09:08.09717	2026-08-19 05:09:09.633461	2026-08-19 05:09:32.935634	2026-08-19	27
252	A006	150	1	1	completed	2026-08-20 08:55:39.04866	2026-08-20 09:05:49.244844	2026-08-20 09:08:36.980078	2026-08-20 09:08:37.994662	2026-08-20	6
226	A026	124	3	1	completed	2026-08-19 05:04:41.76477	2026-08-19 05:09:33.630699	2026-08-19 05:09:34.816379	2026-08-19 05:09:35.744954	2026-08-19	26
225	A025	123	3	1	completed	2026-08-19 05:04:25.390847	2026-08-19 05:09:20.080442	2026-08-19 05:09:21.536171	2026-08-19 05:09:49.232615	2026-08-19	25
257	A011	155	2	1	completed	2026-08-20 08:56:24.881531	2026-08-20 09:05:43.755858	2026-08-20 09:10:21.762124	2026-08-20 09:10:22.419115	2026-08-20	11
256	A010	154	5	1	completed	2026-08-20 08:56:14.990909	2026-08-20 09:03:57.51645	2026-08-20 09:10:28.164325	2026-08-21 01:18:42.130712	2026-08-20	10
241	A041	139	4	2	completed	2026-08-19 05:11:46.352055	2026-08-19 05:12:09.678941	2026-08-19 05:12:10.999667	2026-08-19 05:12:11.759879	2026-08-19	41
258	A012	156	1	1	completed	2026-08-20 08:56:32.720282	2026-08-20 09:10:05.507387	2026-08-20 09:10:37.970442	2026-08-21 01:18:43.045205	2026-08-20	12
242	A042	140	6	2	completed	2026-08-19 05:11:53.648618	2026-08-19 05:24:33.489539	2026-08-19 08:20:33.131186	2026-08-19 10:35:33.194364	2026-08-19	42
305	A003	203	5	1	completed	2026-08-28 13:20:56.177708	2026-08-28 13:22:44.038443	2026-08-28 13:22:53.677965	2026-08-28 13:22:54.694479	2026-08-28	3
265	A019	163	3	1	completed	2026-08-20 09:05:30.567767	2026-08-21 01:18:54.281408	2026-08-21 01:41:26.398243	2026-08-21 01:41:27.412511	2026-08-20	19
304	A002	202	6	2	completed	2026-08-28 13:20:50.331184	2026-08-28 13:22:45.821101	2026-08-28 13:22:55.669773	2026-08-28 13:22:57.03777	2026-08-28	2
240	A040	138	5	1	completed	2026-08-19 05:11:40.544274	2026-08-19 10:35:42.800286	2026-08-20 08:25:45.553708	2026-08-20 08:32:29.366683	2026-08-19	40
269	A002	167	1	1	completed	2026-08-21 01:24:10.150872	2026-08-21 02:14:31.613215	2026-08-21 02:14:32.454405	2026-08-21 02:14:33.166346	2026-08-21	2
303	A001	201	1	1	completed	2026-08-28 13:20:37.581396	2026-08-28 13:22:47.660881	2026-08-28 13:22:58.677936	2026-08-28 13:22:59.389484	2026-08-28	1
275	A008	173	4	2	completed	2026-08-21 02:20:28.900357	2026-08-21 02:20:33.892415	2026-08-21 02:20:35.693214	2026-08-21 02:20:36.476819	2026-08-21	8
253	A007	151	6	2	completed	2026-08-20 08:55:48.281513	2026-08-20 08:57:03.441389	2026-08-20 08:57:07.222897	2026-08-20 08:57:08.14316	2026-08-20	7
293	A026	191	5	1	skipped	2026-08-21 02:53:08.042435	2026-08-21 02:53:43.047775	\N	\N	2026-08-21	26
259	A013	157	6	2	completed	2026-08-20 08:56:40.06188	2026-08-20 08:57:11.87004	2026-08-20 08:57:12.343322	2026-08-20 08:57:12.53568	2026-08-20	13
247	A001	145	5	1	skipped	2026-08-20 08:31:19.924344	2026-08-20 08:57:36.063476	\N	\N	2026-08-20	1
248	A002	146	6	2	completed	2026-08-20 08:31:56.095301	2026-08-20 08:57:15.270109	2026-08-20 09:02:24.957722	2026-08-20 09:02:25.941227	2026-08-20	2
255	A009	153	2	1	completed	2026-08-20 08:56:02.455091	2026-08-20 09:03:49.644631	2026-08-20 09:03:51.316562	2026-08-20 09:03:56.414188	2026-08-20	9
228	A028	126	5	1	skipped	2026-08-19 05:06:25.877791	2026-08-19 05:09:11.870827	\N	\N	2026-08-19	28
261	A015	159	6	2	completed	2026-08-20 08:56:59.375727	2026-08-20 09:04:48.389205	2026-08-20 09:04:50.828291	2026-08-20 09:05:48.516946	2026-08-20	15
295	A028	193	3	1	completed	2026-08-21 23:35:32.678002	2026-08-22 01:01:02.614202	2026-08-22 01:01:12.558546	2026-08-22 01:07:56.141665	2026-08-21	28
249	A003	147	2	1	completed	2026-08-20 08:34:11.330984	2026-08-20 08:35:17.331411	2026-08-20 09:10:03.02726	2026-08-20 09:10:04.659161	2026-08-20	3
244	A044	142	5	1	skipped	2026-08-19 08:10:10.657478	2026-08-20 08:25:54.247554	\N	\N	2026-08-19	44
191	A191	91	5	1	cancelled	2026-08-11 17:30:00	\N	\N	\N	2026-08-11	191
192	A192	92	6	1	cancelled	2026-08-11 17:33:00	\N	\N	\N	2026-08-11	192
243	A043	141	1	1	completed	2026-08-19 08:09:39.914549	2026-08-20 08:25:53.257	2026-08-20 08:35:12.48464	2026-08-20 08:35:13.957093	2026-08-19	43
193	A193	93	1	1	cancelled	2026-08-11 17:36:00	\N	\N	\N	2026-08-11	193
194	A194	94	2	1	cancelled	2026-08-11 17:39:00	\N	\N	\N	2026-08-11	194
195	A195	95	3	1	cancelled	2026-08-11 17:42:00	2026-08-11 17:57:00	\N	\N	2026-08-11	195
260	A014	158	1	1	completed	2026-08-20 08:56:51.542374	2026-08-21 01:18:58.891658	2026-08-21 01:41:21.805216	2026-08-21 01:41:23.436805	2026-08-20	14
306	A004	204	1	1	waiting	2026-08-28 13:21:57.676763	\N	\N	\N	2026-08-28	4
266	A020	164	1	1	completed	2026-08-20 09:08:23.130562	2026-08-21 02:14:27.423121	2026-08-21 02:14:28.150722	2026-08-21 02:14:28.903051	2026-08-20	20
271	A004	169	1	1	completed	2026-08-21 02:11:41.890239	2026-08-21 02:14:33.998827	2026-08-21 02:14:38.815352	2026-08-21 02:14:39.446395	2026-08-21	4
270	A003	168	6	2	completed	2026-08-21 02:11:33.056606	2026-08-21 02:12:10.175321	2026-08-21 02:14:41.9666	2026-08-21 02:14:42.750653	2026-08-21	3
272	A005	170	1	1	completed	2026-08-21 02:11:52.61855	2026-08-21 02:14:43.591193	2026-08-21 02:14:44.782174	2026-08-21 02:14:45.735704	2026-08-21	5
278	A011	176	6	2	completed	2026-08-21 02:23:07.18678	2026-08-21 02:23:55.011343	2026-08-21 02:23:56.587639	2026-08-21 02:24:03.859382	2026-08-21	11
279	A012	177	6	2	completed	2026-08-21 02:23:13.731608	2026-08-21 02:23:37.873665	2026-08-21 02:23:57.675761	2026-08-21 02:24:04.610496	2026-08-21	12
281	A014	179	5	1	completed	2026-08-21 02:23:29.880598	2026-08-21 02:23:40.138463	2026-08-21 02:24:00.859122	2026-08-21 02:24:11.787997	2026-08-21	14
280	A013	178	4	2	completed	2026-08-21 02:23:21.1333	2026-08-21 02:23:39.39413	2026-08-21 02:23:59.803394	2026-08-21 02:24:12.771568	2026-08-21	13
277	A010	175	3	1	completed	2026-08-21 02:23:01.011613	2026-08-21 02:23:41.02629	2026-08-21 02:24:02.067459	2026-08-21 02:24:14.715269	2026-08-21	10
276	A009	174	1	1	completed	2026-08-21 02:22:54.050601	2026-08-21 02:24:16.33133	2026-08-21 02:24:19.091113	2026-08-21 02:24:22.099107	2026-08-21	9
230	A030	128	1	1	completed	2026-08-19 05:08:33.055794	2026-08-19 05:09:22.647668	2026-08-19 05:09:23.568601	2026-08-19 05:09:46.368237	2026-08-19	30
264	A018	162	3	1	completed	2026-08-20 09:02:11.077443	2026-08-20 09:10:47.018593	2026-08-20 09:10:55.523028	2026-08-21 01:18:24.039537	2026-08-20	18
229	A029	127	3	1	completed	2026-08-19 05:07:58.695765	2026-08-19 05:09:36.392471	2026-08-19 05:09:55.50337	2026-08-19 05:09:56.280131	2026-08-19	29
263	A017	161	6	2	completed	2026-08-20 09:01:59.866137	2026-08-20 09:05:46.523183	2026-08-21 01:18:50.153101	2026-08-21 01:18:51.137054	2026-08-20	17
267	A021	165	4	2	completed	2026-08-20 09:08:31.732168	2026-08-20 09:08:38.787825	2026-08-21 01:18:49.117328	2026-08-21 01:18:53.380984	2026-08-20	21
296	A001	194	1	1	completed	2026-08-22 01:00:04.345045	2026-08-22 01:01:01.869581	2026-08-22 01:01:09.615045	2026-08-22 01:03:23.421894	2026-08-22	1
262	A016	160	1	1	completed	2026-08-20 09:01:52.949042	2026-08-21 02:12:40.582074	2026-08-21 02:14:25.784629	2026-08-21 02:14:26.551097	2026-08-20	16
297	A002	195	4	2	completed	2026-08-22 01:00:28.125519	2026-08-22 01:00:58.126881	2026-08-22 01:01:14.783594	2026-08-22 01:07:49.43029	2026-08-22	2
298	A003	196	6	2	completed	2026-08-22 01:00:38.367164	2026-08-22 01:00:59.42285	2026-08-22 01:07:50.269862	2026-08-22 01:07:51.021761	2026-08-22	3
273	A006	171	6	2	completed	2026-08-21 02:14:56.830349	2026-08-21 02:15:07.574455	2026-08-21 02:15:11.574938	2026-08-21 02:15:12.510269	2026-08-21	6
186	A186	86	6	1	cancelled	2026-08-11 17:15:00	\N	\N	\N	2026-08-11	186
238	A038	136	6	2	completed	2026-08-19 05:11:03.142343	2026-08-19 05:11:25.374392	2026-08-19 05:12:17.567075	2026-08-19 05:12:17.975388	2026-08-19	38
235	A035	133	3	1	completed	2026-08-19 05:10:43.062907	2026-08-19 05:11:27.623504	2026-08-19 05:12:21.33522	2026-08-19 05:12:22.311428	2026-08-19	35
233	A033	131	2	1	completed	2026-08-19 05:10:29.486981	2026-08-19 05:24:32.395911	2026-08-19 08:20:23.811961	2026-08-19 08:20:33.996435	2026-08-19	33
236	A036	134	6	2	completed	2026-08-19 05:10:49.290221	2026-08-19 05:11:17.190293	2026-08-19 05:12:14.695172	2026-08-19 08:20:38.970266	2026-08-19	36
232	A032	130	1	1	completed	2026-08-19 05:10:20.51412	2026-08-19 08:20:40.258179	2026-08-19 08:20:41.161874	2026-08-19 08:20:41.778159	2026-08-19	32
239	A039	137	5	1	completed	2026-08-19 05:11:09.214642	2026-08-19 10:35:02.391597	2026-08-19 10:35:07.753068	2026-08-19 10:35:11.487509	2026-08-19	39
234	A034	132	1	1	completed	2026-08-19 05:10:35.710321	2026-08-19 08:20:44.512847	2026-08-19 10:35:41.008911	2026-08-19 10:35:41.639135	2026-08-19	34
237	A037	135	1	1	completed	2026-08-19 05:10:56.198003	2026-08-19 10:35:34.40721	2026-08-19 10:35:38.559937	2026-08-20 08:25:49.82478	2026-08-19	37
285	A018	183	3	1	completed	2026-08-21 02:28:33.104634	2026-08-21 02:29:00.663463	2026-08-21 02:29:09.282579	2026-08-21 02:29:13.115068	2026-08-21	18
288	A021	186	4	2	completed	2026-08-21 02:28:54.186193	2026-08-21 02:28:59.721855	2026-08-21 02:29:14.201485	2026-08-21 02:29:15.11258	2026-08-21	21
245	A045	143	1	1	completed	2026-08-19 10:23:09.173485	2026-08-20 08:35:14.813369	2026-08-20 08:35:15.669053	2026-08-20 08:35:16.429303	2026-08-19	45
287	A020	185	5	1	completed	2026-08-21 02:28:48.848857	2026-08-21 02:29:02.288941	2026-08-21 02:29:04.945282	2026-08-21 02:29:16.849188	2026-08-21	20
282	A015	180	1	1	completed	2026-08-21 02:28:12.299178	2026-08-21 02:29:01.487695	2026-08-21 02:29:05.801232	2026-08-21 02:29:18.025119	2026-08-21	15
250	A004	148	5	1	completed	2026-08-20 08:34:41.124174	2026-08-20 09:02:21.07903	2026-08-20 09:02:23.550885	2026-08-20 09:03:48.620833	2026-08-20	4
283	A016	181	1	1	completed	2026-08-21 02:28:19.345359	2026-08-21 02:29:21.304834	2026-08-21 02:29:24.969107	2026-08-21 02:29:27.265107	2026-08-21	16
284	A017	182	1	1	completed	2026-08-21 02:28:25.468739	2026-08-21 02:29:30.983401	2026-08-21 02:29:32.57777	2026-08-21 02:29:33.368913	2026-08-21	17
286	A019	184	1	1	completed	2026-08-21 02:28:40.572518	2026-08-21 02:29:34.375427	2026-08-21 02:29:35.249186	2026-08-21 02:29:41.656369	2026-08-21	19
1	A001	1	1	1	completed	2026-08-11 08:00:00	2026-08-11 08:15:00	2026-08-11 08:18:00	2026-08-11 08:25:00	2026-08-11	1
2	A002	2	2	1	completed	2026-08-11 08:03:00	2026-08-11 08:18:00	2026-08-11 08:21:00	2026-08-11 08:28:00	2026-08-11	2
3	A003	3	3	1	completed	2026-08-11 08:06:00	2026-08-11 08:21:00	2026-08-11 08:24:00	2026-08-11 08:31:00	2026-08-11	3
4	A004	4	4	1	completed	2026-08-11 08:09:00	2026-08-11 08:24:00	2026-08-11 08:27:00	2026-08-11 08:34:00	2026-08-11	4
5	A005	5	5	1	completed	2026-08-11 08:12:00	2026-08-11 08:27:00	2026-08-11 08:30:00	2026-08-11 08:37:00	2026-08-11	5
6	A006	6	6	1	completed	2026-08-11 08:15:00	2026-08-11 08:30:00	2026-08-11 08:33:00	2026-08-11 08:40:00	2026-08-11	6
7	A007	7	1	1	completed	2026-08-11 08:18:00	2026-08-11 08:33:00	2026-08-11 08:36:00	2026-08-11 08:43:00	2026-08-11	7
8	A008	8	2	1	completed	2026-08-11 08:21:00	2026-08-11 08:36:00	2026-08-11 08:39:00	2026-08-11 08:46:00	2026-08-11	8
9	A009	9	3	1	completed	2026-08-11 08:24:00	2026-08-11 08:39:00	2026-08-11 08:42:00	2026-08-11 08:49:00	2026-08-11	9
10	A010	10	4	2	completed	2026-08-11 08:27:00	2026-08-11 08:42:00	2026-08-11 08:45:00	2026-08-11 08:52:00	2026-08-11	10
11	A011	11	5	1	completed	2026-08-11 08:30:00	2026-08-11 08:45:00	2026-08-11 08:48:00	2026-08-11 08:55:00	2026-08-11	11
12	A012	12	6	1	completed	2026-08-11 08:33:00	2026-08-11 08:48:00	2026-08-11 08:51:00	2026-08-11 08:58:00	2026-08-11	12
13	A013	13	1	1	completed	2026-08-11 08:36:00	2026-08-11 08:51:00	2026-08-11 08:54:00	2026-08-11 09:01:00	2026-08-11	13
14	A014	14	2	1	completed	2026-08-11 08:39:00	2026-08-11 08:54:00	2026-08-11 08:57:00	2026-08-11 09:04:00	2026-08-11	14
15	A015	15	3	1	completed	2026-08-11 08:42:00	2026-08-11 08:57:00	2026-08-11 09:00:00	2026-08-11 09:07:00	2026-08-11	15
16	A016	16	4	1	completed	2026-08-11 08:45:00	2026-08-11 09:00:00	2026-08-11 09:03:00	2026-08-11 09:10:00	2026-08-11	16
17	A017	17	5	1	completed	2026-08-11 08:48:00	2026-08-11 09:03:00	2026-08-11 09:06:00	2026-08-11 09:13:00	2026-08-11	17
18	A018	18	6	1	completed	2026-08-11 08:51:00	2026-08-11 09:06:00	2026-08-11 09:09:00	2026-08-11 09:16:00	2026-08-11	18
19	A019	19	1	1	completed	2026-08-11 08:54:00	2026-08-11 09:09:00	2026-08-11 09:12:00	2026-08-11 09:19:00	2026-08-11	19
20	A020	20	2	2	completed	2026-08-11 08:57:00	2026-08-11 09:12:00	2026-08-11 09:15:00	2026-08-11 09:22:00	2026-08-11	20
21	A021	21	3	1	completed	2026-08-11 09:00:00	2026-08-11 09:15:00	2026-08-11 09:18:00	2026-08-11 09:25:00	2026-08-11	21
22	A022	22	4	1	completed	2026-08-11 09:03:00	2026-08-11 09:18:00	2026-08-11 09:21:00	2026-08-11 09:28:00	2026-08-11	22
23	A023	23	5	1	completed	2026-08-11 09:06:00	2026-08-11 09:21:00	2026-08-11 09:24:00	2026-08-11 09:31:00	2026-08-11	23
24	A024	24	6	1	completed	2026-08-11 09:09:00	2026-08-11 09:24:00	2026-08-11 09:27:00	2026-08-11 09:34:00	2026-08-11	24
25	A025	25	1	1	completed	2026-08-11 09:12:00	2026-08-11 09:27:00	2026-08-11 09:30:00	2026-08-11 09:37:00	2026-08-11	25
26	A026	26	2	1	completed	2026-08-11 09:15:00	2026-08-11 09:30:00	2026-08-11 09:33:00	2026-08-11 09:40:00	2026-08-11	26
27	A027	27	3	1	completed	2026-08-11 09:18:00	2026-08-11 09:33:00	2026-08-11 09:36:00	2026-08-11 09:43:00	2026-08-11	27
28	A028	28	4	1	completed	2026-08-11 09:21:00	2026-08-11 09:36:00	2026-08-11 09:39:00	2026-08-11 09:46:00	2026-08-11	28
29	A029	29	5	1	completed	2026-08-11 09:24:00	2026-08-11 09:39:00	2026-08-11 09:42:00	2026-08-11 09:49:00	2026-08-11	29
30	A030	30	6	2	completed	2026-08-11 09:27:00	2026-08-11 09:42:00	2026-08-11 09:45:00	2026-08-11 09:52:00	2026-08-11	30
31	A031	31	1	1	completed	2026-08-11 09:30:00	2026-08-11 09:45:00	2026-08-11 09:48:00	2026-08-11 09:55:00	2026-08-11	31
32	A032	32	2	1	completed	2026-08-11 09:33:00	2026-08-11 09:48:00	2026-08-11 09:51:00	2026-08-11 09:58:00	2026-08-11	32
33	A033	33	3	1	completed	2026-08-11 09:36:00	2026-08-11 09:51:00	2026-08-11 09:54:00	2026-08-11 10:01:00	2026-08-11	33
34	A034	34	4	1	completed	2026-08-11 09:39:00	2026-08-11 09:54:00	2026-08-11 09:57:00	2026-08-11 10:04:00	2026-08-11	34
35	A035	35	5	1	completed	2026-08-11 09:42:00	2026-08-11 09:57:00	2026-08-11 10:00:00	2026-08-11 10:07:00	2026-08-11	35
36	A036	36	6	1	completed	2026-08-11 09:45:00	2026-08-11 10:00:00	2026-08-11 10:03:00	2026-08-11 10:10:00	2026-08-11	36
37	A037	37	1	1	completed	2026-08-11 09:48:00	2026-08-11 10:03:00	2026-08-11 10:06:00	2026-08-11 10:13:00	2026-08-11	37
38	A038	38	2	1	completed	2026-08-11 09:51:00	2026-08-11 10:06:00	2026-08-11 10:09:00	2026-08-11 10:16:00	2026-08-11	38
39	A039	39	3	1	completed	2026-08-11 09:54:00	2026-08-11 10:09:00	2026-08-11 10:12:00	2026-08-11 10:19:00	2026-08-11	39
40	A040	40	4	2	completed	2026-08-11 09:57:00	2026-08-11 10:12:00	2026-08-11 10:15:00	2026-08-11 10:22:00	2026-08-11	40
41	A041	41	5	1	completed	2026-08-11 10:00:00	2026-08-11 10:15:00	2026-08-11 10:18:00	2026-08-11 10:25:00	2026-08-11	41
42	A042	42	6	1	completed	2026-08-11 10:03:00	2026-08-11 10:18:00	2026-08-11 10:21:00	2026-08-11 10:28:00	2026-08-11	42
43	A043	43	1	1	completed	2026-08-11 10:06:00	2026-08-11 10:21:00	2026-08-11 10:24:00	2026-08-11 10:31:00	2026-08-11	43
44	A044	44	2	1	completed	2026-08-11 10:09:00	2026-08-11 10:24:00	2026-08-11 10:27:00	2026-08-11 10:34:00	2026-08-11	44
45	A045	45	3	1	completed	2026-08-11 10:12:00	2026-08-11 10:27:00	2026-08-11 10:30:00	2026-08-11 10:37:00	2026-08-11	45
46	A046	46	4	1	completed	2026-08-11 10:15:00	2026-08-11 10:30:00	2026-08-11 10:33:00	2026-08-11 10:40:00	2026-08-11	46
47	A047	47	5	1	completed	2026-08-11 10:18:00	2026-08-11 10:33:00	2026-08-11 10:36:00	2026-08-11 10:43:00	2026-08-11	47
48	A048	48	6	1	completed	2026-08-11 10:21:00	2026-08-11 10:36:00	2026-08-11 10:39:00	2026-08-11 10:46:00	2026-08-11	48
49	A049	49	1	1	completed	2026-08-11 10:24:00	2026-08-11 10:39:00	2026-08-11 10:42:00	2026-08-11 10:49:00	2026-08-11	49
50	A050	50	2	2	completed	2026-08-11 10:27:00	2026-08-11 10:42:00	2026-08-11 10:45:00	2026-08-11 10:52:00	2026-08-11	50
51	A051	51	3	1	completed	2026-08-11 10:30:00	2026-08-11 10:45:00	2026-08-11 10:48:00	2026-08-11 10:55:00	2026-08-11	51
52	A052	52	4	1	completed	2026-08-11 10:33:00	2026-08-11 10:48:00	2026-08-11 10:51:00	2026-08-11 10:58:00	2026-08-11	52
53	A053	53	5	1	completed	2026-08-11 10:36:00	2026-08-11 10:51:00	2026-08-11 10:54:00	2026-08-11 11:01:00	2026-08-11	53
54	A054	54	6	1	completed	2026-08-11 10:39:00	2026-08-11 10:54:00	2026-08-11 10:57:00	2026-08-11 11:04:00	2026-08-11	54
55	A055	55	1	1	completed	2026-08-11 10:42:00	2026-08-11 10:57:00	2026-08-11 11:00:00	2026-08-11 11:07:00	2026-08-11	55
56	A056	56	2	1	completed	2026-08-11 10:45:00	2026-08-11 11:00:00	2026-08-11 11:03:00	2026-08-11 11:10:00	2026-08-11	56
57	A057	57	3	1	completed	2026-08-11 10:48:00	2026-08-11 11:03:00	2026-08-11 11:06:00	2026-08-11 11:13:00	2026-08-11	57
58	A058	58	4	1	completed	2026-08-11 10:51:00	2026-08-11 11:06:00	2026-08-11 11:09:00	2026-08-11 11:16:00	2026-08-11	58
59	A059	59	5	1	completed	2026-08-11 10:54:00	2026-08-11 11:09:00	2026-08-11 11:12:00	2026-08-11 11:19:00	2026-08-11	59
60	A060	60	6	2	completed	2026-08-11 10:57:00	2026-08-11 11:12:00	2026-08-11 11:15:00	2026-08-11 11:22:00	2026-08-11	60
61	A061	61	1	1	completed	2026-08-11 11:00:00	2026-08-11 11:15:00	2026-08-11 11:18:00	2026-08-11 11:25:00	2026-08-11	61
62	A062	62	2	1	completed	2026-08-11 11:03:00	2026-08-11 11:18:00	2026-08-11 11:21:00	2026-08-11 11:28:00	2026-08-11	62
63	A063	63	3	1	completed	2026-08-11 11:06:00	2026-08-11 11:21:00	2026-08-11 11:24:00	2026-08-11 11:31:00	2026-08-11	63
64	A064	64	4	1	completed	2026-08-11 11:09:00	2026-08-11 11:24:00	2026-08-11 11:27:00	2026-08-11 11:34:00	2026-08-11	64
65	A065	65	5	1	completed	2026-08-11 11:12:00	2026-08-11 11:27:00	2026-08-11 11:30:00	2026-08-11 11:37:00	2026-08-11	65
66	A066	66	6	1	completed	2026-08-11 11:15:00	2026-08-11 11:30:00	2026-08-11 11:33:00	2026-08-11 11:40:00	2026-08-11	66
67	A067	67	1	1	completed	2026-08-11 11:18:00	2026-08-11 11:33:00	2026-08-11 11:36:00	2026-08-11 11:43:00	2026-08-11	67
68	A068	68	2	1	completed	2026-08-11 11:21:00	2026-08-11 11:36:00	2026-08-11 11:39:00	2026-08-11 11:46:00	2026-08-11	68
69	A069	69	3	1	completed	2026-08-11 11:24:00	2026-08-11 11:39:00	2026-08-11 11:42:00	2026-08-11 11:49:00	2026-08-11	69
70	A070	70	4	2	completed	2026-08-11 11:27:00	2026-08-11 11:42:00	2026-08-11 11:45:00	2026-08-11 11:52:00	2026-08-11	70
71	A071	71	5	1	completed	2026-08-11 11:30:00	2026-08-11 11:45:00	2026-08-11 11:48:00	2026-08-11 11:55:00	2026-08-11	71
72	A072	72	6	1	completed	2026-08-11 11:33:00	2026-08-11 11:48:00	2026-08-11 11:51:00	2026-08-11 11:58:00	2026-08-11	72
73	A073	73	1	1	completed	2026-08-11 11:36:00	2026-08-11 11:51:00	2026-08-11 11:54:00	2026-08-11 12:01:00	2026-08-11	73
74	A074	74	2	1	completed	2026-08-11 11:39:00	2026-08-11 11:54:00	2026-08-11 11:57:00	2026-08-11 12:04:00	2026-08-11	74
75	A075	75	3	1	completed	2026-08-11 11:42:00	2026-08-11 11:57:00	2026-08-11 12:00:00	2026-08-11 12:07:00	2026-08-11	75
76	A076	76	4	1	completed	2026-08-11 11:45:00	2026-08-11 12:00:00	2026-08-11 12:03:00	2026-08-11 12:10:00	2026-08-11	76
77	A077	77	5	1	completed	2026-08-11 11:48:00	2026-08-11 12:03:00	2026-08-11 12:06:00	2026-08-11 12:13:00	2026-08-11	77
78	A078	78	6	1	completed	2026-08-11 11:51:00	2026-08-11 12:06:00	2026-08-11 12:09:00	2026-08-11 12:16:00	2026-08-11	78
79	A079	79	1	1	completed	2026-08-11 11:54:00	2026-08-11 12:09:00	2026-08-11 12:12:00	2026-08-11 12:19:00	2026-08-11	79
80	A080	80	2	2	completed	2026-08-11 11:57:00	2026-08-11 12:12:00	2026-08-11 12:15:00	2026-08-11 12:22:00	2026-08-11	80
81	A081	81	3	1	completed	2026-08-11 12:00:00	2026-08-11 12:15:00	2026-08-11 12:18:00	2026-08-11 12:25:00	2026-08-11	81
82	A082	82	4	1	completed	2026-08-11 12:03:00	2026-08-11 12:18:00	2026-08-11 12:21:00	2026-08-11 12:28:00	2026-08-11	82
83	A083	83	5	1	completed	2026-08-11 12:06:00	2026-08-11 12:21:00	2026-08-11 12:24:00	2026-08-11 12:31:00	2026-08-11	83
84	A084	84	6	1	completed	2026-08-11 12:09:00	2026-08-11 12:24:00	2026-08-11 12:27:00	2026-08-11 12:34:00	2026-08-11	84
85	A085	85	1	1	completed	2026-08-11 12:12:00	2026-08-11 12:27:00	2026-08-11 12:30:00	2026-08-11 12:37:00	2026-08-11	85
86	A086	86	2	1	completed	2026-08-11 12:15:00	2026-08-11 12:30:00	2026-08-11 12:33:00	2026-08-11 12:40:00	2026-08-11	86
87	A087	87	3	1	completed	2026-08-11 12:18:00	2026-08-11 12:33:00	2026-08-11 12:36:00	2026-08-11 12:43:00	2026-08-11	87
88	A088	88	4	1	completed	2026-08-11 12:21:00	2026-08-11 12:36:00	2026-08-11 12:39:00	2026-08-11 12:46:00	2026-08-11	88
89	A089	89	5	1	completed	2026-08-11 12:24:00	2026-08-11 12:39:00	2026-08-11 12:42:00	2026-08-11 12:49:00	2026-08-11	89
90	A090	90	6	2	completed	2026-08-11 12:27:00	2026-08-11 12:42:00	2026-08-11 12:45:00	2026-08-11 12:52:00	2026-08-11	90
91	A091	91	1	1	completed	2026-08-11 12:30:00	2026-08-11 12:45:00	2026-08-11 12:48:00	2026-08-11 12:55:00	2026-08-11	91
92	A092	92	2	1	completed	2026-08-11 12:33:00	2026-08-11 12:48:00	2026-08-11 12:51:00	2026-08-11 12:58:00	2026-08-11	92
93	A093	93	3	1	completed	2026-08-11 12:36:00	2026-08-11 12:51:00	2026-08-11 12:54:00	2026-08-11 13:01:00	2026-08-11	93
94	A094	94	4	1	completed	2026-08-11 12:39:00	2026-08-11 12:54:00	2026-08-11 12:57:00	2026-08-11 13:04:00	2026-08-11	94
95	A095	95	5	1	completed	2026-08-11 12:42:00	2026-08-11 12:57:00	2026-08-11 13:00:00	2026-08-11 13:07:00	2026-08-11	95
96	A096	96	6	1	completed	2026-08-11 12:45:00	2026-08-11 13:00:00	2026-08-11 13:03:00	2026-08-11 13:10:00	2026-08-11	96
97	A097	97	1	1	completed	2026-08-11 12:48:00	2026-08-11 13:03:00	2026-08-11 13:06:00	2026-08-11 13:13:00	2026-08-11	97
98	A098	98	2	1	completed	2026-08-11 12:51:00	2026-08-11 13:06:00	2026-08-11 13:09:00	2026-08-11 13:16:00	2026-08-11	98
99	A099	99	3	1	completed	2026-08-11 12:54:00	2026-08-11 13:09:00	2026-08-11 13:12:00	2026-08-11 13:19:00	2026-08-11	99
100	A100	100	4	2	completed	2026-08-11 12:57:00	2026-08-11 13:12:00	2026-08-11 13:15:00	2026-08-11 13:22:00	2026-08-11	100
101	A101	1	5	1	completed	2026-08-11 13:00:00	2026-08-11 13:15:00	2026-08-11 13:18:00	2026-08-11 13:25:00	2026-08-11	101
102	A102	2	6	1	completed	2026-08-11 13:03:00	2026-08-11 13:18:00	2026-08-11 13:21:00	2026-08-11 13:28:00	2026-08-11	102
103	A103	3	1	1	completed	2026-08-11 13:06:00	2026-08-11 13:21:00	2026-08-11 13:24:00	2026-08-11 13:31:00	2026-08-11	103
104	A104	4	2	1	completed	2026-08-11 13:09:00	2026-08-11 13:24:00	2026-08-11 13:27:00	2026-08-11 13:34:00	2026-08-11	104
105	A105	5	3	1	completed	2026-08-11 13:12:00	2026-08-11 13:27:00	2026-08-11 13:30:00	2026-08-11 13:37:00	2026-08-11	105
106	A106	6	4	1	completed	2026-08-11 13:15:00	2026-08-11 13:30:00	2026-08-11 13:33:00	2026-08-11 13:40:00	2026-08-11	106
107	A107	7	5	1	completed	2026-08-11 13:18:00	2026-08-11 13:33:00	2026-08-11 13:36:00	2026-08-11 13:43:00	2026-08-11	107
108	A108	8	6	1	completed	2026-08-11 13:21:00	2026-08-11 13:36:00	2026-08-11 13:39:00	2026-08-11 13:46:00	2026-08-11	108
109	A109	9	1	1	completed	2026-08-11 13:24:00	2026-08-11 13:39:00	2026-08-11 13:42:00	2026-08-11 13:49:00	2026-08-11	109
110	A110	10	2	2	completed	2026-08-11 13:27:00	2026-08-11 13:42:00	2026-08-11 13:45:00	2026-08-11 13:52:00	2026-08-11	110
111	A111	11	3	1	completed	2026-08-11 13:30:00	2026-08-11 13:45:00	2026-08-11 13:48:00	2026-08-11 13:55:00	2026-08-11	111
112	A112	12	4	1	completed	2026-08-11 13:33:00	2026-08-11 13:48:00	2026-08-11 13:51:00	2026-08-11 13:58:00	2026-08-11	112
113	A113	13	5	1	completed	2026-08-11 13:36:00	2026-08-11 13:51:00	2026-08-11 13:54:00	2026-08-11 14:01:00	2026-08-11	113
114	A114	14	6	1	completed	2026-08-11 13:39:00	2026-08-11 13:54:00	2026-08-11 13:57:00	2026-08-11 14:04:00	2026-08-11	114
115	A115	15	1	1	completed	2026-08-11 13:42:00	2026-08-11 13:57:00	2026-08-11 14:00:00	2026-08-11 14:07:00	2026-08-11	115
116	A116	16	2	1	completed	2026-08-11 13:45:00	2026-08-11 14:00:00	2026-08-11 14:03:00	2026-08-11 14:10:00	2026-08-11	116
117	A117	17	3	1	completed	2026-08-11 13:48:00	2026-08-11 14:03:00	2026-08-11 14:06:00	2026-08-11 14:13:00	2026-08-11	117
118	A118	18	4	1	completed	2026-08-11 13:51:00	2026-08-11 14:06:00	2026-08-11 14:09:00	2026-08-11 14:16:00	2026-08-11	118
119	A119	19	5	1	completed	2026-08-11 13:54:00	2026-08-11 14:09:00	2026-08-11 14:12:00	2026-08-11 14:19:00	2026-08-11	119
120	A120	20	6	2	completed	2026-08-11 13:57:00	2026-08-11 14:12:00	2026-08-11 14:15:00	2026-08-11 14:22:00	2026-08-11	120
121	A121	21	1	1	completed	2026-08-11 14:00:00	2026-08-11 14:15:00	2026-08-11 14:18:00	2026-08-11 14:25:00	2026-08-11	121
122	A122	22	2	1	completed	2026-08-11 14:03:00	2026-08-11 14:18:00	2026-08-11 14:21:00	2026-08-11 14:28:00	2026-08-11	122
123	A123	23	3	1	completed	2026-08-11 14:06:00	2026-08-11 14:21:00	2026-08-11 14:24:00	2026-08-11 14:31:00	2026-08-11	123
124	A124	24	4	1	completed	2026-08-11 14:09:00	2026-08-11 14:24:00	2026-08-11 14:27:00	2026-08-11 14:34:00	2026-08-11	124
125	A125	25	5	1	completed	2026-08-11 14:12:00	2026-08-11 14:27:00	2026-08-11 14:30:00	2026-08-11 14:37:00	2026-08-11	125
126	A126	26	6	1	completed	2026-08-11 14:15:00	2026-08-11 14:30:00	2026-08-11 14:33:00	2026-08-11 14:40:00	2026-08-11	126
127	A127	27	1	1	completed	2026-08-11 14:18:00	2026-08-11 14:33:00	2026-08-11 14:36:00	2026-08-11 14:43:00	2026-08-11	127
128	A128	28	2	1	completed	2026-08-11 14:21:00	2026-08-11 14:36:00	2026-08-11 14:39:00	2026-08-11 14:46:00	2026-08-11	128
129	A129	29	3	1	completed	2026-08-11 14:24:00	2026-08-11 14:39:00	2026-08-11 14:42:00	2026-08-11 14:49:00	2026-08-11	129
130	A130	30	4	2	completed	2026-08-11 14:27:00	2026-08-11 14:42:00	2026-08-11 14:45:00	2026-08-11 14:52:00	2026-08-11	130
131	A131	31	5	1	completed	2026-08-11 14:30:00	2026-08-11 14:45:00	2026-08-11 14:48:00	2026-08-11 14:55:00	2026-08-11	131
132	A132	32	6	1	completed	2026-08-11 14:33:00	2026-08-11 14:48:00	2026-08-11 14:51:00	2026-08-11 14:58:00	2026-08-11	132
133	A133	33	1	1	completed	2026-08-11 14:36:00	2026-08-11 14:51:00	2026-08-11 14:54:00	2026-08-11 15:01:00	2026-08-11	133
134	A134	34	2	1	completed	2026-08-11 14:39:00	2026-08-11 14:54:00	2026-08-11 14:57:00	2026-08-11 15:04:00	2026-08-11	134
135	A135	35	3	1	completed	2026-08-11 14:42:00	2026-08-11 14:57:00	2026-08-11 15:00:00	2026-08-11 15:07:00	2026-08-11	135
136	A136	36	4	1	completed	2026-08-11 14:45:00	2026-08-11 15:00:00	2026-08-11 15:03:00	2026-08-11 15:10:00	2026-08-11	136
137	A137	37	5	1	completed	2026-08-11 14:48:00	2026-08-11 15:03:00	2026-08-11 15:06:00	2026-08-11 15:13:00	2026-08-11	137
138	A138	38	6	1	completed	2026-08-11 14:51:00	2026-08-11 15:06:00	2026-08-11 15:09:00	2026-08-11 15:16:00	2026-08-11	138
139	A139	39	1	1	completed	2026-08-11 14:54:00	2026-08-11 15:09:00	2026-08-11 15:12:00	2026-08-11 15:19:00	2026-08-11	139
140	A140	40	2	2	completed	2026-08-11 14:57:00	2026-08-11 15:12:00	2026-08-11 15:15:00	2026-08-11 15:22:00	2026-08-11	140
141	A141	41	3	1	completed	2026-08-11 15:00:00	2026-08-11 15:15:00	2026-08-11 15:18:00	2026-08-11 15:25:00	2026-08-11	141
142	A142	42	4	1	completed	2026-08-11 15:03:00	2026-08-11 15:18:00	2026-08-11 15:21:00	2026-08-11 15:28:00	2026-08-11	142
143	A143	43	5	1	completed	2026-08-11 15:06:00	2026-08-11 15:21:00	2026-08-11 15:24:00	2026-08-11 15:31:00	2026-08-11	143
144	A144	44	6	1	completed	2026-08-11 15:09:00	2026-08-11 15:24:00	2026-08-11 15:27:00	2026-08-11 15:34:00	2026-08-11	144
145	A145	45	1	1	completed	2026-08-11 15:12:00	2026-08-11 15:27:00	2026-08-11 15:30:00	2026-08-11 15:37:00	2026-08-11	145
146	A146	46	2	1	completed	2026-08-11 15:15:00	2026-08-11 15:30:00	2026-08-11 15:33:00	2026-08-11 15:40:00	2026-08-11	146
147	A147	47	3	1	completed	2026-08-11 15:18:00	2026-08-11 15:33:00	2026-08-11 15:36:00	2026-08-11 15:43:00	2026-08-11	147
148	A148	48	4	1	completed	2026-08-11 15:21:00	2026-08-11 15:36:00	2026-08-11 15:39:00	2026-08-11 15:46:00	2026-08-11	148
149	A149	49	5	1	completed	2026-08-11 15:24:00	2026-08-11 15:39:00	2026-08-11 15:42:00	2026-08-11 15:49:00	2026-08-11	149
150	A150	50	6	2	completed	2026-08-11 15:27:00	2026-08-11 15:42:00	2026-08-11 15:45:00	2026-08-11 15:52:00	2026-08-11	150
151	A151	51	1	1	skipped	2026-08-11 15:30:00	2026-08-11 15:45:00	\N	\N	2026-08-11	151
152	A152	52	2	1	skipped	2026-08-11 15:33:00	2026-08-11 15:48:00	\N	\N	2026-08-11	152
153	A153	53	3	1	skipped	2026-08-11 15:36:00	2026-08-11 15:51:00	\N	\N	2026-08-11	153
154	A154	54	4	1	skipped	2026-08-11 15:39:00	2026-08-11 15:54:00	\N	\N	2026-08-11	154
155	A155	55	5	1	skipped	2026-08-11 15:42:00	2026-08-11 15:57:00	\N	\N	2026-08-11	155
156	A156	56	6	1	skipped	2026-08-11 15:45:00	2026-08-11 16:00:00	\N	\N	2026-08-11	156
157	A157	57	1	1	skipped	2026-08-11 15:48:00	2026-08-11 16:03:00	\N	\N	2026-08-11	157
158	A158	58	2	1	skipped	2026-08-11 15:51:00	2026-08-11 16:06:00	\N	\N	2026-08-11	158
159	A159	59	3	1	skipped	2026-08-11 15:54:00	2026-08-11 16:09:00	\N	\N	2026-08-11	159
160	A160	60	4	2	skipped	2026-08-11 15:57:00	2026-08-11 16:12:00	\N	\N	2026-08-11	160
161	A161	61	5	1	skipped	2026-08-11 16:00:00	2026-08-11 16:15:00	\N	\N	2026-08-11	161
162	A162	62	6	1	skipped	2026-08-11 16:03:00	2026-08-11 16:18:00	\N	\N	2026-08-11	162
163	A163	63	1	1	skipped	2026-08-11 16:06:00	2026-08-11 16:21:00	\N	\N	2026-08-11	163
164	A164	64	2	1	skipped	2026-08-11 16:09:00	2026-08-11 16:24:00	\N	\N	2026-08-11	164
165	A165	65	3	1	skipped	2026-08-11 16:12:00	2026-08-11 16:27:00	\N	\N	2026-08-11	165
166	A166	66	4	1	skipped	2026-08-11 16:15:00	2026-08-11 16:30:00	\N	\N	2026-08-11	166
167	A167	67	5	1	skipped	2026-08-11 16:18:00	2026-08-11 16:33:00	\N	\N	2026-08-11	167
168	A168	68	6	1	skipped	2026-08-11 16:21:00	2026-08-11 16:36:00	\N	\N	2026-08-11	168
169	A169	69	1	1	skipped	2026-08-11 16:24:00	2026-08-11 16:39:00	\N	\N	2026-08-11	169
170	A170	70	2	2	skipped	2026-08-11 16:27:00	2026-08-11 16:42:00	\N	\N	2026-08-11	170
171	A171	71	3	1	cancelled	2026-08-11 16:30:00	\N	\N	\N	2026-08-11	171
172	A172	72	4	1	cancelled	2026-08-11 16:33:00	\N	\N	\N	2026-08-11	172
173	A173	73	5	1	cancelled	2026-08-11 16:36:00	\N	\N	\N	2026-08-11	173
174	A174	74	6	1	cancelled	2026-08-11 16:39:00	\N	\N	\N	2026-08-11	174
175	A175	75	1	1	cancelled	2026-08-11 16:42:00	\N	\N	\N	2026-08-11	175
176	A176	76	2	1	cancelled	2026-08-11 16:45:00	\N	\N	\N	2026-08-11	176
177	A177	77	3	1	cancelled	2026-08-11 16:48:00	\N	\N	\N	2026-08-11	177
178	A178	78	4	1	cancelled	2026-08-11 16:51:00	\N	\N	\N	2026-08-11	178
179	A179	79	5	1	cancelled	2026-08-11 16:54:00	\N	\N	\N	2026-08-11	179
180	A180	80	6	2	cancelled	2026-08-11 16:57:00	\N	\N	\N	2026-08-11	180
181	A181	81	1	1	cancelled	2026-08-11 17:00:00	\N	\N	\N	2026-08-11	181
182	A182	82	2	1	cancelled	2026-08-11 17:03:00	\N	\N	\N	2026-08-11	182
183	A183	83	3	1	cancelled	2026-08-11 17:06:00	\N	\N	\N	2026-08-11	183
184	A184	84	4	1	cancelled	2026-08-11 17:09:00	\N	\N	\N	2026-08-11	184
185	A185	85	5	1	cancelled	2026-08-11 17:12:00	\N	\N	\N	2026-08-11	185
196	A196	96	4	1	skipped	2026-08-11 17:45:00	2026-08-19 02:14:26.93069	\N	\N	2026-08-11	196
197	A197	97	5	1	completed	2026-08-11 17:48:00	2026-08-19 03:57:38.014221	2026-08-19 03:57:40.604597	2026-08-19 03:57:41.40391	2026-08-11	197
198	A198	98	6	1	completed	2026-08-11 17:51:00	2026-08-19 04:02:10.288624	2026-08-19 04:03:55.930004	2026-08-19 04:03:57.201847	2026-08-11	198
199	A199	99	1	1	completed	2026-08-11 17:54:00	2026-08-19 04:02:10.306642	2026-08-19 04:03:46.441901	2026-08-19 04:03:47.793785	2026-08-11	199
200	A200	100	2	2	completed	2026-08-11 17:57:00	2026-08-19 02:13:19.813111	2026-08-19 02:13:54.270155	2026-08-19 02:14:26.891015	2026-08-11	200
201	A201	101	1	1	completed	2026-08-19 02:04:03.494711	2026-08-19 04:02:10.315887	2026-08-19 04:03:50.70551	2026-08-19 04:03:51.665163	2026-08-19	1
202	A202	102	3	1	completed	2026-08-19 02:19:43.231483	2026-08-19 04:02:10.325724	2026-08-19 04:04:12.634658	2026-08-19 04:04:13.385449	2026-08-19	2
203	A203	103	6	1	completed	2026-08-19 02:19:53.526964	2026-08-19 04:02:10.336132	2026-08-19 04:04:02.089892	2026-08-19 04:04:02.993538	2026-08-19	3
204	A204	104	6	1	completed	2026-08-19 02:20:11.742495	2026-08-19 04:04:07.306198	2026-08-19 04:04:58.769583	2026-08-19 04:04:59.776986	2026-08-19	4
205	A205	105	5	1	completed	2026-08-19 02:20:20.407763	2026-08-19 04:04:16.713445	2026-08-19 04:06:15.976689	2026-08-19 04:06:16.768562	2026-08-19	5
206	A206	1	1	1	completed	2026-08-19 02:31:43.192489	2026-08-19 04:04:24.001156	2026-08-19 04:06:24.104504	2026-08-19 04:06:24.801218	2026-08-19	6
207	A207	106	6	2	completed	2026-08-19 02:32:43.727658	2026-08-19 03:35:13.756909	2026-08-19 03:35:20.10906	2026-08-19 03:35:22.756681	2026-08-19	7
208	A208	107	4	2	completed	2026-08-19 02:33:21.941377	2026-08-19 03:36:43.173982	2026-08-19 03:36:48.611747	2026-08-19 03:36:54.988528	2026-08-19	8
209	A209	108	5	1	completed	2026-08-19 02:34:52.72025	2026-08-19 04:04:33.129308	2026-08-19 04:04:42.18597	2026-08-19 04:04:47.969072	2026-08-19	9
210	A210	109	5	1	completed	2026-08-19 02:38:46.995597	2026-08-19 04:04:37.455948	2026-08-19 04:04:51.096757	2026-08-19 04:06:04.704753	2026-08-19	10
211	A211	110	3	1	completed	2026-08-19 02:39:07.70328	2026-08-19 04:04:56.480404	2026-08-19 04:06:03.616775	2026-08-19 04:06:32.792368	2026-08-19	11
212	A212	111	2	1	completed	2026-08-19 02:39:53.023815	2026-08-19 04:05:05.904881	2026-08-19 04:06:09.6648	2026-08-19 04:06:10.320097	2026-08-19	12
213	A213	112	1	1	completed	2026-08-19 02:42:36.040385	2026-08-19 04:06:13.760708	2026-08-19 04:06:44.816635	2026-08-19 04:06:45.424438	2026-08-19	13
214	A214	113	3	1	completed	2026-08-19 03:29:45.36128	2026-08-19 04:06:21.31233	2026-08-19 04:12:36.734219	2026-08-19 04:12:37.398229	2026-08-19	14
215	A215	114	1	1	completed	2026-08-19 03:36:28.255899	2026-08-19 04:06:29.127457	2026-08-19 04:12:43.741754	2026-08-19 04:12:53.894116	2026-08-19	15
216	A216	115	1	1	completed	2026-08-19 04:05:15.809402	2026-08-19 04:06:35.880061	2026-08-19 04:12:44.735234	2026-08-19 04:12:51.846233	2026-08-19	16
217	A217	116	5	1	completed	2026-08-19 04:05:34.969731	2026-08-19 04:06:41.064325	2026-08-19 04:12:45.797633	2026-08-19 04:12:52.766298	2026-08-19	17
218	A218	117	6	2	completed	2026-08-19 04:05:53.261817	2026-08-19 04:06:06.808434	2026-08-19 04:06:37.416469	2026-08-19 04:06:38.168388	2026-08-19	18
219	A219	118	5	1	skipped	2026-08-19 04:07:30.480641	2026-08-19 04:07:38.456206	\N	\N	2026-08-19	19
220	A220	1	1	1	completed	2026-08-19 04:10:44.744374	2026-08-19 04:10:44.840752	2026-08-19 04:12:32.438411	2026-08-19 04:12:34.05498	2026-08-19	20
221	A221	119	1	1	completed	2026-08-19 04:11:42.72262	2026-08-19 04:12:35.470489	2026-08-19 04:12:47.902176	2026-08-19 04:12:50.310306	2026-08-19	21
222	A222	120	3	1	completed	2026-08-19 04:12:00.383685	2026-08-19 04:12:41.982139	2026-08-19 04:12:48.76634	2026-08-19 04:18:09.004308	2026-08-19	22
223	A223	121	2	1	completed	2026-08-19 04:12:22.947046	2026-08-19 04:12:55.623008	2026-08-19 04:18:47.947861	2026-08-19 04:18:48.779858	2026-08-19	23
224	A224	122	5	1	completed	2026-08-19 04:17:57.084441	2026-08-19 04:18:10.092257	2026-08-19 05:09:28.855885	2026-08-19 05:09:29.672438	2026-08-19	24
268	A001	166	1	1	completed	2026-08-21 01:18:13.620937	2026-08-21 02:14:29.582202	2026-08-21 02:14:30.198691	2026-08-21 02:14:30.934642	2026-08-21	1
231	A031	129	5	1	completed	2026-08-19 05:10:10.087504	2026-08-19 05:11:15.599131	2026-08-19 05:12:05.520001	2026-08-19 05:12:16.574792	2026-08-19	31
274	A007	172	3	1	completed	2026-08-21 02:19:43.75779	2026-08-21 02:19:53.707375	2026-08-21 02:19:55.429196	2026-08-21 02:19:56.605323	2026-08-21	7
246	A046	144	3	1	completed	2026-08-19 10:34:02.335612	2026-08-19 10:35:15.296192	2026-08-19 10:35:21.560014	2026-08-19 10:35:24.791463	2026-08-19	46
299	A004	197	2	1	completed	2026-08-22 01:03:31.733787	2026-08-22 01:07:54.005032	2026-08-22 01:07:57.045674	2026-08-22 01:07:57.629624	2026-08-22	4
251	A005	149	4	2	completed	2026-08-20 08:55:14.306292	2026-08-20 08:55:21.775603	2026-08-20 08:55:24.232575	2026-08-20 08:55:25.465288	2026-08-20	5
301	A006	199	6	2	completed	2026-08-22 01:03:46.732488	2026-08-22 01:07:51.718451	2026-08-22 01:08:00.1982	2026-08-22 01:08:00.773637	2026-08-22	6
291	A024	189	4	2	skipped	2026-08-21 02:43:26.304315	2026-08-21 02:53:30.606734	\N	\N	2026-08-21	24
289	A022	187	6	2	skipped	2026-08-21 02:43:14.690168	2026-08-21 02:53:29.464407	\N	\N	2026-08-21	22
302	A007	200	6	2	completed	2026-08-22 01:04:03.949488	2026-08-22 01:07:52.517773	2026-08-22 01:08:01.693668	2026-08-22 01:08:02.229773	2026-08-22	7
292	A025	190	1	1	skipped	2026-08-21 02:43:31.562025	2026-08-21 02:53:43.719372	\N	\N	2026-08-21	25
290	A023	188	1	1	skipped	2026-08-21 02:43:20.714841	2026-08-21 02:53:41.559948	\N	\N	2026-08-21	23
300	A005	198	3	1	completed	2026-08-22 01:03:40.31876	2026-08-22 01:08:02.884706	2026-08-22 01:08:04.797757	2026-08-22 01:08:05.494563	2026-08-22	5
187	A187	87	1	1	cancelled	2026-08-11 17:18:00	\N	\N	\N	2026-08-11	187
188	A188	88	2	1	cancelled	2026-08-11 17:21:00	\N	\N	\N	2026-08-11	188
189	A189	89	3	1	cancelled	2026-08-11 17:24:00	\N	\N	\N	2026-08-11	189
190	A190	90	4	2	cancelled	2026-08-11 17:27:00	\N	\N	\N	2026-08-11	190
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (user_id, full_name, username, password_hash, role_id, phone_number, email, status, created_at) FROM stdin;
2	Seth Waweru	seth.admin	scrypt$2155ed6d8490eee43f17344022b5f4d0$1ec099446cbfae208d722056897132624a5899c05ee330a1b0e5c12d46a04330ace0a9d97d84b44fe0d6b9ea12ba47a05f66e0305685636c45f2322b411d9c00	1	0711000002	seth@qms.local	active	2026-08-10 12:23:57.009331
1	System Administrator	admin	scrypt$2155ed6d8490eee43f17344022b5f4d0$1ec099446cbfae208d722056897132624a5899c05ee330a1b0e5c12d46a04330ace0a9d97d84b44fe0d6b9ea12ba47a05f66e0305685636c45f2322b411d9c00	1	0711000001	admin@qms.local	active	2026-08-10 12:23:57.009331
8	Jane Njeri	jane.staff	scrypt$ea084ae18dd0f8b71c140e136f300369$e901668eb23341ecf607983bf569bb25dea7e06876636998130304631ab4b895478dc493c01c733a46fadd5e4df73e2091032c6b4d2319d0e75841dd2a09ad3f	2	0711000008	jane@qms.local	active	2026-08-10 12:23:57.009331
7	Brian Mwangi	brian.staff	scrypt$ea084ae18dd0f8b71c140e136f300369$e901668eb23341ecf607983bf569bb25dea7e06876636998130304631ab4b895478dc493c01c733a46fadd5e4df73e2091032c6b4d2319d0e75841dd2a09ad3f	2	0711000007	brian@qms.local	active	2026-08-10 12:23:57.009331
6	Grace Akinyi	grace.staff	scrypt$ea084ae18dd0f8b71c140e136f300369$e901668eb23341ecf607983bf569bb25dea7e06876636998130304631ab4b895478dc493c01c733a46fadd5e4df73e2091032c6b4d2319d0e75841dd2a09ad3f	2	0711000006	grace@qms.local	active	2026-08-10 12:23:57.009331
5	Peter Otieno	peter.staff	scrypt$ea084ae18dd0f8b71c140e136f300369$e901668eb23341ecf607983bf569bb25dea7e06876636998130304631ab4b895478dc493c01c733a46fadd5e4df73e2091032c6b4d2319d0e75841dd2a09ad3f	2	0711000005	peter@qms.local	active	2026-08-10 12:23:57.009331
4	John Kamau	john.staff	scrypt$ea084ae18dd0f8b71c140e136f300369$e901668eb23341ecf607983bf569bb25dea7e06876636998130304631ab4b895478dc493c01c733a46fadd5e4df73e2091032c6b4d2319d0e75841dd2a09ad3f	2	0711000004	john@qms.local	active	2026-08-10 12:23:57.009331
3	Mary Wanjiku	mary.staff	scrypt$ea084ae18dd0f8b71c140e136f300369$e901668eb23341ecf607983bf569bb25dea7e06876636998130304631ab4b895478dc493c01c733a46fadd5e4df73e2091032c6b4d2319d0e75841dd2a09ad3f	2	0711000003	mary@qms.local	active	2026-08-10 12:23:57.009331
11	James Maina	james.staff	scrypt$7de40406847883bdbf8148c7e123a789$7c84d8c0c6fdb18ee35414d6c7d10c2bedc3a7f3ea461c49362399ac57319977961f35c5d2b07536938e2052348d35fd91535b988da72aa14112afae05dc017c	2	0711000010	james.staff@qms.local	active	2026-08-19 04:19:45.584746
12	Seth Waigwa Waweru	Seth	scrypt$008154ff4b786505539cc1e9c9061106$c346c485b71e30da8f246264f63603b818f160006d8581a4134880101e527f64d2092612dbb01d3542d8e4bc40dbd69926da37a0c5fa8bfcf39280ab4a26348f	2	0715620230	waweruseth10@gmail.com	active	2026-08-19 04:21:45.614314
\.


--
-- Name: counters_counter_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.counters_counter_id_seq', 5, true);


--
-- Name: customers_customer_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.customers_customer_id_seq', 204, true);


--
-- Name: feedback_feedback_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.feedback_feedback_id_seq', 63, true);


--
-- Name: notifications_notification_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.notifications_notification_id_seq', 266, true);


--
-- Name: queue_events_event_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.queue_events_event_id_seq', 651, true);


--
-- Name: roles_role_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.roles_role_id_seq', 2, true);


--
-- Name: service_records_service_record_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.service_records_service_record_id_seq', 261, true);


--
-- Name: services_service_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.services_service_id_seq', 6, true);


--
-- Name: tickets_ticket_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.tickets_ticket_id_seq', 306, true);


--
-- Name: users_user_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_user_id_seq', 12, true);


--
-- Name: counter_services counter_services_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.counter_services
    ADD CONSTRAINT counter_services_pkey PRIMARY KEY (counter_id, service_id);


--
-- Name: counters counters_counter_number_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.counters
    ADD CONSTRAINT counters_counter_number_key UNIQUE (counter_number);


--
-- Name: counters counters_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.counters
    ADD CONSTRAINT counters_pkey PRIMARY KEY (counter_id);


--
-- Name: customers customers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_pkey PRIMARY KEY (customer_id);


--
-- Name: feedback feedback_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.feedback
    ADD CONSTRAINT feedback_pkey PRIMARY KEY (feedback_id);


--
-- Name: feedback feedback_ticket_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.feedback
    ADD CONSTRAINT feedback_ticket_id_key UNIQUE (ticket_id);


--
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (notification_id);


--
-- Name: queue_events queue_events_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.queue_events
    ADD CONSTRAINT queue_events_pkey PRIMARY KEY (event_id);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (role_id);


--
-- Name: roles roles_role_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_role_name_key UNIQUE (role_name);


--
-- Name: service_records service_records_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_records
    ADD CONSTRAINT service_records_pkey PRIMARY KEY (service_record_id);


--
-- Name: service_records service_records_ticket_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_records
    ADD CONSTRAINT service_records_ticket_id_key UNIQUE (ticket_id);


--
-- Name: services services_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.services
    ADD CONSTRAINT services_pkey PRIMARY KEY (service_id);


--
-- Name: services services_service_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.services
    ADD CONSTRAINT services_service_name_key UNIQUE (service_name);


--
-- Name: system_settings system_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_settings
    ADD CONSTRAINT system_settings_pkey PRIMARY KEY (setting_key);


--
-- Name: tickets tickets_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tickets
    ADD CONSTRAINT tickets_pkey PRIMARY KEY (ticket_id);


--
-- Name: tickets uq_tickets_daily_number; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tickets
    ADD CONSTRAINT uq_tickets_daily_number UNIQUE (business_date, display_number);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);


--
-- Name: users users_username_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_username_key UNIQUE (username);


--
-- Name: idx_counter_services_service; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_counter_services_service ON public.counter_services USING btree (service_id, status);


--
-- Name: idx_notifications_ticket_read; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_notifications_ticket_read ON public.notifications USING btree (ticket_id, is_read);


--
-- Name: idx_queue_events_ticket_time; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_queue_events_ticket_time ON public.queue_events USING btree (ticket_id, event_time DESC);


--
-- Name: idx_queue_events_user_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_queue_events_user_id ON public.queue_events USING btree (user_id);


--
-- Name: idx_service_records_counter_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_service_records_counter_id ON public.service_records USING btree (counter_id);


--
-- Name: idx_service_records_staff_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_service_records_staff_id ON public.service_records USING btree (staff_id);


--
-- Name: idx_tickets_business_date; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_tickets_business_date ON public.tickets USING btree (business_date, display_number);


--
-- Name: idx_tickets_completed_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_tickets_completed_at ON public.tickets USING btree (completed_at DESC) WHERE ((status)::text = 'completed'::text);


--
-- Name: idx_tickets_customer_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_tickets_customer_id ON public.tickets USING btree (customer_id);


--
-- Name: idx_tickets_service_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_tickets_service_id ON public.tickets USING btree (service_id);


--
-- Name: idx_tickets_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_tickets_status ON public.tickets USING btree (status);


--
-- Name: idx_tickets_waiting_order; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_tickets_waiting_order ON public.tickets USING btree (priority DESC, issued_at) WHERE ((status)::text = 'waiting'::text);


--
-- Name: counter_services counter_services_counter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.counter_services
    ADD CONSTRAINT counter_services_counter_id_fkey FOREIGN KEY (counter_id) REFERENCES public.counters(counter_id) ON DELETE CASCADE;


--
-- Name: counter_services counter_services_service_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.counter_services
    ADD CONSTRAINT counter_services_service_id_fkey FOREIGN KEY (service_id) REFERENCES public.services(service_id) ON DELETE CASCADE;


--
-- Name: feedback feedback_ticket_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.feedback
    ADD CONSTRAINT feedback_ticket_id_fkey FOREIGN KEY (ticket_id) REFERENCES public.tickets(ticket_id);


--
-- Name: users fk_users_role; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES public.roles(role_id);


--
-- Name: notifications notifications_ticket_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_ticket_id_fkey FOREIGN KEY (ticket_id) REFERENCES public.tickets(ticket_id);


--
-- Name: queue_events queue_events_ticket_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.queue_events
    ADD CONSTRAINT queue_events_ticket_id_fkey FOREIGN KEY (ticket_id) REFERENCES public.tickets(ticket_id);


--
-- Name: queue_events queue_events_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.queue_events
    ADD CONSTRAINT queue_events_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id);


--
-- Name: service_records service_records_counter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_records
    ADD CONSTRAINT service_records_counter_id_fkey FOREIGN KEY (counter_id) REFERENCES public.counters(counter_id);


--
-- Name: service_records service_records_staff_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_records
    ADD CONSTRAINT service_records_staff_id_fkey FOREIGN KEY (staff_id) REFERENCES public.users(user_id);


--
-- Name: service_records service_records_ticket_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_records
    ADD CONSTRAINT service_records_ticket_id_fkey FOREIGN KEY (ticket_id) REFERENCES public.tickets(ticket_id);


--
-- Name: tickets tickets_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tickets
    ADD CONSTRAINT tickets_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.customers(customer_id);


--
-- Name: tickets tickets_service_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tickets
    ADD CONSTRAINT tickets_service_id_fkey FOREIGN KEY (service_id) REFERENCES public.services(service_id);


--
-- PostgreSQL database dump complete
--

\unrestrict RHYC8GNcqDyQIFVp5gK2BLpfvoMyqzVrZdeDwwkUdxaV0xHhHeMugA653LyboKl

