--
-- PostgreSQL database dump
--

\restrict 2hQylySW4Eyof66DMG9VMDpkgfmDjG9foXVT7oONQdit7mPXnOlBQAdxKjqFs8W

-- Dumped from database version 17.10
-- Dumped by pg_dump version 17.10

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
-- Name: public; Type: SCHEMA; Schema: -; Owner: user
--

-- *not* creating schema, since initdb creates it


ALTER SCHEMA public OWNER TO "user";

--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: user
--

COMMENT ON SCHEMA public IS '';


--
-- Name: cart_status; Type: TYPE; Schema: public; Owner: user
--

CREATE TYPE public.cart_status AS ENUM (
    'active',
    'ordered',
    'abandoned'
);


ALTER TYPE public.cart_status OWNER TO "user";

--
-- Name: order_status; Type: TYPE; Schema: public; Owner: user
--

CREATE TYPE public.order_status AS ENUM (
    'pending',
    'paid',
    'shipped',
    'completed',
    'canceled'
);


ALTER TYPE public.order_status OWNER TO "user";

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: addresses; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.addresses (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    city character varying(255),
    street character varying(255),
    house character varying(255),
    is_default boolean DEFAULT false NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.addresses OWNER TO "user";

--
-- Name: addresses_id_seq; Type: SEQUENCE; Schema: public; Owner: user
--

CREATE SEQUENCE public.addresses_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.addresses_id_seq OWNER TO "user";

--
-- Name: addresses_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: user
--

ALTER SEQUENCE public.addresses_id_seq OWNED BY public.addresses.id;


--
-- Name: cache; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.cache (
    key character varying(255) NOT NULL,
    value text NOT NULL,
    expiration bigint NOT NULL
);


ALTER TABLE public.cache OWNER TO "user";

--
-- Name: cache_locks; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.cache_locks (
    key character varying(255) NOT NULL,
    owner character varying(255) NOT NULL,
    expiration bigint NOT NULL
);


ALTER TABLE public.cache_locks OWNER TO "user";

--
-- Name: cart_items; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.cart_items (
    id bigint NOT NULL,
    cart_id bigint NOT NULL,
    product_id bigint NOT NULL,
    quantity integer DEFAULT 1 NOT NULL,
    price numeric(12,2) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.cart_items OWNER TO "user";

--
-- Name: COLUMN cart_items.id; Type: COMMENT; Schema: public; Owner: user
--

COMMENT ON COLUMN public.cart_items.id IS 'Первичный ключ позиции корзины';


--
-- Name: COLUMN cart_items.quantity; Type: COMMENT; Schema: public; Owner: user
--

COMMENT ON COLUMN public.cart_items.quantity IS 'Количество товара';


--
-- Name: COLUMN cart_items.price; Type: COMMENT; Schema: public; Owner: user
--

COMMENT ON COLUMN public.cart_items.price IS 'Цена за единицу товара';


--
-- Name: cart_items_id_seq; Type: SEQUENCE; Schema: public; Owner: user
--

CREATE SEQUENCE public.cart_items_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.cart_items_id_seq OWNER TO "user";

--
-- Name: cart_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: user
--

ALTER SEQUENCE public.cart_items_id_seq OWNED BY public.cart_items.id;


--
-- Name: carts; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.carts (
    id bigint NOT NULL,
    user_id bigint,
    status character varying(255) DEFAULT 'active'::character varying NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    CONSTRAINT carts_status_check CHECK (((status)::text = ANY ((ARRAY['active'::character varying, 'ordered'::character varying, 'abandoned'::character varying])::text[])))
);


ALTER TABLE public.carts OWNER TO "user";

--
-- Name: COLUMN carts.id; Type: COMMENT; Schema: public; Owner: user
--

COMMENT ON COLUMN public.carts.id IS 'Первичный ключ корзины';


--
-- Name: COLUMN carts.status; Type: COMMENT; Schema: public; Owner: user
--

COMMENT ON COLUMN public.carts.status IS 'Статус корзины: active, ordered, abandoned';


--
-- Name: carts_id_seq; Type: SEQUENCE; Schema: public; Owner: user
--

CREATE SEQUENCE public.carts_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.carts_id_seq OWNER TO "user";

--
-- Name: carts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: user
--

ALTER SEQUENCE public.carts_id_seq OWNED BY public.carts.id;


--
-- Name: categories; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.categories (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    slug character varying(255) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.categories OWNER TO "user";

--
-- Name: categories_id_seq; Type: SEQUENCE; Schema: public; Owner: user
--

CREATE SEQUENCE public.categories_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.categories_id_seq OWNER TO "user";

--
-- Name: categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: user
--

ALTER SEQUENCE public.categories_id_seq OWNED BY public.categories.id;


--
-- Name: daily_sales_reports; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.daily_sales_reports (
    id bigint NOT NULL,
    report_date date NOT NULL,
    orders_count integer DEFAULT 0 NOT NULL,
    sales_count integer DEFAULT 0 NOT NULL,
    revenue numeric(12,2) DEFAULT '0'::numeric NOT NULL,
    canceled_count integer DEFAULT 0 NOT NULL,
    calculated_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    average_order_value numeric(12,2) DEFAULT '0'::numeric NOT NULL,
    pending_count integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.daily_sales_reports OWNER TO "user";

--
-- Name: daily_sales_reports_id_seq; Type: SEQUENCE; Schema: public; Owner: user
--

CREATE SEQUENCE public.daily_sales_reports_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.daily_sales_reports_id_seq OWNER TO "user";

--
-- Name: daily_sales_reports_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: user
--

ALTER SEQUENCE public.daily_sales_reports_id_seq OWNED BY public.daily_sales_reports.id;


--
-- Name: failed_jobs; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.failed_jobs (
    id bigint NOT NULL,
    uuid character varying(255) NOT NULL,
    connection character varying(255) NOT NULL,
    queue character varying(255) NOT NULL,
    payload text NOT NULL,
    exception text NOT NULL,
    failed_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.failed_jobs OWNER TO "user";

--
-- Name: failed_jobs_id_seq; Type: SEQUENCE; Schema: public; Owner: user
--

CREATE SEQUENCE public.failed_jobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.failed_jobs_id_seq OWNER TO "user";

--
-- Name: failed_jobs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: user
--

ALTER SEQUENCE public.failed_jobs_id_seq OWNED BY public.failed_jobs.id;


--
-- Name: job_batches; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.job_batches (
    id character varying(255) NOT NULL,
    name character varying(255) NOT NULL,
    total_jobs integer NOT NULL,
    pending_jobs integer NOT NULL,
    failed_jobs integer NOT NULL,
    failed_job_ids text NOT NULL,
    options text,
    cancelled_at integer,
    created_at integer NOT NULL,
    finished_at integer
);


ALTER TABLE public.job_batches OWNER TO "user";

--
-- Name: jobs; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.jobs (
    id bigint NOT NULL,
    queue character varying(255) NOT NULL,
    payload text NOT NULL,
    attempts smallint NOT NULL,
    reserved_at integer,
    available_at integer NOT NULL,
    created_at integer NOT NULL
);


ALTER TABLE public.jobs OWNER TO "user";

--
-- Name: jobs_id_seq; Type: SEQUENCE; Schema: public; Owner: user
--

CREATE SEQUENCE public.jobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.jobs_id_seq OWNER TO "user";

--
-- Name: jobs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: user
--

ALTER SEQUENCE public.jobs_id_seq OWNED BY public.jobs.id;


--
-- Name: migrations; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.migrations (
    id integer NOT NULL,
    migration character varying(255) NOT NULL,
    batch integer NOT NULL
);


ALTER TABLE public.migrations OWNER TO "user";

--
-- Name: migrations_id_seq; Type: SEQUENCE; Schema: public; Owner: user
--

CREATE SEQUENCE public.migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.migrations_id_seq OWNER TO "user";

--
-- Name: migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: user
--

ALTER SEQUENCE public.migrations_id_seq OWNED BY public.migrations.id;


--
-- Name: order_items; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.order_items (
    id bigint NOT NULL,
    order_id bigint NOT NULL,
    product_id bigint NOT NULL,
    quantity integer NOT NULL,
    price numeric(12,2) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.order_items OWNER TO "user";

--
-- Name: COLUMN order_items.id; Type: COMMENT; Schema: public; Owner: user
--

COMMENT ON COLUMN public.order_items.id IS 'Первичный ключ позиции заказа';


--
-- Name: COLUMN order_items.quantity; Type: COMMENT; Schema: public; Owner: user
--

COMMENT ON COLUMN public.order_items.quantity IS 'Количество товара';


--
-- Name: COLUMN order_items.price; Type: COMMENT; Schema: public; Owner: user
--

COMMENT ON COLUMN public.order_items.price IS 'Цена за единицу товара на момент покупки';


--
-- Name: order_items_id_seq; Type: SEQUENCE; Schema: public; Owner: user
--

CREATE SEQUENCE public.order_items_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.order_items_id_seq OWNER TO "user";

--
-- Name: order_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: user
--

ALTER SEQUENCE public.order_items_id_seq OWNED BY public.order_items.id;


--
-- Name: order_payments; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.order_payments (
    id bigint NOT NULL,
    provider character varying(255) NOT NULL,
    status character varying(255) NOT NULL,
    amount numeric(10,2) NOT NULL,
    currency character varying(3) NOT NULL,
    external_payment_id character varying(255),
    idempotence_key character varying(255) NOT NULL,
    confirmation_url text,
    request_payload json,
    response_payload json,
    paid_at timestamp(0) without time zone,
    canceled_at timestamp(0) without time zone,
    error_message text,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    order_id bigint
);


ALTER TABLE public.order_payments OWNER TO "user";

--
-- Name: order_payments_id_seq; Type: SEQUENCE; Schema: public; Owner: user
--

CREATE SEQUENCE public.order_payments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.order_payments_id_seq OWNER TO "user";

--
-- Name: order_payments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: user
--

ALTER SEQUENCE public.order_payments_id_seq OWNED BY public.order_payments.id;


--
-- Name: orders; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.orders (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    total numeric(12,2) NOT NULL,
    status character varying(255) DEFAULT 'pending'::character varying NOT NULL,
    shipping_address text,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    address_id bigint,
    payment_method character varying(255) NOT NULL,
    CONSTRAINT orders_status_check CHECK (((status)::text = ANY ((ARRAY['pending'::character varying, 'paid'::character varying, 'shipped'::character varying, 'completed'::character varying, 'canceled'::character varying])::text[])))
);


ALTER TABLE public.orders OWNER TO "user";

--
-- Name: COLUMN orders.id; Type: COMMENT; Schema: public; Owner: user
--

COMMENT ON COLUMN public.orders.id IS 'Первичный ключ заказа';


--
-- Name: COLUMN orders.total; Type: COMMENT; Schema: public; Owner: user
--

COMMENT ON COLUMN public.orders.total IS 'Общая сумма заказа';


--
-- Name: COLUMN orders.status; Type: COMMENT; Schema: public; Owner: user
--

COMMENT ON COLUMN public.orders.status IS 'Статус заказа';


--
-- Name: COLUMN orders.shipping_address; Type: COMMENT; Schema: public; Owner: user
--

COMMENT ON COLUMN public.orders.shipping_address IS 'Адрес доставки';


--
-- Name: orders_id_seq; Type: SEQUENCE; Schema: public; Owner: user
--

CREATE SEQUENCE public.orders_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.orders_id_seq OWNER TO "user";

--
-- Name: orders_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: user
--

ALTER SEQUENCE public.orders_id_seq OWNED BY public.orders.id;


--
-- Name: password_reset_tokens; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.password_reset_tokens (
    email character varying(255) NOT NULL,
    token character varying(255) NOT NULL,
    created_at timestamp(0) without time zone
);


ALTER TABLE public.password_reset_tokens OWNER TO "user";

--
-- Name: payment_receipts; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.payment_receipts (
    id bigint NOT NULL,
    order_payment_id bigint NOT NULL,
    external_receipt_id character varying(255),
    type character varying(255) NOT NULL,
    status character varying(255) NOT NULL,
    send_to_customer boolean DEFAULT true NOT NULL,
    request_payload json,
    response_payload json,
    error_message text,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.payment_receipts OWNER TO "user";

--
-- Name: payment_receipts_id_seq; Type: SEQUENCE; Schema: public; Owner: user
--

CREATE SEQUENCE public.payment_receipts_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.payment_receipts_id_seq OWNER TO "user";

--
-- Name: payment_receipts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: user
--

ALTER SEQUENCE public.payment_receipts_id_seq OWNED BY public.payment_receipts.id;


--
-- Name: products; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.products (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    price numeric(12,2) NOT NULL,
    image character varying(255),
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    sku character varying(255) NOT NULL,
    category_id bigint,
    stock integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.products OWNER TO "user";

--
-- Name: COLUMN products.id; Type: COMMENT; Schema: public; Owner: user
--

COMMENT ON COLUMN public.products.id IS 'Первичный ключ продукта';


--
-- Name: COLUMN products.name; Type: COMMENT; Schema: public; Owner: user
--

COMMENT ON COLUMN public.products.name IS 'Название продукта';


--
-- Name: COLUMN products.description; Type: COMMENT; Schema: public; Owner: user
--

COMMENT ON COLUMN public.products.description IS 'Описание продукта';


--
-- Name: COLUMN products.price; Type: COMMENT; Schema: public; Owner: user
--

COMMENT ON COLUMN public.products.price IS 'Цена продукта';


--
-- Name: COLUMN products.image; Type: COMMENT; Schema: public; Owner: user
--

COMMENT ON COLUMN public.products.image IS 'URL изображения продукта';


--
-- Name: COLUMN products.sku; Type: COMMENT; Schema: public; Owner: user
--

COMMENT ON COLUMN public.products.sku IS 'Артикул продукта';


--
-- Name: products_id_seq; Type: SEQUENCE; Schema: public; Owner: user
--

CREATE SEQUENCE public.products_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.products_id_seq OWNER TO "user";

--
-- Name: products_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: user
--

ALTER SEQUENCE public.products_id_seq OWNED BY public.products.id;


--
-- Name: role_user; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.role_user (
    user_id bigint NOT NULL,
    role_id bigint NOT NULL
);


ALTER TABLE public.role_user OWNER TO "user";

--
-- Name: roles; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.roles (
    id bigint NOT NULL,
    name character varying(100) NOT NULL,
    slug character varying(50) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.roles OWNER TO "user";

--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: user
--

CREATE SEQUENCE public.roles_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.roles_id_seq OWNER TO "user";

--
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: user
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- Name: sessions; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.sessions (
    id character varying(255) NOT NULL,
    user_id bigint,
    ip_address character varying(45),
    user_agent text,
    payload text NOT NULL,
    last_activity integer NOT NULL
);


ALTER TABLE public.sessions OWNER TO "user";

--
-- Name: users; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    first_name character varying(255) NOT NULL,
    last_name character varying(255) NOT NULL,
    email character varying(255) NOT NULL,
    phone character varying(20),
    email_verified_at timestamp(0) without time zone,
    password character varying(255) NOT NULL,
    remember_token character varying(100),
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    status character varying(255) DEFAULT 'active'::character varying NOT NULL
);


ALTER TABLE public.users OWNER TO "user";

--
-- Name: COLUMN users.id; Type: COMMENT; Schema: public; Owner: user
--

COMMENT ON COLUMN public.users.id IS 'Первичный ключ пользователя';


--
-- Name: COLUMN users.first_name; Type: COMMENT; Schema: public; Owner: user
--

COMMENT ON COLUMN public.users.first_name IS 'Имя пользователя';


--
-- Name: COLUMN users.last_name; Type: COMMENT; Schema: public; Owner: user
--

COMMENT ON COLUMN public.users.last_name IS 'Фамилия пользователя';


--
-- Name: COLUMN users.email; Type: COMMENT; Schema: public; Owner: user
--

COMMENT ON COLUMN public.users.email IS 'Уникальный адрес электронной почты';


--
-- Name: COLUMN users.phone; Type: COMMENT; Schema: public; Owner: user
--

COMMENT ON COLUMN public.users.phone IS 'Номер телефона пользователя';


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: user
--

CREATE SEQUENCE public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_id_seq OWNER TO "user";

--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: user
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: addresses id; Type: DEFAULT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.addresses ALTER COLUMN id SET DEFAULT nextval('public.addresses_id_seq'::regclass);


--
-- Name: cart_items id; Type: DEFAULT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.cart_items ALTER COLUMN id SET DEFAULT nextval('public.cart_items_id_seq'::regclass);


--
-- Name: carts id; Type: DEFAULT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.carts ALTER COLUMN id SET DEFAULT nextval('public.carts_id_seq'::regclass);


--
-- Name: categories id; Type: DEFAULT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.categories ALTER COLUMN id SET DEFAULT nextval('public.categories_id_seq'::regclass);


--
-- Name: daily_sales_reports id; Type: DEFAULT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.daily_sales_reports ALTER COLUMN id SET DEFAULT nextval('public.daily_sales_reports_id_seq'::regclass);


--
-- Name: failed_jobs id; Type: DEFAULT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.failed_jobs ALTER COLUMN id SET DEFAULT nextval('public.failed_jobs_id_seq'::regclass);


--
-- Name: jobs id; Type: DEFAULT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.jobs ALTER COLUMN id SET DEFAULT nextval('public.jobs_id_seq'::regclass);


--
-- Name: migrations id; Type: DEFAULT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.migrations ALTER COLUMN id SET DEFAULT nextval('public.migrations_id_seq'::regclass);


--
-- Name: order_items id; Type: DEFAULT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.order_items ALTER COLUMN id SET DEFAULT nextval('public.order_items_id_seq'::regclass);


--
-- Name: order_payments id; Type: DEFAULT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.order_payments ALTER COLUMN id SET DEFAULT nextval('public.order_payments_id_seq'::regclass);


--
-- Name: orders id; Type: DEFAULT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.orders ALTER COLUMN id SET DEFAULT nextval('public.orders_id_seq'::regclass);


--
-- Name: payment_receipts id; Type: DEFAULT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.payment_receipts ALTER COLUMN id SET DEFAULT nextval('public.payment_receipts_id_seq'::regclass);


--
-- Name: products id; Type: DEFAULT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.products ALTER COLUMN id SET DEFAULT nextval('public.products_id_seq'::regclass);


--
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Data for Name: addresses; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.addresses (id, user_id, city, street, house, is_default, created_at, updated_at) FROM stdin;
1	7	Чита	Бабушкина	25	t	2026-10-27 13:21:18	2026-10-27 13:21:18
\.


--
-- Data for Name: cache; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.cache (key, value, expiration) FROM stdin;
laravel-cache-356a192b7913b04c54574d18c28d46e6395428ab:timer	i:1793086550;	1793086550
laravel-cache-356a192b7913b04c54574d18c28d46e6395428ab	i:4;	1793086550
laravel-cache-da4b9237bacccdf19c0760cab7aec4a8359010b0:timer	i:1793088035;	1793088035
laravel-cache-da4b9237bacccdf19c0760cab7aec4a8359010b0	i:1;	1793088035
laravel-cache-77de68daecd823babbb58edb1c8e14d7106e83bb:timer	i:1793093264;	1793093264
laravel-cache-77de68daecd823babbb58edb1c8e14d7106e83bb	i:6;	1793093264
laravel-cache-1b6453892473a467d07372d45eb05abc2031647a:timer	i:1793093734;	1793093734
laravel-cache-1b6453892473a467d07372d45eb05abc2031647a	i:2;	1793093734
laravel-cache-ac3478d69a3c81fa62e60f5c3696165a4e5e6ac4:timer	i:1793093867;	1793093867
laravel-cache-ac3478d69a3c81fa62e60f5c3696165a4e5e6ac4	i:2;	1793093867
\.


--
-- Data for Name: cache_locks; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.cache_locks (key, owner, expiration) FROM stdin;
\.


--
-- Data for Name: cart_items; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.cart_items (id, cart_id, product_id, quantity, price, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: carts; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.carts (id, user_id, status, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: categories; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.categories (id, name, slug, created_at, updated_at) FROM stdin;
1	Смартфоны	smartphones	2026-10-27 10:11:11	2026-10-27 10:11:11
2	Ноутбуки	laptops	2026-10-27 10:11:11	2026-10-27 10:11:11
3	Принтеры	printers	2026-10-27 10:11:11	2026-10-27 10:11:11
\.


--
-- Data for Name: daily_sales_reports; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.daily_sales_reports (id, report_date, orders_count, sales_count, revenue, canceled_count, calculated_at, created_at, updated_at, average_order_value, pending_count) FROM stdin;
1	2026-10-27	2	1	40999.00	0	2026-10-27 14:38:01	2026-10-27 10:11:33	2026-10-27 14:38:01	40999.00	1
2	2026-10-26	0	0	0.00	0	2026-10-27 14:38:01	2026-10-27 10:11:33	2026-10-27 14:38:01	0.00	0
3	2026-10-25	0	0	0.00	0	2026-10-27 14:38:01	2026-10-27 10:11:33	2026-10-27 14:38:01	0.00	0
4	2026-10-24	0	0	0.00	0	2026-10-27 14:38:01	2026-10-27 10:11:33	2026-10-27 14:38:01	0.00	0
5	2026-10-23	0	0	0.00	0	2026-10-27 14:38:01	2026-10-27 10:11:33	2026-10-27 14:38:01	0.00	0
6	2026-10-22	0	0	0.00	0	2026-10-27 14:38:01	2026-10-27 10:11:33	2026-10-27 14:38:01	0.00	0
7	2026-10-21	0	0	0.00	0	2026-10-27 14:38:01	2026-10-27 10:11:33	2026-10-27 14:38:01	0.00	0
\.


--
-- Data for Name: failed_jobs; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.failed_jobs (id, uuid, connection, queue, payload, exception, failed_at) FROM stdin;
1	c04abb05-2969-4fca-9c4e-bcd58a6a1a7a	rabbitmq	users.notifications.verify	{"uuid":"c04abb05-2969-4fca-9c4e-bcd58a6a1a7a","displayName":"App\\\\Jobs\\\\SendRegistrationVerificationJob","job":"Illuminate\\\\Queue\\\\CallQueuedHandler@call","maxTries":3,"maxExceptions":null,"failOnTimeout":false,"backoff":"10,30,60","timeout":null,"retryUntil":null,"deleteWhenMissingModels":false,"data":{"commandName":"App\\\\Jobs\\\\SendRegistrationVerificationJob","command":"O:40:\\"App\\\\Jobs\\\\SendRegistrationVerificationJob\\":2:{s:48:\\"\\u0000App\\\\Jobs\\\\SendRegistrationVerificationJob\\u0000userId\\";i:4;s:5:\\"queue\\";s:26:\\"users.notifications.verify\\";}","batchId":null},"createdAt":1793093378,"id":"f2c32311-fbf8-4259-b71b-41f8d1f43bbe","delay":null}	Symfony\\Component\\Mailer\\Exception\\TransportException: Connection could not be established with host "smtp.mail.ru:597": stream_socket_client(): Unable to connect to smtp.mail.ru:597 (Connection timed out) in /var/www/html/vendor/symfony/mailer/Transport/Smtp/Stream/SocketStream.php:154\nStack trace:\n#0 [internal function]: Symfony\\Component\\Mailer\\Transport\\Smtp\\Stream\\SocketStream->{closure:Symfony\\Component\\Mailer\\Transport\\Smtp\\Stream\\SocketStream::initialize():153}(2, 'stream_socket_c...', '/var/www/html/v...', 157)\n#1 /var/www/html/vendor/symfony/mailer/Transport/Smtp/Stream/SocketStream.php(157): stream_socket_client('smtp.mail.ru:59...', 0, '', 60.0, 4, Resource id #1531)\n#2 /var/www/html/vendor/symfony/mailer/Transport/Smtp/SmtpTransport.php(268): Symfony\\Component\\Mailer\\Transport\\Smtp\\Stream\\SocketStream->initialize()\n#3 /var/www/html/vendor/symfony/mailer/Transport/Smtp/SmtpTransport.php(200): Symfony\\Component\\Mailer\\Transport\\Smtp\\SmtpTransport->start()\n#4 /var/www/html/vendor/symfony/mailer/Transport/AbstractTransport.php(69): Symfony\\Component\\Mailer\\Transport\\Smtp\\SmtpTransport->doSend(Object(Symfony\\Component\\Mailer\\SentMessage))\n#5 /var/www/html/vendor/symfony/mailer/Transport/Smtp/SmtpTransport.php(138): Symfony\\Component\\Mailer\\Transport\\AbstractTransport->send(Object(Symfony\\Component\\Mime\\Email), Object(Symfony\\Component\\Mailer\\DelayedEnvelope))\n#6 /var/www/html/vendor/laravel/framework/src/Illuminate/Mail/Mailer.php(584): Symfony\\Component\\Mailer\\Transport\\Smtp\\SmtpTransport->send(Object(Symfony\\Component\\Mime\\Email), Object(Symfony\\Component\\Mailer\\DelayedEnvelope))\n#7 /var/www/html/vendor/laravel/framework/src/Illuminate/Mail/Mailer.php(331): Illuminate\\Mail\\Mailer->sendSymfonyMessage(Object(Symfony\\Component\\Mime\\Email))\n#8 /var/www/html/vendor/laravel/framework/src/Illuminate/Notifications/Channels/MailChannel.php(66): Illuminate\\Mail\\Mailer->send(Object(Closure), Array, Object(Closure))\n#9 /var/www/html/vendor/laravel/framework/src/Illuminate/Notifications/NotificationSender.php(165): Illuminate\\Notifications\\Channels\\MailChannel->send(Object(App\\Models\\User), Object(App\\Notifications\\CustomVerifyEmail))\n#10 /var/www/html/vendor/laravel/framework/src/Illuminate/Notifications/NotificationSender.php(120): Illuminate\\Notifications\\NotificationSender->sendToNotifiable(Object(App\\Models\\User), '8a72e6c0-2182-4...', Object(App\\Notifications\\CustomVerifyEmail), 'mail')\n#11 /var/www/html/vendor/laravel/framework/src/Illuminate/Support/Traits/Localizable.php(19): Illuminate\\Notifications\\NotificationSender->{closure:Illuminate\\Notifications\\NotificationSender::sendNow():115}()\n#12 /var/www/html/vendor/laravel/framework/src/Illuminate/Notifications/NotificationSender.php(115): Illuminate\\Notifications\\NotificationSender->withLocale(NULL, Object(Closure))\n#13 /var/www/html/vendor/laravel/framework/src/Illuminate/Notifications/NotificationSender.php(93): Illuminate\\Notifications\\NotificationSender->sendNow(Object(Illuminate\\Database\\Eloquent\\Collection), Object(App\\Notifications\\CustomVerifyEmail))\n#14 /var/www/html/vendor/laravel/framework/src/Illuminate/Notifications/ChannelManager.php(48): Illuminate\\Notifications\\NotificationSender->send(Object(App\\Models\\User), Object(App\\Notifications\\CustomVerifyEmail))\n#15 /var/www/html/vendor/laravel/framework/src/Illuminate/Notifications/RoutesNotifications.php(18): Illuminate\\Notifications\\ChannelManager->send(Object(App\\Models\\User), Object(App\\Notifications\\CustomVerifyEmail))\n#16 /var/www/html/app/Services/UserNotificationService.php(19): App\\Models\\User->notify(Object(App\\Notifications\\CustomVerifyEmail))\n#17 /var/www/html/app/Jobs/SendRegistrationVerificationJob.php(46): App\\Services\\UserNotificationService->sendEmailVerification(Object(App\\Models\\User))\n#18 /var/www/html/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(36): App\\Jobs\\SendRegistrationVerificationJob->handle(Object(App\\Services\\UserNotificationService))\n#19 /var/www/html/vendor/laravel/framework/src/Illuminate/Container/Util.php(43): Illuminate\\Container\\BoundMethod::{closure:Illuminate\\Container\\BoundMethod::call():35}()\n#20 /var/www/html/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(96): Illuminate\\Container\\Util::unwrapIfClosure(Object(Closure))\n#21 /var/www/html/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(35): Illuminate\\Container\\BoundMethod::callBoundMethod(Object(Illuminate\\Foundation\\Application), Array, Object(Closure))\n#22 /var/www/html/vendor/laravel/framework/src/Illuminate/Container/Container.php(799): Illuminate\\Container\\BoundMethod::call(Object(Illuminate\\Foundation\\Application), Array, Array, NULL)\n#23 /var/www/html/vendor/laravel/framework/src/Illuminate/Bus/Dispatcher.php(136): Illuminate\\Container\\Container->call(Array)\n#24 /var/www/html/vendor/laravel/framework/src/Illuminate/Pipeline/Pipeline.php(180): Illuminate\\Bus\\Dispatcher->{closure:Illuminate\\Bus\\Dispatcher::dispatchNow():133}(Object(App\\Jobs\\SendRegistrationVerificationJob))\n#25 /var/www/html/vendor/laravel/framework/src/Illuminate/Pipeline/Pipeline.php(137): Illuminate\\Pipeline\\Pipeline->{closure:Illuminate\\Pipeline\\Pipeline::prepareDestination():178}(Object(App\\Jobs\\SendRegistrationVerificationJob))\n#26 /var/www/html/vendor/laravel/framework/src/Illuminate/Bus/Dispatcher.php(140): Illuminate\\Pipeline\\Pipeline->then(Object(Closure))\n#27 /var/www/html/vendor/laravel/framework/src/Illuminate/Queue/CallQueuedHandler.php(153): Illuminate\\Bus\\Dispatcher->dispatchNow(Object(App\\Jobs\\SendRegistrationVerificationJob), false)\n#28 /var/www/html/vendor/laravel/framework/src/Illuminate/Pipeline/Pipeline.php(180): Illuminate\\Queue\\CallQueuedHandler->{closure:Illuminate\\Queue\\CallQueuedHandler::dispatchThroughMiddleware():146}(Object(App\\Jobs\\SendRegistrationVerificationJob))\n#29 /var/www/html/vendor/laravel/framework/src/Illuminate/Pipeline/Pipeline.php(137): Illuminate\\Pipeline\\Pipeline->{closure:Illuminate\\Pipeline\\Pipeline::prepareDestination():178}(Object(App\\Jobs\\SendRegistrationVerificationJob))\n#30 /var/www/html/vendor/laravel/framework/src/Illuminate/Queue/CallQueuedHandler.php(146): Illuminate\\Pipeline\\Pipeline->then(Object(Closure))\n#31 /var/www/html/vendor/laravel/framework/src/Illuminate/Queue/CallQueuedHandler.php(84): Illuminate\\Queue\\CallQueuedHandler->dispatchThroughMiddleware(Object(VladimirYuldashev\\LaravelQueueRabbitMQ\\Queue\\Jobs\\RabbitMQJob), Object(App\\Jobs\\SendRegistrationVerificationJob))\n#32 /var/www/html/vendor/laravel/framework/src/Illuminate/Queue/Jobs/Job.php(102): Illuminate\\Queue\\CallQueuedHandler->call(Object(VladimirYuldashev\\LaravelQueueRabbitMQ\\Queue\\Jobs\\RabbitMQJob), Array)\n#33 /var/www/html/vendor/laravel/framework/src/Illuminate/Queue/Worker.php(553): Illuminate\\Queue\\Jobs\\Job->fire()\n#34 /var/www/html/vendor/laravel/framework/src/Illuminate/Queue/Worker.php(499): Illuminate\\Queue\\Worker->process('rabbitmq', Object(VladimirYuldashev\\LaravelQueueRabbitMQ\\Queue\\Jobs\\RabbitMQJob), Object(Illuminate\\Queue\\WorkerOptions))\n#35 /var/www/html/vendor/laravel/framework/src/Illuminate/Queue/Worker.php(245): Illuminate\\Queue\\Worker->runJob(Object(VladimirYuldashev\\LaravelQueueRabbitMQ\\Queue\\Jobs\\RabbitMQJob), 'rabbitmq', Object(Illuminate\\Queue\\WorkerOptions))\n#36 /var/www/html/vendor/laravel/framework/src/Illuminate/Queue/Console/WorkCommand.php(149): Illuminate\\Queue\\Worker->daemon('rabbitmq', 'users.notificat...', Object(Illuminate\\Queue\\WorkerOptions))\n#37 /var/www/html/vendor/laravel/framework/src/Illuminate/Queue/Console/WorkCommand.php(132): Illuminate\\Queue\\Console\\WorkCommand->runWorker('rabbitmq', 'users.notificat...')\n#38 /var/www/html/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(36): Illuminate\\Queue\\Console\\WorkCommand->handle()\n#39 /var/www/html/vendor/laravel/framework/src/Illuminate/Container/Util.php(43): Illuminate\\Container\\BoundMethod::{closure:Illuminate\\Container\\BoundMethod::call():35}()\n#40 /var/www/html/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(96): Illuminate\\Container\\Util::unwrapIfClosure(Object(Closure))\n#41 /var/www/html/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(35): Illuminate\\Container\\BoundMethod::callBoundMethod(Object(Illuminate\\Foundation\\Application), Array, Object(Closure))\n#42 /var/www/html/vendor/laravel/framework/src/Illuminate/Container/Container.php(799): Illuminate\\Container\\BoundMethod::call(Object(Illuminate\\Foundation\\Application), Array, Array, NULL)\n#43 /var/www/html/vendor/laravel/framework/src/Illuminate/Console/Command.php(280): Illuminate\\Container\\Container->call(Array)\n#44 /var/www/html/vendor/symfony/console/Command/Command.php(284): Illuminate\\Console\\Command->execute(Object(Symfony\\Component\\Console\\Input\\ArgvInput), Object(Illuminate\\Console\\OutputStyle))\n#45 /var/www/html/vendor/laravel/framework/src/Illuminate/Console/Command.php(249): Symfony\\Component\\Console\\Command\\Command->run(Object(Symfony\\Component\\Console\\Input\\ArgvInput), Object(Illuminate\\Console\\OutputStyle))\n#46 /var/www/html/vendor/symfony/console/Application.php(1144): Illuminate\\Console\\Command->run(Object(Symfony\\Component\\Console\\Input\\ArgvInput), Object(Symfony\\Component\\Console\\Output\\ConsoleOutput))\n#47 /var/www/html/vendor/symfony/console/Application.php(379): Symfony\\Component\\Console\\Application->doRunCommand(Object(Illuminate\\Queue\\Console\\WorkCommand), Object(Symfony\\Component\\Console\\Input\\ArgvInput), Object(Symfony\\Component\\Console\\Output\\ConsoleOutput))\n#48 /var/www/html/vendor/symfony/console/Application.php(218): Symfony\\Component\\Console\\Application->doRun(Object(Symfony\\Component\\Console\\Input\\ArgvInput), Object(Symfony\\Component\\Console\\Output\\ConsoleOutput))\n#49 /var/www/html/vendor/laravel/framework/src/Illuminate/Foundation/Console/Kernel.php(198): Symfony\\Component\\Console\\Application->run(Object(Symfony\\Component\\Console\\Input\\ArgvInput), Object(Symfony\\Component\\Console\\Output\\ConsoleOutput))\n#50 /var/www/html/vendor/laravel/framework/src/Illuminate/Foundation/Application.php(1235): Illuminate\\Foundation\\Console\\Kernel->handle(Object(Symfony\\Component\\Console\\Input\\ArgvInput), Object(Symfony\\Component\\Console\\Output\\ConsoleOutput))\n#51 /var/www/html/artisan(16): Illuminate\\Foundation\\Application->handleCommand(Object(Symfony\\Component\\Console\\Input\\ArgvInput))\n#52 {main}	2026-10-27 12:33:23
\.


--
-- Data for Name: job_batches; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.job_batches (id, name, total_jobs, pending_jobs, failed_jobs, failed_job_ids, options, cancelled_at, created_at, finished_at) FROM stdin;
\.


--
-- Data for Name: jobs; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.jobs (id, queue, payload, attempts, reserved_at, available_at, created_at) FROM stdin;
\.


--
-- Data for Name: migrations; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.migrations (id, migration, batch) FROM stdin;
1	0001_01_01_000000_create_users_table	1
2	0001_01_01_000001_create_cache_table	1
3	0001_01_01_000002_create_jobs_table	1
4	2026_06_08_143033_create_products_table	1
5	2026_06_08_143420_create_carts_table	1
6	2026_06_08_143640_create_cart_items_table	1
7	2026_06_08_143744_create_orders_table	1
8	2026_06_08_143838_create_order_items_table	1
9	2026_07_12_161951_add_sku_to_products_table	1
10	2026_07_14_005732_create_categories_table	1
11	2026_07_14_011433_add_category_id_to_products_table	1
12	2026_07_16_092840_add_stock_to_products_table	1
13	2026_07_27_084402_create_addresses_table	1
14	2026_07_30_144902_add_address_id_to_orders_table	1
15	2026_07_30_145922_add_payment_method_to_orders_table	1
16	2026_08_03_104350_create_roles_table	1
17	2026_08_03_110754_create_role_user_table	1
18	2026_09_10_013418_add_status_to_users_table	1
19	2026_09_30_053135_create_order_payments_table	1
20	2026_09_30_054356_create_payment_receipts_table	1
21	2026_10_03_150006_add_order_id_to_order_payments_table	1
22	2026_10_09_021253_create_daily_sales_reports_table	1
23	2026_10_10_154426_add_average_order_value_to_daily_sales_reports_table	1
24	2026_10_10_163134_add_pending_count_to_daily_sales_reports_table	1
\.


--
-- Data for Name: order_items; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.order_items (id, order_id, product_id, quantity, price, created_at, updated_at) FROM stdin;
1	1	11	1	60000.00	2026-10-27 14:02:05	2026-10-27 14:02:05
2	2	7	1	40999.00	2026-10-27 14:02:32	2026-10-27 14:02:32
\.


--
-- Data for Name: order_payments; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.order_payments (id, provider, status, amount, currency, external_payment_id, idempotence_key, confirmation_url, request_payload, response_payload, paid_at, canceled_at, error_message, created_at, updated_at, order_id) FROM stdin;
1	yookassa	succeeded	40999.00	RUB	32729889-000f-5001-9000-1353a4157e0f	339c416a-ea0a-43db-ac67-f4b48858f087	https://yoomoney.ru/checkout/payments/v2/contract?orderId=32729889-000f-5001-9000-1353a4157e0f	{"amount":{"value":"40999.00","currency":"RUB"},"capture":true,"confirmation":{"type":"redirect","return_url":"http:\\/\\/localhost:82\\/payments\\/yookassa\\/return\\/2"},"description":"\\u041e\\u043f\\u043b\\u0430\\u0442\\u0430 \\u0437\\u0430\\u043a\\u0430\\u0437\\u0430 #2","metadata":{"order_id":2},"receipt":{"customer":{"email":"rob_victory10@mail.ru"},"items":[{"description":"\\u0422\\u043e\\u0432\\u0430\\u0440 ID 7","quantity":"1","amount":{"value":"40999.00","currency":"RUB"},"vat_code":1,"payment_mode":"full_payment","payment_subject":"commodity"}],"tax_system_code":1}}	{"id":"32729889-000f-5001-9000-1353a4157e0f","status":"succeeded","amount":{"value":"40999.00","currency":"RUB"},"income_amount":{"value":"39248.34","currency":"RUB"},"description":"\\u041e\\u043f\\u043b\\u0430\\u0442\\u0430 \\u0437\\u0430\\u043a\\u0430\\u0437\\u0430 #2","recipient":{"account_id":"1481170","gateway_id":"2857136"},"payment_method":{"type":"bank_card","id":"32729889-000f-5001-9000-1353a4157e0f","saved":false,"status":"inactive","title":"Bank card *0004","card":{"first6":"220000","last4":"0004","expiry_year":"2029","expiry_month":"10","card_type":"Mir"}},"captured_at":"2026-10-27T11:03:34.682Z","created_at":"2026-10-27T11:02:33.482Z","test":true,"refunded_amount":{"value":"0.00","currency":"RUB"},"paid":true,"refundable":true,"metadata":{"order_id":"2"},"authorization_details":{"rrn":"403011984027390","auth_code":"514704","three_d_secure":{"applied":true,"protocol":"v1","method_completed":false,"challenge_completed":true}}}	2026-10-27 14:11:34	\N	\N	2026-10-27 14:02:33	2026-10-27 14:11:34	2
\.


--
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.orders (id, user_id, total, status, shipping_address, created_at, updated_at, address_id, payment_method) FROM stdin;
1	7	60000.00	pending	г. Чита, ул. Бабушкина, д. 25	2026-10-27 14:02:05	2026-10-27 14:02:05	1	cash
2	7	40999.00	paid	г. Чита, ул. Бабушкина, д. 25	2026-10-27 14:02:32	2026-10-27 14:10:45	1	yookassa
\.


--
-- Data for Name: password_reset_tokens; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.password_reset_tokens (email, token, created_at) FROM stdin;
\.


--
-- Data for Name: payment_receipts; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.payment_receipts (id, order_payment_id, external_receipt_id, type, status, send_to_customer, request_payload, response_payload, error_message, created_at, updated_at) FROM stdin;
1	1	\N	sell	done	t	{"customer":{"email":"rob_victory10@mail.ru"},"items":[{"description":"\\u0422\\u043e\\u0432\\u0430\\u0440 ID 7","quantity":"1","amount":{"value":"40999.00","currency":"RUB"},"vat_code":1,"payment_mode":"full_payment","payment_subject":"commodity"}],"tax_system_code":1}	{"id":"32729889-000f-5001-9000-1353a4157e0f","status":"succeeded","amount":{"value":"40999.00","currency":"RUB"},"income_amount":{"value":"39248.34","currency":"RUB"},"description":"\\u041e\\u043f\\u043b\\u0430\\u0442\\u0430 \\u0437\\u0430\\u043a\\u0430\\u0437\\u0430 #2","recipient":{"account_id":"1481170","gateway_id":"2857136"},"payment_method":{"type":"bank_card","id":"32729889-000f-5001-9000-1353a4157e0f","saved":false,"status":"inactive","title":"Bank card *0004","card":{"first6":"220000","last4":"0004","expiry_year":"2029","expiry_month":"10","card_type":"Mir"}},"captured_at":"2026-10-27T11:03:34.682Z","created_at":"2026-10-27T11:02:33.482Z","test":true,"refunded_amount":{"value":"0.00","currency":"RUB"},"paid":true,"refundable":true,"metadata":{"order_id":"2"},"authorization_details":{"rrn":"403011984027390","auth_code":"514704","three_d_secure":{"applied":true,"protocol":"v1","method_completed":false,"challenge_completed":true}}}	\N	2026-10-27 14:02:33	2026-10-27 14:11:34
\.


--
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.products (id, name, description, price, image, created_at, updated_at, sku, category_id, stock) FROM stdin;
1	Kyocera PA4500	Лазерный принтер	40299.00	\N	2026-10-27 10:24:36	2026-10-27 10:24:36	PRN-KY-4500	3	10
11	Lenovo	Ноутбук офисный	60000.00	\N	2026-10-27 10:24:36	2026-10-27 10:24:36	NB-LN-OFFICE	2	10
9	iPhone 17 Pro	Флагманский смартфон Apple	130000.00	\N	2026-10-27 10:24:36	2026-10-27 10:24:36	MPH-AP-17P	1	10
2	Honor 600 Pro 512Гб	Смартфон 8 ядерным процессором	74999.00	\N	2026-10-27 10:24:36	2026-10-27 10:24:36	MPH-HN-600P	1	10
4	iPhone 16 Pro	Флагманский смартфон Apple	120000.00	\N	2026-10-27 10:24:36	2026-10-27 10:24:36	MPH-AP-16P	1	10
10	MacBook Pro	Мощный ноутбук для разработчиков	250000.00	\N	2026-10-27 10:24:36	2026-10-27 10:24:36	NB-AP-MBP2	2	10
5	MacBook Pro	Мощный ноутбук для разработчиков	250000.00	\N	2026-10-27 10:24:36	2026-10-27 10:24:36	NB-AP-MBP1	2	10
6	Kyocera PA500	Лазерный принтер	20299.00	\N	2026-10-27 10:24:36	2026-10-27 10:24:36	PRN-KY-500	3	10
8	HUAWEI Pura	Смартфон	20999.00	\N	2026-10-27 10:24:36	2026-10-27 10:24:36	MPH-HW-PUR	1	10
3	HUAWEI Pura 80	Смартфон	41999.00	\N	2026-10-27 10:24:36	2026-10-27 10:24:36	MPH-HW-P80	1	10
7	Honor 600	Смартфон 8 ядерным процессором	40999.00	\N	2026-10-27 10:24:36	2026-10-27 14:10:45	MPH-HN-600	1	9
\.


--
-- Data for Name: role_user; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.role_user (user_id, role_id) FROM stdin;
6	2
\.


--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.roles (id, name, slug, created_at, updated_at) FROM stdin;
1	Пользователь	user	2026-10-27 10:24:36	2026-10-27 10:24:36
2	Администратор	admin	2026-10-27 10:24:36	2026-10-27 10:24:36
3	Менеджер	manager	2026-10-27 10:24:36	2026-10-27 10:24:36
\.


--
-- Data for Name: sessions; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.sessions (id, user_id, ip_address, user_agent, payload, last_activity) FROM stdin;
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.users (id, first_name, last_name, email, phone, email_verified_at, password, remember_token, created_at, updated_at, status) FROM stdin;
6	Dashieva	Dasha	rdc25@mail.ru	\N	2026-10-27 13:13:54	$2y$12$aWesFuS/gClTOjSz8UdxUufY7qjXnylWWnD4Jv6ehYJDzX5t/OTDC	\N	2026-10-27 13:13:18	2026-10-27 13:13:54	active
7	Rabdanova	Ouna	rob_victory10@mail.ru	\N	2026-10-27 13:20:01	$2y$12$SMj9NW1wY7ZbIbyj3VqWE.KF3AE1VmlIEAKXq8kfkuOXlRZN6Zawe	\N	2026-10-27 13:19:21	2026-10-27 13:20:01	active
\.


--
-- Name: addresses_id_seq; Type: SEQUENCE SET; Schema: public; Owner: user
--

SELECT pg_catalog.setval('public.addresses_id_seq', 1, true);


--
-- Name: cart_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: user
--

SELECT pg_catalog.setval('public.cart_items_id_seq', 1, false);


--
-- Name: carts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: user
--

SELECT pg_catalog.setval('public.carts_id_seq', 1, false);


--
-- Name: categories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: user
--

SELECT pg_catalog.setval('public.categories_id_seq', 3, true);


--
-- Name: daily_sales_reports_id_seq; Type: SEQUENCE SET; Schema: public; Owner: user
--

SELECT pg_catalog.setval('public.daily_sales_reports_id_seq', 7, true);


--
-- Name: failed_jobs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: user
--

SELECT pg_catalog.setval('public.failed_jobs_id_seq', 1, true);


--
-- Name: jobs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: user
--

SELECT pg_catalog.setval('public.jobs_id_seq', 1, false);


--
-- Name: migrations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: user
--

SELECT pg_catalog.setval('public.migrations_id_seq', 24, true);


--
-- Name: order_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: user
--

SELECT pg_catalog.setval('public.order_items_id_seq', 2, true);


--
-- Name: order_payments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: user
--

SELECT pg_catalog.setval('public.order_payments_id_seq', 1, true);


--
-- Name: orders_id_seq; Type: SEQUENCE SET; Schema: public; Owner: user
--

SELECT pg_catalog.setval('public.orders_id_seq', 2, true);


--
-- Name: payment_receipts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: user
--

SELECT pg_catalog.setval('public.payment_receipts_id_seq', 1, true);


--
-- Name: products_id_seq; Type: SEQUENCE SET; Schema: public; Owner: user
--

SELECT pg_catalog.setval('public.products_id_seq', 11, true);


--
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: user
--

SELECT pg_catalog.setval('public.roles_id_seq', 3, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: user
--

SELECT pg_catalog.setval('public.users_id_seq', 7, true);


--
-- Name: addresses addresses_pkey; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.addresses
    ADD CONSTRAINT addresses_pkey PRIMARY KEY (id);


--
-- Name: cache_locks cache_locks_pkey; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.cache_locks
    ADD CONSTRAINT cache_locks_pkey PRIMARY KEY (key);


--
-- Name: cache cache_pkey; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.cache
    ADD CONSTRAINT cache_pkey PRIMARY KEY (key);


--
-- Name: cart_items cart_items_pkey; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_pkey PRIMARY KEY (id);


--
-- Name: carts carts_pkey; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.carts
    ADD CONSTRAINT carts_pkey PRIMARY KEY (id);


--
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (id);


--
-- Name: categories categories_slug_unique; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_slug_unique UNIQUE (slug);


--
-- Name: daily_sales_reports daily_sales_reports_pkey; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.daily_sales_reports
    ADD CONSTRAINT daily_sales_reports_pkey PRIMARY KEY (id);


--
-- Name: daily_sales_reports daily_sales_reports_report_date_unique; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.daily_sales_reports
    ADD CONSTRAINT daily_sales_reports_report_date_unique UNIQUE (report_date);


--
-- Name: failed_jobs failed_jobs_pkey; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.failed_jobs
    ADD CONSTRAINT failed_jobs_pkey PRIMARY KEY (id);


--
-- Name: failed_jobs failed_jobs_uuid_unique; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.failed_jobs
    ADD CONSTRAINT failed_jobs_uuid_unique UNIQUE (uuid);


--
-- Name: job_batches job_batches_pkey; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.job_batches
    ADD CONSTRAINT job_batches_pkey PRIMARY KEY (id);


--
-- Name: jobs jobs_pkey; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.jobs
    ADD CONSTRAINT jobs_pkey PRIMARY KEY (id);


--
-- Name: migrations migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.migrations
    ADD CONSTRAINT migrations_pkey PRIMARY KEY (id);


--
-- Name: order_items order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (id);


--
-- Name: order_payments order_payments_idempotence_key_unique; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.order_payments
    ADD CONSTRAINT order_payments_idempotence_key_unique UNIQUE (idempotence_key);


--
-- Name: order_payments order_payments_pkey; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.order_payments
    ADD CONSTRAINT order_payments_pkey PRIMARY KEY (id);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- Name: password_reset_tokens password_reset_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_pkey PRIMARY KEY (email);


--
-- Name: payment_receipts payment_receipts_pkey; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.payment_receipts
    ADD CONSTRAINT payment_receipts_pkey PRIMARY KEY (id);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- Name: products products_sku_unique; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_sku_unique UNIQUE (sku);


--
-- Name: role_user role_user_pkey; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.role_user
    ADD CONSTRAINT role_user_pkey PRIMARY KEY (user_id, role_id);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: roles roles_slug_unique; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_slug_unique UNIQUE (slug);


--
-- Name: sessions sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT sessions_pkey PRIMARY KEY (id);


--
-- Name: users users_email_unique; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_unique UNIQUE (email);


--
-- Name: users users_phone_unique; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_unique UNIQUE (phone);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: cache_expiration_index; Type: INDEX; Schema: public; Owner: user
--

CREATE INDEX cache_expiration_index ON public.cache USING btree (expiration);


--
-- Name: cache_locks_expiration_index; Type: INDEX; Schema: public; Owner: user
--

CREATE INDEX cache_locks_expiration_index ON public.cache_locks USING btree (expiration);


--
-- Name: failed_jobs_connection_queue_failed_at_index; Type: INDEX; Schema: public; Owner: user
--

CREATE INDEX failed_jobs_connection_queue_failed_at_index ON public.failed_jobs USING btree (connection, queue, failed_at);


--
-- Name: jobs_queue_index; Type: INDEX; Schema: public; Owner: user
--

CREATE INDEX jobs_queue_index ON public.jobs USING btree (queue);


--
-- Name: payment_receipts_external_receipt_id_index; Type: INDEX; Schema: public; Owner: user
--

CREATE INDEX payment_receipts_external_receipt_id_index ON public.payment_receipts USING btree (external_receipt_id);


--
-- Name: sessions_last_activity_index; Type: INDEX; Schema: public; Owner: user
--

CREATE INDEX sessions_last_activity_index ON public.sessions USING btree (last_activity);


--
-- Name: sessions_user_id_index; Type: INDEX; Schema: public; Owner: user
--

CREATE INDEX sessions_user_id_index ON public.sessions USING btree (user_id);


--
-- Name: addresses addresses_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.addresses
    ADD CONSTRAINT addresses_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: cart_items cart_items_cart_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_cart_id_foreign FOREIGN KEY (cart_id) REFERENCES public.carts(id) ON DELETE CASCADE;


--
-- Name: cart_items cart_items_product_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_product_id_foreign FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: carts carts_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.carts
    ADD CONSTRAINT carts_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: order_items order_items_order_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_order_id_foreign FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;


--
-- Name: order_items order_items_product_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_product_id_foreign FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: order_payments order_payments_order_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.order_payments
    ADD CONSTRAINT order_payments_order_id_foreign FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;


--
-- Name: orders orders_address_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_address_id_foreign FOREIGN KEY (address_id) REFERENCES public.addresses(id) ON DELETE SET NULL;


--
-- Name: orders orders_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: payment_receipts payment_receipts_order_payment_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.payment_receipts
    ADD CONSTRAINT payment_receipts_order_payment_id_foreign FOREIGN KEY (order_payment_id) REFERENCES public.order_payments(id) ON DELETE CASCADE;


--
-- Name: products products_category_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_category_id_foreign FOREIGN KEY (category_id) REFERENCES public.categories(id) ON DELETE SET NULL;


--
-- Name: role_user role_user_role_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.role_user
    ADD CONSTRAINT role_user_role_id_foreign FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE CASCADE;


--
-- Name: role_user role_user_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.role_user
    ADD CONSTRAINT role_user_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: user
--

REVOKE USAGE ON SCHEMA public FROM PUBLIC;


--
-- PostgreSQL database dump complete
--

\unrestrict 2hQylySW4Eyof66DMG9VMDpkgfmDjG9foXVT7oONQdit7mPXnOlBQAdxKjqFs8W

