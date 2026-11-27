--
-- PostgreSQL database dump
--

\restrict X2W43JvvMfUdsozwMbLabtVwBLGadgf2eUVa5vVgTLDw7XNmaDyLdzzcus8eXMz

-- Dumped from database version 17.11 (Debian 17.11-1.pgdg13+2)
-- Dumped by pg_dump version 17.11 (Debian 17.11-1.pgdg13+2)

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
-- Name: administradores; Type: TABLE; Schema: public; Owner: anavrin
--

CREATE TABLE public.administradores (
    id character varying(50) NOT NULL,
    nome character varying(150) NOT NULL,
    email character varying(255) NOT NULL,
    senha_hash text NOT NULL,
    ativo boolean NOT NULL
);


ALTER TABLE public.administradores OWNER TO anavrin;

--
-- Name: alembic_version; Type: TABLE; Schema: public; Owner: anavrin
--

CREATE TABLE public.alembic_version (
    version_num character varying(32) NOT NULL
);


ALTER TABLE public.alembic_version OWNER TO anavrin;

--
-- Name: catalogo_atendimentos; Type: TABLE; Schema: public; Owner: anavrin
--

CREATE TABLE public.catalogo_atendimentos (
    id integer NOT NULL,
    ordem integer NOT NULL,
    valor character varying(150) NOT NULL
);


ALTER TABLE public.catalogo_atendimentos OWNER TO anavrin;

--
-- Name: catalogo_atendimentos_id_seq; Type: SEQUENCE; Schema: public; Owner: anavrin
--

CREATE SEQUENCE public.catalogo_atendimentos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.catalogo_atendimentos_id_seq OWNER TO anavrin;

--
-- Name: catalogo_atendimentos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: anavrin
--

ALTER SEQUENCE public.catalogo_atendimentos_id_seq OWNED BY public.catalogo_atendimentos.id;


--
-- Name: ensaios; Type: TABLE; Schema: public; Owner: anavrin
--

CREATE TABLE public.ensaios (
    chave integer NOT NULL,
    id character varying(50) NOT NULL,
    terapeuta_id character varying(50) NOT NULL,
    nome character varying(150) NOT NULL,
    fotografias json NOT NULL
);


ALTER TABLE public.ensaios OWNER TO anavrin;

--
-- Name: ensaios_chave_seq; Type: SEQUENCE; Schema: public; Owner: anavrin
--

CREATE SEQUENCE public.ensaios_chave_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.ensaios_chave_seq OWNER TO anavrin;

--
-- Name: ensaios_chave_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: anavrin
--

ALTER SEQUENCE public.ensaios_chave_seq OWNED BY public.ensaios.chave;


--
-- Name: historico_atividades; Type: TABLE; Schema: public; Owner: anavrin
--

