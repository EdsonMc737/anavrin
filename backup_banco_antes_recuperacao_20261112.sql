--
-- PostgreSQL database dump
--

\restrict xHNttrRPeOut2pybogzGwsfKroazgUKpctFZAg6arUTcUhbxOUpzFIc4SubzACQ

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
ad99098458b0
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
1	ENSAIO-0001	ANV-TRP-0001	Ensaio Anavrin	[{"foto": "img/terapeutas/RitaLorena/ensaio/RitaLorena_01.jpg", "descricao": "Retrato editorial", "ordem": 1}, {"foto": "img/terapeutas/RitaLorena/ensaio/RitaLorena_01.jpg", "descricao": "Retrato editorial", "ordem": 2}, {"foto": "img/terapeutas/RitaLorena/ensaio/RitaLorena_04.jpg", "descricao": "Ensaio Anavrin", "ordem": 4}]
2	ENSAIO-0002	ANV-TRP-0002	Ensaio Anavrin	[{"foto": "img/terapeutas/AndreaBrito/ensaio/AndreaBrito_01.jpg", "descricao": "Retrato editorial", "ordem": 1}, {"foto": "img/terapeutas/AndreaBrito/ensaio/AndreaBrito_02.jpg", "descricao": "Ensaio de apresenta\\u00e7\\u00e3o", "ordem": 2}]
3	ENSAIO-0003	ANV-TRP-0003	Ensaio Anavrin	[{"foto": "img/terapeutas/AntonellaRosa/ensaio/AntonellaRosa_01.jpg", "descricao": "Retrato editorial", "ordem": 1}]
4	ENSAIO-0004	ANV-TRP-0004	Ensaio Anavrin	[{"foto": "img/terapeutas/CarolineDrumond/ensaio/CarolineDrumond_01.jpg", "descricao": "Retrato editorial", "ordem": 1}]
5	ENSAIO-0005	ANV-TRP-0005	Ensaio Anavrin	[{"foto": "img/terapeutas/CatarinaLuna/ensaio/CatarinaLuna_01.jpg", "descricao": "Retrato editorial", "ordem": 1}]
6	ENSAIO-0006	ANV-TRP-0006	Ensaio Anavrin	[{"foto": "img/terapeutas/MariaMata/ensaio/MariaMata_01.jpg", "descricao": "Retrato editorial", "ordem": 1}]
7	ENSAIO-0007	ANV-TRP-0007	Ensaio Anavrin	[{"foto": "img/terapeutas/MariaMata/ensaio/MariaMata_01.jpg", "descricao": "Retrato editorial", "ordem": 1}]
8	ENSAIO-0008	ANV-TRP-0008	Ensaio Anavrin	[{"foto": "img/terapeutas/MariaMata/ensaio/MariaMata_01.jpg", "descricao": "Retrato editorial", "ordem": 1}]
9	ENSAIO-0009	ANV-TRP-0009	Ensaio Anavrin	[{"foto": "img/terapeutas/IsabellyLaura/ensaio/IsabellyLaura_01.jpg", "descricao": "Retrato editorial", "ordem": 1}]
10	ENSAIO-0010	ANV-TRP-0010	Ensaio Anavrin	[{"foto": "img/terapeutas/MariaMata/ensaio/MariaMata_01.jpg", "descricao": "Retrato editorial", "ordem": 1}]
11	ENSAIO-0011	ANV-TRP-0011	Ensaio Anavrin	[{"foto": "img/terapeutas/MariaMata/ensaio/MariaMata_01.jpg", "descricao": "Retrato editorial", "ordem": 1}]
12	ENSAIO-0011	ANV-TRP-0012	Ensaio Anavrin	[{"foto": "img/terapeutas/IsabellyGomes/ensaio/IsabellyGomes_01.jpg", "descricao": "Retrato editorial", "ordem": 1}]
16	ENSAIO-1C22FBA8	ANV-TRP-70A98F77	Ensaio Sabrina Mariah Amanda Viana	[{"foto": "img/terapeutas/cadastradas/ANV-TRP-70A98F77/ensaio/d6047d82a4b44fafaac8f6fed447e7f3.jpg", "descricao": "0005 01 1200", "ordem": 1}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-70A98F77/ensaio/6c1ab5b186324287a43fa0fa89a95339.jpg", "descricao": "0005 02 1200", "ordem": 2}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-70A98F77/ensaio/ebb8e1bb110243f495e4ee3be528daba.jpg", "descricao": "0005 03 1800", "ordem": 3}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-70A98F77/ensaio/69377e4d201d41769f3f07ffc4b31460.jpg", "descricao": "0005 04 1200", "ordem": 4}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-70A98F77/ensaio/70dfb24b20814d8b85605e504dbbdcef.jpg", "descricao": "0005 05 1200", "ordem": 5}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-70A98F77/ensaio/931eafe105e6447190bb0b554e23f29e.jpg", "descricao": "0005 06 1200", "ordem": 6}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-70A98F77/ensaio/428fc3de802d488aba7891fca594da7a.jpg", "descricao": "0005 07 1200", "ordem": 7}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-70A98F77/ensaio/1215f401d9414c7e818eb419b8df0dfa.jpg", "descricao": "0005 08 1200", "ordem": 8}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-70A98F77/ensaio/73df04a237274a7f8f010970da486069.jpg", "descricao": "0005 09 1200", "ordem": 9}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-70A98F77/ensaio/8db4e151153c44259bac32ec65bcdbb8.jpg", "descricao": "0005 10 1200", "ordem": 10}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-70A98F77/ensaio/45cc1bcdf93c44b68e695e496fe7fa29.jpg", "descricao": "0005 11 1200", "ordem": 11}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-70A98F77/ensaio/6b5b90e7a2ea413ba47c1aca3d862f73.jpg", "descricao": "0005 14 1200", "ordem": 12}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-70A98F77/ensaio/b36e4f8274ca4cc2b6e81283056e4334.jpg", "descricao": "0005 15 1200", "ordem": 13}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-70A98F77/ensaio/add7340220cc405a9616921b713376a4.jpg", "descricao": "0005 17 1200", "ordem": 14}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-70A98F77/ensaio/fb4484592d2b4045925352cb91d0a7cd.jpg", "descricao": "0005 18 1200", "ordem": 15}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-70A98F77/ensaio/c98ad17d81114a9db12e2f469040b70a.jpg", "descricao": "0005 19 1800", "ordem": 16}]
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
ANV-TRP-0002	NOVA	img/terapeutas/AndreaBrito/principal/AndreaBrito.jpg	img/terapeutas/AndreaBrito/perfil/AndreaBrito.jpg	Andrea Lavínia Ester Brito	Touro	Jardins	25		["Four Hands", "Massagem Relaxante", "Massagem Personalizada", "Sess\\u00e3o Casal"]	t
ANV-TRP-0004	NOVA	img/terapeutas/CarolineDrumond/principal/CarolineDrumond.jpg	img/terapeutas/CarolineDrumond/perfil/CarolineDrumond.jpg	Caroline Daiane Drumond	Libra	Jardins	28		[]	t
ANV-TRP-0005	NOVA	img/terapeutas/CatarinaLuna/principal/CatarinaLuna.jpg	img/terapeutas/CatarinaLuna/perfil/CatarinaLuna.jpg	Catarina Luna Rosângela	Leão	Jardins	\N		[]	t
ANV-TRP-0006	NOVA	img/terapeutas/MariaMata/principal/MariaMata.jpg	img/terapeutas/MariaMata/perfil/MariaMata.jpg	Maria Sophia Aline da Mata	Aries	Jardins	\N		[]	t
ANV-TRP-0007	NOVA	img/terapeutas/IsadoraCunha/principal/IsadoraCunha.jpg	img/terapeutas/IsadoraCunha/perfil/IsadoraCunha.jpg	Isadora Caroline da Cunha	Câncer	Jardins	30		[]	t
ANV-TRP-0008	NOVA	img/terapeutas/SarahAlmeida/principal/SarahAlmeida.jpg	img/terapeutas/SarahAlmeida/perfil/SarahAlmeida.jpg	Sarah Ester Almeida	Capricórnio	Jardins	30		[]	t
ANV-TRP-0009	NOVA	img/terapeutas/IsabellyLaura/principal/IsabellyLaura.jpg	img/terapeutas/IsabellyLaura/perfil/IsabellyLaura.jpg	Isabelly Silvana Laura Gomes	Escorpião	Jardins	30		[]	t
ANV-TRP-0010	NOVA	img/terapeutas/LaraAurora/principal/LaraAurora.jpg	img/terapeutas/LaraAurora/perfil/LaraAurora.jpg	Lara Pietra Aurora	Gêmeos	Jardins	29		[]	t
ANV-TRP-0012	NOVA	img/terapeutas/IsabellyGomes/principal/IsabellyGomes.jpg	img/terapeutas/IsabellyGomes/perfil/IsabellyGomes.jpg	Ayla Josefa Daiane Viana	Câncer	Jardins	27		[]	t
ANV-TRP-0001	NOVA	img/terapeutas/RitaLorena/principal/RitaLorena.jpg	img/terapeutas/RitaLorena/perfil/RitaLorena.jpg	Rita Lorena Marcela	Aquário	Jardins	23		["Four Hands", "Massagem Relaxante", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium"]	t
ANV-TRP-0011	NOVA	img/terapeutas/SophiaBarbosa/principal/SophiaBarbosa01.jpg	img/terapeutas/SophiaBarbosa/perfil/SophiaBarbosa.jpg	Sophia Vanessa Nina Barbosa	Escorpião	Jardins	25		[]	t
ANV-TRP-0003	NOVA	img/terapeutas/AntonellaRosa/principal/AntonellaRosa.jpg	img/terapeutas/AntonellaRosa/perfil/AntonellaRosa.jpg	Antonella Marli Fátima da Rosa	Escorpião		27		[]	t
ANV-TRP-2C5A4B7D	\N	img/terapeutas/cadastradas/54c91f01e68d48fda2d26d35691388cf.jpg	img/terapeutas/cadastradas/e9c5a1184d584ff7838a6ac3350de246.jpg	Jennifer Aline Castro	\N	Morumbi	26	Áries	["Four Hands", "Massagem Relaxante", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada", "Sess\\u00e3o Casal"]	t
ANV-TRP-92AFF2B6	NOVA	img/terapeutas/cadastradas/c7ae85bf64b245abbae4933e3572fd00.jpg	img/terapeutas/cadastradas/f80fec3a8d144c7daec964811e4f88cb.jpg	Renata Márcia Vanessa da Cunha	Leão	\N	26	2 anos	["Four Hands", "Massagem Personalizada", "Sess\\u00e3o Casal"]	t
ANV-TRP-70A98F77	RET	img/terapeutas/cadastradas/c8ad8920339646a3a6a789bea8d80bd4.jpg	img/terapeutas/cadastradas/7d07c19073fa4bbc8b47d58a17940c45.jpg	Sabrina Mariah Amanda Viana	Touro	Morumbi	29	2 anos	["Four Hands", "Massagem Relaxante", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada", "Sess\\u00e3o Casal"]	t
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

SELECT pg_catalog.setval('public.ensaios_chave_seq', 16, true);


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
-- PostgreSQL database dump complete
--

\unrestrict xHNttrRPeOut2pybogzGwsfKroazgUKpctFZAg6arUTcUhbxOUpzFIc4SubzACQ

