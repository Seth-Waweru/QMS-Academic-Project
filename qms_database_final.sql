--
-- PostgreSQL database dump
--

\restrict HVYWb8f2aY9iZ1Cpc4egDOHFRf32MLeZcLkZWVLvWFYn5sg6cwjloq2Laagbd7d

-- Dumped from database version 18.1
-- Dumped by pg_dump version 18.1

-- Started on 2026-08-19 16:50:32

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
-- TOC entry 228 (class 1259 OID 16900)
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
-- TOC entry 224 (class 1259 OID 16868)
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
-- TOC entry 234 (class 1259 OID 16974)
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
-- TOC entry 226 (class 1259 OID 16879)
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
-- TOC entry 230 (class 1259 OID 16918)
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
-- TOC entry 222 (class 1259 OID 16843)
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
-- TOC entry 240 (class 1259 OID 17067)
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
-- TOC entry 243 (class 1259 OID 17083)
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
-- TOC entry 227 (class 1259 OID 16899)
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
-- TOC entry 5161 (class 0 OID 0)
-- Dependencies: 227
-- Name: counters_counter_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.counters_counter_id_seq OWNED BY public.counters.counter_id;


--
-- TOC entry 223 (class 1259 OID 16867)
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
-- TOC entry 5162 (class 0 OID 0)
-- Dependencies: 223
-- Name: customers_customer_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.customers_customer_id_seq OWNED BY public.customers.customer_id;


--
-- TOC entry 241 (class 1259 OID 17072)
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
-- TOC entry 238 (class 1259 OID 17030)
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
-- TOC entry 237 (class 1259 OID 17029)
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
-- TOC entry 5163 (class 0 OID 0)
-- Dependencies: 237
-- Name: feedback_feedback_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.feedback_feedback_id_seq OWNED BY public.feedback.feedback_id;


--
-- TOC entry 236 (class 1259 OID 17007)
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
-- TOC entry 235 (class 1259 OID 17006)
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
-- TOC entry 5164 (class 0 OID 0)
-- Dependencies: 235
-- Name: notifications_notification_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.notifications_notification_id_seq OWNED BY public.notifications.notification_id;


--
-- TOC entry 232 (class 1259 OID 16949)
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
-- TOC entry 231 (class 1259 OID 16948)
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
-- TOC entry 5165 (class 0 OID 0)
-- Dependencies: 231
-- Name: queue_events_event_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.queue_events_event_id_seq OWNED BY public.queue_events.event_id;


--
-- TOC entry 220 (class 1259 OID 16830)
-- Name: roles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.roles (
    role_id integer NOT NULL,
    role_name character varying(50) NOT NULL,
    description text
);


ALTER TABLE public.roles OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 16829)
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
-- TOC entry 5166 (class 0 OID 0)
-- Dependencies: 219
-- Name: roles_role_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.roles_role_id_seq OWNED BY public.roles.role_id;


--
-- TOC entry 242 (class 1259 OID 17076)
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
-- TOC entry 233 (class 1259 OID 16973)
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
-- TOC entry 5167 (class 0 OID 0)
-- Dependencies: 233
-- Name: service_records_service_record_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.service_records_service_record_id_seq OWNED BY public.service_records.service_record_id;


--
-- TOC entry 225 (class 1259 OID 16878)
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
-- TOC entry 5168 (class 0 OID 0)
-- Dependencies: 225
-- Name: services_service_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.services_service_id_seq OWNED BY public.services.service_id;


--
-- TOC entry 244 (class 1259 OID 17105)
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
-- TOC entry 229 (class 1259 OID 16917)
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
-- TOC entry 5169 (class 0 OID 0)
-- Dependencies: 229
-- Name: tickets_ticket_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.tickets_ticket_id_seq OWNED BY public.tickets.ticket_id;


--
-- TOC entry 221 (class 1259 OID 16842)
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
-- TOC entry 5170 (class 0 OID 0)
-- Dependencies: 221
-- Name: users_user_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.users_user_id_seq OWNED BY public.users.user_id;


--
-- TOC entry 239 (class 1259 OID 17062)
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
-- TOC entry 4888 (class 2604 OID 16903)
-- Name: counters counter_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.counters ALTER COLUMN counter_id SET DEFAULT nextval('public.counters_counter_id_seq'::regclass);


