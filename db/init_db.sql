--
-- PostgreSQL database dump
--

\restrict vOU4AVBsNhdUxJ3ztdJmOfT1G2OMZMcJuVHxo6ebiUS8N8purW6Peb508cmCW4m

-- Dumped from database version 18.4
-- Dumped by pg_dump version 18.4

-- Started on 2026-07-12 11:36:12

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
-- TOC entry 224 (class 1259 OID 16651)
-- Name: t_bill; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.t_bill (
    id integer NOT NULL,
    creator_id integer NOT NULL,
    tax_payer_id integer NOT NULL,
    title character varying(100) NOT NULL,
    currency character varying(3) DEFAULT 'MYR'::character varying NOT NULL,
    due_date date,
    status character varying(20) DEFAULT 'OPEN'::character varying NOT NULL,
    tax_rate numeric(5,2) DEFAULT 0,
    tax_mode character varying(20) DEFAULT 'EXCLUSIVE'::character varying,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.t_bill OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 16650)
-- Name: t_bill_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.t_bill_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.t_bill_id_seq OWNER TO postgres;

--
-- TOC entry 5121 (class 0 OID 0)
-- Dependencies: 223
-- Name: t_bill_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.t_bill_id_seq OWNED BY public.t_bill.id;


--
-- TOC entry 226 (class 1259 OID 16680)
-- Name: t_bill_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.t_bill_item (
    id integer NOT NULL,
    bill_id integer NOT NULL,
    name character varying(100) NOT NULL,
    quantity integer DEFAULT 1 NOT NULL,
    price numeric(12,2) NOT NULL,
    subtotal numeric(12,2) NOT NULL,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.t_bill_item OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 16679)
-- Name: t_bill_item_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.t_bill_item_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.t_bill_item_id_seq OWNER TO postgres;

--
-- TOC entry 5122 (class 0 OID 0)
-- Dependencies: 225
-- Name: t_bill_item_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.t_bill_item_id_seq OWNED BY public.t_bill_item.id;


--
-- TOC entry 228 (class 1259 OID 16700)
-- Name: t_bill_item_share; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.t_bill_item_share (
    id integer NOT NULL,
    bill_item_id integer NOT NULL,
    participant_id integer NOT NULL,
    share numeric(12,2) NOT NULL,
    share_tax numeric(12,2) DEFAULT 0,
    share_total numeric(12,2) NOT NULL,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.t_bill_item_share OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 16699)
-- Name: t_bill_item_share_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.t_bill_item_share_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.t_bill_item_share_id_seq OWNER TO postgres;

--
-- TOC entry 5123 (class 0 OID 0)
-- Dependencies: 227
-- Name: t_bill_item_share_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.t_bill_item_share_id_seq OWNED BY public.t_bill_item_share.id;


--
-- TOC entry 230 (class 1259 OID 16726)
-- Name: t_bill_participant; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.t_bill_participant (
    id integer NOT NULL,
    bill_id integer NOT NULL,
    user_id integer NOT NULL,
    base_share numeric(12,2) DEFAULT 0,
    tax_amount numeric(12,2) DEFAULT 0,
    amount_owed numeric(12,2) DEFAULT 0,
    payment_status character varying(20) DEFAULT 'PENDING'::character varying,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.t_bill_participant OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 16725)
-- Name: t_bill_participant_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.t_bill_participant_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.t_bill_participant_id_seq OWNER TO postgres;

--
-- TOC entry 5124 (class 0 OID 0)
-- Dependencies: 229
-- Name: t_bill_participant_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.t_bill_participant_id_seq OWNED BY public.t_bill_participant.id;


--
-- TOC entry 222 (class 1259 OID 16628)
-- Name: t_friend; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.t_friend (
    id integer NOT NULL,
    requester_id integer NOT NULL,
    addressee_id integer NOT NULL,
    status character varying(20),
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.t_friend OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 16627)
-- Name: t_friend_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.t_friend_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.t_friend_id_seq OWNER TO postgres;

