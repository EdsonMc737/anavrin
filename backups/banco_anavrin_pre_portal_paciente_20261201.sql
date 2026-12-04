--
-- PostgreSQL database dump
--

\restrict VDBDTUMhu32KhGkCP8epgJOh2RLZX6f0NuHYzEVuvjZczCFNfJB9cfw2vhPy2iE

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
-- Name: acessos_terapeutas; Type: TABLE; Schema: public; Owner: anavrin
--

CREATE TABLE public.acessos_terapeutas (
    terapeuta_id character varying(50) NOT NULL,
    email character varying(255) NOT NULL,
    senha_hash text NOT NULL,
    presenca character varying(20) NOT NULL,
    ultima_alteracao_presenca timestamp without time zone
);


ALTER TABLE public.acessos_terapeutas OWNER TO anavrin;

--
-- Name: administradores; Type: TABLE; Schema: public; Owner: anavrin
--

CREATE TABLE public.administradores (
    id character varying(50) NOT NULL,
    nome character varying(150) NOT NULL,
    email character varying(255) NOT NULL,
    senha_hash text NOT NULL,
    ativo boolean NOT NULL,
    perfil character varying(30) DEFAULT 'central'::character varying NOT NULL,
    unidade_id character varying(50)
);


ALTER TABLE public.administradores OWNER TO anavrin;

--
-- Name: agendamentos; Type: TABLE; Schema: public; Owner: anavrin
--