--
-- TOC entry 4882 (class 2604 OID 16871)
-- Name: customers customer_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customers ALTER COLUMN customer_id SET DEFAULT nextval('public.customers_customer_id_seq'::regclass);


--
-- TOC entry 4903 (class 2604 OID 17033)
-- Name: feedback feedback_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.feedback ALTER COLUMN feedback_id SET DEFAULT nextval('public.feedback_feedback_id_seq'::regclass);


--
-- TOC entry 4900 (class 2604 OID 17010)
-- Name: notifications notification_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications ALTER COLUMN notification_id SET DEFAULT nextval('public.notifications_notification_id_seq'::regclass);


--
-- TOC entry 4896 (class 2604 OID 16952)
-- Name: queue_events event_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.queue_events ALTER COLUMN event_id SET DEFAULT nextval('public.queue_events_event_id_seq'::regclass);


--
-- TOC entry 4878 (class 2604 OID 16833)
-- Name: roles role_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles ALTER COLUMN role_id SET DEFAULT nextval('public.roles_role_id_seq'::regclass);


--
-- TOC entry 4898 (class 2604 OID 16977)
-- Name: service_records service_record_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_records ALTER COLUMN service_record_id SET DEFAULT nextval('public.service_records_service_record_id_seq'::regclass);


--
-- TOC entry 4884 (class 2604 OID 16882)
-- Name: services service_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.services ALTER COLUMN service_id SET DEFAULT nextval('public.services_service_id_seq'::regclass);


--
-- TOC entry 4891 (class 2604 OID 16921)
-- Name: tickets ticket_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tickets ALTER COLUMN ticket_id SET DEFAULT nextval('public.tickets_ticket_id_seq'::regclass);


--
-- TOC entry 4879 (class 2604 OID 16846)
-- Name: users user_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users ALTER COLUMN user_id SET DEFAULT nextval('public.users_user_id_seq'::regclass);


--
-- TOC entry 5154 (class 0 OID 17083)
-- Dependencies: 243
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
\.


--
-- TOC entry 5143 (class 0 OID 16900)
-- Dependencies: 228
-- Data for Name: counters; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.counters (counter_id, counter_number, counter_name, status, created_at) FROM stdin;
5	5	General Services Counter	busy	2026-08-10 12:25:09.041226
4	4	Loans Counter	available	2026-08-10 12:25:09.041226
3	3	Cash Services Counter	available	2026-08-10 12:25:09.041226
2	2	Account Services Counter	busy	2026-08-10 12:25:09.041226
1	1	Customer Support Counter	busy	2026-08-10 12:25:09.041226
\.


--
-- TOC entry 5139 (class 0 OID 16868)
-- Dependencies: 224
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
\.


--
-- TOC entry 5153 (class 0 OID 17030)
-- Dependencies: 238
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
\.


--
-- TOC entry 5151 (class 0 OID 17007)
-- Dependencies: 236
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
\.


--
-- TOC entry 5147 (class 0 OID 16949)
-- Dependencies: 232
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
\.


--
-- TOC entry 5135 (class 0 OID 16830)
-- Dependencies: 220
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.roles (role_id, role_name, description) FROM stdin;
1	Administrator	Manages the Queue Management System and system settings
2	Staff	Serves customers and manages queue tickets
\.


--
-- TOC entry 5149 (class 0 OID 16974)
-- Dependencies: 234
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
193	242	1	4	2026-08-19 05:24:33.489539	\N	\N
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
192	233	2	12	2026-08-19 05:24:32.395911	\N	\N
188	236	5	11	2026-08-19 05:12:14.695172	\N	\N
191	241	4	3	2026-08-19 05:12:10.999667	2026-08-19 05:12:11.759879	\N
187	231	2	12	2026-08-19 05:12:05.520001	2026-08-19 05:12:16.574792	\N
189	238	1	5	2026-08-19 05:12:17.567075	2026-08-19 05:12:17.975388	\N
190	235	3	8	2026-08-19 05:12:21.33522	2026-08-19 05:12:22.311428	\N
\.