CREATE TABLE public.historico_atividades (
    id integer NOT NULL,
    administrador_id character varying(50),
    administrador_nome character varying(150),
    acao character varying(50) NOT NULL,
    descricao text NOT NULL,
    terapeuta_id character varying(50),
    terapeuta_nome character varying(150),
    data_hora timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.historico_atividades OWNER TO anavrin;

--
-- Name: historico_atividades_id_seq; Type: SEQUENCE; Schema: public; Owner: anavrin
--

CREATE SEQUENCE public.historico_atividades_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.historico_atividades_id_seq OWNER TO anavrin;

--
-- Name: historico_atividades_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: anavrin
--

ALTER SEQUENCE public.historico_atividades_id_seq OWNED BY public.historico_atividades.id;


--
-- Name: status_equipe; Type: TABLE; Schema: public; Owner: anavrin
--

CREATE TABLE public.status_equipe (
    id integer NOT NULL,
    ordem integer NOT NULL,
    valor character varying(100) NOT NULL
);


ALTER TABLE public.status_equipe OWNER TO anavrin;

--
-- Name: status_equipe_id_seq; Type: SEQUENCE; Schema: public; Owner: anavrin
--

CREATE SEQUENCE public.status_equipe_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.status_equipe_id_seq OWNER TO anavrin;

--
-- Name: status_equipe_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: anavrin
--

ALTER SEQUENCE public.status_equipe_id_seq OWNED BY public.status_equipe.id;


--
-- Name: terapeutas; Type: TABLE; Schema: public; Owner: anavrin
--

CREATE TABLE public.terapeutas (
    id character varying(50) NOT NULL,
    status_equipe character varying(100),
    foto_apresentacao character varying(255),
    foto_perfil character varying(255),
    nome character varying(150) NOT NULL,
    signo character varying(50),
    unidade character varying(100),
    idade integer,
    experiencia character varying(100),
    tipos_atendimento json NOT NULL,
    ativo boolean NOT NULL
);


ALTER TABLE public.terapeutas OWNER TO anavrin;

--
-- Name: terapeutas_arquivadas; Type: TABLE; Schema: public; Owner: anavrin
--

CREATE TABLE public.terapeutas_arquivadas (
    id character varying(50) NOT NULL,
    status_equipe character varying(100),
    foto_apresentacao character varying(255),
    foto_perfil character varying(255),
    nome character varying(150) NOT NULL,
    signo character varying(50),
    unidade character varying(100),
    idade integer,
    experiencia character varying(100),
    tipos_atendimento json NOT NULL,
    ativo boolean NOT NULL
);


ALTER TABLE public.terapeutas_arquivadas OWNER TO anavrin;

--
-- Name: catalogo_atendimentos id; Type: DEFAULT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.catalogo_atendimentos ALTER COLUMN id SET DEFAULT nextval('public.catalogo_atendimentos_id_seq'::regclass);


--
-- Name: ensaios chave; Type: DEFAULT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.ensaios ALTER COLUMN chave SET DEFAULT nextval('public.ensaios_chave_seq'::regclass);


--
-- Name: historico_atividades id; Type: DEFAULT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.historico_atividades ALTER COLUMN id SET DEFAULT nextval('public.historico_atividades_id_seq'::regclass);


--
-- Name: status_equipe id; Type: DEFAULT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.status_equipe ALTER COLUMN id SET DEFAULT nextval('public.status_equipe_id_seq'::regclass);


--
-- Data for Name: administradores; Type: TABLE DATA; Schema: public; Owner: anavrin
--

COPY public.administradores (id, nome, email, senha_hash, ativo) FROM stdin;
ADM-0001	Administrador Principal	admin@anavrin.com.br	HASH_DA_SENHA	t
ADM-0E3766FC	edson	edsonm737@gmail.com	scrypt:32768:8:1$4r6VwQKn8ZPkHT4f$c9c6785666fb904d94e1aae437934436205d8b53bf17173355b1cbae4701a4afdc6347dadbeca6da34492fd4fd5c8bfc18a11062519d13bcf304d820e8302ce6	t
ADM-654934AA	edson moreira	edsonmoreira90@hotmail.com	scrypt:32768:8:1$wLOdU9yxxxYDvwTT$550842a4550c08676ca1090db49121f95a7a0897bf822a986a94e385f576afa8a851cfbacb4bd230f383849e1abf3a01e9295f81a017e3f7763325353ab15563	t
ADM-575D23A4	Gabriel	gabriel@gmail.com	scrypt:32768:8:1$a3pcKd3HxH8RuuCd$09843be14c30eddda33d9170dcf68f8941e2ae776d00ebbbee6d1642452f68585538f6b7a24a0a3538a225c372c2d59a3ef77d811786a712b1aaeaad7c6f2a8a	t
\.


--
-- Data for Name: alembic_version; Type: TABLE DATA; Schema: public; Owner: anavrin
--

COPY public.alembic_version (version_num) FROM stdin;
50069e06981a
\.


--
-- Data for Name: catalogo_atendimentos; Type: TABLE DATA; Schema: public; Owner: anavrin
--

COPY public.catalogo_atendimentos (id, ordem, valor) FROM stdin;
1	1	Four Hands
2	2	Massagem Relaxante
3	3	Jacuzzi & Ofurô — Sessão Premium
4	4	Massagem Personalizada
5	5	Sessão Casal
\.


--
-- Data for Name: ensaios; Type: TABLE DATA; Schema: public; Owner: anavrin
--

COPY public.ensaios (chave, id, terapeuta_id, nome, fotografias) FROM stdin;
7	ENSAIO-0007	ANV-TRP-0007	Ensaio Anavrin	[{"foto": "img/terapeutas/IsadoraCunha/ensaio/0033-01 (1).jpg", "descricao": "0033-01 (1)", "ordem": 1}, {"foto": "img/terapeutas/IsadoraCunha/ensaio/0033-01.jpg", "descricao": "0033-01", "ordem": 2}, {"foto": "img/terapeutas/IsadoraCunha/ensaio/0033-02.jpg", "descricao": "0033-02", "ordem": 3}, {"foto": "img/terapeutas/IsadoraCunha/ensaio/0033-03.jpg", "descricao": "0033-03", "ordem": 4}, {"foto": "img/terapeutas/IsadoraCunha/ensaio/0033-04.jpg", "descricao": "0033-04", "ordem": 5}, {"foto": "img/terapeutas/IsadoraCunha/ensaio/0033-05.jpg", "descricao": "0033-05", "ordem": 6}, {"foto": "img/terapeutas/IsadoraCunha/ensaio/0033-06.jpg", "descricao": "0033-06", "ordem": 7}, {"foto": "img/terapeutas/IsadoraCunha/ensaio/0033-07.jpg", "descricao": "0033-07", "ordem": 8}, {"foto": "img/terapeutas/IsadoraCunha/ensaio/0033-08.jpg", "descricao": "0033-08", "ordem": 9}]
3	ENSAIO-0003	ANV-TRP-0003	Ensaio Anavrin	[{"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-01_1200.jpg", "descricao": "0015-01_1200", "ordem": 1}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-02_1200.jpg", "descricao": "0015-02_1200", "ordem": 2}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-03_1200.jpg", "descricao": "0015-03_1200", "ordem": 3}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-04_1200.jpg", "descricao": "0015-04_1200", "ordem": 4}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-05_1200.jpg", "descricao": "0015-05_1200", "ordem": 5}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-06_1200.jpg", "descricao": "0015-06_1200", "ordem": 6}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-07_1200.jpg", "descricao": "0015-07_1200", "ordem": 7}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-08_1200.jpg", "descricao": "0015-08_1200", "ordem": 8}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-09_1200.jpg", "descricao": "0015-09_1200", "ordem": 9}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-10_1200.jpg", "descricao": "0015-10_1200", "ordem": 10}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-11_1200.jpg", "descricao": "0015-11_1200", "ordem": 11}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-12_1200.jpg", "descricao": "0015-12_1200", "ordem": 12}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-13_1200.jpg", "descricao": "0015-13_1200", "ordem": 13}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-14_1200.jpg", "descricao": "0015-14_1200", "ordem": 14}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-15_1200.jpg", "descricao": "0015-15_1200", "ordem": 15}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-16_1200.jpg", "descricao": "0015-16_1200", "ordem": 16}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-17_1200.jpg", "descricao": "0015-17_1200", "ordem": 17}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-18_1200.jpg", "descricao": "0015-18_1200", "ordem": 18}]
2	ENSAIO-0002	ANV-TRP-0002	Ensaio Andrea Lavínia Ester Brito	[{"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-01.jpg", "descricao": "kira-w-piece-01", "ordem": 1}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-02.jpg", "descricao": "kira-w-piece-02", "ordem": 2}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-03.jpg", "descricao": "kira-w-piece-03", "ordem": 3}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-04.jpg", "descricao": "kira-w-piece-04", "ordem": 4}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-05.jpg", "descricao": "kira-w-piece-05", "ordem": 5}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-06.jpg", "descricao": "kira-w-piece-06", "ordem": 6}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-07.jpg", "descricao": "kira-w-piece-07", "ordem": 7}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-08.jpg", "descricao": "kira-w-piece-08", "ordem": 8}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-09.jpg", "descricao": "kira-w-piece-09", "ordem": 9}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-10.jpg", "descricao": "kira-w-piece-10", "ordem": 10}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-11.jpg", "descricao": "kira-w-piece-11", "ordem": 11}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-12.jpg", "descricao": "kira-w-piece-12", "ordem": 12}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-13.jpg", "descricao": "kira-w-piece-13", "ordem": 13}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-14.jpg", "descricao": "kira-w-piece-14", "ordem": 14}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-15.jpg", "descricao": "kira-w-piece-15", "ordem": 15}]
4	ENSAIO-0004	ANV-TRP-0004	Ensaio Caroline Daiane Drumond	[{"foto": "img/terapeutas/CarolineDrumond/ensaio/0039-01_w400.jpg", "descricao": "0039-01_w400", "ordem": 1}, {"foto": "img/terapeutas/CarolineDrumond/ensaio/0039-02_1200.jpg", "descricao": "0039-02_1200", "ordem": 2}, {"foto": "img/terapeutas/CarolineDrumond/ensaio/0039-03_1800.jpg", "descricao": "0039-03_1800", "ordem": 3}, {"foto": "img/terapeutas/CarolineDrumond/ensaio/0039-04_1200.jpg", "descricao": "0039-04_1200", "ordem": 4}, {"foto": "img/terapeutas/CarolineDrumond/ensaio/0039-05_1800.jpg", "descricao": "0039-05_1800", "ordem": 5}, {"foto": "img/terapeutas/CarolineDrumond/ensaio/0039-06_1200.jpg", "descricao": "0039-06_1200", "ordem": 6}, {"foto": "img/terapeutas/CarolineDrumond/ensaio/0039-07_1200.jpg", "descricao": "0039-07_1200", "ordem": 7}, {"foto": "img/terapeutas/CarolineDrumond/ensaio/0039-08_1200.jpg", "descricao": "0039-08_1200", "ordem": 8}, {"foto": "img/terapeutas/CarolineDrumond/ensaio/0039-09_1800.jpg", "descricao": "0039-09_1800", "ordem": 9}, {"foto": "img/terapeutas/CarolineDrumond/ensaio/0039-10_1800.jpg", "descricao": "0039-10_1800", "ordem": 10}, {"foto": "img/terapeutas/CarolineDrumond/ensaio/0039-12_1800.jpg", "descricao": "0039-12_1800", "ordem": 11}, {"foto": "img/terapeutas/CarolineDrumond/ensaio/0039-13_1200.jpg", "descricao": "0039-13_1200", "ordem": 12}, {"foto": "img/terapeutas/CarolineDrumond/ensaio/0039-14_1200.jpg", "descricao": "0039-14_1200", "ordem": 13}, {"foto": "img/terapeutas/CarolineDrumond/ensaio/0039-15_1200.jpg", "descricao": "0039-15_1200", "ordem": 14}, {"foto": "img/terapeutas/CarolineDrumond/ensaio/0039-16_1800.jpg", "descricao": "0039-16_1800", "ordem": 15}, {"foto": "img/terapeutas/CarolineDrumond/ensaio/0039-17_1200.jpg", "descricao": "0039-17_1200", "ordem": 16}, {"foto": "img/terapeutas/CarolineDrumond/ensaio/0039-18_1200.jpg", "descricao": "0039-18_1200", "ordem": 17}]
5	ENSAIO-0005	ANV-TRP-0005	Ensaio Anavrin	[{"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-01_1200.jpg", "descricao": "0017-01_1200", "ordem": 1}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-02_1200.jpg", "descricao": "0017-02_1200", "ordem": 2}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-03_1200.jpg", "descricao": "0017-03_1200", "ordem": 3}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-04_1200.jpg", "descricao": "0017-04_1200", "ordem": 4}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-05_1200.jpg", "descricao": "0017-05_1200", "ordem": 5}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-06_1800.jpg", "descricao": "0017-06_1800", "ordem": 6}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-07_1200.jpg", "descricao": "0017-07_1200", "ordem": 7}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-08_1200.jpg", "descricao": "0017-08_1200", "ordem": 8}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-09_1200.jpg", "descricao": "0017-09_1200", "ordem": 9}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-10_1200.jpg", "descricao": "0017-10_1200", "ordem": 10}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-11_1200.jpg", "descricao": "0017-11_1200", "ordem": 11}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-12_1200.jpg", "descricao": "0017-12_1200", "ordem": 12}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-13_1200.jpg", "descricao": "0017-13_1200", "ordem": 13}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-14_1200.jpg", "descricao": "0017-14_1200", "ordem": 14}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-15_1200.jpg", "descricao": "0017-15_1200", "ordem": 15}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-16_1200.jpg", "descricao": "0017-16_1200", "ordem": 16}]
6	ENSAIO-0006	ANV-TRP-0006	Ensaio Anavrin	[{"foto": "img/terapeutas/MariaMata/ensaio/0021-01_1200.jpg", "descricao": "0021-01_1200", "ordem": 1}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-02_1200.jpg", "descricao": "0021-02_1200", "ordem": 2}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-03_1200.jpg", "descricao": "0021-03_1200", "ordem": 3}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-04_1800.jpg", "descricao": "0021-04_1800", "ordem": 4}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-05_1200.jpg", "descricao": "0021-05_1200", "ordem": 5}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-06_1200.jpg", "descricao": "0021-06_1200", "ordem": 6}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-07_1200.jpg", "descricao": "0021-07_1200", "ordem": 7}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-08_1200.jpg", "descricao": "0021-08_1200", "ordem": 8}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-09_1200.jpg", "descricao": "0021-09_1200", "ordem": 9}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-10_1200.jpg", "descricao": "0021-10_1200", "ordem": 10}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-11_1200.jpg", "descricao": "0021-11_1200", "ordem": 11}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-12_1200.jpg", "descricao": "0021-12_1200", "ordem": 12}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-13_1200.jpg", "descricao": "0021-13_1200", "ordem": 13}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-14_1200.jpg", "descricao": "0021-14_1200", "ordem": 14}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-15_1200.jpg", "descricao": "0021-15_1200", "ordem": 15}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-16_1200.jpg", "descricao": "0021-16_1200", "ordem": 16}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-17_1200.jpg", "descricao": "0021-17_1200", "ordem": 17}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-18_1200.jpg", "descricao": "0021-18_1200", "ordem": 18}]
9	ENSAIO-0009	ANV-TRP-0009	Ensaio Anavrin	[{"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-01_1200.jpg", "descricao": "0038-01_1200", "ordem": 1}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-02_1200.jpg", "descricao": "0038-02_1200", "ordem": 2}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-03_1200.jpg", "descricao": "0038-03_1200", "ordem": 3}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-04_1200.jpg", "descricao": "0038-04_1200", "ordem": 4}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-05_1200.jpg", "descricao": "0038-05_1200", "ordem": 5}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-06_1200.jpg", "descricao": "0038-06_1200", "ordem": 6}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-07_1200.jpg", "descricao": "0038-07_1200", "ordem": 7}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-08_1200.jpg", "descricao": "0038-08_1200", "ordem": 8}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-09_1200.jpg", "descricao": "0038-09_1200", "ordem": 9}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-10_1200.jpg", "descricao": "0038-10_1200", "ordem": 10}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-11_1800.jpg", "descricao": "0038-11_1800", "ordem": 11}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-12_1200.jpg", "descricao": "0038-12_1200", "ordem": 12}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-13_1200.jpg", "descricao": "0038-13_1200", "ordem": 13}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-16_1200.jpg", "descricao": "0038-16_1200", "ordem": 14}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-18_1200.jpg", "descricao": "0038-18_1200", "ordem": 15}]
10	ENSAIO-0010	ANV-TRP-0010	Ensaio Anavrin	[{"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-01.jpg", "descricao": "lisa-introducing-lisa-01", "ordem": 1}, {"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-02.jpg", "descricao": "lisa-introducing-lisa-02", "ordem": 2}, {"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-03.jpg", "descricao": "lisa-introducing-lisa-03", "ordem": 3}, {"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-04.jpg", "descricao": "lisa-introducing-lisa-04", "ordem": 4}, {"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-05.jpg", "descricao": "lisa-introducing-lisa-05", "ordem": 5}, {"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-06.jpg", "descricao": "lisa-introducing-lisa-06", "ordem": 6}, {"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-07.jpg", "descricao": "lisa-introducing-lisa-07", "ordem": 7}, {"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-08.jpg", "descricao": "lisa-introducing-lisa-08", "ordem": 8}, {"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-11.jpg", "descricao": "lisa-introducing-lisa-11", "ordem": 9}, {"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-12.jpg", "descricao": "lisa-introducing-lisa-12", "ordem": 10}, {"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-13.jpg", "descricao": "lisa-introducing-lisa-13", "ordem": 11}, {"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-14.jpg", "descricao": "lisa-introducing-lisa-14", "ordem": 12}, {"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-15.jpg", "descricao": "lisa-introducing-lisa-15", "ordem": 13}]
11	ENSAIO-0011	ANV-TRP-0011	Ensaio Anavrin	[{"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-01.jpg", "descricao": "0005-01", "ordem": 1}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-02.jpg", "descricao": "0005-02", "ordem": 2}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-03.jpg", "descricao": "0005-03", "ordem": 3}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-04.jpg", "descricao": "0005-04", "ordem": 4}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-05.jpg", "descricao": "0005-05", "ordem": 5}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-06.jpg", "descricao": "0005-06", "ordem": 6}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-07.jpg", "descricao": "0005-07", "ordem": 7}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-08.jpg", "descricao": "0005-08", "ordem": 8}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-09.jpg", "descricao": "0005-09", "ordem": 9}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-10.jpg", "descricao": "0005-10", "ordem": 10}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-11.jpg", "descricao": "0005-11", "ordem": 11}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-12.jpg", "descricao": "0005-12", "ordem": 12}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-13.jpg", "descricao": "0005-13", "ordem": 13}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-14.jpg", "descricao": "0005-14", "ordem": 14}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-15.jpg", "descricao": "0005-15", "ordem": 15}]
12	ENSAIO-0011	ANV-TRP-0012	Ensaio Anavrin	[{"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-01_1800.jpg", "descricao": "0004-01_1800", "ordem": 1}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-02_1200.jpg", "descricao": "0004-02_1200", "ordem": 2}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-03_1200.jpg", "descricao": "0004-03_1200", "ordem": 3}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-04_1200.jpg", "descricao": "0004-04_1200", "ordem": 4}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-05_1200.jpg", "descricao": "0004-05_1200", "ordem": 5}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-06_1200.jpg", "descricao": "0004-06_1200", "ordem": 6}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-07_1200.jpg", "descricao": "0004-07_1200", "ordem": 7}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-08_1800.jpg", "descricao": "0004-08_1800", "ordem": 8}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-09_1800.jpg", "descricao": "0004-09_1800", "ordem": 9}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-10_1200.jpg", "descricao": "0004-10_1200", "ordem": 10}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-11_1200.jpg", "descricao": "0004-11_1200", "ordem": 11}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-12_1200.jpg", "descricao": "0004-12_1200", "ordem": 12}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-13_1800.jpg", "descricao": "0004-13_1800", "ordem": 13}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-14_1200.jpg", "descricao": "0004-14_1200", "ordem": 14}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-15_1200.jpg", "descricao": "0004-15_1200", "ordem": 15}]
21	ENSAIO-0AA716A1	ANV-TRP-431A9C7B	Ensaio Marli Malu Sales	[{"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/6793b59ed0fa4e67a6610535d1b58644.jpg", "descricao": "0199 02 1200", "ordem": 1}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/9c8c3604072b4dcc9cd5d55693e00848.jpg", "descricao": "0199 06 1200", "ordem": 2}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/7a0739cd45bc475bb7bc9112a5041dd0.jpg", "descricao": "0199 07 1200", "ordem": 3}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/d55a015629cf49028baa46b811ca475c.jpg", "descricao": "0200 03 1200", "ordem": 4}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/9b1222c8ab1145099fa15e6c1305f13c.jpg", "descricao": "0200 04 1200", "ordem": 5}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/6559d3d98a944b35bf3937e77869ca10.jpg", "descricao": "0200 05 1200", "ordem": 6}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/d400f22ec3604ed48c46c205e7c664f5.jpg", "descricao": "0200 09 1200", "ordem": 7}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/0a4ba64bacb24571848b11ba1cec66d2.jpg", "descricao": "1208 02 1200", "ordem": 8}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/65f80203d36b44cdbca0a1a939135c27.jpg", "descricao": "1208 03 1200", "ordem": 9}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/30b2ab3a2c924a199beae5fdaedcdbf8.jpg", "descricao": "1208 04 1200", "ordem": 10}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/de8f6bcfa9a74979a6af3f533587a8d4.jpg", "descricao": "1208 05 1200", "ordem": 11}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/e968dd0677334670af1bf12fb478a157.jpg", "descricao": "1208 06 1200", "ordem": 12}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/108d2b2de8e141fb96d00c8e2051a6b7.jpg", "descricao": "1208 07 1200", "ordem": 13}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/a8f1dfd7e0cb456bb55f71112074d6f2.jpg", "descricao": "1208 08 1200", "ordem": 14}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/6f59bbf6c750437dbf7dc588072d2b52.jpg", "descricao": "1208 09 1200", "ordem": 15}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/084843f5e08a4891ae5684b043ec6bc2.jpg", "descricao": "1209 02 1200", "ordem": 16}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/ec47d1bfef234a85a4788038c21cfd2c.jpg", "descricao": "1209 03 1200", "ordem": 17}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/f52a8cd3bbbe40c28bfee3894f18b372.jpg", "descricao": "1209 04 1200", "ordem": 18}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/81546f24f7684465a77c9550e2d98287.jpg", "descricao": "2119 01 1200", "ordem": 19}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/274b668e88a243708d86f4269a0a9b93.jpg", "descricao": "2119 02 1200", "ordem": 20}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/1188c04e8f2d4052af0a906089330adf.jpg", "descricao": "2119 03 1200", "ordem": 21}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/73e89da54a704b48ac60a8cab3e9e869.jpg", "descricao": "2119 04 1200", "ordem": 22}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/9debbc4b9cac461b81cfcf89effdce9d.jpg", "descricao": "2119 05 1200", "ordem": 23}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/e7f36f0a6de14a2289393a35d1ed6015.jpg", "descricao": "2119 06 1200", "ordem": 24}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/413b455e78d84bc0afd2d2a36833f661.jpg", "descricao": "2119 07 1200", "ordem": 25}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/080e506aefa84b7b9ed044ecfbc02eb9.jpg", "descricao": "2119 08 1200", "ordem": 26}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/52584aa1d06e44a088f9e7e901ce68be.jpg", "descricao": "2119 09 1200", "ordem": 27}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/3c53647d51194bfc975b7916dc1ed398.jpg", "descricao": "2119 10 1200", "ordem": 28}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/40853d7901784256a343aa6225fbcf78.jpg", "descricao": "2119 11 1200", "ordem": 29}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/8d59e368cf9b48de8ebb772875d5f6da.jpg", "descricao": "2119 12 1200", "ordem": 30}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/81a6b51c0ac94b999adac07f90d513da.jpg", "descricao": "2119 13 1200", "ordem": 31}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/ae9c10d1c1d440f3a202c0c7f32e6534.jpg", "descricao": "2119 14 1200", "ordem": 32}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/3c9a9b9ee06b4b5fb74b327d601452c3.jpg", "descricao": "2119 15 1200", "ordem": 33}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/7ac568ece95644658acd8e3b3860a8af.jpg", "descricao": "2119 16 1200", "ordem": 34}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/d8d1e1623fae47f8be893105f727d8de.jpg", "descricao": "001", "ordem": 35}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/29813eb9c4764e89b88376d4af8d6262.jpg", "descricao": "002", "ordem": 36}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/777ba756a9474d7b8fdbe5e9c28547c2.jpg", "descricao": "003", "ordem": 37}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/385b693734ad403591cacfbff9f4419c.jpg", "descricao": "004", "ordem": 38}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/75e4046a4e404e51b3e98d63e03ff6ad.jpg", "descricao": "005", "ordem": 39}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/fb6d0df060ef4509b839819b17227e02.jpg", "descricao": "006", "ordem": 40}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/1f54110f4ebb4c36a97691b250818e37.jpg", "descricao": "007", "ordem": 41}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/f89e8ef611e341fe8751ae5b833c313e.jpg", "descricao": "008", "ordem": 42}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/12321a440e004839bd892eab6a5b871d.jpg", "descricao": "009", "ordem": 43}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/ca0ae5d9c2704b5fa34e41971b30f82a.jpg", "descricao": "010", "ordem": 44}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/aeb4ba4f14694093a707ee07acd51106.jpg", "descricao": "011", "ordem": 45}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/d1272c1332ac4794a30a2883c538e810.jpg", "descricao": "012", "ordem": 46}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/ef4df383927149989a6622d5b82365d4.jpg", "descricao": "013", "ordem": 47}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/29bfe14b9612443095ec715a0ef1fda9.jpg", "descricao": "014", "ordem": 48}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/cb02e8c928314620b966dcdb45f962d0.jpg", "descricao": "015", "ordem": 49}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/d92d6b94d09f48039888151913fcac0a.jpg", "descricao": "016", "ordem": 50}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/c2bfc459e0ef45888cbf79bad0c1fe88.jpg", "descricao": "017", "ordem": 51}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/944458d54c964f4a84a3d7ca5a5e25a3.jpg", "descricao": "018", "ordem": 52}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/38699ffa53c943e4a8ed459a1e6377db.jpg", "descricao": "019", "ordem": 53}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/9bbd6765b3bb44d2b7f0402416321fb4.jpg", "descricao": "020", "ordem": 54}]
19	ENSAIO-9C263E41	ANV-TRP-CB20B102	Ensaio Cláudia Vera Novaes	[{"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/65ff90f7184848249e44e0cc80827da9.jpg", "descricao": "0036 01 1200", "ordem": 1}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/d0538dde394d4c4aaaba1620a1d4a8c1.jpg", "descricao": "0036 02 1200", "ordem": 2}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/f5aebb56802b46c4bef749488f9d6753.jpg", "descricao": "0036 03 1200", "ordem": 3}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/1a54e68fd5dc408289a292b816c305f6.jpg", "descricao": "0036 04 1200", "ordem": 4}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/d41a0580706c4bc88def9cee8fcee9d6.jpg", "descricao": "0036 05 1200", "ordem": 5}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/39055c5b6a344c7d86c6d5ee0417af2f.jpg", "descricao": "0036 06 1200", "ordem": 6}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/4711619a335942178eabb8dc711707a3.jpg", "descricao": "0036 07 1800", "ordem": 7}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/80dc92edc09a4789a45a7365a25211c7.jpg", "descricao": "0036 08 1200", "ordem": 8}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/97297ae2fc754de699d0143c2412b544.jpg", "descricao": "0036 09 1200", "ordem": 9}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/737fb1abcf7e45ba92199e821efac827.jpg", "descricao": "0036 10 1800", "ordem": 10}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/4280a7d0173144c388616f846dc48bed.jpg", "descricao": "0036 11 1800", "ordem": 11}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/f9fc4eefd9224486b93e68cd9efd3043.jpg", "descricao": "0036 12 1800", "ordem": 12}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/2b088c7b7ef44e5aa6478a0d09db4b94.jpg", "descricao": "0036 13 1200", "ordem": 13}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/dcaf9ccd4f4c407d91d8ad1110aef4d5.jpg", "descricao": "0036 14 1800", "ordem": 14}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/67bc26b33b65460b83b76d79f8d8a153.jpg", "descricao": "0036 15 1200", "ordem": 15}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/f709d6c3d14c40bca9643a49159e30f7.jpg", "descricao": "0036 16 1800", "ordem": 16}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/7bdb419f06914121804c1e65c853455d.jpg", "descricao": "0036 17 1200", "ordem": 17}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/911b1f2d86d149489024fd26ddfdb656.jpg", "descricao": "0036 18 1200", "ordem": 18}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/23c54e48923240c2b0ce51dc4c1eba89.jpg", "descricao": "Breathtaking Brunette Klaudia 01", "ordem": 19}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/589e97c592684347be388412983ef5b8.jpg", "descricao": "Breathtaking Brunette Klaudia 02", "ordem": 20}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/62978f03542140729513ea97d3305a8d.jpg", "descricao": "Breathtaking Brunette Klaudia 03", "ordem": 21}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/a100e9aecce24e049917a0e0d44ea600.jpg", "descricao": "Breathtaking Brunette Klaudia 04", "ordem": 22}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/2f407445475741f7a2e374f645684070.jpg", "descricao": "Breathtaking Brunette Klaudia 05", "ordem": 23}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/c575f2fa2eb647228e604300d5a58fb6.jpg", "descricao": "Breathtaking Brunette Klaudia 06", "ordem": 24}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/f12f364d486f4eba810125a8d3f43159.jpg", "descricao": "Breathtaking Brunette Klaudia 07", "ordem": 25}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/e145980a2228409385ac32bfa005fbe9.jpg", "descricao": "Breathtaking Brunette Klaudia 08", "ordem": 26}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/3a1a16f7488f417888c0b9bdcf3af6d3.jpg", "descricao": "Breathtaking Brunette Klaudia 09", "ordem": 27}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/d3b2131453044c708a9fad9293f1f7b0.jpg", "descricao": "Breathtaking Brunette Klaudia 10", "ordem": 28}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/2463e862b88646e29c33a2e8c87603a6.jpg", "descricao": "Breathtaking Brunette Klaudia 11", "ordem": 29}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/f942fdc9fc854f46a085a7f90764b672.jpg", "descricao": "Breathtaking Brunette Klaudia 12", "ordem": 30}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/688e9a2820cb4b78ade0d671cd255ab9.jpg", "descricao": "Curvy Klaudia Poses Eroticaly 01", "ordem": 31}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/213744d2ac9f4f06b725c91e08fdcd4a.jpg", "descricao": "0001 01", "ordem": 32}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/6fef4924244344cbadbe4e90d5b96737.jpg", "descricao": "0001 02", "ordem": 33}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/36ea5f097e4245d59e3e398b549892d5.jpg", "descricao": "0001 03", "ordem": 34}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/15ac3139faad4c08a6d5772651271a80.jpg", "descricao": "0001 04", "ordem": 35}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/7f60e2cb3e534020b3f6b4e291545d69.jpg", "descricao": "0001 05", "ordem": 36}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/87db44c954304f6d80eb409d967a9b66.jpg", "descricao": "0001 06", "ordem": 37}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/dfea36a2ee3d4a3b847cfbdc4f773035.jpg", "descricao": "0001 08", "ordem": 38}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/cb67e75459bc448b80419308e22737c2.jpg", "descricao": "0001 09", "ordem": 39}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/7a49d4d8f0e34a9f8ffd8242b6070bd8.jpg", "descricao": "0001 10", "ordem": 40}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/801a727bbc79477eb77ecf88696fe3fc.jpg", "descricao": "0001 11", "ordem": 41}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/138fe2e6fb6a4b01af4314c833b69685.jpg", "descricao": "0001 12", "ordem": 42}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/59cfc74cc7904a9c8b0ed8663506bb85.jpg", "descricao": "0001 13", "ordem": 43}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/98e6292573f241cea4ce1cac3e5fd310.jpg", "descricao": "0001 14", "ordem": 44}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/1fe4b542f2ef4540aef82eabcce4a606.jpg", "descricao": "0001 16", "ordem": 45}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/71f413d440cb4252846e353707d4e926.jpg", "descricao": "0001 17", "ordem": 46}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/432bca313db34f1b84c63dbe6632c026.jpg", "descricao": "0001 18", "ordem": 47}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/27754663a1784914aa2f7dfe2dfc288a.jpg", "descricao": "0001 19", "ordem": 48}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/3295d8d8f9d4475da22916e7b21e6915.jpg", "descricao": "0001 20", "ordem": 49}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/a30ae293055b4757953cdd1c58ae0863.jpg", "descricao": "0005 01 1", "ordem": 50}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/478a85bafc4c4a838d2d983c05cd739a.jpg", "descricao": "0005 01", "ordem": 51}]
18	ENSAIO-7C99D16C	ANV-TRP-53E7B36A	Ensaio Emilly Silvana Drumond	[{"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/a347ff52009544b5a365051f5677138d.jpg", "descricao": "0001 01 1200 1", "ordem": 1}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/8a9a257d661d472482b82a9cf0bb6c9b.jpg", "descricao": "0001 02 1800", "ordem": 2}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/20bfcd1b8ac84564811cc91dd93d4239.jpg", "descricao": "0001 03 1200", "ordem": 3}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/41175d92fa8a4ae8891295dac3b06519.jpg", "descricao": "0001 04 1200", "ordem": 4}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/d50b1030079648148b9fdcdafd201c09.jpg", "descricao": "0001 05 1200", "ordem": 5}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/9256ebc7596c49afa7756865a2181953.jpg", "descricao": "0001 06 1200", "ordem": 6}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/57b29181f27f45729a54e49c27be33d1.jpg", "descricao": "0001 07 1200", "ordem": 7}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/07bd01e5f8e14d3d8654494a052272a6.jpg", "descricao": "0001 08 1200", "ordem": 8}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/e001b36a945c4e4dab3df6c4f59f655f.jpg", "descricao": "0001 09 1200", "ordem": 9}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/8c7aee468671431d86024985daaed8ff.jpg", "descricao": "0001 10 1800", "ordem": 10}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/bb75f4254b744771b049adafb8941db5.jpg", "descricao": "0001 11 1200", "ordem": 11}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/9daf6f4bd838491db761b76eb754262d.jpg", "descricao": "0001 12 1200", "ordem": 12}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/254ea41203514b6d9b7a750ba7affe2b.jpg", "descricao": "0001 13 1200", "ordem": 13}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/ef80b1db2a7e4e79bcba0da6ccb8b05c.jpg", "descricao": "0001 14 1800", "ordem": 14}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/44d8229fefb2456182edc71abfe603f9.jpg", "descricao": "0001 15 1800", "ordem": 15}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/26658c165d1145b0a3b605b360d234af.jpg", "descricao": "0001 16 1800", "ordem": 16}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/557661f976be40dcba6fa945119f1ef5.jpg", "descricao": "0001 17 1800", "ordem": 17}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/3253b1005c04483cba48523e7ca1b056.jpg", "descricao": "0001 01 1200", "ordem": 18}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/afaa2f2f14d1448880db82b468d591e1.jpg", "descricao": "0001 02 2400", "ordem": 19}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/7cd5171f5b7348b49b307127d1104f66.jpg", "descricao": "0001 03 1200", "ordem": 20}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/da0c923740a7450b97d30905c7ec5d5c.jpg", "descricao": "0001 04 1200", "ordem": 21}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/dce3ab949c3e4ac89715a3395366055d.jpg", "descricao": "0001 05 1200", "ordem": 22}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/909b37a4bc544997bb7bc8967be60747.jpg", "descricao": "0001 06 1200", "ordem": 23}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/62dab23150c04753978fa2f8242ff324.jpg", "descricao": "0001 07 1200", "ordem": 24}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/054070dbe5a94ed5aa3dbf9c6007ad54.jpg", "descricao": "0001 08 1200", "ordem": 25}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/51d554238b804c67b107e93dff637b4e.jpg", "descricao": "0001 09 1200", "ordem": 26}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/e2a74183d11c4c32b51e539ac7ea1420.jpg", "descricao": "0001 10 2400", "ordem": 27}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/df039715d60b40b49a7362a70b3af72a.jpg", "descricao": "0001 11 1200", "ordem": 28}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/f89f07e2fc2f4f12b07a42e21e715747.jpg", "descricao": "0001 12 1200", "ordem": 29}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/129dd24db27248e8a8d702b959693012.jpg", "descricao": "0001 13 1200", "ordem": 30}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/87392365b21a44529480c1893011fa7d.jpg", "descricao": "0001 14 2400", "ordem": 31}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/0f8c52d3626446299b493e5d948624cc.jpg", "descricao": "0001 15 2400", "ordem": 32}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/a6730c2b4f7e499592ff09596f536b53.jpg", "descricao": "0001 16 2400", "ordem": 33}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/cb9eba10230848efbbb40dcb88bb39f8.jpg", "descricao": "0001 17 2400", "ordem": 34}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/383fe91b1d8f4f2597efc2947f937a06.jpg", "descricao": "001", "ordem": 35}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/3af6f640f12641d0bdc2160932677fd7.jpg", "descricao": "002", "ordem": 36}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/098588d8f0c34e2cbead8cc21b14a7bd.jpg", "descricao": "003", "ordem": 37}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/93b1d3ff3f3b4771a72cc813f4b6029b.jpg", "descricao": "004", "ordem": 38}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/d5343d70621f4c42a0fa4c446ccb2b68.jpg", "descricao": "005", "ordem": 39}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/db12275170db4de28d8a0bde0b44e1c5.jpg", "descricao": "006", "ordem": 40}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/c96d24c01c8c4733b8ca5d56c3b64628.jpg", "descricao": "007", "ordem": 41}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/10f6e020cc5b4b08ab4a9bfb5315b4ae.jpg", "descricao": "008", "ordem": 42}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/3fec02e2911441c8aea7a96cf95d3750.jpg", "descricao": "009", "ordem": 43}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/27fb688899d8429281d6cb60b3268266.jpg", "descricao": "010", "ordem": 44}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/b8e2ed13119d4dbc9977bb2286d45bb5.jpg", "descricao": "011", "ordem": 45}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/28cd5ab46dea49869a9f7d8a4c985b1c.jpg", "descricao": "012", "ordem": 46}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/dbbdb75042e34c9cbf906de199269fa3.jpg", "descricao": "013", "ordem": 47}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/6f5aca7564864af2878373d8f1f2f251.jpg", "descricao": "014", "ordem": 48}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/96896c02ef5d4e9399e899a39514f482.jpg", "descricao": "015", "ordem": 49}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/74969a2a61b940c89774fc9c577cf111.jpg", "descricao": "016", "ordem": 50}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/8992a93fe8f94c71ada694a5db1da92c.jpg", "descricao": "017", "ordem": 51}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/f3c6f838c47d4ca092ed6d2df211ddd9.jpg", "descricao": "018", "ordem": 52}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/8440bee1d84f4e49b431369917272da8.jpg", "descricao": "019", "ordem": 53}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/8620ef4082854a68ba5f655ef6d5f725.jpg", "descricao": "020", "ordem": 54}]
22	ENSAIO-975B51F7	ANV-TRP-64807A59	Ensaio Laís Vitória Bárbara Fogaça	[{"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/14f944248f3745a58aeda084b65e2232.jpg", "descricao": "Hailee Rain Wet Tits 01", "ordem": 1}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/cba708cb7e234c70842a58fb06e42900.jpg", "descricao": "Hailee Rain Wet Tits 02 1", "ordem": 2}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/b37e693192e54f3c9008418ee20ad995.jpg", "descricao": "Hailee Rain Wet Tits 02", "ordem": 3}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/000618b49cda4682a2b748ae1f92b934.jpg", "descricao": "Hailee Rain Wet Tits 03 1", "ordem": 4}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/cc0ac15c5a144102b844df111b3e917e.jpg", "descricao": "Hailee Rain Wet Tits 03", "ordem": 5}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/eb7eee6c5008417993e9601ed1098850.jpg", "descricao": "Hailee Rain Wet Tits 04", "ordem": 6}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/6d0177f0550a4b0abf1c2d07cf8f28a2.jpg", "descricao": "Hailee Rain Wet Tits 05", "ordem": 7}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/b3ae9c84d4ac4596b8e0e3f3656fbe41.jpg", "descricao": "Hailee Rain Wet Tits 06", "ordem": 8}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/4c386da276c343d48d6c0b96f894d503.jpg", "descricao": "Hailee Rain Wet Tits 07", "ordem": 9}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/65bef9646c6e452f832b4ed3c46bf81d.jpg", "descricao": "Hailee Rain Wet Tits 08", "ordem": 10}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/93b9189214b042af924afbe022dab957.jpg", "descricao": "Hailee Rain Wet Tits 09", "ordem": 11}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/23012559963d4618a65721aece079824.jpg", "descricao": "Hailee Rain Wet Tits 10", "ordem": 12}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/49ef4a3ef74b4ade85a6dcdad37d03bc.jpg", "descricao": "Hailee Rain Wet Tits 11", "ordem": 13}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/2a2dfdaf92db48b9abc572d9d07e156a.jpg", "descricao": "Hailee Rain Wet Tits 12", "ordem": 14}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/9bc9706a98a848b5a8e23ee4bb186a18.jpg", "descricao": "Hailee Rain Wet Tits 13", "ordem": 15}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/ad0783fdcba24d72887b4206601ab76b.jpg", "descricao": "Hailee Rain Wet Tits 14", "ordem": 16}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/975aa4dbe06d44c5bc7142e666b9284a.jpg", "descricao": "Hailee Rain Wet Tits 15", "ordem": 17}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/c45fd788a927486489caf16a7b18c33d.jpg", "descricao": "Kristen Pyles Perfection 01", "ordem": 18}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/debc1678610e40d6bb7be7678f84b465.jpg", "descricao": "0002 01 1200", "ordem": 19}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/e7e8d5a00c6b4b579bc3d4d2574b330e.jpg", "descricao": "0002 02 1200", "ordem": 20}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/1b579fbd9240425b9e3799661ffd5ca4.jpg", "descricao": "0002 03 1200", "ordem": 21}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/1df092254b6545d7af2ee92bff04f3f9.jpg", "descricao": "0002 04 1200", "ordem": 22}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/b2464cb609794cdf99eea75755bf578f.jpg", "descricao": "0002 05 1200", "ordem": 23}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/ea78392e070447dda08e5dd1bdb03efa.jpg", "descricao": "0002 06 1200", "ordem": 24}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/7c1eb3dea879456dbb3e959c342834f8.jpg", "descricao": "0002 07 2400", "ordem": 25}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/25188a1f3e7d47ce9407f3c103ca4d84.jpg", "descricao": "0002 08 2400", "ordem": 26}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/3acebcef776942b5b69f461c08823c85.jpg", "descricao": "0002 09 1200", "ordem": 27}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/e70199175e6648068eaa6c54a6683551.jpg", "descricao": "0002 10 1200", "ordem": 28}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/623a5ee92acc4b5db94f2eb9cd07417d.jpg", "descricao": "0002 11 1200", "ordem": 29}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/e4bfdba67a7244faaa5ae25932a3aab0.jpg", "descricao": "0002 12 1200", "ordem": 30}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/ec9d82468d2c46c8ac7f857f29652a2f.jpg", "descricao": "0002 13 1200", "ordem": 31}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/b7b8925472c94edbafa66225b381c27b.jpg", "descricao": "0002 14 2400", "ordem": 32}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/0d3d5583064347518aac5afbfca45790.jpg", "descricao": "0002 15 2400", "ordem": 33}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/423dbf7c945e44b693b7f4b238e89212.jpg", "descricao": "001", "ordem": 34}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/e408721fddd14cd1a0505e02174c4524.jpg", "descricao": "002", "ordem": 35}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/30323e3816b84db4b83e44fdd7768e05.jpg", "descricao": "003", "ordem": 36}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/22a317805ef845708db9423a4ad737c2.jpg", "descricao": "004", "ordem": 37}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/09c7d6dc379542db8f0549feadb96c74.jpg", "descricao": "005", "ordem": 38}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/8ea1a1e19b4f4d29a7ebfcd5d7e8deab.jpg", "descricao": "006", "ordem": 39}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/17041d8717e54c50bb52c2fcce15d6f4.jpg", "descricao": "007", "ordem": 40}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/c34abf4700534f02ba105a73f3300be6.jpg", "descricao": "008", "ordem": 41}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/125f975d817246ab99d2b037601ddfd1.jpg", "descricao": "009", "ordem": 42}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/4a4459db7e1f4477aec633d02a23b282.jpg", "descricao": "010", "ordem": 43}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/9df88c5ef6764c84aa37e1f7632beac6.jpg", "descricao": "011", "ordem": 44}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/e2534854d9ae4ff88dda740fc459465e.jpg", "descricao": "012", "ordem": 45}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/a5d32da4787a49439bea1e986f6909b3.jpg", "descricao": "013", "ordem": 46}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/96ed0d795900408eb4f05f4451d1d97b.jpg", "descricao": "014", "ordem": 47}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/c2cb3ef5eef84be88738e44820954b15.jpg", "descricao": "015", "ordem": 48}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/86625a30d747497b9d9ff7228908f14b.jpg", "descricao": "016", "ordem": 49}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/9ae6a25ceb4345f7938266bea54a5b6a.jpg", "descricao": "017", "ordem": 50}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/3790e8ec1db442ec9b0b18ef0ac07cfb.jpg", "descricao": "018", "ordem": 51}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/d75ff00d56614e10b08320bb39bbf2bf.jpg", "descricao": "019", "ordem": 52}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/f5b51e06a38c4611b0e07c45efe68468.jpg", "descricao": "020", "ordem": 53}]
24	ENSAIO-101676C7	ANV-TRP-B960B879	Ensaio Débora Fernanda Moreira	[{"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/15a208c7f88144e48411dfb73e9ca3e1.jpg", "descricao": "0002 01 1200", "ordem": 1}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/8b8216f3a59944679b0fce0f77663b0b.jpg", "descricao": "0002 02 1200", "ordem": 2}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/d36f59a28b414e57aeeeabb72d5b74da.jpg", "descricao": "0002 03 1200", "ordem": 3}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/84f0049ada6141a7b4f41966c1fffb37.jpg", "descricao": "0002 04 1200", "ordem": 4}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/e6376983328f40b5b8a049c98f00f77d.jpg", "descricao": "0002 05 1200", "ordem": 5}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/937febbaecb2432b951524d87ab9363f.jpg", "descricao": "0002 06 1200", "ordem": 6}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/de9a045338064f52891299ef4a6d0ed7.jpg", "descricao": "0002 07 2400", "ordem": 7}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/92d5a44781c542e8aff0555953a602a6.jpg", "descricao": "0002 08 2400", "ordem": 8}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/e64d960697e3425c8ac0752de17d6acd.jpg", "descricao": "0002 09 1200", "ordem": 9}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/8553db335efa4a0a87e8b3d3c831caa8.jpg", "descricao": "0002 10 1200", "ordem": 10}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/e7297a5bc9144001a947abf8a018bfbe.jpg", "descricao": "0002 11 1200", "ordem": 11}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/5a77bc7c9a6c4671a82dec0963ec2da1.jpg", "descricao": "0002 12 1200", "ordem": 12}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/24e8271499e34acbab2edccf7cf8e3b8.jpg", "descricao": "0002 13 1200", "ordem": 13}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/2b4e74609e084de4a509658bf608817f.jpg", "descricao": "0002 14 2400", "ordem": 14}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/baf12dea039f49c2ad4d6d23c49644f1.jpg", "descricao": "0002 15 2400", "ordem": 15}]
23	ENSAIO-5099D208	ANV-TRP-D742A56A	Ensaio Liz Silvana Sarah Moura	[{"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/3485f19c435d43d2b62fff5fe337f187.jpg", "descricao": "0001 01", "ordem": 1}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/ceb0daea3bc94b54b1d57cf932d78945.jpg", "descricao": "0001 02", "ordem": 2}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/081ea6272df648b5b33dc1341fbd9eff.jpg", "descricao": "0001 03", "ordem": 3}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/2263ef3f893345108082867f91f41d33.jpg", "descricao": "0001 04", "ordem": 4}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/0bd243f6176e45b7972817bf02ea1f12.jpg", "descricao": "0001 05", "ordem": 5}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/b88a44e740fc442b86e472ee32082624.jpg", "descricao": "0001 06", "ordem": 6}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/109a85d42e554d408ee903d1560a5570.jpg", "descricao": "0001 08", "ordem": 7}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/21ebfa1e6c7749e29946cca90003d2e5.jpg", "descricao": "0001 09", "ordem": 8}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/a0b588fb392749e2bcda72759d8d9316.jpg", "descricao": "0001 10", "ordem": 9}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/d6785c2d355a4f05ad817c4a7cc4c270.jpg", "descricao": "0001 11", "ordem": 10}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/faae98eac7d14f5ab9f2d048305a2797.jpg", "descricao": "0001 12", "ordem": 11}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/4685709a8d3f479e8d26d141e1f83aa3.jpg", "descricao": "0001 13", "ordem": 12}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/2927a11b50104b6cadd1175df317820c.jpg", "descricao": "0001 14", "ordem": 13}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/71a3994a955e4c3f8dabbc7742aea2ac.jpg", "descricao": "0001 16", "ordem": 14}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/b10e1ba0575f4f09b5f10383d03d9be9.jpg", "descricao": "0001 17", "ordem": 15}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/7ad73fad91244c8d9bf8afd3e7310f48.jpg", "descricao": "0001 18", "ordem": 16}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/7404df27c8b1425fabdc9e0ba66f9cc8.jpg", "descricao": "0001 19", "ordem": 17}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/d876176a4b834e10ab0d2bb4a5442cc6.jpg", "descricao": "0001 20", "ordem": 18}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/97c0077f8f274c34bbe5e30b7dca9264.jpg", "descricao": "001", "ordem": 19}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/96e3b9eae1594d26b622e9c99c7bc3ef.jpg", "descricao": "002", "ordem": 20}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/64ccf60879154655ad4a5adf3393af6c.jpg", "descricao": "003", "ordem": 21}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/50de612d9038438aab245cc4164c693f.jpg", "descricao": "004", "ordem": 22}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/9ed2d9c6b8cc48dd94e9b17a4c215681.jpg", "descricao": "005", "ordem": 23}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/b891ca9f4e404f8481d5764edc23d3b4.jpg", "descricao": "006", "ordem": 24}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/83d57eb8ab9b45018fc747e48fdd1ed8.jpg", "descricao": "007", "ordem": 25}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/8df7e88627ce45679dda1e6d0c6689b5.jpg", "descricao": "008", "ordem": 26}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/29757f9b0654422e9fd06e1209f2b53f.jpg", "descricao": "009", "ordem": 27}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/9296ca04ae9b4731b2ca41f6639fe7d7.jpg", "descricao": "010", "ordem": 28}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/f2f822328f394414ae465750700ea719.jpg", "descricao": "011", "ordem": 29}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/7bb85eac44fa4710973e6e241fac4a87.jpg", "descricao": "012", "ordem": 30}]
20	ENSAIO-153844FC	ANV-TRP-7806C631	Ensaio Stella Renata Andrea Oliveira	[{"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/5ef74331245e46b2a33dcfcc92891b3e.jpg", "descricao": "0001 01 1200", "ordem": 1}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/4880c952bc3a46648826fde39ee9bbb7.jpg", "descricao": "0001 02 1800", "ordem": 2}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/e0a8bdb1c3c74c98b24b2bd964886ceb.jpg", "descricao": "0001 03 1200", "ordem": 3}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/9a485617d776489698972c3cd24cf5f8.jpg", "descricao": "0001 04 1800", "ordem": 4}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/4ce8408a0e5c4cf48a29b67f0c7090d3.jpg", "descricao": "0001 05 1800", "ordem": 5}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/c81a64cdaf6846d2b6c73b4234258b21.jpg", "descricao": "0001 06 1800", "ordem": 6}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/669c028b34d34215a44baeb4d868662f.jpg", "descricao": "0001 07 1800", "ordem": 7}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/9887c79ac3d74a82a137555366ab713c.jpg", "descricao": "0001 08 1200", "ordem": 8}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/b6496f7159094fe791131e6c501a5721.jpg", "descricao": "0001 09 1200", "ordem": 9}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/cc7e4f19a7564ef3aa482b9646abba22.jpg", "descricao": "0001 10 1200", "ordem": 10}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/7ae92e9dd30e4764bd4ee95918557ad5.jpg", "descricao": "0001 11 1800", "ordem": 11}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/9ded94f9f43e421897b987a5c5460fda.jpg", "descricao": "0001 12 1200", "ordem": 12}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/fbd96c66b6ec4f04959cbd0d6c7af729.jpg", "descricao": "0001 13 1800", "ordem": 13}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/55c7334a767f494cbb61cc4f5d10e2aa.jpg", "descricao": "0001 14 1800", "ordem": 14}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/ba3f7785427b4bbb8672a6b7568f123d.jpg", "descricao": "0032 01 1200", "ordem": 15}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/b3ebc1f9d51b44298b455a12b8318524.jpg", "descricao": "0032 02 1200", "ordem": 16}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/482482dda3314ebbbdb4927621abd7d2.jpg", "descricao": "0032 03 1200", "ordem": 17}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/59422d896b574171a3e71a772ccb65f8.jpg", "descricao": "0032 04 1200", "ordem": 18}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/d279db88380440b9a567071b7c286687.jpg", "descricao": "0032 05 1200", "ordem": 19}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/a99e75e2cca146abbdbcd6d9d82d2a23.jpg", "descricao": "0032 06 1200", "ordem": 20}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/6ac3a85c125648ddbfdd66ebebbfd96c.jpg", "descricao": "0032 07 1200", "ordem": 21}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/5f2a64dba8d6444ca727fc013a5367b9.jpg", "descricao": "0032 08 1200", "ordem": 22}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/5151a51d22384686acd8178f60dee115.jpg", "descricao": "0032 09 1200", "ordem": 23}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/1f494e8235844605b743aca5e4ab212d.jpg", "descricao": "0032 10 1200", "ordem": 24}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/535d432504e4454ba0535e4c721c4bdb.jpg", "descricao": "0032 18 1200", "ordem": 25}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/2f879bf6fe9d475980bd7347088dc059.jpg", "descricao": "0007 01", "ordem": 26}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/32a8ba65ce3e440a8e01c5dda485077d.jpg", "descricao": "0007 02", "ordem": 27}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/6b58642836fd403ca472ade30fb24f89.jpg", "descricao": "0007 03", "ordem": 28}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/e945f2b7ac2d47dbb32a699b15a55dae.jpg", "descricao": "0007 04", "ordem": 29}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/6e069594cc874523bc384d67e0d3361f.jpg", "descricao": "0007 05", "ordem": 30}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/96b35b40a01347f989f0103929bb1b41.jpg", "descricao": "0007 06", "ordem": 31}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/cdca92da1e61458490d673e8ceeed347.jpg", "descricao": "0007 07", "ordem": 32}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/9e4ad297eb8142c8aeee3069ca6caa0d.jpg", "descricao": "0007 08", "ordem": 33}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/6cf853b32dbf4a3d9cdc4cb919c7c866.jpg", "descricao": "0007 09", "ordem": 34}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/f567a5e55a694ae7b51c8942875423df.jpg", "descricao": "0007 10", "ordem": 35}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/1f5912a19abf4273b9958ea0fcee5f09.jpg", "descricao": "0007 11", "ordem": 36}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/dc5fd870bb814bc78158d1c63200b245.jpg", "descricao": "0007 12", "ordem": 37}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/6d640bebd0c54415b03f84fcf0556e23.jpg", "descricao": "0009 01", "ordem": 38}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/f688f54e297c44b790dd352aa6f503cb.jpg", "descricao": "001", "ordem": 39}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/d754dc3346df405e89d4a363bd436d75.jpg", "descricao": "002", "ordem": 40}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/4b687e4b15b6442f8a274c5655a4916c.jpg", "descricao": "003", "ordem": 41}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/520938fd3bfa4b28885c17030687ce81.jpg", "descricao": "004", "ordem": 42}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/e73321dcff8c4e4695178b6e583e7662.jpg", "descricao": "005", "ordem": 43}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/37c39d28915042c593e9fc251a8f1fa9.jpg", "descricao": "006", "ordem": 44}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/3c59625fd35a4c10bf70cfa3adca82f4.jpg", "descricao": "007", "ordem": 45}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/b8fcfb589f5d429da9881f32e69d3bea.jpg", "descricao": "008", "ordem": 46}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/da0e0cb87602450fbacd45a9af3ec100.jpg", "descricao": "009", "ordem": 47}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/dfe7301ff36f4206a222a3430d99b47e.jpg", "descricao": "010", "ordem": 48}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/dcaea33870f74a1788378ec9dbcfb75d.jpg", "descricao": "011", "ordem": 49}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/0ebfdbdeeb6448f5ac1961d453986a1e.jpg", "descricao": "012", "ordem": 50}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/a2cabd870f074dfeaa6f903970c7d2ea.jpg", "descricao": "013", "ordem": 51}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/6a4d420eefac46f783fb10ea9581d592.jpg", "descricao": "014", "ordem": 52}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/3d62da203b6848e8bf655c0e7d44e13e.jpg", "descricao": "015", "ordem": 53}]
25	ENSAIO-E18E6BB2	ANV-TRP-C3C41048	Ensaio Sophia Yasmin Olivia Moraes	[{"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/25d6e847caab44e58acdd9271974af3a.jpg", "descricao": "001", "ordem": 1}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/4328691dfc9045998de3d76380a01c1f.jpg", "descricao": "002", "ordem": 2}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/b8c1d091fe9f4d72a877813e05503c05.jpg", "descricao": "003", "ordem": 3}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/d415b493fdaa49c7aaccdbf5932561d5.jpg", "descricao": "004", "ordem": 4}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/52e2efe8e5a842b780433179060177b1.jpg", "descricao": "005", "ordem": 5}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/19a95ff9805240c2bf39ff949c6377e2.jpg", "descricao": "006", "ordem": 6}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/013945f99d9d4af7bc7e90b83e2bc4a4.jpg", "descricao": "007", "ordem": 7}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/7d99214b582c4417baa98c26502bef06.jpg", "descricao": "008", "ordem": 8}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/015fabc560aa40d1a992cdc871c7d961.jpg", "descricao": "009", "ordem": 9}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/b50f45ed937b4a66886af4c7335e1888.jpg", "descricao": "010", "ordem": 10}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/c8b19df9dee549069e16d875e3c06897.jpg", "descricao": "011", "ordem": 11}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/02ea103d8200470393ea5e756858f612.jpg", "descricao": "012", "ordem": 12}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/2d1db626a8f647a39693916b776e629c.jpg", "descricao": "013", "ordem": 13}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/1110059f217d4115935836e8a839eb8e.jpg", "descricao": "014", "ordem": 14}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/df39bae06f1945ba95a3f094f359e73a.jpg", "descricao": "015", "ordem": 15}]
\.