--
-- TOC entry 5125 (class 0 OID 0)
-- Dependencies: 221
-- Name: t_friend_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.t_friend_id_seq OWNED BY public.t_friend.id;


--
-- TOC entry 232 (class 1259 OID 16753)
-- Name: t_notification; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.t_notification (
    id integer NOT NULL,
    user_id integer NOT NULL,
    bill_id integer,
    title character varying(100) NOT NULL,
    description text,
    is_read boolean DEFAULT false,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.t_notification OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 16752)
-- Name: t_notification_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.t_notification_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.t_notification_id_seq OWNER TO postgres;

--
-- TOC entry 5126 (class 0 OID 0)
-- Dependencies: 231
-- Name: t_notification_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.t_notification_id_seq OWNED BY public.t_notification.id;


--
-- TOC entry 220 (class 1259 OID 16609)
-- Name: t_user; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.t_user (
    id integer NOT NULL,
    email character varying(255) NOT NULL,
    username character varying(50) NOT NULL,
    password_hash character varying(255) NOT NULL,
    nickname character varying(50),
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.t_user OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 16608)
-- Name: t_user_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.t_user_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.t_user_id_seq OWNER TO postgres;

--
-- TOC entry 5127 (class 0 OID 0)
-- Dependencies: 219
-- Name: t_user_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.t_user_id_seq OWNED BY public.t_user.id;


--
-- TOC entry 4891 (class 2604 OID 16654)
-- Name: t_bill id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_bill ALTER COLUMN id SET DEFAULT nextval('public.t_bill_id_seq'::regclass);


--
-- TOC entry 4898 (class 2604 OID 16683)
-- Name: t_bill_item id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_bill_item ALTER COLUMN id SET DEFAULT nextval('public.t_bill_item_id_seq'::regclass);


--
-- TOC entry 4901 (class 2604 OID 16703)
-- Name: t_bill_item_share id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_bill_item_share ALTER COLUMN id SET DEFAULT nextval('public.t_bill_item_share_id_seq'::regclass);


--
-- TOC entry 4904 (class 2604 OID 16729)
-- Name: t_bill_participant id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_bill_participant ALTER COLUMN id SET DEFAULT nextval('public.t_bill_participant_id_seq'::regclass);


--
-- TOC entry 4889 (class 2604 OID 16631)
-- Name: t_friend id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_friend ALTER COLUMN id SET DEFAULT nextval('public.t_friend_id_seq'::regclass);


--
-- TOC entry 4910 (class 2604 OID 16756)
-- Name: t_notification id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_notification ALTER COLUMN id SET DEFAULT nextval('public.t_notification_id_seq'::regclass);


--
-- TOC entry 4886 (class 2604 OID 16612)
-- Name: t_user id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_user ALTER COLUMN id SET DEFAULT nextval('public.t_user_id_seq'::regclass);


--
-- TOC entry 5107 (class 0 OID 16651)
-- Dependencies: 224
-- Data for Name: t_bill; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.t_bill (id, creator_id, tax_payer_id, title, currency, due_date, status, tax_rate, tax_mode, created_at, updated_at) FROM stdin;
1	1	1	Eat with Ali	MYR	\N	OPEN	6.00	EXCLUSIVE	2026-07-12 10:54:44.812921+08	2026-07-12 10:54:44.812921+08
2	1	1	Eat with Ali	MYR	2026-07-12	OPEN	6.00	EXCLUSIVE	2026-07-12 11:19:17.766782+08	2026-07-12 11:19:17.766782+08
3	1	1	Eat with Ali BAba	MYR	2026-07-12	OPEN	12.00	EXCLUSIVE	2026-07-12 11:22:49.053667+08	2026-07-12 11:22:49.053667+08
4	1	1	car	MYR	2026-07-12	OPEN	6.00	EXCLUSIVE	2026-07-12 11:23:15.692168+08	2026-07-12 11:23:15.692168+08
5	1	1	aaaaa	MYR	2026-07-12	OPEN	6.00	EXCLUSIVE	2026-07-12 11:25:33.688809+08	2026-07-12 11:25:33.688809+08
\.