CREATE TABLE public.agendamentos (
    id character varying(50) NOT NULL,
    terapeuta_id character varying(50) NOT NULL,
    cliente_nome character varying(150) NOT NULL,
    cliente_telefone character varying(30),
    tipo_atendimento character varying(150) NOT NULL,
    data date NOT NULL,
    hora_inicio time without time zone NOT NULL,
    hora_fim time without time zone NOT NULL,
    status character varying(20) NOT NULL,
    observacoes text,
    criado_em timestamp with time zone DEFAULT now() NOT NULL,
    atualizado_em timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.agendamentos OWNER TO anavrin;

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
-- Name: clientes; Type: TABLE; Schema: public; Owner: anavrin
--

CREATE TABLE public.clientes (
    id character varying(50) NOT NULL,
    unidade_id character varying(50) NOT NULL,
    nome character varying(150) NOT NULL,
    telefone character varying(30) NOT NULL,
    email character varying(255),
    data_nascimento date,
    observacoes text,
    ativo boolean NOT NULL,
    criado_em timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.clientes OWNER TO anavrin;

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
-- Name: historico_presenca_terapeutas; Type: TABLE; Schema: public; Owner: anavrin
--

CREATE TABLE public.historico_presenca_terapeutas (
    id integer NOT NULL,
    terapeuta_id character varying(50) NOT NULL,
    presenca character varying(20) NOT NULL,
    registrado_em timestamp without time zone NOT NULL
);


ALTER TABLE public.historico_presenca_terapeutas OWNER TO anavrin;

--
-- Name: historico_presenca_terapeutas_id_seq; Type: SEQUENCE; Schema: public; Owner: anavrin
--

CREATE SEQUENCE public.historico_presenca_terapeutas_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.historico_presenca_terapeutas_id_seq OWNER TO anavrin;

--
-- Name: historico_presenca_terapeutas_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: anavrin
--

ALTER SEQUENCE public.historico_presenca_terapeutas_id_seq OWNED BY public.historico_presenca_terapeutas.id;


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
    ativo boolean NOT NULL,
    unidade_id character varying(50)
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
    ativo boolean NOT NULL,
    unidade_id character varying(50)
);


ALTER TABLE public.terapeutas_arquivadas OWNER TO anavrin;

--
-- Name: unidades; Type: TABLE; Schema: public; Owner: anavrin
--

CREATE TABLE public.unidades (
    id character varying(50) NOT NULL,
    nome character varying(100) NOT NULL,
    ativo boolean DEFAULT true NOT NULL
);


ALTER TABLE public.unidades OWNER TO anavrin;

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
-- Name: historico_presenca_terapeutas id; Type: DEFAULT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.historico_presenca_terapeutas ALTER COLUMN id SET DEFAULT nextval('public.historico_presenca_terapeutas_id_seq'::regclass);


--
-- Name: status_equipe id; Type: DEFAULT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.status_equipe ALTER COLUMN id SET DEFAULT nextval('public.status_equipe_id_seq'::regclass);


--
-- Data for Name: acessos_terapeutas; Type: TABLE DATA; Schema: public; Owner: anavrin
--

COPY public.acessos_terapeutas (terapeuta_id, email, senha_hash, presenca, ultima_alteracao_presenca) FROM stdin;
ANV-TRP-CB20B102	marcia-drumond76@hotmail.co.uk	scrypt:32768:8:1$5maHgmc8orl6eWEU$9fe794d9b0ce71522c0f0aeed40f14e8cf80ef6663bb128bcf45aec910012ac7fd31c49495fef665a0f4e02e4b55c01b223df6ee8ab97eca80aaa927f499c880	dentro	2026-12-01 15:45:09.68221
ANV-TRP-AD285CD2	priscila_maite_damata@renoveseuseguro.com	scrypt:32768:8:1$c5TZPCLobidnPYgx$078cc1aba739ed3db7d81dc26d1ad686a5cc7cae6ce118523f2322c6bf1bea2956b5d3e8cdfd95afa0e296fbd8e0a2d1382c15c7b068c7e4be60ccb98faccf3e	dentro	2026-12-01 17:14:38.113451
ANV-TRP-4A36887F	tatianehadassagoncalves@seal.com.br	scrypt:32768:8:1$CsiSJSb752Uy7lCb$92e0d712c02601b6efe2b69d2000d887d7b86665a5158e8e8e17feddedf7830f47fbdf1681aa12a340a2195f81d18a38157c6781890f232b2ec62e84e19dbf33	fora	\N
\.


--
-- Data for Name: administradores; Type: TABLE DATA; Schema: public; Owner: anavrin
--

COPY public.administradores (id, nome, email, senha_hash, ativo, perfil, unidade_id) FROM stdin;
ADM-0E3766FC	edson	edsonm737@gmail.com	scrypt:32768:8:1$4r6VwQKn8ZPkHT4f$c9c6785666fb904d94e1aae437934436205d8b53bf17173355b1cbae4701a4afdc6347dadbeca6da34492fd4fd5c8bfc18a11062519d13bcf304d820e8302ce6	t	central	\N
ADM-654934AA	Edson Moreira da Costa	edsonmoreira90@hotmail.com	scrypt:32768:8:1$wLOdU9yxxxYDvwTT$550842a4550c08676ca1090db49121f95a7a0897bf822a986a94e385f576afa8a851cfbacb4bd230f383849e1abf3a01e9295f81a017e3f7763325353ab15563	t	central	\N
ADM-0001	Administrador Principal	admin@anavrin.com.br	HASH_DA_SENHA	f	central	\N
ADM-4374594BC22D	Paulo Martins	paulo@gmail.com	scrypt:32768:8:1$SFMtClRebFjy6WaL$e81c77ca8b81e0a299c2e5e968c406857b218bff15cdf9fa9ea39032897402c20251ede748e47552e0f0a88d6371d31f6f54a93233c8ab71fee8ba1ab36fe806	t	responsavel_unidade	jardim-paulista
ADM-575D23A4	Gabriel Souza da silva	gabriel@gmail.com	scrypt:32768:8:1$xIVfKvKGG7KwBeh4$66f44ff57c51d1cab8f9d2c324b101e8e96b0a9371f97359bf6827da9ed729c8ab35734a08ec4796cc122d13d23fd837d234d85ce365da5673bbb746ccf707d9	t	responsavel_unidade	brooklin
\.


--
-- Data for Name: agendamentos; Type: TABLE DATA; Schema: public; Owner: anavrin
--

COPY public.agendamentos (id, terapeuta_id, cliente_nome, cliente_telefone, tipo_atendimento, data, hora_inicio, hora_fim, status, observacoes, criado_em, atualizado_em) FROM stdin;
1c53ffbe-3b32-4c5f-81e8-4b2c7680d88f	ANV-TRP-0004	Gabi2	11985699703	forhands	2026-11-26	18:00:00	18:55:00	confirmado	Gaybriel e viado	2026-11-26 17:49:54.425626+00	2026-11-26 19:26:54.529242+00
b4d522c7-9bbd-455e-b08b-d21ad4a929b9	ANV-TRP-0002	Edson	11985699703	forhands	2026-11-27	14:00:00	15:00:00	realizado	teste	2026-11-26 17:50:47.789108+00	2026-11-26 21:33:03.32667+00
65cb37dd-80a7-4cb2-b16d-865a117f0a3d	ANV-TRP-0002	Gabriel	11999999999	Massagem Relaxante	2026-11-27	14:00:00	15:00:00	realizado	\N	2026-11-26 17:59:48.762371+00	2026-11-27 21:30:44.144199+00
66ae59d2-6377-4a4c-9988-5b51726ca23b	ANV-TRP-AD285CD2	Gabi2	11999999999	forhands	2026-12-01	15:00:00	15:59:00	agendado	\N	2026-12-01 17:19:48.219046+00	2026-12-01 17:19:48.219046+00
48043b0a-6ca8-45c0-b161-c13be94f6dc4	ANV-TRP-AD285CD2	Gabriel	11999999999	forhands	2026-12-01	17:00:00	17:59:00	confirmado	\N	2026-12-01 17:44:50.033506+00	2026-12-01 17:44:50.033506+00
83aea1ca-19ae-4d54-8994-08c8333ed8f6	ANV-TRP-AD285CD2	Edson	11999999999	Massagem Relaxante	2026-12-01	16:00:00	16:59:00	confirmado	muito carismatico	2026-12-01 17:44:01.850352+00	2026-12-01 17:45:01.009705+00
\.


--
-- Data for Name: alembic_version; Type: TABLE DATA; Schema: public; Owner: anavrin
--

COPY public.alembic_version (version_num) FROM stdin;
a25bc5ce6725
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
-- Data for Name: clientes; Type: TABLE DATA; Schema: public; Owner: anavrin
--

COPY public.clientes (id, unidade_id, nome, telefone, email, data_nascimento, observacoes, ativo, criado_em) FROM stdin;
be16a62a-5294-4678-88dd-b02a287fc911	brooklin	Pietro Emanuel Gael da Mata	(16) 99875-1149	pietro.emanuel.damata@grupoarteoficio.com.br	2006-08-23	\N	t	2026-11-27 16:31:09.359717+00
0617c146-5909-4d9a-bc83-5b369a316bf3	brooklin	Marcos Vinicius Felipe da Mota	(19) 99851-8858	marcosviniciusdamota@celiosilva.com	2006-07-21	\N	t	2026-11-27 16:32:04.078163+00
7911370f-541e-4b48-944f-ff03322bebbe	brooklin	joao da silva	118888-88888	silva@gmail.com	1975-01-02	\N	t	2026-11-27 16:29:26.400538+00
7a3717ab-a0b1-4a20-9580-15f4937e620a	brooklin	Gael André Ribeiro	(16) 99335-3858	gael-ribeiro92@uou.com.br	2004-08-09	\N	t	2026-11-27 22:32:53.402299+00
\.


--
-- Data for Name: ensaios; Type: TABLE DATA; Schema: public; Owner: anavrin
--

COPY public.ensaios (chave, id, terapeuta_id, nome, fotografias) FROM stdin;
7	ENSAIO-0007	ANV-TRP-0007	Ensaio Isadora Caroline da Cunha	[{"foto": "img/terapeutas/IsadoraCunha/ensaio/0033-01 (1).jpg", "descricao": "0033-01 (1)", "ordem": 1}, {"foto": "img/terapeutas/IsadoraCunha/ensaio/0033-01.jpg", "descricao": "0033-01", "ordem": 2}, {"foto": "img/terapeutas/IsadoraCunha/ensaio/0033-02.jpg", "descricao": "0033-02", "ordem": 3}, {"foto": "img/terapeutas/IsadoraCunha/ensaio/0033-03.jpg", "descricao": "0033-03", "ordem": 4}, {"foto": "img/terapeutas/IsadoraCunha/ensaio/0033-04.jpg", "descricao": "0033-04", "ordem": 5}, {"foto": "img/terapeutas/IsadoraCunha/ensaio/0033-05.jpg", "descricao": "0033-05", "ordem": 6}, {"foto": "img/terapeutas/IsadoraCunha/ensaio/0033-06.jpg", "descricao": "0033-06", "ordem": 7}, {"foto": "img/terapeutas/IsadoraCunha/ensaio/0033-07.jpg", "descricao": "0033-07", "ordem": 8}, {"foto": "img/terapeutas/IsadoraCunha/ensaio/0033-08.jpg", "descricao": "0033-08", "ordem": 9}]
2	ENSAIO-0002	ANV-TRP-0002	Ensaio Andrea Lavínia Ester Brito	[{"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-01.jpg", "descricao": "kira-w-piece-01", "ordem": 1}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-02.jpg", "descricao": "kira-w-piece-02", "ordem": 2}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-03.jpg", "descricao": "kira-w-piece-03", "ordem": 3}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-04.jpg", "descricao": "kira-w-piece-04", "ordem": 4}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-05.jpg", "descricao": "kira-w-piece-05", "ordem": 5}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-06.jpg", "descricao": "kira-w-piece-06", "ordem": 6}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-07.jpg", "descricao": "kira-w-piece-07", "ordem": 7}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-08.jpg", "descricao": "kira-w-piece-08", "ordem": 8}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-09.jpg", "descricao": "kira-w-piece-09", "ordem": 9}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-10.jpg", "descricao": "kira-w-piece-10", "ordem": 10}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-11.jpg", "descricao": "kira-w-piece-11", "ordem": 11}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-12.jpg", "descricao": "kira-w-piece-12", "ordem": 12}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-13.jpg", "descricao": "kira-w-piece-13", "ordem": 13}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-14.jpg", "descricao": "kira-w-piece-14", "ordem": 14}, {"foto": "img/terapeutas/AndreaBrito/ensaio/kira-w-piece-15.jpg", "descricao": "kira-w-piece-15", "ordem": 15}]
3	ENSAIO-0003	ANV-TRP-0003	Ensaio Antonella Marli Fátima da Rosa	[{"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-01_1200.jpg", "descricao": "0015-01_1200", "ordem": 1}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-02_1200.jpg", "descricao": "0015-02_1200", "ordem": 2}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-03_1200.jpg", "descricao": "0015-03_1200", "ordem": 3}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-04_1200.jpg", "descricao": "0015-04_1200", "ordem": 4}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-05_1200.jpg", "descricao": "0015-05_1200", "ordem": 5}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-06_1200.jpg", "descricao": "0015-06_1200", "ordem": 6}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-07_1200.jpg", "descricao": "0015-07_1200", "ordem": 7}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-08_1200.jpg", "descricao": "0015-08_1200", "ordem": 8}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-09_1200.jpg", "descricao": "0015-09_1200", "ordem": 9}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-10_1200.jpg", "descricao": "0015-10_1200", "ordem": 10}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-11_1200.jpg", "descricao": "0015-11_1200", "ordem": 11}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-12_1200.jpg", "descricao": "0015-12_1200", "ordem": 12}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-13_1200.jpg", "descricao": "0015-13_1200", "ordem": 13}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-14_1200.jpg", "descricao": "0015-14_1200", "ordem": 14}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-15_1200.jpg", "descricao": "0015-15_1200", "ordem": 15}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-16_1200.jpg", "descricao": "0015-16_1200", "ordem": 16}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-17_1200.jpg", "descricao": "0015-17_1200", "ordem": 17}, {"foto": "img/terapeutas/AntonellaRosa/ensaio/0015-18_1200.jpg", "descricao": "0015-18_1200", "ordem": 18}]
9	ENSAIO-0009	ANV-TRP-0009	Ensaio Anavrin	[{"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-01_1200.jpg", "descricao": "0038-01_1200", "ordem": 1}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-02_1200.jpg", "descricao": "0038-02_1200", "ordem": 2}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-03_1200.jpg", "descricao": "0038-03_1200", "ordem": 3}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-04_1200.jpg", "descricao": "0038-04_1200", "ordem": 4}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-05_1200.jpg", "descricao": "0038-05_1200", "ordem": 5}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-06_1200.jpg", "descricao": "0038-06_1200", "ordem": 6}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-07_1200.jpg", "descricao": "0038-07_1200", "ordem": 7}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-08_1200.jpg", "descricao": "0038-08_1200", "ordem": 8}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-09_1200.jpg", "descricao": "0038-09_1200", "ordem": 9}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-10_1200.jpg", "descricao": "0038-10_1200", "ordem": 10}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-11_1800.jpg", "descricao": "0038-11_1800", "ordem": 11}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-12_1200.jpg", "descricao": "0038-12_1200", "ordem": 12}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-13_1200.jpg", "descricao": "0038-13_1200", "ordem": 13}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-16_1200.jpg", "descricao": "0038-16_1200", "ordem": 14}, {"foto": "img/terapeutas/IsabellyLaura/ensaio/0038-18_1200.jpg", "descricao": "0038-18_1200", "ordem": 15}]
6	ENSAIO-0006	ANV-TRP-0006	Ensaio Maria Sophia Aline da Mata	[{"foto": "img/terapeutas/MariaMata/ensaio/0021-01_1200.jpg", "descricao": "0021-01_1200", "ordem": 1}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-02_1200.jpg", "descricao": "0021-02_1200", "ordem": 2}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-03_1200.jpg", "descricao": "0021-03_1200", "ordem": 3}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-04_1800.jpg", "descricao": "0021-04_1800", "ordem": 4}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-05_1200.jpg", "descricao": "0021-05_1200", "ordem": 5}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-06_1200.jpg", "descricao": "0021-06_1200", "ordem": 6}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-07_1200.jpg", "descricao": "0021-07_1200", "ordem": 7}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-08_1200.jpg", "descricao": "0021-08_1200", "ordem": 8}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-09_1200.jpg", "descricao": "0021-09_1200", "ordem": 9}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-10_1200.jpg", "descricao": "0021-10_1200", "ordem": 10}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-11_1200.jpg", "descricao": "0021-11_1200", "ordem": 11}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-12_1200.jpg", "descricao": "0021-12_1200", "ordem": 12}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-13_1200.jpg", "descricao": "0021-13_1200", "ordem": 13}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-14_1200.jpg", "descricao": "0021-14_1200", "ordem": 14}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-15_1200.jpg", "descricao": "0021-15_1200", "ordem": 15}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-16_1200.jpg", "descricao": "0021-16_1200", "ordem": 16}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-17_1200.jpg", "descricao": "0021-17_1200", "ordem": 17}, {"foto": "img/terapeutas/MariaMata/ensaio/0021-18_1200.jpg", "descricao": "0021-18_1200", "ordem": 18}]
10	ENSAIO-0010	ANV-TRP-0010	Ensaio Lara Pietra Aurora	[{"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-01.jpg", "descricao": "lisa-introducing-lisa-01", "ordem": 1}, {"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-02.jpg", "descricao": "lisa-introducing-lisa-02", "ordem": 2}, {"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-03.jpg", "descricao": "lisa-introducing-lisa-03", "ordem": 3}, {"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-04.jpg", "descricao": "lisa-introducing-lisa-04", "ordem": 4}, {"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-05.jpg", "descricao": "lisa-introducing-lisa-05", "ordem": 5}, {"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-06.jpg", "descricao": "lisa-introducing-lisa-06", "ordem": 6}, {"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-07.jpg", "descricao": "lisa-introducing-lisa-07", "ordem": 7}, {"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-08.jpg", "descricao": "lisa-introducing-lisa-08", "ordem": 8}, {"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-11.jpg", "descricao": "lisa-introducing-lisa-11", "ordem": 9}, {"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-12.jpg", "descricao": "lisa-introducing-lisa-12", "ordem": 10}, {"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-13.jpg", "descricao": "lisa-introducing-lisa-13", "ordem": 11}, {"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-14.jpg", "descricao": "lisa-introducing-lisa-14", "ordem": 12}, {"foto": "img/terapeutas/LaraAurora/ensaio/lisa-introducing-lisa-15.jpg", "descricao": "lisa-introducing-lisa-15", "ordem": 13}]
11	ENSAIO-0011	ANV-TRP-0011	Ensaio Anavrin	[{"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-01.jpg", "descricao": "0005-01", "ordem": 1}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-02.jpg", "descricao": "0005-02", "ordem": 2}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-03.jpg", "descricao": "0005-03", "ordem": 3}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-04.jpg", "descricao": "0005-04", "ordem": 4}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-05.jpg", "descricao": "0005-05", "ordem": 5}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-06.jpg", "descricao": "0005-06", "ordem": 6}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-07.jpg", "descricao": "0005-07", "ordem": 7}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-08.jpg", "descricao": "0005-08", "ordem": 8}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-09.jpg", "descricao": "0005-09", "ordem": 9}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-10.jpg", "descricao": "0005-10", "ordem": 10}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-11.jpg", "descricao": "0005-11", "ordem": 11}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-12.jpg", "descricao": "0005-12", "ordem": 12}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-13.jpg", "descricao": "0005-13", "ordem": 13}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-14.jpg", "descricao": "0005-14", "ordem": 14}, {"foto": "img/terapeutas/SophiaBarbosa/ensaio/0005-15.jpg", "descricao": "0005-15", "ordem": 15}]
12	ENSAIO-0011	ANV-TRP-0012	Ensaio Anavrin	[{"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-01_1800.jpg", "descricao": "0004-01_1800", "ordem": 1}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-02_1200.jpg", "descricao": "0004-02_1200", "ordem": 2}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-03_1200.jpg", "descricao": "0004-03_1200", "ordem": 3}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-04_1200.jpg", "descricao": "0004-04_1200", "ordem": 4}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-05_1200.jpg", "descricao": "0004-05_1200", "ordem": 5}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-06_1200.jpg", "descricao": "0004-06_1200", "ordem": 6}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-07_1200.jpg", "descricao": "0004-07_1200", "ordem": 7}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-08_1800.jpg", "descricao": "0004-08_1800", "ordem": 8}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-09_1800.jpg", "descricao": "0004-09_1800", "ordem": 9}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-10_1200.jpg", "descricao": "0004-10_1200", "ordem": 10}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-11_1200.jpg", "descricao": "0004-11_1200", "ordem": 11}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-12_1200.jpg", "descricao": "0004-12_1200", "ordem": 12}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-13_1800.jpg", "descricao": "0004-13_1800", "ordem": 13}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-14_1200.jpg", "descricao": "0004-14_1200", "ordem": 14}, {"foto": "img/terapeutas/IsabellyGomes/ensaio/0004-15_1200.jpg", "descricao": "0004-15_1200", "ordem": 15}]
18	ENSAIO-7C99D16C	ANV-TRP-53E7B36A	Ensaio Emilly Silvana Drumond	[{"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/383fe91b1d8f4f2597efc2947f937a06.jpg", "descricao": "001", "ordem": 1}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/3af6f640f12641d0bdc2160932677fd7.jpg", "descricao": "002", "ordem": 2}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/098588d8f0c34e2cbead8cc21b14a7bd.jpg", "descricao": "003", "ordem": 3}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/93b1d3ff3f3b4771a72cc813f4b6029b.jpg", "descricao": "004", "ordem": 4}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/d5343d70621f4c42a0fa4c446ccb2b68.jpg", "descricao": "005", "ordem": 5}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/db12275170db4de28d8a0bde0b44e1c5.jpg", "descricao": "006", "ordem": 6}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/c96d24c01c8c4733b8ca5d56c3b64628.jpg", "descricao": "007", "ordem": 7}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/10f6e020cc5b4b08ab4a9bfb5315b4ae.jpg", "descricao": "008", "ordem": 8}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/3fec02e2911441c8aea7a96cf95d3750.jpg", "descricao": "009", "ordem": 9}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/27fb688899d8429281d6cb60b3268266.jpg", "descricao": "010", "ordem": 10}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/b8e2ed13119d4dbc9977bb2286d45bb5.jpg", "descricao": "011", "ordem": 11}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/28cd5ab46dea49869a9f7d8a4c985b1c.jpg", "descricao": "012", "ordem": 12}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/dbbdb75042e34c9cbf906de199269fa3.jpg", "descricao": "013", "ordem": 13}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/6f5aca7564864af2878373d8f1f2f251.jpg", "descricao": "014", "ordem": 14}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/96896c02ef5d4e9399e899a39514f482.jpg", "descricao": "015", "ordem": 15}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/74969a2a61b940c89774fc9c577cf111.jpg", "descricao": "016", "ordem": 16}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/8992a93fe8f94c71ada694a5db1da92c.jpg", "descricao": "017", "ordem": 17}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/f3c6f838c47d4ca092ed6d2df211ddd9.jpg", "descricao": "018", "ordem": 18}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/8440bee1d84f4e49b431369917272da8.jpg", "descricao": "019", "ordem": 19}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-53E7B36A/ensaio/8620ef4082854a68ba5f655ef6d5f725.jpg", "descricao": "020", "ordem": 20}]
22	ENSAIO-975B51F7	ANV-TRP-64807A59	Ensaio Laís Vitória Bárbara Fogaça	[{"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/14f944248f3745a58aeda084b65e2232.jpg", "descricao": "Hailee Rain Wet Tits 01", "ordem": 1}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/cba708cb7e234c70842a58fb06e42900.jpg", "descricao": "Hailee Rain Wet Tits 02 1", "ordem": 2}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/b37e693192e54f3c9008418ee20ad995.jpg", "descricao": "Hailee Rain Wet Tits 02", "ordem": 3}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/000618b49cda4682a2b748ae1f92b934.jpg", "descricao": "Hailee Rain Wet Tits 03 1", "ordem": 4}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/cc0ac15c5a144102b844df111b3e917e.jpg", "descricao": "Hailee Rain Wet Tits 03", "ordem": 5}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/eb7eee6c5008417993e9601ed1098850.jpg", "descricao": "Hailee Rain Wet Tits 04", "ordem": 6}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/6d0177f0550a4b0abf1c2d07cf8f28a2.jpg", "descricao": "Hailee Rain Wet Tits 05", "ordem": 7}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/b3ae9c84d4ac4596b8e0e3f3656fbe41.jpg", "descricao": "Hailee Rain Wet Tits 06", "ordem": 8}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/4c386da276c343d48d6c0b96f894d503.jpg", "descricao": "Hailee Rain Wet Tits 07", "ordem": 9}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/65bef9646c6e452f832b4ed3c46bf81d.jpg", "descricao": "Hailee Rain Wet Tits 08", "ordem": 10}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/93b9189214b042af924afbe022dab957.jpg", "descricao": "Hailee Rain Wet Tits 09", "ordem": 11}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/23012559963d4618a65721aece079824.jpg", "descricao": "Hailee Rain Wet Tits 10", "ordem": 12}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/49ef4a3ef74b4ade85a6dcdad37d03bc.jpg", "descricao": "Hailee Rain Wet Tits 11", "ordem": 13}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/2a2dfdaf92db48b9abc572d9d07e156a.jpg", "descricao": "Hailee Rain Wet Tits 12", "ordem": 14}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/9bc9706a98a848b5a8e23ee4bb186a18.jpg", "descricao": "Hailee Rain Wet Tits 13", "ordem": 15}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/ad0783fdcba24d72887b4206601ab76b.jpg", "descricao": "Hailee Rain Wet Tits 14", "ordem": 16}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/975aa4dbe06d44c5bc7142e666b9284a.jpg", "descricao": "Hailee Rain Wet Tits 15", "ordem": 17}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/c45fd788a927486489caf16a7b18c33d.jpg", "descricao": "Kristen Pyles Perfection 01", "ordem": 18}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/debc1678610e40d6bb7be7678f84b465.jpg", "descricao": "0002 01 1200", "ordem": 19}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/e7e8d5a00c6b4b579bc3d4d2574b330e.jpg", "descricao": "0002 02 1200", "ordem": 20}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/1b579fbd9240425b9e3799661ffd5ca4.jpg", "descricao": "0002 03 1200", "ordem": 21}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/1df092254b6545d7af2ee92bff04f3f9.jpg", "descricao": "0002 04 1200", "ordem": 22}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/b2464cb609794cdf99eea75755bf578f.jpg", "descricao": "0002 05 1200", "ordem": 23}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/ea78392e070447dda08e5dd1bdb03efa.jpg", "descricao": "0002 06 1200", "ordem": 24}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/7c1eb3dea879456dbb3e959c342834f8.jpg", "descricao": "0002 07 2400", "ordem": 25}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/25188a1f3e7d47ce9407f3c103ca4d84.jpg", "descricao": "0002 08 2400", "ordem": 26}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/3acebcef776942b5b69f461c08823c85.jpg", "descricao": "0002 09 1200", "ordem": 27}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/e70199175e6648068eaa6c54a6683551.jpg", "descricao": "0002 10 1200", "ordem": 28}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/623a5ee92acc4b5db94f2eb9cd07417d.jpg", "descricao": "0002 11 1200", "ordem": 29}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/e4bfdba67a7244faaa5ae25932a3aab0.jpg", "descricao": "0002 12 1200", "ordem": 30}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/ec9d82468d2c46c8ac7f857f29652a2f.jpg", "descricao": "0002 13 1200", "ordem": 31}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/b7b8925472c94edbafa66225b381c27b.jpg", "descricao": "0002 14 2400", "ordem": 32}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/0d3d5583064347518aac5afbfca45790.jpg", "descricao": "0002 15 2400", "ordem": 33}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/423dbf7c945e44b693b7f4b238e89212.jpg", "descricao": "001", "ordem": 34}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/e408721fddd14cd1a0505e02174c4524.jpg", "descricao": "002", "ordem": 35}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/30323e3816b84db4b83e44fdd7768e05.jpg", "descricao": "003", "ordem": 36}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/22a317805ef845708db9423a4ad737c2.jpg", "descricao": "004", "ordem": 37}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/09c7d6dc379542db8f0549feadb96c74.jpg", "descricao": "005", "ordem": 38}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/8ea1a1e19b4f4d29a7ebfcd5d7e8deab.jpg", "descricao": "006", "ordem": 39}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/17041d8717e54c50bb52c2fcce15d6f4.jpg", "descricao": "007", "ordem": 40}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/c34abf4700534f02ba105a73f3300be6.jpg", "descricao": "008", "ordem": 41}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/125f975d817246ab99d2b037601ddfd1.jpg", "descricao": "009", "ordem": 42}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/4a4459db7e1f4477aec633d02a23b282.jpg", "descricao": "010", "ordem": 43}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/9df88c5ef6764c84aa37e1f7632beac6.jpg", "descricao": "011", "ordem": 44}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/e2534854d9ae4ff88dda740fc459465e.jpg", "descricao": "012", "ordem": 45}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/a5d32da4787a49439bea1e986f6909b3.jpg", "descricao": "013", "ordem": 46}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/96ed0d795900408eb4f05f4451d1d97b.jpg", "descricao": "014", "ordem": 47}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/c2cb3ef5eef84be88738e44820954b15.jpg", "descricao": "015", "ordem": 48}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/86625a30d747497b9d9ff7228908f14b.jpg", "descricao": "016", "ordem": 49}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/9ae6a25ceb4345f7938266bea54a5b6a.jpg", "descricao": "017", "ordem": 50}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/3790e8ec1db442ec9b0b18ef0ac07cfb.jpg", "descricao": "018", "ordem": 51}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/d75ff00d56614e10b08320bb39bbf2bf.jpg", "descricao": "019", "ordem": 52}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-64807A59/ensaio/f5b51e06a38c4611b0e07c45efe68468.jpg", "descricao": "020", "ordem": 53}]
19	ENSAIO-9C263E41	ANV-TRP-CB20B102	Ensaio Cláudia Vera Novaes	[{"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/213744d2ac9f4f06b725c91e08fdcd4a.jpg", "descricao": "0001 01", "ordem": 1}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/8c502ee9fc1b49fab3b4e5f947d88feb.jpg", "descricao": "001", "ordem": 2}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/73940f8c614b46b0a5dcdb3b754292c2.jpg", "descricao": "002", "ordem": 3}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/aab37116572f4dc5b327de2dae8caf6c.jpg", "descricao": "001", "ordem": 4}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/6a50b387c8854c8baddd6b28f2eb22d6.jpg", "descricao": "001", "ordem": 5}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/ffca9af16b7a452eb9ea921ee60b36cb.jpg", "descricao": "002", "ordem": 6}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/2e064f9478534346a63554928a6763f5.jpg", "descricao": "001", "ordem": 7}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/14e596105d514f3cb70c4ba646c0a565.jpg", "descricao": "001", "ordem": 8}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-CB20B102/ensaio/5efe7a9a86354f46bfe8cc64ae84ec6a.jpg", "descricao": "002", "ordem": 9}]
24	ENSAIO-101676C7	ANV-TRP-B960B879	Ensaio Débora Fernanda Moreira	[{"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/15a208c7f88144e48411dfb73e9ca3e1.jpg", "descricao": "0002 01 1200", "ordem": 1}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/8b8216f3a59944679b0fce0f77663b0b.jpg", "descricao": "0002 02 1200", "ordem": 2}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/d36f59a28b414e57aeeeabb72d5b74da.jpg", "descricao": "0002 03 1200", "ordem": 3}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/84f0049ada6141a7b4f41966c1fffb37.jpg", "descricao": "0002 04 1200", "ordem": 4}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/e6376983328f40b5b8a049c98f00f77d.jpg", "descricao": "0002 05 1200", "ordem": 5}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/937febbaecb2432b951524d87ab9363f.jpg", "descricao": "0002 06 1200", "ordem": 6}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/de9a045338064f52891299ef4a6d0ed7.jpg", "descricao": "0002 07 2400", "ordem": 7}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/92d5a44781c542e8aff0555953a602a6.jpg", "descricao": "0002 08 2400", "ordem": 8}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/e64d960697e3425c8ac0752de17d6acd.jpg", "descricao": "0002 09 1200", "ordem": 9}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/8553db335efa4a0a87e8b3d3c831caa8.jpg", "descricao": "0002 10 1200", "ordem": 10}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/e7297a5bc9144001a947abf8a018bfbe.jpg", "descricao": "0002 11 1200", "ordem": 11}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/5a77bc7c9a6c4671a82dec0963ec2da1.jpg", "descricao": "0002 12 1200", "ordem": 12}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/24e8271499e34acbab2edccf7cf8e3b8.jpg", "descricao": "0002 13 1200", "ordem": 13}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/2b4e74609e084de4a509658bf608817f.jpg", "descricao": "0002 14 2400", "ordem": 14}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-B960B879/ensaio/baf12dea039f49c2ad4d6d23c49644f1.jpg", "descricao": "0002 15 2400", "ordem": 15}]
23	ENSAIO-5099D208	ANV-TRP-D742A56A	Ensaio Liz Silvana Sarah Moura	[{"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/3485f19c435d43d2b62fff5fe337f187.jpg", "descricao": "0001 01", "ordem": 1}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/ceb0daea3bc94b54b1d57cf932d78945.jpg", "descricao": "0001 02", "ordem": 2}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/081ea6272df648b5b33dc1341fbd9eff.jpg", "descricao": "0001 03", "ordem": 3}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/2263ef3f893345108082867f91f41d33.jpg", "descricao": "0001 04", "ordem": 4}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/0bd243f6176e45b7972817bf02ea1f12.jpg", "descricao": "0001 05", "ordem": 5}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/b88a44e740fc442b86e472ee32082624.jpg", "descricao": "0001 06", "ordem": 6}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/109a85d42e554d408ee903d1560a5570.jpg", "descricao": "0001 08", "ordem": 7}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/21ebfa1e6c7749e29946cca90003d2e5.jpg", "descricao": "0001 09", "ordem": 8}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/a0b588fb392749e2bcda72759d8d9316.jpg", "descricao": "0001 10", "ordem": 9}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/d6785c2d355a4f05ad817c4a7cc4c270.jpg", "descricao": "0001 11", "ordem": 10}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/faae98eac7d14f5ab9f2d048305a2797.jpg", "descricao": "0001 12", "ordem": 11}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/4685709a8d3f479e8d26d141e1f83aa3.jpg", "descricao": "0001 13", "ordem": 12}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/2927a11b50104b6cadd1175df317820c.jpg", "descricao": "0001 14", "ordem": 13}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/71a3994a955e4c3f8dabbc7742aea2ac.jpg", "descricao": "0001 16", "ordem": 14}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/b10e1ba0575f4f09b5f10383d03d9be9.jpg", "descricao": "0001 17", "ordem": 15}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/7ad73fad91244c8d9bf8afd3e7310f48.jpg", "descricao": "0001 18", "ordem": 16}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/7404df27c8b1425fabdc9e0ba66f9cc8.jpg", "descricao": "0001 19", "ordem": 17}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/d876176a4b834e10ab0d2bb4a5442cc6.jpg", "descricao": "0001 20", "ordem": 18}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/97c0077f8f274c34bbe5e30b7dca9264.jpg", "descricao": "001", "ordem": 19}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/96e3b9eae1594d26b622e9c99c7bc3ef.jpg", "descricao": "002", "ordem": 20}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/64ccf60879154655ad4a5adf3393af6c.jpg", "descricao": "003", "ordem": 21}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/50de612d9038438aab245cc4164c693f.jpg", "descricao": "004", "ordem": 22}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/9ed2d9c6b8cc48dd94e9b17a4c215681.jpg", "descricao": "005", "ordem": 23}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/b891ca9f4e404f8481d5764edc23d3b4.jpg", "descricao": "006", "ordem": 24}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/83d57eb8ab9b45018fc747e48fdd1ed8.jpg", "descricao": "007", "ordem": 25}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/8df7e88627ce45679dda1e6d0c6689b5.jpg", "descricao": "008", "ordem": 26}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/29757f9b0654422e9fd06e1209f2b53f.jpg", "descricao": "009", "ordem": 27}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/9296ca04ae9b4731b2ca41f6639fe7d7.jpg", "descricao": "010", "ordem": 28}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/f2f822328f394414ae465750700ea719.jpg", "descricao": "011", "ordem": 29}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-D742A56A/ensaio/7bb85eac44fa4710973e6e241fac4a87.jpg", "descricao": "012", "ordem": 30}]
20	ENSAIO-153844FC	ANV-TRP-7806C631	Ensaio Stella Renata Andrea Oliveira	[{"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/5ef74331245e46b2a33dcfcc92891b3e.jpg", "descricao": "0001 01 1200", "ordem": 1}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/4880c952bc3a46648826fde39ee9bbb7.jpg", "descricao": "0001 02 1800", "ordem": 2}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/e0a8bdb1c3c74c98b24b2bd964886ceb.jpg", "descricao": "0001 03 1200", "ordem": 3}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/9a485617d776489698972c3cd24cf5f8.jpg", "descricao": "0001 04 1800", "ordem": 4}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/4ce8408a0e5c4cf48a29b67f0c7090d3.jpg", "descricao": "0001 05 1800", "ordem": 5}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/c81a64cdaf6846d2b6c73b4234258b21.jpg", "descricao": "0001 06 1800", "ordem": 6}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/669c028b34d34215a44baeb4d868662f.jpg", "descricao": "0001 07 1800", "ordem": 7}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/9887c79ac3d74a82a137555366ab713c.jpg", "descricao": "0001 08 1200", "ordem": 8}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/b6496f7159094fe791131e6c501a5721.jpg", "descricao": "0001 09 1200", "ordem": 9}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/cc7e4f19a7564ef3aa482b9646abba22.jpg", "descricao": "0001 10 1200", "ordem": 10}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/7ae92e9dd30e4764bd4ee95918557ad5.jpg", "descricao": "0001 11 1800", "ordem": 11}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/9ded94f9f43e421897b987a5c5460fda.jpg", "descricao": "0001 12 1200", "ordem": 12}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/fbd96c66b6ec4f04959cbd0d6c7af729.jpg", "descricao": "0001 13 1800", "ordem": 13}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/55c7334a767f494cbb61cc4f5d10e2aa.jpg", "descricao": "0001 14 1800", "ordem": 14}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/ba3f7785427b4bbb8672a6b7568f123d.jpg", "descricao": "0032 01 1200", "ordem": 15}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/b3ebc1f9d51b44298b455a12b8318524.jpg", "descricao": "0032 02 1200", "ordem": 16}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/482482dda3314ebbbdb4927621abd7d2.jpg", "descricao": "0032 03 1200", "ordem": 17}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/59422d896b574171a3e71a772ccb65f8.jpg", "descricao": "0032 04 1200", "ordem": 18}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/d279db88380440b9a567071b7c286687.jpg", "descricao": "0032 05 1200", "ordem": 19}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/a99e75e2cca146abbdbcd6d9d82d2a23.jpg", "descricao": "0032 06 1200", "ordem": 20}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/6ac3a85c125648ddbfdd66ebebbfd96c.jpg", "descricao": "0032 07 1200", "ordem": 21}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/5f2a64dba8d6444ca727fc013a5367b9.jpg", "descricao": "0032 08 1200", "ordem": 22}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/5151a51d22384686acd8178f60dee115.jpg", "descricao": "0032 09 1200", "ordem": 23}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/1f494e8235844605b743aca5e4ab212d.jpg", "descricao": "0032 10 1200", "ordem": 24}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/535d432504e4454ba0535e4c721c4bdb.jpg", "descricao": "0032 18 1200", "ordem": 25}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/2f879bf6fe9d475980bd7347088dc059.jpg", "descricao": "0007 01", "ordem": 26}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/32a8ba65ce3e440a8e01c5dda485077d.jpg", "descricao": "0007 02", "ordem": 27}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/6b58642836fd403ca472ade30fb24f89.jpg", "descricao": "0007 03", "ordem": 28}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/e945f2b7ac2d47dbb32a699b15a55dae.jpg", "descricao": "0007 04", "ordem": 29}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/6e069594cc874523bc384d67e0d3361f.jpg", "descricao": "0007 05", "ordem": 30}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/96b35b40a01347f989f0103929bb1b41.jpg", "descricao": "0007 06", "ordem": 31}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/cdca92da1e61458490d673e8ceeed347.jpg", "descricao": "0007 07", "ordem": 32}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/9e4ad297eb8142c8aeee3069ca6caa0d.jpg", "descricao": "0007 08", "ordem": 33}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/6cf853b32dbf4a3d9cdc4cb919c7c866.jpg", "descricao": "0007 09", "ordem": 34}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/f567a5e55a694ae7b51c8942875423df.jpg", "descricao": "0007 10", "ordem": 35}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/1f5912a19abf4273b9958ea0fcee5f09.jpg", "descricao": "0007 11", "ordem": 36}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/dc5fd870bb814bc78158d1c63200b245.jpg", "descricao": "0007 12", "ordem": 37}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/6d640bebd0c54415b03f84fcf0556e23.jpg", "descricao": "0009 01", "ordem": 38}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/f688f54e297c44b790dd352aa6f503cb.jpg", "descricao": "001", "ordem": 39}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/d754dc3346df405e89d4a363bd436d75.jpg", "descricao": "002", "ordem": 40}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/4b687e4b15b6442f8a274c5655a4916c.jpg", "descricao": "003", "ordem": 41}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/520938fd3bfa4b28885c17030687ce81.jpg", "descricao": "004", "ordem": 42}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/e73321dcff8c4e4695178b6e583e7662.jpg", "descricao": "005", "ordem": 43}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/37c39d28915042c593e9fc251a8f1fa9.jpg", "descricao": "006", "ordem": 44}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/3c59625fd35a4c10bf70cfa3adca82f4.jpg", "descricao": "007", "ordem": 45}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/b8fcfb589f5d429da9881f32e69d3bea.jpg", "descricao": "008", "ordem": 46}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/da0e0cb87602450fbacd45a9af3ec100.jpg", "descricao": "009", "ordem": 47}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/dfe7301ff36f4206a222a3430d99b47e.jpg", "descricao": "010", "ordem": 48}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/dcaea33870f74a1788378ec9dbcfb75d.jpg", "descricao": "011", "ordem": 49}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/0ebfdbdeeb6448f5ac1961d453986a1e.jpg", "descricao": "012", "ordem": 50}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/a2cabd870f074dfeaa6f903970c7d2ea.jpg", "descricao": "013", "ordem": 51}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/6a4d420eefac46f783fb10ea9581d592.jpg", "descricao": "014", "ordem": 52}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7806C631/ensaio/3d62da203b6848e8bf655c0e7d44e13e.jpg", "descricao": "015", "ordem": 53}]
25	ENSAIO-E18E6BB2	ANV-TRP-C3C41048	Ensaio Sophia Yasmin Olivia Moraes	[{"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/e223415f3c1a4344a24d76b4e54c7aa0.jpg", "descricao": "001", "ordem": 1}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/dcf9c1cbcdd348e4b5a4970dfc611ba5.jpg", "descricao": "003", "ordem": 2}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/0d437242f6e5498787106387a8f371c5.jpg", "descricao": "004", "ordem": 3}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/0a5fada8d16343dc8f6af8c3fb8dfcc5.jpg", "descricao": "001", "ordem": 4}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/059dc9ba4ee14833ad1d5b6d8edcbc86.jpg", "descricao": "002", "ordem": 5}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/4233d44dc4d94998a089b997d1477c75.jpg", "descricao": "003", "ordem": 6}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/7aab44c43b6e46dca9d13047402b102e.jpg", "descricao": "004", "ordem": 7}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/9a78c82be8bc4fab961df7e42932fb85.jpg", "descricao": "001", "ordem": 8}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/b5237e09c9114c7893047bd95da3b381.jpg", "descricao": "001", "ordem": 9}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/5bbeefa1552a4563bd434ccbbfd404f3.jpg", "descricao": "002", "ordem": 10}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/ca5b124e6494418c942ab7da166e6687.jpg", "descricao": "003", "ordem": 11}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/241c778c765b4546b54e399977a797ef.jpg", "descricao": "005", "ordem": 12}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/1b3ace9860c74b1da5888f3add0f5ee5.jpg", "descricao": "001", "ordem": 13}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-C3C41048/ensaio/ebfa2ebaa17f47e4911991e7ce9685e9.jpg", "descricao": "002", "ordem": 14}]
5	ENSAIO-0005	ANV-TRP-0005	Ensaio Catarina Luna Rosângela	[{"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-01_1200.jpg", "descricao": "0017-01_1200", "ordem": 1}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-02_1200.jpg", "descricao": "0017-02_1200", "ordem": 2}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-03_1200.jpg", "descricao": "0017-03_1200", "ordem": 3}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-04_1200.jpg", "descricao": "0017-04_1200", "ordem": 4}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-05_1200.jpg", "descricao": "0017-05_1200", "ordem": 5}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-06_1800.jpg", "descricao": "0017-06_1800", "ordem": 6}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-07_1200.jpg", "descricao": "0017-07_1200", "ordem": 7}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-08_1200.jpg", "descricao": "0017-08_1200", "ordem": 8}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-09_1200.jpg", "descricao": "0017-09_1200", "ordem": 9}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-10_1200.jpg", "descricao": "0017-10_1200", "ordem": 10}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-11_1200.jpg", "descricao": "0017-11_1200", "ordem": 11}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-12_1200.jpg", "descricao": "0017-12_1200", "ordem": 12}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-13_1200.jpg", "descricao": "0017-13_1200", "ordem": 13}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-14_1200.jpg", "descricao": "0017-14_1200", "ordem": 14}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-15_1200.jpg", "descricao": "0017-15_1200", "ordem": 15}, {"foto": "img/terapeutas/CatarinaLuna/ensaio/0017-16_1200.jpg", "descricao": "0017-16_1200", "ordem": 16}]
26	ENSAIO-BB0A2F60	ANV-TRP-F6E7DDDE	Ensaio Emanuelly Aline Almada	[{"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/a1d6f484467c457b8c7c553b7619f717.jpg", "descricao": "001", "ordem": 1}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/7e0e2d9e1dd44b6c8216c726b4dfa267.jpg", "descricao": "002", "ordem": 2}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/2db57560ff3c4669bbf1e6cf1fa33a00.jpg", "descricao": "003", "ordem": 3}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/f7dc83ad64954e348381d3ca5211dfe1.jpg", "descricao": "004", "ordem": 4}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/d4a4166dea0a4c85ad1014f920d926a5.jpg", "descricao": "005", "ordem": 5}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/7a6288d7353d481791513d85e247d7fa.jpg", "descricao": "006", "ordem": 6}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/6a11df3c59754069b31b7e41c5c7e3c2.jpg", "descricao": "009", "ordem": 7}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/8e55d9f327de447b923daa08e84bd0f2.jpg", "descricao": "011", "ordem": 8}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/bafe03eee78540c19e3ad15a12df532e.jpg", "descricao": "012", "ordem": 9}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/aa3147a0e7bf47c89d0d4d48d005aae9.jpg", "descricao": "013", "ordem": 10}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/507aa4e64cd1484897e55f9698391e50.jpg", "descricao": "014", "ordem": 11}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/b758d54604ba4275931117b043433695.jpg", "descricao": "015", "ordem": 12}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/18363b0f9f404317a806801ef8798238.jpg", "descricao": "016", "ordem": 13}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/793b0a6d4c9e483ead5f75d1c4ed69f5.jpg", "descricao": "017", "ordem": 14}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/8eecc17bff1642e8ac3a900a72782d2b.jpg", "descricao": "018", "ordem": 15}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/0f3183d9807542e78e030fcd8845c513.jpg", "descricao": "001", "ordem": 16}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/7fe9db9ad2ae41d9a39395c7e9c6dc17.jpg", "descricao": "002", "ordem": 17}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/0c62959dd04d438eb6d80539fe9941c3.jpg", "descricao": "003", "ordem": 18}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/7dd8450df0bb4ec4a81a717560e5b76c.jpg", "descricao": "004", "ordem": 19}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/651072b00f714c96b621bc4a7c740bc2.jpg", "descricao": "005", "ordem": 20}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/8c9f5d4d38b74805a049473780f9572d.jpg", "descricao": "006", "ordem": 21}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/dd5349c219094ab28d2d921b2502b594.jpg", "descricao": "007", "ordem": 22}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/ecdd073b90b44472b97f11a5a46997ff.jpg", "descricao": "008", "ordem": 23}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/ed8642532c9a4f3e956d21294c659214.jpg", "descricao": "009", "ordem": 24}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/808d94f27b47491f94304395f6259e04.jpg", "descricao": "010", "ordem": 25}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/ca3c9b7b09ad44ffbe30c7ec8c17db13.jpg", "descricao": "011", "ordem": 26}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/a980d27663474fbb91a6df42901c1a73.jpg", "descricao": "012", "ordem": 27}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/f68e52683e0c4ccab1dce3dc5b697aee.jpg", "descricao": "013", "ordem": 28}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/80534de9dda64614ad535f48dfb5d71b.jpg", "descricao": "014", "ordem": 29}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/6b7034967eb14598a4f5dfb2d028c576.jpg", "descricao": "015", "ordem": 30}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/17d7c2b0fdc34c0285789d30424e3947.jpg", "descricao": "016", "ordem": 31}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/b2f015a06566430b86039d5e513997bd.jpg", "descricao": "017", "ordem": 32}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-F6E7DDDE/ensaio/92526b07c1524253b3c3ee97e6944456.jpg", "descricao": "018", "ordem": 33}]
28	ENSAIO-3DB6DF20	ANV-TRP-4A36887F	Ensaio Tatiane Hadassa Helena Gonçalves	[{"foto": "img/terapeutas/cadastradas/ANV-TRP-4A36887F/ensaio/c31dece752f242ada02a5e1a49cf178c.jpg", "descricao": "001", "ordem": 1}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-4A36887F/ensaio/eee927931891418a9570c3f385c38bb8.jpg", "descricao": "002", "ordem": 2}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-4A36887F/ensaio/72c8fb132ee448af92d5cf314359389c.jpg", "descricao": "004", "ordem": 3}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-4A36887F/ensaio/e3e24c3a44b4407e96823b2db4062a82.jpg", "descricao": "005", "ordem": 4}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-4A36887F/ensaio/ce2598f3966545e592c7fcf6ddf77c48.jpg", "descricao": "001", "ordem": 5}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-4A36887F/ensaio/72a2700397a34f70b6960970c237d21a.jpg", "descricao": "002", "ordem": 6}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-4A36887F/ensaio/a607f4a7f9f347e09625c726eea40f02.jpg", "descricao": "003", "ordem": 7}]
30	ENSAIO-E768023D	ANV-TRP-7271F54E	Ensaio Jennifer Fernanda Cláudia Almeida	[{"foto": "img/terapeutas/cadastradas/ANV-TRP-7271F54E/ensaio/94123ace9c8845d68915209bca0ad401.jpg", "descricao": "001", "ordem": 1}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7271F54E/ensaio/259ff8da73bc42e0aeb4ae2683b37934.jpg", "descricao": "002", "ordem": 2}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7271F54E/ensaio/053094418eed44e3966036dd0d82b231.jpg", "descricao": "001", "ordem": 3}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7271F54E/ensaio/14d48c650bd34f50b381465a44372f2e.jpg", "descricao": "002", "ordem": 4}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7271F54E/ensaio/e1c34fb149d741a9b09fe4f774084f80.jpg", "descricao": "001", "ordem": 5}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7271F54E/ensaio/35e378008804470f871dd4db7f8eb222.jpg", "descricao": "003", "ordem": 6}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7271F54E/ensaio/9a15874c85ef4ddc99de0c57df29048c.jpg", "descricao": "004", "ordem": 7}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7271F54E/ensaio/cecb9c165f0a4588a670b9f696e8f3ec.jpg", "descricao": "001", "ordem": 8}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7271F54E/ensaio/9ac8165169fa48c8aedd8f8dadf5e0f8.jpg", "descricao": "001", "ordem": 9}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7271F54E/ensaio/16281b4fd135417b85b47060021473c4.jpg", "descricao": "002", "ordem": 10}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7271F54E/ensaio/9b7066699de84f76a0ba85ca3875028b.jpg", "descricao": "003", "ordem": 11}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7271F54E/ensaio/dd490440db0e49c29204e90102d35943.jpg", "descricao": "001", "ordem": 12}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7271F54E/ensaio/d7c4a2d92b4647ccb7cb455022c896ee.jpg", "descricao": "002", "ordem": 13}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7271F54E/ensaio/a2a1c2bc12234ebbb7bf42e26abf0be0.jpg", "descricao": "001", "ordem": 14}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7271F54E/ensaio/70ffcdeedad94518af374330de98c8c8.jpg", "descricao": "002", "ordem": 15}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7271F54E/ensaio/8396b6221dba46e5860933b1bfdb649f.jpg", "descricao": "001", "ordem": 16}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7271F54E/ensaio/5d97bace55c648a79bd7c2093ecbda6e.jpg", "descricao": "002", "ordem": 17}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-7271F54E/ensaio/2636eecf8a674c508b15b7aa66e3ce69.jpg", "descricao": "003", "ordem": 18}]
4	ENSAIO-0004	ANV-TRP-0004	Ensaio Caroline Daiane Drumond	[{"foto": "img/terapeutas/CarolineDrumond/ensaio/0039-01_w400.jpg", "descricao": "0039-01_w400", "ordem": 1}, {"foto": "img/terapeutas/CarolineDrumond/ensaio/0039-02_1200.jpg", "descricao": "0039-02_1200", "ordem": 2}, {"foto": "img/terapeutas/CarolineDrumond/ensaio/0039-03_1800.jpg", "descricao": "0039-03_1800", "ordem": 3}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-0004/ensaio/d241a9d5da9d4e70aab368aaf212d18b.jpg", "descricao": "001", "ordem": 4}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-0004/ensaio/9ba5404ac9b04ae5ab20cc263b12dc98.jpg", "descricao": "002", "ordem": 5}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-0004/ensaio/bce17bd11d30458abf86a6b9749c676a.jpg", "descricao": "001", "ordem": 6}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-0004/ensaio/a9cc12bbcc4149d8805676e00c17071d.jpg", "descricao": "002", "ordem": 7}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-0004/ensaio/af805bf0d7a2412c9dcbd868ceb64a09.jpg", "descricao": "003", "ordem": 8}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-0004/ensaio/b8b11dc81e45498dbf7bfd2169e1ccac.jpg", "descricao": "001", "ordem": 9}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-0004/ensaio/b5f4d4e13c104f93814ec5ac0bc07de1.jpg", "descricao": "002", "ordem": 10}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-0004/ensaio/745998e69e9e40bdbdf70d2279762b4a.jpg", "descricao": "003", "ordem": 11}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-0004/ensaio/eb652fa666054aa7acbbf112ed4dfaee.jpg", "descricao": "001", "ordem": 12}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-0004/ensaio/d4703eac57e545cdaedbfd3ff2cda65a.jpg", "descricao": "003", "ordem": 13}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-0004/ensaio/da6c653e1ad54476a43370dd86fade4e.jpg", "descricao": "004", "ordem": 14}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-0004/ensaio/a4ee5573c61448d6a7dd9f8b41d01ff2.jpg", "descricao": "005", "ordem": 15}]
29	ENSAIO-89CAEBFA	ANV-TRP-8800DDC3	Ensaio Eduarda Patrícia das Neves	[{"foto": "img/terapeutas/cadastradas/ANV-TRP-8800DDC3/ensaio/d0788633689e40fc876b201d975cefec.jpg", "descricao": "001", "ordem": 1}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-8800DDC3/ensaio/f8ffd747ee73474bb5565bc6a120aaa6.jpg", "descricao": "002", "ordem": 2}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-8800DDC3/ensaio/08266581c33d48babd3d16ed55aa2af7.jpg", "descricao": "003", "ordem": 3}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-8800DDC3/ensaio/fc3670e224ff4f3b98ae23ae13b7756c.jpg", "descricao": "001", "ordem": 4}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-8800DDC3/ensaio/39f07475f6e24c068e768d98e8ad27d9.jpg", "descricao": "002", "ordem": 5}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-8800DDC3/ensaio/ecf0e7c4f0bb43a4ad35b676cb840df6.jpg", "descricao": "001", "ordem": 6}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-8800DDC3/ensaio/9f960e10ab22404595b498876f29cb86.jpg", "descricao": "002", "ordem": 7}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-8800DDC3/ensaio/0fe3015964fc4c42b9976cd07a4fb3ee.jpg", "descricao": "003", "ordem": 8}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-8800DDC3/ensaio/239ab0fc841440f6975fc2f7416a2530.jpg", "descricao": "001", "ordem": 9}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-8800DDC3/ensaio/a3ba45e5a45d42d6b1d156c8a9cccd67.jpg", "descricao": "002", "ordem": 10}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-8800DDC3/ensaio/5abae2cca5fa47518c4365da0f3d93d2.jpg", "descricao": "003", "ordem": 11}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-8800DDC3/ensaio/27e8b56b51ca4e8ca25ae6fad08c118e.jpg", "descricao": "001", "ordem": 12}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-8800DDC3/ensaio/7c39b96957cc472583c4bf310b0a4902.jpg", "descricao": "001", "ordem": 13}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-8800DDC3/ensaio/570e7e8c2a244f4599adecc79a0415d6.jpg", "descricao": "002", "ordem": 14}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-8800DDC3/ensaio/7d32114859294cb08d84341796b32dc1.jpg", "descricao": "001", "ordem": 15}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-8800DDC3/ensaio/5c697224134c4d76a3ee110e657f56f2.jpg", "descricao": "002", "ordem": 16}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-8800DDC3/ensaio/dd812035ea0149edaab617a8f83987f3.jpg", "descricao": "001", "ordem": 17}]
27	ENSAIO-B00EDE9C	ANV-TRP-AD285CD2	Ensaio Priscila Maitê da Mata	[{"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/5ee1303d79e64105b20bf004c30b9642.jpg", "descricao": "001", "ordem": 1}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/80529e452b534688ab44a277e981356b.jpg", "descricao": "002", "ordem": 2}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/bfeeb739fcec46918cf1998c91f5c6e3.jpg", "descricao": "005", "ordem": 3}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/df53dccb1b574fbbbe4d53e00cbc4d90.jpg", "descricao": "006", "ordem": 4}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/9b1ba0935f96461e846be52e4c9efa6f.jpg", "descricao": "008", "ordem": 5}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/aad786082490452690049bdb39e2d2d2.jpg", "descricao": "001", "ordem": 6}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/aac5e2d6a6784547bf66e002f104100a.jpg", "descricao": "002", "ordem": 7}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/987d154787434e6c801b2a1a0b4cae42.jpg", "descricao": "001", "ordem": 8}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/f311707e85124c03806644a22045501f.jpg", "descricao": "002", "ordem": 9}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/28d087b7c96f4273895cce6eaecc2b29.jpg", "descricao": "004", "ordem": 10}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/c8254eca5eaf48529e4af75aa4cfca64.jpg", "descricao": "001", "ordem": 11}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/bd072368557740c7a6f2149d0fffa5e2.jpg", "descricao": "002", "ordem": 12}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/13861ed2e14840ae8f5873ab8edf8221.jpg", "descricao": "003", "ordem": 13}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/107d7dd9f4e7444db83ca29e2dd9c58d.jpg", "descricao": "001", "ordem": 14}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/e81c7b2d3f744060a385b9c0fe311573.jpg", "descricao": "001", "ordem": 15}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/d264f351c3bc4ca1a24347d148f386ae.jpg", "descricao": "002", "ordem": 16}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/b894ce6e277740358763959a2ffe6f4b.jpg", "descricao": "001", "ordem": 17}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/35c9be279fd142e69ebb9a5758391faa.jpg", "descricao": "002", "ordem": 18}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/63385039fc9c4f57998bb286e628f9a8.jpg", "descricao": "003", "ordem": 19}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/3fa130cff3134cbcb6118127a980ed62.jpg", "descricao": "004", "ordem": 20}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/bc8da6490c804759a4cd1b4dae1e00a0.jpg", "descricao": "001", "ordem": 21}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/778993ff5f8341879eaf9372b0a49858.jpg", "descricao": "002", "ordem": 22}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/4aa9537633894fdd9aeb2e50e2482e88.jpg", "descricao": "001", "ordem": 23}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/a8eea4e043d249768c91fe4fc6bd7427.jpg", "descricao": "002", "ordem": 24}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-AD285CD2/ensaio/2ee2559954c14921b8bff4d62b6dd781.jpg", "descricao": "003", "ordem": 25}]
21	ENSAIO-0AA716A1	ANV-TRP-431A9C7B	Ensaio Marli Malu Sales	[{"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/d8d1e1623fae47f8be893105f727d8de.jpg", "descricao": "001", "ordem": 1}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/29813eb9c4764e89b88376d4af8d6262.jpg", "descricao": "002", "ordem": 2}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/385b693734ad403591cacfbff9f4419c.jpg", "descricao": "004", "ordem": 3}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/75e4046a4e404e51b3e98d63e03ff6ad.jpg", "descricao": "005", "ordem": 4}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/f89e8ef611e341fe8751ae5b833c313e.jpg", "descricao": "008", "ordem": 5}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/97b5a6078af8458ba1f62c08f4857194.jpg", "descricao": "003", "ordem": 6}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/f0ff2f07704c408794f19934d2cbcd3b.jpg", "descricao": "006", "ordem": 7}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/9b287427167e4d80aff8212050fc6401.jpg", "descricao": "001", "ordem": 8}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/d50ee3fc31e448869055b17dcc59e668.jpg", "descricao": "006", "ordem": 9}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/f7ce36dd488e41289861f35da91cc148.jpg", "descricao": "008", "ordem": 10}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/5cf9aebd7ba94fda9d00e78ce0725250.jpg", "descricao": "010", "ordem": 11}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/29852bf08d194fd989b740a5d2621b5a.jpg", "descricao": "001", "ordem": 12}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/0912fe07929943f499b4d0cae1bd8cd3.jpg", "descricao": "002", "ordem": 13}, {"foto": "img/terapeutas/cadastradas/ANV-TRP-431A9C7B/ensaio/75354f21c3294dcca3fd6dfaa9067fc5.jpg", "descricao": "003", "ordem": 14}]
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
14	ADM-0E3766FC	edson	cadastro	Agendamento de Edson com Antonella Marli Fátima da Rosa cadastrado.	ANV-TRP-0003	Antonella Marli Fátima da Rosa	2026-11-26 17:49:54.425626+00
15	ADM-0E3766FC	edson	cadastro	Agendamento de Edson com Andrea Lavínia Ester Brito cadastrado.	ANV-TRP-0002	Andrea Lavínia Ester Brito	2026-11-26 17:50:47.789108+00
16	ADM-0E3766FC	edson	cadastro	Agendamento de Gabriel com Ayla Josefa Daiane Viana cadastrado.	ANV-TRP-0012	Ayla Josefa Daiane Viana	2026-11-26 17:59:48.762371+00
17	ADM-0E3766FC	edson	edicao	Agendamento de Gabriel com Andrea Lavínia Ester Brito atualizado.	ANV-TRP-0002	Andrea Lavínia Ester Brito	2026-11-26 18:36:11.157423+00
18	ADM-0E3766FC	edson	edicao	Status do agendamento de Gabriel alterado de confirmado para cancelado.	ANV-TRP-0002	Andrea Lavínia Ester Brito	2026-11-26 19:01:55.558029+00
19	ADM-0E3766FC	edson	edicao	Status do agendamento de Edson alterado de agendado para cancelado.	ANV-TRP-0002	Andrea Lavínia Ester Brito	2026-11-26 19:02:12.957929+00
20	ADM-0E3766FC	edson	edicao	Status do agendamento de Gabriel alterado de agendado para cancelado.	ANV-TRP-0012	Ayla Josefa Daiane Viana	2026-11-26 19:02:21.454962+00
21	ADM-0E3766FC	edson	edicao	Status do agendamento de Gabriel alterado de cancelado para agendado.	ANV-TRP-0002	Andrea Lavínia Ester Brito	2026-11-26 19:07:15.500487+00
22	ADM-0E3766FC	edson	edicao	Status do agendamento de Gabriel alterado de agendado para confirmado.	ANV-TRP-0002	Andrea Lavínia Ester Brito	2026-11-26 19:25:02.071007+00
23	ADM-0E3766FC	edson	edicao	Agendamento de Gabi2 com Caroline Daiane Drumond atualizado.	ANV-TRP-0004	Caroline Daiane Drumond	2026-11-26 19:26:54.529242+00
24	ADM-0E3766FC	edson	edicao	Agendamento de Edson com Andrea Lavínia Ester Brito atualizado.	ANV-TRP-0002	Andrea Lavínia Ester Brito	2026-11-26 19:34:35.074774+00
25	ADM-0E3766FC	edson	arquivamento	Terapeuta Catarina Luna Rosângela foi arquivada.	ANV-TRP-0005	Catarina Luna Rosângela	2026-11-26 20:22:51.138047+00
26	ADM-0E3766FC	edson	arquivamento	Terapeuta Maria Sophia Aline da Mata foi arquivada.	ANV-TRP-0006	Maria Sophia Aline da Mata	2026-11-26 21:32:25.411152+00
27	ADM-0E3766FC	edson	arquivamento	Terapeuta Isadora Caroline da Cunha foi arquivada.	ANV-TRP-0007	Isadora Caroline da Cunha	2026-11-26 21:32:27.495781+00
28	ADM-0E3766FC	edson	reativacao	Terapeuta Catarina Luna Rosângela foi reativada.	ANV-TRP-0005	Catarina Luna Rosângela	2026-11-26 21:32:32.25002+00
29	ADM-0E3766FC	edson	reativacao	Terapeuta Maria Sophia Aline da Mata foi reativada.	ANV-TRP-0006	Maria Sophia Aline da Mata	2026-11-26 21:32:33.826592+00
30	ADM-0E3766FC	edson	reativacao	Terapeuta Isadora Caroline da Cunha foi reativada.	ANV-TRP-0007	Isadora Caroline da Cunha	2026-11-26 21:32:35.826962+00
31	ADM-0E3766FC	edson	edicao	Status do agendamento de Edson alterado de cancelado para realizado.	ANV-TRP-0002	Andrea Lavínia Ester Brito	2026-11-26 21:33:03.32667+00
32	ADM-0E3766FC	edson	edicao	Status do agendamento de Gabriel alterado de cancelado para cancelado.	ANV-TRP-0012	Ayla Josefa Daiane Viana	2026-11-26 21:33:14.617745+00
33	ADM-0E3766FC	edson	edicao	Agendamento de Gabriel com Ayla Josefa Daiane Viana atualizado.	ANV-TRP-0012	Ayla Josefa Daiane Viana	2026-11-26 21:33:18.176426+00
34	ADM-0E3766FC	edson	edicao	Status do agendamento de Gabriel alterado de cancelado para realizado.	ANV-TRP-0012	Ayla Josefa Daiane Viana	2026-11-26 21:33:24.820411+00
35	ADM-0E3766FC	edson	arquivamento	Terapeuta Isabelly Silvana Laura Gomes foi arquivada.	ANV-TRP-0009	Isabelly Silvana Laura Gomes	2026-11-26 21:35:27.620555+00
36	ADM-0E3766FC	edson	desativacao	Terapeuta Lara Pietra Aurora foi desativada.	ANV-TRP-0010	Lara Pietra Aurora	2026-11-26 22:23:54.017515+00
37	ADM-0E3766FC	edson	arquivamento	Terapeuta Ayla Josefa Daiane Viana foi arquivada.	ANV-TRP-0012	Ayla Josefa Daiane Viana	2026-11-26 22:23:58.508254+00
38	ADM-0E3766FC	edson	ativacao	Terapeuta Lara Pietra Aurora foi ativada.	ANV-TRP-0010	Lara Pietra Aurora	2026-11-26 22:26:44.804737+00
39	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Antonella Marli Fátima da Rosa foram atualizados.	ANV-TRP-0003	Antonella Marli Fátima da Rosa	2026-11-27 12:55:19.724657+00
40	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Antonella Marli Fátima da Rosa foram atualizados.	ANV-TRP-0003	Antonella Marli Fátima da Rosa	2026-11-27 12:55:31.383927+00
41	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Sophia Yasmin Olivia Moraes foram atualizados.	ANV-TRP-C3C41048	Sophia Yasmin Olivia Moraes	2026-11-27 12:55:59.20602+00
42	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Catarina Luna Rosângela foram atualizados.	ANV-TRP-0005	Catarina Luna Rosângela	2026-11-27 12:57:44.340404+00
43	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Maria Sophia Aline da Mata foram atualizados.	ANV-TRP-0006	Maria Sophia Aline da Mata	2026-11-27 12:57:57.327939+00
44	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Marli Malu Sales foram atualizados.	ANV-TRP-431A9C7B	Marli Malu Sales	2026-11-27 12:58:07.967307+00
45	ADM-575D23A4	Gabriel	cadastro	Cadastro da terapeuta Emanuelly Aline Almada.	ANV-TRP-F6E7DDDE	Emanuelly Aline Almada	2026-11-27 14:25:37.052712+00
46	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Emanuelly Aline Almada foram atualizados.	ANV-TRP-F6E7DDDE	Emanuelly Aline Almada	2026-11-27 18:28:16.13486+00
47	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Emanuelly Aline Almada foram atualizados.	ANV-TRP-F6E7DDDE	Emanuelly Aline Almada	2026-11-27 18:34:26.471509+00
48	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Emanuelly Aline Almada foram atualizados.	ANV-TRP-F6E7DDDE	Emanuelly Aline Almada	2026-11-27 18:35:08.808675+00
49	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Cláudia Vera Novaes foram atualizados.	ANV-TRP-CB20B102	Cláudia Vera Novaes	2026-11-27 19:09:53.452284+00
50	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Emilly Silvana Drumond foram atualizados.	ANV-TRP-53E7B36A	Emilly Silvana Drumond	2026-11-27 19:11:19.177041+00
51	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Marli Malu Sales foram atualizados.	ANV-TRP-431A9C7B	Marli Malu Sales	2026-11-27 19:11:45.361426+00
52	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Marli Malu Sales foram atualizados.	ANV-TRP-431A9C7B	Marli Malu Sales	2026-11-27 19:12:07.586257+00
53	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Emilly Silvana Drumond foram atualizados.	ANV-TRP-53E7B36A	Emilly Silvana Drumond	2026-11-27 19:13:07.23824+00
54	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Marli Malu Sales foram atualizados.	ANV-TRP-431A9C7B	Marli Malu Sales	2026-11-27 19:13:27.442851+00
55	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Isadora Caroline da Cunha foram atualizados.	ANV-TRP-0007	Isadora Caroline da Cunha	2026-11-27 19:15:42.896525+00
56	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Lara Pietra Aurora foram atualizados.	ANV-TRP-0010	Lara Pietra Aurora	2026-11-27 19:16:59.41108+00
57	ADM-0E3766FC	edson	cadastro	Cadastro da terapeuta Priscila Maitê da Mata.	ANV-TRP-AD285CD2	Priscila Maitê da Mata	2026-11-27 20:39:10.341323+00
58	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Cláudia Vera Novaes foram atualizados.	ANV-TRP-CB20B102	Cláudia Vera Novaes	2026-11-27 21:29:50.514232+00
59	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Cláudia Vera Novaes foram atualizados.	ANV-TRP-CB20B102	Cláudia Vera Novaes	2026-11-27 21:29:58.571891+00
60	ADM-0E3766FC	edson	edicao	Agendamento de Gabriel com Andrea Lavínia Ester Brito atualizado.	ANV-TRP-0002	Andrea Lavínia Ester Brito	2026-11-27 21:30:44.144199+00
61	ADM-0E3766FC	edson	cadastro	Cadastro da terapeuta Tatiane Hadassa Helena Gonçalves.	ANV-TRP-4A36887F	Tatiane Hadassa Helena Gonçalves	2026-11-27 22:39:53.338518+00
62	ADM-0E3766FC	edson	cadastro	Cadastro da terapeuta Eduarda Patrícia das Neves.	ANV-TRP-8800DDC3	Eduarda Patrícia das Neves	2026-11-27 22:45:20.55396+00
63	ADM-0E3766FC	edson	cadastro	Cadastro da terapeuta Jennifer Fernanda Cláudia Almeida.	ANV-TRP-7271F54E	Jennifer Fernanda Cláudia Almeida	2026-11-27 22:49:18.661549+00
64	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Jennifer Fernanda Cláudia Almeida foram atualizados.	ANV-TRP-7271F54E	Jennifer Fernanda Cláudia Almeida	2026-11-27 22:50:17.26715+00
65	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Jennifer Fernanda Cláudia Almeida foram atualizados.	ANV-TRP-7271F54E	Jennifer Fernanda Cláudia Almeida	2026-11-27 22:51:36.480994+00
66	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Jennifer Fernanda Cláudia Almeida foram atualizados.	ANV-TRP-7271F54E	Jennifer Fernanda Cláudia Almeida	2026-11-27 22:52:07.815822+00
67	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Jennifer Fernanda Cláudia Almeida foram atualizados.	ANV-TRP-7271F54E	Jennifer Fernanda Cláudia Almeida	2026-11-27 22:53:38.238685+00
68	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Jennifer Fernanda Cláudia Almeida foram atualizados.	ANV-TRP-7271F54E	Jennifer Fernanda Cláudia Almeida	2026-11-27 22:53:58.904053+00
69	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Jennifer Fernanda Cláudia Almeida foram atualizados.	ANV-TRP-7271F54E	Jennifer Fernanda Cláudia Almeida	2026-11-27 22:55:07.469762+00
70	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Jennifer Fernanda Cláudia Almeida foram atualizados.	ANV-TRP-7271F54E	Jennifer Fernanda Cláudia Almeida	2026-11-27 22:55:40.128626+00
71	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Jennifer Fernanda Cláudia Almeida foram atualizados.	ANV-TRP-7271F54E	Jennifer Fernanda Cláudia Almeida	2026-11-27 22:57:37.807376+00
72	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Jennifer Fernanda Cláudia Almeida foram atualizados.	ANV-TRP-7271F54E	Jennifer Fernanda Cláudia Almeida	2026-11-27 22:57:56.903438+00
73	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Jennifer Fernanda Cláudia Almeida foram atualizados.	ANV-TRP-7271F54E	Jennifer Fernanda Cláudia Almeida	2026-11-27 22:58:32.742605+00
74	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Jennifer Fernanda Cláudia Almeida foram atualizados.	ANV-TRP-7271F54E	Jennifer Fernanda Cláudia Almeida	2026-11-27 23:00:32.250138+00
75	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Caroline Daiane Drumond foram atualizados.	ANV-TRP-0004	Caroline Daiane Drumond	2026-11-27 23:02:10.171094+00
76	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Caroline Daiane Drumond foram atualizados.	ANV-TRP-0004	Caroline Daiane Drumond	2026-11-27 23:04:33.851456+00
77	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Caroline Daiane Drumond foram atualizados.	ANV-TRP-0004	Caroline Daiane Drumond	2026-11-27 23:05:46.085175+00
78	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Caroline Daiane Drumond foram atualizados.	ANV-TRP-0004	Caroline Daiane Drumond	2026-11-27 23:08:38.783233+00
79	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Caroline Daiane Drumond foram atualizados.	ANV-TRP-0004	Caroline Daiane Drumond	2026-11-27 23:09:38.035145+00
80	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Eduarda Patrícia das Neves foram atualizados.	ANV-TRP-8800DDC3	Eduarda Patrícia das Neves	2026-11-27 23:11:59.294601+00
81	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Eduarda Patrícia das Neves foram atualizados.	ANV-TRP-8800DDC3	Eduarda Patrícia das Neves	2026-11-27 23:13:33.328553+00
82	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Eduarda Patrícia das Neves foram atualizados.	ANV-TRP-8800DDC3	Eduarda Patrícia das Neves	2026-11-27 23:13:58.348578+00
83	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Eduarda Patrícia das Neves foram atualizados.	ANV-TRP-8800DDC3	Eduarda Patrícia das Neves	2026-11-27 23:14:33.659318+00
84	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Eduarda Patrícia das Neves foram atualizados.	ANV-TRP-8800DDC3	Eduarda Patrícia das Neves	2026-11-27 23:15:26.684552+00
85	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Eduarda Patrícia das Neves foram atualizados.	ANV-TRP-8800DDC3	Eduarda Patrícia das Neves	2026-11-27 23:17:20.850865+00
86	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Eduarda Patrícia das Neves foram atualizados.	ANV-TRP-8800DDC3	Eduarda Patrícia das Neves	2026-11-27 23:17:42.46204+00
87	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Eduarda Patrícia das Neves foram atualizados.	ANV-TRP-8800DDC3	Eduarda Patrícia das Neves	2026-11-27 23:19:54.279743+00
88	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Eduarda Patrícia das Neves foram atualizados.	ANV-TRP-8800DDC3	Eduarda Patrícia das Neves	2026-11-27 23:20:07.78402+00
89	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Cláudia Vera Novaes foram atualizados.	ANV-TRP-CB20B102	Cláudia Vera Novaes	2026-11-27 23:20:58.126245+00
90	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Cláudia Vera Novaes foram atualizados.	ANV-TRP-CB20B102	Cláudia Vera Novaes	2026-11-27 23:23:27.044927+00
91	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Cláudia Vera Novaes foram atualizados.	ANV-TRP-CB20B102	Cláudia Vera Novaes	2026-11-27 23:23:50.856111+00
92	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Cláudia Vera Novaes foram atualizados.	ANV-TRP-CB20B102	Cláudia Vera Novaes	2026-11-27 23:26:20.573847+00
93	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Cláudia Vera Novaes foram atualizados.	ANV-TRP-CB20B102	Cláudia Vera Novaes	2026-11-27 23:26:46.845827+00
94	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Cláudia Vera Novaes foram atualizados.	ANV-TRP-CB20B102	Cláudia Vera Novaes	2026-11-27 23:29:23.973571+00
95	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Tatiane Hadassa Helena Gonçalves foram atualizados.	ANV-TRP-4A36887F	Tatiane Hadassa Helena Gonçalves	2026-11-27 23:32:35.218597+00
96	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Tatiane Hadassa Helena Gonçalves foram atualizados.	ANV-TRP-4A36887F	Tatiane Hadassa Helena Gonçalves	2026-11-27 23:33:06.933741+00
97	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Priscila Maitê da Mata foram atualizados.	ANV-TRP-AD285CD2	Priscila Maitê da Mata	2026-11-27 23:37:16.088248+00
98	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Priscila Maitê da Mata foram atualizados.	ANV-TRP-AD285CD2	Priscila Maitê da Mata	2026-11-27 23:37:44.20159+00
99	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Priscila Maitê da Mata foram atualizados.	ANV-TRP-AD285CD2	Priscila Maitê da Mata	2026-11-27 23:38:10.035855+00
100	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Priscila Maitê da Mata foram atualizados.	ANV-TRP-AD285CD2	Priscila Maitê da Mata	2026-11-27 23:39:04.747426+00
101	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Priscila Maitê da Mata foram atualizados.	ANV-TRP-AD285CD2	Priscila Maitê da Mata	2026-11-27 23:39:49.15807+00
102	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Priscila Maitê da Mata foram atualizados.	ANV-TRP-AD285CD2	Priscila Maitê da Mata	2026-11-27 23:40:24.42268+00
103	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Priscila Maitê da Mata foram atualizados.	ANV-TRP-AD285CD2	Priscila Maitê da Mata	2026-11-27 23:40:44.448048+00
104	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Priscila Maitê da Mata foram atualizados.	ANV-TRP-AD285CD2	Priscila Maitê da Mata	2026-11-27 23:41:22.099521+00
105	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Priscila Maitê da Mata foram atualizados.	ANV-TRP-AD285CD2	Priscila Maitê da Mata	2026-11-27 23:41:42.722579+00
106	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Priscila Maitê da Mata foram atualizados.	ANV-TRP-AD285CD2	Priscila Maitê da Mata	2026-11-27 23:42:13.093873+00
107	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Priscila Maitê da Mata foram atualizados.	ANV-TRP-AD285CD2	Priscila Maitê da Mata	2026-11-27 23:42:32.581634+00
108	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Marli Malu Sales foram atualizados.	ANV-TRP-431A9C7B	Marli Malu Sales	2026-11-27 23:45:39.770053+00
109	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Marli Malu Sales foram atualizados.	ANV-TRP-431A9C7B	Marli Malu Sales	2026-11-27 23:46:16.095224+00
110	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Marli Malu Sales foram atualizados.	ANV-TRP-431A9C7B	Marli Malu Sales	2026-11-27 23:46:51.901492+00
111	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Sophia Yasmin Olivia Moraes foram atualizados.	ANV-TRP-C3C41048	Sophia Yasmin Olivia Moraes	2026-11-27 23:57:36.710987+00
112	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Sophia Yasmin Olivia Moraes foram atualizados.	ANV-TRP-C3C41048	Sophia Yasmin Olivia Moraes	2026-11-27 23:58:13.728802+00
113	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Sophia Yasmin Olivia Moraes foram atualizados.	ANV-TRP-C3C41048	Sophia Yasmin Olivia Moraes	2026-11-27 23:59:40.513192+00
114	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Sophia Yasmin Olivia Moraes foram atualizados.	ANV-TRP-C3C41048	Sophia Yasmin Olivia Moraes	2026-11-28 00:01:55.027885+00
115	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Sophia Yasmin Olivia Moraes foram atualizados.	ANV-TRP-C3C41048	Sophia Yasmin Olivia Moraes	2026-11-28 00:02:24.661373+00
116	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Sophia Yasmin Olivia Moraes foram atualizados.	ANV-TRP-C3C41048	Sophia Yasmin Olivia Moraes	2026-11-28 00:03:03.366026+00
117	ADM-0E3766FC	edson	edicao	Dados e/ou fotografias da terapeuta Sophia Yasmin Olivia Moraes foram atualizados.	ANV-TRP-C3C41048	Sophia Yasmin Olivia Moraes	2026-11-28 00:03:34.886249+00
118	ADM-0E3766FC	edson	cadastro	Agendamento de Gabi2 com Priscila Maitê da Mata cadastrado.	ANV-TRP-AD285CD2	Priscila Maitê da Mata	2026-12-01 17:19:48.219046+00
119	ADM-0E3766FC	edson	cadastro	Agendamento de Edson com Priscila Maitê da Mata cadastrado.	ANV-TRP-AD285CD2	Priscila Maitê da Mata	2026-12-01 17:44:01.850352+00
120	ADM-0E3766FC	edson	cadastro	Agendamento de Gabriel com Priscila Maitê da Mata cadastrado.	ANV-TRP-AD285CD2	Priscila Maitê da Mata	2026-12-01 17:44:50.033506+00
121	ADM-0E3766FC	edson	edicao	Status do agendamento de Edson alterado de agendado para confirmado.	ANV-TRP-AD285CD2	Priscila Maitê da Mata	2026-12-01 17:45:01.009705+00
122	ADM-0E3766FC	edson	reativacao	Terapeuta Isabelly Silvana Laura Gomes foi reativada.	ANV-TRP-0009	Isabelly Silvana Laura Gomes	2026-12-01 17:49:51.325695+00
123	ADM-0E3766FC	edson	reativacao	Terapeuta Ayla Josefa Daiane Viana foi reativada.	ANV-TRP-0012	Ayla Josefa Daiane Viana	2026-12-01 17:49:53.421105+00
\.