--
-- Data for Name: historico_atividades; Type: TABLE DATA; Schema: public; Owner: anavrin
--

COPY public.historico_atividades (id, administrador_id, administrador_nome, acao, descricao, terapeuta_id, terapeuta_nome, data_hora) FROM stdin;
2	ADM-0E3766FC	edson	cadastro	Cadastro da terapeuta Liz Silvana Sarah Moura.	ANV-TRP-D742A56A	Liz Silvana Sarah Moura	2026-11-13 13:16:20.378367+00
3	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Liz Silvana Sarah Moura foram atualizados.	ANV-TRP-D742A56A	Liz Silvana Sarah Moura	2026-11-13 13:16:20.378367+00
4	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Cláudia Vera Novaes foram atualizados.	ANV-TRP-CB20B102	Cláudia Vera Novaes	2026-11-13 14:04:15.814761+00
5	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Caroline Daiane Drumond foram atualizados.	ANV-TRP-0004	Caroline Daiane Drumond	2026-11-13 14:04:53.506232+00
6	ADM-0E3766FC	edson	cadastro	Cadastro da terapeuta Débora Fernanda Moreira.	ANV-TRP-B960B879	Débora Fernanda Moreira	2026-11-13 17:41:11.63616+00
7	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Emilly Silvana Drumond foram atualizados.	ANV-TRP-53E7B36A	Emilly Silvana Drumond	2026-11-26 16:24:26.604284+00
8	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Emilly Silvana Drumond foram atualizados.	ANV-TRP-53E7B36A	Emilly Silvana Drumond	2026-11-26 16:27:08.215288+00
9	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Laís Vitória Bárbara Fogaça foram atualizados.	ANV-TRP-64807A59	Laís Vitória Bárbara Fogaça	2026-11-26 16:29:00.394341+00
10	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Liz Silvana Sarah Moura foram atualizados.	ANV-TRP-D742A56A	Liz Silvana Sarah Moura	2026-11-26 16:32:32.435611+00
11	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Marli Malu Sales foram atualizados.	ANV-TRP-431A9C7B	Marli Malu Sales	2026-11-26 16:34:35.520449+00
12	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Stella Renata Andrea Oliveira foram atualizados.	ANV-TRP-7806C631	Stella Renata Andrea Oliveira	2026-11-26 16:41:03.607614+00
13	ADM-0E3766FC	edson	cadastro	Cadastro da terapeuta Sophia Yasmin Olivia Moraes.	ANV-TRP-C3C41048	Sophia Yasmin Olivia Moraes	2026-11-26 16:50:15.988633+00
\.