--
-- TOC entry 5109 (class 0 OID 16680)
-- Dependencies: 226
-- Data for Name: t_bill_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.t_bill_item (id, bill_id, name, quantity, price, subtotal, created_at) FROM stdin;
1	1	chicken rice	1	12.00	12.00	2026-07-12 10:54:44.812921+08
2	1	babi	1	20.00	20.00	2026-07-12 10:54:44.812921+08
3	2	chicken babi	1	12.00	12.00	2026-07-12 11:19:17.766782+08
4	3	dubi	1	12.00	12.00	2026-07-12 11:22:49.053667+08
5	4	grab	1	13.00	13.00	2026-07-12 11:23:15.692168+08
6	5	aaa	1	13333.00	13333.00	2026-07-12 11:25:33.688809+08
\.


--
-- TOC entry 5111 (class 0 OID 16700)
-- Dependencies: 228
-- Data for Name: t_bill_item_share; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.t_bill_item_share (id, bill_item_id, participant_id, share, share_tax, share_total, created_at) FROM stdin;
1	1	1	12.00	0.72	12.72	2026-07-12 10:54:44.812921+08
2	2	2	20.00	1.20	21.20	2026-07-12 10:54:44.812921+08
3	3	2	12.00	0.72	12.72	2026-07-12 11:19:17.766782+08
4	4	1	6.00	0.72	6.72	2026-07-12 11:22:49.053667+08
5	4	2	6.00	0.72	6.72	2026-07-12 11:22:49.053667+08
6	5	2	13.00	0.78	13.78	2026-07-12 11:23:15.692168+08
7	6	2	13333.00	799.98	14132.98	2026-07-12 11:25:33.688809+08
\.


--
-- TOC entry 5113 (class 0 OID 16726)
-- Dependencies: 230
-- Data for Name: t_bill_participant; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.t_bill_participant (id, bill_id, user_id, base_share, tax_amount, amount_owed, payment_status, created_at) FROM stdin;
1	2	2	12.00	0.72	12.72	PENDING	2026-07-12 11:19:17.766782+08
2	3	1	6.00	0.72	6.72	PENDING	2026-07-12 11:22:49.053667+08
3	3	2	6.00	0.72	6.72	PENDING	2026-07-12 11:22:49.053667+08
4	4	2	13.00	0.78	13.78	PENDING	2026-07-12 11:23:15.692168+08
5	5	2	13333.00	799.98	14132.98	PENDING	2026-07-12 11:25:33.688809+08
\.


--
-- TOC entry 5105 (class 0 OID 16628)
-- Dependencies: 222
-- Data for Name: t_friend; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.t_friend (id, requester_id, addressee_id, status, created_at) FROM stdin;
\.


--
-- TOC entry 5115 (class 0 OID 16753)
-- Dependencies: 232
-- Data for Name: t_notification; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.t_notification (id, user_id, bill_id, title, description, is_read, created_at) FROM stdin;
\.


--
-- TOC entry 5103 (class 0 OID 16609)
-- Dependencies: 220
-- Data for Name: t_user; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.t_user (id, email, username, password_hash, nickname, created_at, updated_at) FROM stdin;
1	rowan@example.com	rowan	hashed_pwd_1	Rowan	2026-07-12 10:50:15.759434+08	2026-07-12 10:50:15.759434+08
2	ali@example.com	ali	hashed_pwd_2	Ali	2026-07-12 10:50:15.759434+08	2026-07-12 10:50:15.759434+08
\.


--
-- TOC entry 5128 (class 0 OID 0)
-- Dependencies: 223
-- Name: t_bill_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.t_bill_id_seq', 5, true);


--
-- TOC entry 5129 (class 0 OID 0)
-- Dependencies: 225
-- Name: t_bill_item_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.t_bill_item_id_seq', 6, true);