--
-- Data for Name: historico_presenca_terapeutas; Type: TABLE DATA; Schema: public; Owner: anavrin
--

COPY public.historico_presenca_terapeutas (id, terapeuta_id, presenca, registrado_em) FROM stdin;
1	ANV-TRP-AD285CD2	fora	2026-12-01 15:13:05.249904
2	ANV-TRP-AD285CD2	dentro	2026-12-01 15:13:15.058518
3	ANV-TRP-AD285CD2	fora	2026-12-01 15:13:22.716149
4	ANV-TRP-AD285CD2	dentro	2026-12-01 15:15:10.424486
5	ANV-TRP-AD285CD2	fora	2026-12-01 15:24:30.996563
6	ANV-TRP-AD285CD2	dentro	2026-12-01 15:24:34.11251
7	ANV-TRP-AD285CD2	fora	2026-12-01 15:24:43.748913
8	ANV-TRP-AD285CD2	dentro	2026-12-01 15:24:44.969795
9	ANV-TRP-AD285CD2	fora	2026-12-01 15:25:59.564017
10	ANV-TRP-AD285CD2	dentro	2026-12-01 15:26:03.251572
11	ANV-TRP-CB20B102	dentro	2026-12-01 15:45:09.68221
12	ANV-TRP-AD285CD2	fora	2026-12-01 17:14:36.713342
13	ANV-TRP-AD285CD2	dentro	2026-12-01 17:14:38.113451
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