--
-- TOC entry 5141 (class 0 OID 16879)
-- Dependencies: 226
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
-- TOC entry 5155 (class 0 OID 17105)
-- Dependencies: 244
-- Data for Name: system_settings; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_settings (setting_key, setting_value, data_type, description, updated_at) FROM stdin;
organisation_name	QueueFlow Bank	text	Name printed on tickets and reports	2026-08-19 04:54:17.005072
ticket_prefix	A	text	Prefix used for daily ticket numbers	2026-08-19 04:54:17.005072
default_service_minutes	10	integer	Expected minutes per customer	2026-08-19 04:54:17.005072
recall_seconds	30	integer	Seconds before a called ticket can be recalled	2026-08-19 04:54:17.005072
max_recall_attempts	2	integer	Recalls allowed before no-show	2026-08-19 04:54:17.005072
display_refresh_seconds	5	integer	Fallback display refresh period	2026-08-19 04:54:17.005072
opening_time	08:00	time	Daily opening time	2026-08-19 04:54:17.005072
closing_time	17:00	time	Daily closing time	2026-08-19 04:54:17.005072
priority_enabled	true	boolean	Whether priority affects queue order	2026-08-19 04:54:17.005072
\.


--
-- TOC entry 5145 (class 0 OID 16918)
-- Dependencies: 230
-- Data for Name: tickets; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tickets (ticket_id, ticket_number, customer_id, service_id, priority, status, issued_at, called_at, service_started_at, completed_at, business_date, display_number) FROM stdin;
227	A027	125	6	2	completed	2026-08-19 05:05:06.684474	2026-08-19 05:09:08.09717	2026-08-19 05:09:09.633461	2026-08-19 05:09:32.935634	2026-08-19	27
226	A026	124	3	1	completed	2026-08-19 05:04:41.76477	2026-08-19 05:09:33.630699	2026-08-19 05:09:34.816379	2026-08-19 05:09:35.744954	2026-08-19	26
225	A025	123	3	1	completed	2026-08-19 05:04:25.390847	2026-08-19 05:09:20.080442	2026-08-19 05:09:21.536171	2026-08-19 05:09:49.232615	2026-08-19	25
240	A040	138	5	1	waiting	2026-08-19 05:11:40.544274	\N	\N	\N	2026-08-19	40
241	A041	139	4	2	completed	2026-08-19 05:11:46.352055	2026-08-19 05:12:09.678941	2026-08-19 05:12:10.999667	2026-08-19 05:12:11.759879	2026-08-19	41
242	A042	140	6	2	called	2026-08-19 05:11:53.648618	2026-08-19 05:24:33.489539	\N	\N	2026-08-19	42
228	A028	126	5	1	skipped	2026-08-19 05:06:25.877791	2026-08-19 05:09:11.870827	\N	\N	2026-08-19	28
230	A030	128	1	1	completed	2026-08-19 05:08:33.055794	2026-08-19 05:09:22.647668	2026-08-19 05:09:23.568601	2026-08-19 05:09:46.368237	2026-08-19	30
229	A029	127	3	1	completed	2026-08-19 05:07:58.695765	2026-08-19 05:09:36.392471	2026-08-19 05:09:55.50337	2026-08-19 05:09:56.280131	2026-08-19	29
232	A032	130	1	1	waiting	2026-08-19 05:10:20.51412	\N	\N	\N	2026-08-19	32
234	A034	132	1	1	waiting	2026-08-19 05:10:35.710321	\N	\N	\N	2026-08-19	34
237	A037	135	1	1	waiting	2026-08-19 05:10:56.198003	\N	\N	\N	2026-08-19	37
239	A039	137	5	1	waiting	2026-08-19 05:11:09.214642	\N	\N	\N	2026-08-19	39
236	A036	134	6	2	serving	2026-08-19 05:10:49.290221	2026-08-19 05:11:17.190293	2026-08-19 05:12:14.695172	\N	2026-08-19	36
238	A038	136	6	2	completed	2026-08-19 05:11:03.142343	2026-08-19 05:11:25.374392	2026-08-19 05:12:17.567075	2026-08-19 05:12:17.975388	2026-08-19	38
235	A035	133	3	1	completed	2026-08-19 05:10:43.062907	2026-08-19 05:11:27.623504	2026-08-19 05:12:21.33522	2026-08-19 05:12:22.311428	2026-08-19	35
233	A033	131	2	1	called	2026-08-19 05:10:29.486981	2026-08-19 05:24:32.395911	\N	\N	2026-08-19	33
1	A001	1	1	1	completed	2026-08-11 08:00:00	2026-08-11 08:15:00	2026-08-11 08:18:00	2026-08-11 08:25:00	2026-08-11	1
2	A002	2	2	1	completed	2026-08-11 08:03:00	2026-08-11 08:18:00	2026-08-11 08:21:00	2026-08-11 08:28:00	2026-08-11	2
3	A003	3	3	1	completed	2026-08-11 08:06:00	2026-08-11 08:21:00	2026-08-11 08:24:00	2026-08-11 08:31:00	2026-08-11	3
4	A004	4	4	1	completed	2026-08-11 08:09:00	2026-08-11 08:24:00	2026-08-11 08:27:00	2026-08-11 08:34:00	2026-08-11	4
5	A005	5	5	1	completed	2026-08-11 08:12:00	2026-08-11 08:27:00	2026-08-11 08:30:00	2026-08-11 08:37:00	2026-08-11	5
6	A006	6	6	1	completed	2026-08-11 08:15:00	2026-08-11 08:30:00	2026-08-11 08:33:00	2026-08-11 08:40:00	2026-08-11	6
7	A007	7	1	1	completed	2026-08-11 08:18:00	2026-08-11 08:33:00	2026-08-11 08:36:00	2026-08-11 08:43:00	2026-08-11	7
186	A186	86	6	1	called	2026-08-11 17:15:00	\N	\N	\N	2026-08-11	186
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
187	A187	87	1	1	called	2026-08-11 17:18:00	\N	\N	\N	2026-08-11	187
188	A188	88	2	1	called	2026-08-11 17:21:00	\N	\N	\N	2026-08-11	188
189	A189	89	3	1	called	2026-08-11 17:24:00	\N	\N	\N	2026-08-11	189
190	A190	90	4	2	called	2026-08-11 17:27:00	\N	\N	\N	2026-08-11	190
191	A191	91	5	1	called	2026-08-11 17:30:00	\N	\N	\N	2026-08-11	191
192	A192	92	6	1	called	2026-08-11 17:33:00	\N	\N	\N	2026-08-11	192
193	A193	93	1	1	called	2026-08-11 17:36:00	\N	\N	\N	2026-08-11	193
194	A194	94	2	1	called	2026-08-11 17:39:00	\N	\N	\N	2026-08-11	194
195	A195	95	3	1	called	2026-08-11 17:42:00	2026-08-11 17:57:00	\N	\N	2026-08-11	195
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
231	A031	129	5	1	completed	2026-08-19 05:10:10.087504	2026-08-19 05:11:15.599131	2026-08-19 05:12:05.520001	2026-08-19 05:12:16.574792	2026-08-19	31
\.