--
-- Data for Name: status_equipe; Type: TABLE DATA; Schema: public; Owner: anavrin
--

COPY public.status_equipe (id, ordem, valor) FROM stdin;
1	1	NOVA
2	2	RET
3	3	VET
\.


--
-- Data for Name: terapeutas; Type: TABLE DATA; Schema: public; Owner: anavrin
--

COPY public.terapeutas (id, status_equipe, foto_apresentacao, foto_perfil, nome, signo, unidade, idade, experiencia, tipos_atendimento, ativo) FROM stdin;
ANV-TRP-0005	NOVA	img/terapeutas/CatarinaLuna/principal/CatarinaLuna.jpg	img/terapeutas/CatarinaLuna/perfil/CatarinaLuna.jpg	Catarina Luna Rosângela	Leão	Jardins	\N		[]	t
ANV-TRP-0006	NOVA	img/terapeutas/MariaMata/principal/MariaMata.jpg	img/terapeutas/MariaMata/perfil/MariaMata.jpg	Maria Sophia Aline da Mata	Aries	Jardins	\N		[]	t
ANV-TRP-0007	NOVA	img/terapeutas/IsadoraCunha/principal/IsadoraCunha.jpg	img/terapeutas/IsadoraCunha/perfil/IsadoraCunha.jpg	Isadora Caroline da Cunha	Câncer	Jardins	30		[]	t
ANV-TRP-0009	NOVA	img/terapeutas/IsabellyLaura/principal/IsabellyLaura.jpg	img/terapeutas/IsabellyLaura/perfil/IsabellyLaura.jpg	Isabelly Silvana Laura Gomes	Escorpião	Jardins	30		[]	t
ANV-TRP-0010	NOVA	img/terapeutas/LaraAurora/principal/LaraAurora.jpg	img/terapeutas/LaraAurora/perfil/LaraAurora.jpg	Lara Pietra Aurora	Gêmeos	Jardins	29		[]	t
ANV-TRP-0012	NOVA	img/terapeutas/IsabellyGomes/principal/IsabellyGomes.jpg	img/terapeutas/IsabellyGomes/perfil/IsabellyGomes.jpg	Ayla Josefa Daiane Viana	Câncer	Jardins	27		[]	t
ANV-TRP-CB20B102	NOVA	img/terapeutas/cadastradas/458709fb4c814338a7260c7da71346b5.jpg	img/terapeutas/cadastradas/baaedaf79b5b4865acb2ef0343c352cc.jpg	Cláudia Vera Novaes	Cláudia Vera Novaes	Morumbi	\N	6 meses	["Four Hands", "Massagem Relaxante", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada", "Sess\\u00e3o Casal"]	t
ANV-TRP-0004	NOVA	img/terapeutas/CarolineDrumond/principal/CarolineDrumond.jpg	img/terapeutas/CarolineDrumond/perfil/CarolineDrumond.jpg	Caroline Daiane Drumond	Libra	Jardins	28	6 meses	["Four Hands", "Massagem Relaxante", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada", "Sess\\u00e3o Casal"]	t
ANV-TRP-0003	NOVA	img/terapeutas/AntonellaRosa/principal/AntonellaRosa.jpg	img/terapeutas/AntonellaRosa/perfil/AntonellaRosa.jpg	Antonella Marli Fátima da Rosa	Escorpião		27		[]	t
ANV-TRP-0011	NOVA	img/terapeutas/SophiaBarbosa/perfil/SophiaBarbosa01.jpg	img/terapeutas/SophiaBarbosa/perfil/SophiaBarbosa.jpg	Sophia Vanessa Nina Barbosa	Escorpião	Jardins	25		[]	t
ANV-TRP-B960B879	NOVA	img/terapeutas/cadastradas/661372bc0715414e9c0ddd94feb51b41.jpg	img/terapeutas/cadastradas/4ee01a93f2b6434d9d4f73d68a8f536f.jpg	Débora Fernanda Moreira	Câncer	Morumbi	33	6 meses	["Four Hands", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada"]	t
ANV-TRP-53E7B36A	NOVA	img/terapeutas/cadastradas/e09ea295cdc0431482a06f9847c252ab.jpg	img/terapeutas/cadastradas/11d7331674994661a3cec85d26e88ade.jpg	Emilly Silvana Drumond	Aquário	Jardins	29	2 anos	["Four Hands", "Massagem Relaxante", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada", "Sess\\u00e3o Casal"]	t
ANV-TRP-0002	RET	img/terapeutas/AndreaBrito/principal/AndreaBrito.jpg	img/terapeutas/AndreaBrito/perfil/AndreaBrito.jpg	Andrea Lavínia Ester Brito	Leão	Morumbi	25	2 anos	["Four Hands", "Massagem Relaxante", "Massagem Personalizada", "Sess\\u00e3o Casal"]	t
ANV-TRP-64807A59	RET	img/terapeutas/cadastradas/42bcb63dca334ff39ec89bdee3111b44.jpg	img/terapeutas/cadastradas/c861405ef91440008efe062b88b8d76d.jpg	Laís Vitória Bárbara Fogaça	Áries	Jardins	24	1 ano	["Four Hands", "Massagem Relaxante", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada", "Sess\\u00e3o Casal"]	t
ANV-TRP-D742A56A	VET	img/terapeutas/cadastradas/57a56854992842d493721602eef37dd6.jpg	img/terapeutas/cadastradas/e56d6a9226804246857c5cc38a400a3c.jpg	Liz Silvana Sarah Moura	Libra	Jardins	28	5 - anos	["Four Hands", "Massagem Relaxante", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada", "Sess\\u00e3o Casal"]	t
ANV-TRP-431A9C7B	\N	img/terapeutas/cadastradas/fcc8161f807a44478318043d049ff0d8.jpg	img/terapeutas/cadastradas/17652d79fa624d3b8113b99a3c270dd9.jpg	Marli Malu Sales	Gêmeos	\N	22	1 ano	["Four Hands", "Massagem Personalizada"]	t
ANV-TRP-7806C631	NOVA	img/terapeutas/cadastradas/dd0386722bcb40e8acd5f114f3d3ff8b.jpg	img/terapeutas/cadastradas/cd7a832561ee4b8d9fc6b6ce8424014e.jpg	Stella Renata Andrea Oliveira	Aquário	Jardins	29	6 meses	["Massagem Relaxante", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada"]	t
ANV-TRP-C3C41048	NOVA	\N	img/terapeutas/cadastradas/a2c933b4d00e4ba8a274e4c78cfa414d.jpg	Sophia Yasmin Olivia Moraes	Capricórnio	\N	30	6 meses	["Four Hands", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada"]	t
\.


--
-- Data for Name: terapeutas_arquivadas; Type: TABLE DATA; Schema: public; Owner: anavrin
--

COPY public.terapeutas_arquivadas (id, status_equipe, foto_apresentacao, foto_perfil, nome, signo, unidade, idade, experiencia, tipos_atendimento, ativo) FROM stdin;
\.


--
-- Name: catalogo_atendimentos_id_seq; Type: SEQUENCE SET; Schema: public; Owner: anavrin
--

SELECT pg_catalog.setval('public.catalogo_atendimentos_id_seq', 5, true);


--
-- Name: ensaios_chave_seq; Type: SEQUENCE SET; Schema: public; Owner: anavrin
--

SELECT pg_catalog.setval('public.ensaios_chave_seq', 25, true);


--
-- Name: historico_atividades_id_seq; Type: SEQUENCE SET; Schema: public; Owner: anavrin
--

SELECT pg_catalog.setval('public.historico_atividades_id_seq', 13, true);


--
-- Name: status_equipe_id_seq; Type: SEQUENCE SET; Schema: public; Owner: anavrin
--

SELECT pg_catalog.setval('public.status_equipe_id_seq', 3, true);


--
-- Name: administradores administradores_email_key; Type: CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.administradores
    ADD CONSTRAINT administradores_email_key UNIQUE (email);


--
-- Name: administradores administradores_pkey; Type: CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.administradores
    ADD CONSTRAINT administradores_pkey PRIMARY KEY (id);


--
-- Name: alembic_version alembic_version_pkc; Type: CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.alembic_version
    ADD CONSTRAINT alembic_version_pkc PRIMARY KEY (version_num);


--
-- Name: catalogo_atendimentos catalogo_atendimentos_ordem_key; Type: CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.catalogo_atendimentos
    ADD CONSTRAINT catalogo_atendimentos_ordem_key UNIQUE (ordem);


--
-- Name: catalogo_atendimentos catalogo_atendimentos_pkey; Type: CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.catalogo_atendimentos
    ADD CONSTRAINT catalogo_atendimentos_pkey PRIMARY KEY (id);


--
-- Name: catalogo_atendimentos catalogo_atendimentos_valor_key; Type: CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.catalogo_atendimentos
    ADD CONSTRAINT catalogo_atendimentos_valor_key UNIQUE (valor);


--
-- Name: ensaios ensaios_pkey; Type: CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.ensaios
    ADD CONSTRAINT ensaios_pkey PRIMARY KEY (chave);


--
-- Name: historico_atividades historico_atividades_pkey; Type: CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.historico_atividades
    ADD CONSTRAINT historico_atividades_pkey PRIMARY KEY (id);


--
-- Name: status_equipe status_equipe_ordem_key; Type: CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.status_equipe
    ADD CONSTRAINT status_equipe_ordem_key UNIQUE (ordem);


--
-- Name: status_equipe status_equipe_pkey; Type: CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.status_equipe
    ADD CONSTRAINT status_equipe_pkey PRIMARY KEY (id);


--
-- Name: status_equipe status_equipe_valor_key; Type: CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.status_equipe
    ADD CONSTRAINT status_equipe_valor_key UNIQUE (valor);


--
-- Name: terapeutas_arquivadas terapeutas_arquivadas_pkey; Type: CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.terapeutas_arquivadas
    ADD CONSTRAINT terapeutas_arquivadas_pkey PRIMARY KEY (id);


--
-- Name: terapeutas terapeutas_pkey; Type: CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.terapeutas
    ADD CONSTRAINT terapeutas_pkey PRIMARY KEY (id);


--
-- Name: ensaios ensaios_terapeuta_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.ensaios
    ADD CONSTRAINT ensaios_terapeuta_id_fkey FOREIGN KEY (terapeuta_id) REFERENCES public.terapeutas(id);


--
-- Name: historico_atividades historico_atividades_administrador_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.historico_atividades
    ADD CONSTRAINT historico_atividades_administrador_id_fkey FOREIGN KEY (administrador_id) REFERENCES public.administradores(id) ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--

\unrestrict X2W43JvvMfUdsozwMbLabtVwBLGadgf2eUVa5vVgTLDw7XNmaDyLdzzcus8eXMz