--
-- TOC entry 5130 (class 0 OID 0)
-- Dependencies: 227
-- Name: t_bill_item_share_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.t_bill_item_share_id_seq', 7, true);


--
-- TOC entry 5131 (class 0 OID 0)
-- Dependencies: 229
-- Name: t_bill_participant_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.t_bill_participant_id_seq', 5, true);


--
-- TOC entry 5132 (class 0 OID 0)
-- Dependencies: 221
-- Name: t_friend_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.t_friend_id_seq', 1, false);


--
-- TOC entry 5133 (class 0 OID 0)
-- Dependencies: 231
-- Name: t_notification_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.t_notification_id_seq', 1, false);


--
-- TOC entry 5134 (class 0 OID 0)
-- Dependencies: 219
-- Name: t_user_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.t_user_id_seq', 2, true);


--
-- TOC entry 4929 (class 2606 OID 16693)
-- Name: t_bill_item t_bill_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_bill_item
    ADD CONSTRAINT t_bill_item_pkey PRIMARY KEY (id);


--
-- TOC entry 4933 (class 2606 OID 16712)
-- Name: t_bill_item_share t_bill_item_share_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_bill_item_share
    ADD CONSTRAINT t_bill_item_share_pkey PRIMARY KEY (id);


--
-- TOC entry 4938 (class 2606 OID 16739)
-- Name: t_bill_participant t_bill_participant_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_bill_participant
    ADD CONSTRAINT t_bill_participant_pkey PRIMARY KEY (id);


--
-- TOC entry 4926 (class 2606 OID 16668)
-- Name: t_bill t_bill_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_bill
    ADD CONSTRAINT t_bill_pkey PRIMARY KEY (id);


--
-- TOC entry 4920 (class 2606 OID 16637)
-- Name: t_friend t_friend_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_friend
    ADD CONSTRAINT t_friend_pkey PRIMARY KEY (id);


--
-- TOC entry 4922 (class 2606 OID 16639)
-- Name: t_friend t_friend_requester_id_addressee_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_friend
    ADD CONSTRAINT t_friend_requester_id_addressee_id_key UNIQUE (requester_id, addressee_id);


--
-- TOC entry 4943 (class 2606 OID 16765)
-- Name: t_notification t_notification_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_notification
    ADD CONSTRAINT t_notification_pkey PRIMARY KEY (id);


--
-- TOC entry 4914 (class 2606 OID 16624)
-- Name: t_user t_user_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_user
    ADD CONSTRAINT t_user_email_key UNIQUE (email);


--
-- TOC entry 4916 (class 2606 OID 16622)
-- Name: t_user t_user_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_user
    ADD CONSTRAINT t_user_pkey PRIMARY KEY (id);


--
-- TOC entry 4918 (class 2606 OID 16626)
-- Name: t_user t_user_username_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_user
    ADD CONSTRAINT t_user_username_key UNIQUE (username);


--
-- TOC entry 4935 (class 2606 OID 16714)
-- Name: t_bill_item_share uq_bill_item_participant; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_bill_item_share
    ADD CONSTRAINT uq_bill_item_participant UNIQUE (bill_item_id, participant_id);


--
-- TOC entry 4940 (class 2606 OID 16741)
-- Name: t_bill_participant uq_bill_participant; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_bill_participant
    ADD CONSTRAINT uq_bill_participant UNIQUE (bill_id, user_id);


--
-- TOC entry 4923 (class 1259 OID 16776)
-- Name: idx_bill_creator; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_bill_creator ON public.t_bill USING btree (creator_id);


--
-- TOC entry 4927 (class 1259 OID 16778)
-- Name: idx_bill_item_bill; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_bill_item_bill ON public.t_bill_item USING btree (bill_id);


--
-- TOC entry 4930 (class 1259 OID 16780)
-- Name: idx_bill_item_share_bill_item; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_bill_item_share_bill_item ON public.t_bill_item_share USING btree (bill_item_id);


--
-- TOC entry 4931 (class 1259 OID 16779)
-- Name: idx_bill_item_share_participant; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_bill_item_share_participant ON public.t_bill_item_share USING btree (participant_id);