--
-- TOC entry 5137 (class 0 OID 16843)
-- Dependencies: 222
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
-- TOC entry 5171 (class 0 OID 0)
-- Dependencies: 227
-- Name: counters_counter_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.counters_counter_id_seq', 5, true);


--
-- TOC entry 5172 (class 0 OID 0)
-- Dependencies: 223
-- Name: customers_customer_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.customers_customer_id_seq', 140, true);


--
-- TOC entry 5173 (class 0 OID 0)
-- Dependencies: 237
-- Name: feedback_feedback_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.feedback_feedback_id_seq', 51, true);


--
-- TOC entry 5174 (class 0 OID 0)
-- Dependencies: 235
-- Name: notifications_notification_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.notifications_notification_id_seq', 202, true);


--
-- TOC entry 5175 (class 0 OID 0)
-- Dependencies: 231
-- Name: queue_events_event_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.queue_events_event_id_seq', 358, true);


--
-- TOC entry 5176 (class 0 OID 0)
-- Dependencies: 219
-- Name: roles_role_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.roles_role_id_seq', 2, true);


--
-- TOC entry 5177 (class 0 OID 0)
-- Dependencies: 233
-- Name: service_records_service_record_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.service_records_service_record_id_seq', 193, true);


--
-- TOC entry 5178 (class 0 OID 0)
-- Dependencies: 225
-- Name: services_service_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.services_service_id_seq', 6, true);


--
-- TOC entry 5179 (class 0 OID 0)
-- Dependencies: 229
-- Name: tickets_ticket_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.tickets_ticket_id_seq', 242, true);


--
-- TOC entry 5180 (class 0 OID 0)
-- Dependencies: 221
-- Name: users_user_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_user_id_seq', 12, true);