COPY public.terapeutas (id, status_equipe, foto_apresentacao, foto_perfil, nome, signo, unidade, idade, experiencia, tipos_atendimento, ativo, unidade_id) FROM stdin;
ANV-TRP-CB20B102	NOVA	img/terapeutas/cadastradas/458709fb4c814338a7260c7da71346b5.jpg	img/terapeutas/cadastradas/baaedaf79b5b4865acb2ef0343c352cc.jpg	Cláudia Vera Novaes	Cláudia Vera Novaes	Brooklin	22	6 meses	["Four Hands", "Massagem Relaxante", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada", "Sess\\u00e3o Casal"]	t	brooklin
ANV-TRP-0004	NOVA	img/terapeutas/CarolineDrumond/principal/CarolineDrumond.jpg	img/terapeutas/CarolineDrumond/perfil/CarolineDrumond.jpg	Caroline Daiane Drumond	Libra	Jardim Paulista	28	6 meses	["Four Hands", "Massagem Relaxante", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada", "Sess\\u00e3o Casal"]	t	jardim-paulista
ANV-TRP-0011	NOVA	img/terapeutas/SophiaBarbosa/perfil/SophiaBarbosa01.jpg	img/terapeutas/SophiaBarbosa/perfil/SophiaBarbosa.jpg	Sophia Vanessa Nina Barbosa	Escorpião	Jardins	25		[]	t	jardim-paulista
ANV-TRP-B960B879	NOVA	img/terapeutas/cadastradas/661372bc0715414e9c0ddd94feb51b41.jpg	img/terapeutas/cadastradas/4ee01a93f2b6434d9d4f73d68a8f536f.jpg	Débora Fernanda Moreira	Câncer	Morumbi	33	6 meses	["Four Hands", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada"]	t	brooklin
ANV-TRP-0002	RET	img/terapeutas/AndreaBrito/principal/AndreaBrito.jpg	img/terapeutas/AndreaBrito/perfil/AndreaBrito.jpg	Andrea Lavínia Ester Brito	Leão	Morumbi	25	2 anos	["Four Hands", "Massagem Relaxante", "Massagem Personalizada", "Sess\\u00e3o Casal"]	t	brooklin
ANV-TRP-64807A59	RET	img/terapeutas/cadastradas/42bcb63dca334ff39ec89bdee3111b44.jpg	img/terapeutas/cadastradas/c861405ef91440008efe062b88b8d76d.jpg	Laís Vitória Bárbara Fogaça	Áries	Jardins	24	1 ano	["Four Hands", "Massagem Relaxante", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada", "Sess\\u00e3o Casal"]	t	jardim-paulista
ANV-TRP-D742A56A	VET	img/terapeutas/cadastradas/57a56854992842d493721602eef37dd6.jpg	img/terapeutas/cadastradas/e56d6a9226804246857c5cc38a400a3c.jpg	Liz Silvana Sarah Moura	Libra	Jardins	28	5 - anos	["Four Hands", "Massagem Relaxante", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada", "Sess\\u00e3o Casal"]	t	jardim-paulista
ANV-TRP-7806C631	NOVA	img/terapeutas/cadastradas/dd0386722bcb40e8acd5f114f3d3ff8b.jpg	img/terapeutas/cadastradas/cd7a832561ee4b8d9fc6b6ce8424014e.jpg	Stella Renata Andrea Oliveira	Aquário	Jardins	29	6 meses	["Massagem Relaxante", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada"]	t	jardim-paulista
ANV-TRP-431A9C7B	\N	img/terapeutas/cadastradas/288e597b82404b2396f9f516782b22b9.jpg	img/terapeutas/cadastradas/17652d79fa624d3b8113b99a3c270dd9.jpg	Marli Malu Sales	Gêmeos	Brooklin	22	1 ano	["Four Hands", "Massagem Personalizada"]	t	brooklin
ANV-TRP-0007	NOVA	img/terapeutas/IsadoraCunha/principal/IsadoraCunha.jpg	img/terapeutas/IsadoraCunha/perfil/IsadoraCunha.jpg	Isadora Caroline da Cunha	Câncer	Jardim Paulista	30	6 meses	["Four Hands", "Massagem Relaxante", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada", "Sess\\u00e3o Casal"]	t	jardim-paulista
ANV-TRP-F6E7DDDE	NOVA	img/terapeutas/cadastradas/9272af64b9e142b8a5bb309afed4f9db.jpg	img/terapeutas/cadastradas/8a7492ecde4f48c781db4263c2bbc4e0.jpg	Emanuelly Aline Almada	Peixes	Brooklin	20	5 - anos	["Four Hands", "Massagem Relaxante", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada", "Sess\\u00e3o Casal"]	t	brooklin
ANV-TRP-0010	NOVA	img/terapeutas/cadastradas/3ff088e9c0f34c1182f84f378da722ca.jpg	img/terapeutas/LaraAurora/perfil/LaraAurora.jpg	Lara Pietra Aurora	Gêmeos	Jardim Paulista	29	\N	["Four Hands", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada", "Sess\\u00e3o Casal"]	t	jardim-paulista
ANV-TRP-0005	NOVA	img/terapeutas/CatarinaLuna/principal/CatarinaLuna.jpg	img/terapeutas/CatarinaLuna/perfil/CatarinaLuna.jpg	Catarina Luna Rosângela	Leão	Jardins	29	1 ano	["Four Hands", "Massagem Relaxante", "Massagem Personalizada"]	t	jardim-paulista
ANV-TRP-0006	NOVA	img/terapeutas/MariaMata/principal/MariaMata.jpg	img/terapeutas/MariaMata/perfil/MariaMata.jpg	Maria Sophia Aline da Mata	Aries	Jardins	22	\N	["Four Hands", "Massagem Relaxante", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada", "Sess\\u00e3o Casal"]	t	jardim-paulista
ANV-TRP-53E7B36A	NOVA	img/terapeutas/cadastradas/3f98ba4ceebc456ab517754592a37cb3.jpg	img/terapeutas/cadastradas/11d7331674994661a3cec85d26e88ade.jpg	Emilly Silvana Drumond	Aquário	Jardim Paulista	29	2 anos	["Four Hands", "Massagem Relaxante", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada", "Sess\\u00e3o Casal"]	t	jardim-paulista
ANV-TRP-0003	NOVA	img/terapeutas/AntonellaRosa/principal/AntonellaRosa.jpg	img/terapeutas/AntonellaRosa/perfil/AntonellaRosa.jpg	Antonella Marli Fátima da Rosa	Escorpião	Morumbi	27	\N	["Massagem Relaxante", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium"]	t	brooklin
ANV-TRP-0009	NOVA	img/terapeutas/IsabellyLaura/principal/IsabellyLaura.jpg	img/terapeutas/IsabellyLaura/perfil/IsabellyLaura.jpg	Isabelly Silvana Laura Gomes	Escorpião	Jardins	30		[]	t	jardim-paulista
ANV-TRP-AD285CD2	NOVA	img/terapeutas/cadastradas/2d420b7183c448149c1546ed1623548f.jpg	img/terapeutas/cadastradas/2fc2205fb7bb482b92040ef2b57f3715.jpg	Priscila Maitê da Mata	Converter Texto to HTMLCortar TextosDividir String	Jardim Paulista	29	6 meses	["Four Hands", "Massagem Relaxante", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada", "Sess\\u00e3o Casal"]	t	jardim-paulista
ANV-TRP-4A36887F	NOVA	img/terapeutas/cadastradas/ccdfb4a9bde7473caeaefbf4c98e31ea.jpg	img/terapeutas/cadastradas/2015b519314446e7ad70ad539cd9a51f.jpg	Tatiane Hadassa Helena Gonçalves	Áries	Jardim Paulista	30	2 anos	["Four Hands", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada"]	t	jardim-paulista
ANV-TRP-7271F54E	RET	img/terapeutas/cadastradas/5ccc065d6abc4e7ca0035a732205d8a8.jpg	img/terapeutas/cadastradas/85a8874aaebb4b41a9c28364ef042a41.jpg	Jennifer Fernanda Cláudia Almeida	Peixes	Jardim Paulista	24	6 meses	["Four Hands", "Massagem Relaxante", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium"]	t	jardim-paulista
ANV-TRP-C3C41048	NOVA	img/terapeutas/cadastradas/83d1297060b84d8793a97a9aec75f1f9.jpg	img/terapeutas/cadastradas/45be42843d774d16960a5519583831cb.jpg	Sophia Yasmin Olivia Moraes	Capricórnio	Brooklin	30	6 meses	["Four Hands", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada"]	t	brooklin
ANV-TRP-8800DDC3	NOVA	img/terapeutas/cadastradas/44aa3d4872974fd082380a89dcc8f0ee.jpg	img/terapeutas/cadastradas/3be03468e1564b6aae6e307e2070a173.jpg	Eduarda Patrícia das Neves	Aquário	Brooklin	28	1 ano	["Four Hands", "Massagem Relaxante", "Jacuzzi & Ofur\\u00f4 \\u2014 Sess\\u00e3o Premium", "Massagem Personalizada", "Sess\\u00e3o Casal"]	t	brooklin
ANV-TRP-0012	NOVA	img/terapeutas/IsabellyGomes/principal/IsabellyGomes.jpg	img/terapeutas/IsabellyGomes/perfil/IsabellyGomes.jpg	Ayla Josefa Daiane Viana	Câncer	Jardins	27		[]	t	jardim-paulista
\.


--
-- Data for Name: terapeutas_arquivadas; Type: TABLE DATA; Schema: public; Owner: anavrin
--

COPY public.terapeutas_arquivadas (id, status_equipe, foto_apresentacao, foto_perfil, nome, signo, unidade, idade, experiencia, tipos_atendimento, ativo, unidade_id) FROM stdin;
\.


--
-- Data for Name: unidades; Type: TABLE DATA; Schema: public; Owner: anavrin
--

COPY public.unidades (id, nome, ativo) FROM stdin;
jardim-paulista	Jardim Paulista	t
brooklin	Brooklin	t
\.


--
-- Name: catalogo_atendimentos_id_seq; Type: SEQUENCE SET; Schema: public; Owner: anavrin
--

SELECT pg_catalog.setval('public.catalogo_atendimentos_id_seq', 5, true);


--
-- Name: ensaios_chave_seq; Type: SEQUENCE SET; Schema: public; Owner: anavrin
--

SELECT pg_catalog.setval('public.ensaios_chave_seq', 30, true);


--
-- Name: historico_atividades_id_seq; Type: SEQUENCE SET; Schema: public; Owner: anavrin
--

SELECT pg_catalog.setval('public.historico_atividades_id_seq', 123, true);


--
-- Name: historico_presenca_terapeutas_id_seq; Type: SEQUENCE SET; Schema: public; Owner: anavrin
--

SELECT pg_catalog.setval('public.historico_presenca_terapeutas_id_seq', 13, true);


--
-- Name: status_equipe_id_seq; Type: SEQUENCE SET; Schema: public; Owner: anavrin
--

SELECT pg_catalog.setval('public.status_equipe_id_seq', 3, true);


--
-- Name: acessos_terapeutas acessos_terapeutas_email_key; Type: CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.acessos_terapeutas
    ADD CONSTRAINT acessos_terapeutas_email_key UNIQUE (email);


--
-- Name: acessos_terapeutas acessos_terapeutas_pkey; Type: CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.acessos_terapeutas
    ADD CONSTRAINT acessos_terapeutas_pkey PRIMARY KEY (terapeuta_id);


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
-- Name: agendamentos agendamentos_pkey; Type: CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.agendamentos
    ADD CONSTRAINT agendamentos_pkey PRIMARY KEY (id);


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
-- Name: clientes clientes_pkey; Type: CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.clientes
    ADD CONSTRAINT clientes_pkey PRIMARY KEY (id);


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
-- Name: historico_presenca_terapeutas historico_presenca_terapeutas_pkey; Type: CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.historico_presenca_terapeutas
    ADD CONSTRAINT historico_presenca_terapeutas_pkey PRIMARY KEY (id);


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
-- Name: unidades unidades_nome_key; Type: CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.unidades
    ADD CONSTRAINT unidades_nome_key UNIQUE (nome);


--
-- Name: unidades unidades_pkey; Type: CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.unidades
    ADD CONSTRAINT unidades_pkey PRIMARY KEY (id);


--
-- Name: ix_historico_presenca_terapeutas_terapeuta_id; Type: INDEX; Schema: public; Owner: anavrin
--

CREATE INDEX ix_historico_presenca_terapeutas_terapeuta_id ON public.historico_presenca_terapeutas USING btree (terapeuta_id);


--
-- Name: acessos_terapeutas acessos_terapeutas_terapeuta_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.acessos_terapeutas
    ADD CONSTRAINT acessos_terapeutas_terapeuta_id_fkey FOREIGN KEY (terapeuta_id) REFERENCES public.terapeutas(id);


--
-- Name: agendamentos agendamentos_terapeuta_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.agendamentos
    ADD CONSTRAINT agendamentos_terapeuta_id_fkey FOREIGN KEY (terapeuta_id) REFERENCES public.terapeutas(id);


--
-- Name: clientes clientes_unidade_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.clientes
    ADD CONSTRAINT clientes_unidade_id_fkey FOREIGN KEY (unidade_id) REFERENCES public.unidades(id);


--
-- Name: ensaios ensaios_terapeuta_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.ensaios
    ADD CONSTRAINT ensaios_terapeuta_id_fkey FOREIGN KEY (terapeuta_id) REFERENCES public.terapeutas(id);


--
-- Name: administradores fk_administradores_unidade; Type: FK CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.administradores
    ADD CONSTRAINT fk_administradores_unidade FOREIGN KEY (unidade_id) REFERENCES public.unidades(id);


--
-- Name: terapeutas_arquivadas fk_terapeutas_arquivadas_unidade; Type: FK CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.terapeutas_arquivadas
    ADD CONSTRAINT fk_terapeutas_arquivadas_unidade FOREIGN KEY (unidade_id) REFERENCES public.unidades(id);


--
-- Name: terapeutas fk_terapeutas_unidade; Type: FK CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.terapeutas
    ADD CONSTRAINT fk_terapeutas_unidade FOREIGN KEY (unidade_id) REFERENCES public.unidades(id);


--
-- Name: historico_atividades historico_atividades_administrador_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.historico_atividades
    ADD CONSTRAINT historico_atividades_administrador_id_fkey FOREIGN KEY (administrador_id) REFERENCES public.administradores(id) ON DELETE SET NULL;


--
-- Name: historico_presenca_terapeutas historico_presenca_terapeutas_terapeuta_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: anavrin
--

ALTER TABLE ONLY public.historico_presenca_terapeutas
    ADD CONSTRAINT historico_presenca_terapeutas_terapeuta_id_fkey FOREIGN KEY (terapeuta_id) REFERENCES public.terapeutas(id);


--
-- PostgreSQL database dump complete
--

\unrestrict VDBDTUMhu32KhGkCP8epgJOh2RLZX6f0NuHYzEVuvjZczCFNfJB9cfw2vhPy2iE