--
-- TOC entry 4936 (class 1259 OID 16781)
-- Name: idx_bill_participant_user; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_bill_participant_user ON public.t_bill_participant USING btree (user_id);


--
-- TOC entry 4924 (class 1259 OID 16777)
-- Name: idx_bill_tax_payer; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_bill_tax_payer ON public.t_bill USING btree (tax_payer_id);


--
-- TOC entry 4941 (class 1259 OID 16782)
-- Name: idx_notification_user; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_notification_user ON public.t_notification USING btree (user_id);


--
-- TOC entry 4946 (class 2606 OID 16669)
-- Name: t_bill fk_bill_creator; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_bill
    ADD CONSTRAINT fk_bill_creator FOREIGN KEY (creator_id) REFERENCES public.t_user(id);


--
-- TOC entry 4948 (class 2606 OID 16694)
-- Name: t_bill_item fk_bill_item_bill; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_bill_item
    ADD CONSTRAINT fk_bill_item_bill FOREIGN KEY (bill_id) REFERENCES public.t_bill(id) ON DELETE CASCADE;


--
-- TOC entry 4949 (class 2606 OID 16715)
-- Name: t_bill_item_share fk_bill_item_share_bill_item; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_bill_item_share
    ADD CONSTRAINT fk_bill_item_share_bill_item FOREIGN KEY (bill_item_id) REFERENCES public.t_bill_item(id) ON DELETE CASCADE;


--
-- TOC entry 4950 (class 2606 OID 16720)
-- Name: t_bill_item_share fk_bill_item_share_participant; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_bill_item_share
    ADD CONSTRAINT fk_bill_item_share_participant FOREIGN KEY (participant_id) REFERENCES public.t_user(id);


--
-- TOC entry 4951 (class 2606 OID 16742)
-- Name: t_bill_participant fk_bill_participant_bill; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_bill_participant
    ADD CONSTRAINT fk_bill_participant_bill FOREIGN KEY (bill_id) REFERENCES public.t_bill(id) ON DELETE CASCADE;


--
-- TOC entry 4952 (class 2606 OID 16747)
-- Name: t_bill_participant fk_bill_participant_user; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_bill_participant
    ADD CONSTRAINT fk_bill_participant_user FOREIGN KEY (user_id) REFERENCES public.t_user(id);


--
-- TOC entry 4947 (class 2606 OID 16674)
-- Name: t_bill fk_bill_tax_payer; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_bill
    ADD CONSTRAINT fk_bill_tax_payer FOREIGN KEY (tax_payer_id) REFERENCES public.t_user(id);


--
-- TOC entry 4953 (class 2606 OID 16771)
-- Name: t_notification fk_notification_bill; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_notification
    ADD CONSTRAINT fk_notification_bill FOREIGN KEY (bill_id) REFERENCES public.t_bill(id) ON DELETE CASCADE;


--
-- TOC entry 4954 (class 2606 OID 16766)
-- Name: t_notification fk_notification_user; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_notification
    ADD CONSTRAINT fk_notification_user FOREIGN KEY (user_id) REFERENCES public.t_user(id);


--
-- TOC entry 4944 (class 2606 OID 16645)
-- Name: t_friend t_friend_addressee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_friend
    ADD CONSTRAINT t_friend_addressee_id_fkey FOREIGN KEY (addressee_id) REFERENCES public.t_user(id);


--
-- TOC entry 4945 (class 2606 OID 16640)
-- Name: t_friend t_friend_requester_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_friend
    ADD CONSTRAINT t_friend_requester_id_fkey FOREIGN KEY (requester_id) REFERENCES public.t_user(id);


-- Completed on 2026-07-12 11:36:13

--
-- PostgreSQL database dump complete
--

\unrestrict vOU4AVBsNhdUxJ3ztdJmOfT1G2OMZMcJuVHxo6ebiUS8N8purW6Peb508cmCW4m