--
-- TOC entry 4967 (class 2606 OID 17094)
-- Name: counter_services counter_services_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.counter_services
    ADD CONSTRAINT counter_services_pkey PRIMARY KEY (counter_id, service_id);


--
-- TOC entry 4936 (class 2606 OID 16915)
-- Name: counters counters_counter_number_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.counters
    ADD CONSTRAINT counters_counter_number_key UNIQUE (counter_number);


--
-- TOC entry 4938 (class 2606 OID 16913)
-- Name: counters counters_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.counters
    ADD CONSTRAINT counters_pkey PRIMARY KEY (counter_id);


--
-- TOC entry 4930 (class 2606 OID 16877)
-- Name: customers customers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_pkey PRIMARY KEY (customer_id);


--
-- TOC entry 4963 (class 2606 OID 17043)
-- Name: feedback feedback_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.feedback
    ADD CONSTRAINT feedback_pkey PRIMARY KEY (feedback_id);


--
-- TOC entry 4965 (class 2606 OID 17045)
-- Name: feedback feedback_ticket_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.feedback
    ADD CONSTRAINT feedback_ticket_id_key UNIQUE (ticket_id);


--
-- TOC entry 4961 (class 2606 OID 17023)
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (notification_id);


--
-- TOC entry 4952 (class 2606 OID 16962)
-- Name: queue_events queue_events_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.queue_events
    ADD CONSTRAINT queue_events_pkey PRIMARY KEY (event_id);


--
-- TOC entry 4922 (class 2606 OID 16839)
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (role_id);


--
-- TOC entry 4924 (class 2606 OID 16841)
-- Name: roles roles_role_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_role_name_key UNIQUE (role_name);


--
-- TOC entry 4956 (class 2606 OID 16988)
-- Name: service_records service_records_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_records
    ADD CONSTRAINT service_records_pkey PRIMARY KEY (service_record_id);


--
-- TOC entry 4958 (class 2606 OID 16990)
-- Name: service_records service_records_ticket_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_records
    ADD CONSTRAINT service_records_ticket_id_key UNIQUE (ticket_id);


--
-- TOC entry 4932 (class 2606 OID 16896)
-- Name: services services_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.services
    ADD CONSTRAINT services_pkey PRIMARY KEY (service_id);


--
-- TOC entry 4934 (class 2606 OID 16898)
-- Name: services services_service_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.services
    ADD CONSTRAINT services_service_name_key UNIQUE (service_name);


--
-- TOC entry 4970 (class 2606 OID 17118)
-- Name: system_settings system_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_settings
    ADD CONSTRAINT system_settings_pkey PRIMARY KEY (setting_key);


--
-- TOC entry 4946 (class 2606 OID 16935)
-- Name: tickets tickets_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tickets
    ADD CONSTRAINT tickets_pkey PRIMARY KEY (ticket_id);


--
-- TOC entry 4948 (class 2606 OID 17123)
-- Name: tickets uq_tickets_daily_number; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tickets
    ADD CONSTRAINT uq_tickets_daily_number UNIQUE (business_date, display_number);


--
-- TOC entry 4926 (class 2606 OID 16859)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);


--
-- TOC entry 4928 (class 2606 OID 16861)
-- Name: users users_username_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_username_key UNIQUE (username);


--
-- TOC entry 4968 (class 1259 OID 17124)
-- Name: idx_counter_services_service; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_counter_services_service ON public.counter_services USING btree (service_id, status);


--
-- TOC entry 4959 (class 1259 OID 17060)
-- Name: idx_notifications_ticket_read; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_notifications_ticket_read ON public.notifications USING btree (ticket_id, is_read);


--
-- TOC entry 4949 (class 1259 OID 17056)
-- Name: idx_queue_events_ticket_time; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_queue_events_ticket_time ON public.queue_events USING btree (ticket_id, event_time DESC);


--
-- TOC entry 4950 (class 1259 OID 17057)
-- Name: idx_queue_events_user_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_queue_events_user_id ON public.queue_events USING btree (user_id);


--
-- TOC entry 4953 (class 1259 OID 17058)
-- Name: idx_service_records_counter_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_service_records_counter_id ON public.service_records USING btree (counter_id);


--
-- TOC entry 4954 (class 1259 OID 17059)
-- Name: idx_service_records_staff_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_service_records_staff_id ON public.service_records USING btree (staff_id);


--
-- TOC entry 4939 (class 1259 OID 17125)
-- Name: idx_tickets_business_date; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_tickets_business_date ON public.tickets USING btree (business_date, display_number);


--
-- TOC entry 4940 (class 1259 OID 17055)
-- Name: idx_tickets_completed_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_tickets_completed_at ON public.tickets USING btree (completed_at DESC) WHERE ((status)::text = 'completed'::text);


--
-- TOC entry 4941 (class 1259 OID 17053)
-- Name: idx_tickets_customer_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_tickets_customer_id ON public.tickets USING btree (customer_id);


--
-- TOC entry 4942 (class 1259 OID 17054)
-- Name: idx_tickets_service_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_tickets_service_id ON public.tickets USING btree (service_id);


--
-- TOC entry 4943 (class 1259 OID 17052)
-- Name: idx_tickets_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_tickets_status ON public.tickets USING btree (status);


--
-- TOC entry 4944 (class 1259 OID 17051)
-- Name: idx_tickets_waiting_order; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_tickets_waiting_order ON public.tickets USING btree (priority DESC, issued_at) WHERE ((status)::text = 'waiting'::text);


--
-- TOC entry 4981 (class 2606 OID 17095)
-- Name: counter_services counter_services_counter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.counter_services
    ADD CONSTRAINT counter_services_counter_id_fkey FOREIGN KEY (counter_id) REFERENCES public.counters(counter_id) ON DELETE CASCADE;


--
-- TOC entry 4982 (class 2606 OID 17100)
-- Name: counter_services counter_services_service_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.counter_services
    ADD CONSTRAINT counter_services_service_id_fkey FOREIGN KEY (service_id) REFERENCES public.services(service_id) ON DELETE CASCADE;


--
-- TOC entry 4980 (class 2606 OID 17046)
-- Name: feedback feedback_ticket_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.feedback
    ADD CONSTRAINT feedback_ticket_id_fkey FOREIGN KEY (ticket_id) REFERENCES public.tickets(ticket_id);


--
-- TOC entry 4971 (class 2606 OID 16862)
-- Name: users fk_users_role; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES public.roles(role_id);


--
-- TOC entry 4979 (class 2606 OID 17024)
-- Name: notifications notifications_ticket_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_ticket_id_fkey FOREIGN KEY (ticket_id) REFERENCES public.tickets(ticket_id);


--
-- TOC entry 4974 (class 2606 OID 16963)
-- Name: queue_events queue_events_ticket_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.queue_events
    ADD CONSTRAINT queue_events_ticket_id_fkey FOREIGN KEY (ticket_id) REFERENCES public.tickets(ticket_id);


--
-- TOC entry 4975 (class 2606 OID 16968)
-- Name: queue_events queue_events_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.queue_events
    ADD CONSTRAINT queue_events_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id);


--
-- TOC entry 4976 (class 2606 OID 16996)
-- Name: service_records service_records_counter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_records
    ADD CONSTRAINT service_records_counter_id_fkey FOREIGN KEY (counter_id) REFERENCES public.counters(counter_id);


--
-- TOC entry 4977 (class 2606 OID 17001)
-- Name: service_records service_records_staff_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_records
    ADD CONSTRAINT service_records_staff_id_fkey FOREIGN KEY (staff_id) REFERENCES public.users(user_id);


--
-- TOC entry 4978 (class 2606 OID 16991)
-- Name: service_records service_records_ticket_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_records
    ADD CONSTRAINT service_records_ticket_id_fkey FOREIGN KEY (ticket_id) REFERENCES public.tickets(ticket_id);


--
-- TOC entry 4972 (class 2606 OID 16938)
-- Name: tickets tickets_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tickets
    ADD CONSTRAINT tickets_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.customers(customer_id);


--
-- TOC entry 4973 (class 2606 OID 16943)
-- Name: tickets tickets_service_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tickets
    ADD CONSTRAINT tickets_service_id_fkey FOREIGN KEY (service_id) REFERENCES public.services(service_id);


-- Completed on 2026-08-19 16:50:32

--
-- PostgreSQL database dump complete
--

\unrestrict HVYWb8f2aY9iZ1Cpc4egDOHFRf32MLeZcLkZWVLvWFYn5sg6cwjloq2Laagbd7d

