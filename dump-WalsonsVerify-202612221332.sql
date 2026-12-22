--
-- PostgreSQL database dump
--

\restrict h6t2f1HZIDLJMZgZhxNE4s1K2f8NgvKwllKom5QSCVKLk3tTBv2uIlDiJVNJHZ2

-- Dumped from database version 17.12
-- Dumped by pg_dump version 17.12

-- Started on 2026-12-22 13:32:34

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
-- TOC entry 280 (class 1255 OID 19007)
-- Name: set_updated_at(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.set_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN NEW.updated_at = now(); RETURN NEW; END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 254 (class 1259 OID 27526)
-- Name: admin_activity_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.admin_activity_log (
    id bigint NOT NULL,
    actor_user_id bigint NOT NULL,
    action text NOT NULL,
    company_id bigint,
    target_user_id bigint,
    target_id bigint,
    details jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- TOC entry 253 (class 1259 OID 27525)
-- Name: admin_activity_log_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.admin_activity_log_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5488 (class 0 OID 0)
-- Dependencies: 253
-- Name: admin_activity_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.admin_activity_log_id_seq OWNED BY public.admin_activity_log.id;


--
-- TOC entry 218 (class 1259 OID 18801)
-- Name: audit_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.audit_log (
    id bigint NOT NULL,
    user_id bigint,
    action text NOT NULL,
    detail jsonb,
    ip text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- TOC entry 217 (class 1259 OID 18800)
-- Name: audit_log_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.audit_log_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5489 (class 0 OID 0)
-- Dependencies: 217
-- Name: audit_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.audit_log_id_seq OWNED BY public.audit_log.id;


--
-- TOC entry 249 (class 1259 OID 27457)
-- Name: billing_accounts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.billing_accounts (
    id bigint NOT NULL,
    company_id bigint,
    owner_user_id bigint,
    status text DEFAULT 'active'::text NOT NULL,
    CONSTRAINT billing_accounts_check CHECK ((num_nonnulls(company_id, owner_user_id) = 1)),
    CONSTRAINT billing_accounts_status_check CHECK ((status = ANY (ARRAY['active'::text, 'inactive'::text])))
);


--
-- TOC entry 248 (class 1259 OID 27456)
-- Name: billing_accounts_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.billing_accounts_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5490 (class 0 OID 0)
-- Dependencies: 248
-- Name: billing_accounts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.billing_accounts_id_seq OWNED BY public.billing_accounts.id;


--
-- TOC entry 228 (class 1259 OID 18874)
-- Name: check_types; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.check_types (
    id bigint NOT NULL,
    slug text NOT NULL,
    name text NOT NULL,
    price numeric(10,2) DEFAULT 0 NOT NULL,
    description text,
    active boolean DEFAULT true NOT NULL,
    category text,
    category_label text,
    tat text,
    icon text,
    badge text,
    source text,
    features jsonb,
    required_doc_type text,
    allowed_doc_types jsonb
);


--
-- TOC entry 227 (class 1259 OID 18873)
-- Name: check_types_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.check_types_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5491 (class 0 OID 0)
-- Dependencies: 227
-- Name: check_types_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.check_types_id_seq OWNED BY public.check_types.id;


--
-- TOC entry 246 (class 1259 OID 27420)
-- Name: companies; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.companies (
    id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    status text DEFAULT 'active'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT companies_code_check CHECK ((code ~ '^[a-z0-9][a-z0-9-]{1,39}$'::text)),
    CONSTRAINT companies_name_check CHECK (((char_length(btrim(name)) >= 2) AND (char_length(btrim(name)) <= 120))),
    CONSTRAINT companies_status_check CHECK ((status = ANY (ARRAY['active'::text, 'inactive'::text, 'archived'::text])))
);


--
-- TOC entry 245 (class 1259 OID 27419)
-- Name: companies_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.companies_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5492 (class 0 OID 0)
-- Dependencies: 245
-- Name: companies_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.companies_id_seq OWNED BY public.companies.id;


--
-- TOC entry 247 (class 1259 OID 27435)
-- Name: company_memberships; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.company_memberships (
    company_id bigint NOT NULL,
    user_id bigint NOT NULL,
    role text NOT NULL,
    status text DEFAULT 'active'::text NOT NULL,
    CONSTRAINT company_memberships_role_check CHECK ((role = ANY (ARRAY['operator'::text, 'onboarding_user'::text]))),
    CONSTRAINT company_memberships_status_check CHECK ((status = ANY (ARRAY['active'::text, 'inactive'::text])))
);


--
-- TOC entry 239 (class 1259 OID 18987)
-- Name: documents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.documents (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    request_id bigint,
    doc_type text NOT NULL,
    file_path text,
    ocr_text text,
    ocr_data jsonb,
    status text DEFAULT 'uploaded'::text NOT NULL,
    uploaded_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- TOC entry 238 (class 1259 OID 18986)
-- Name: documents_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.documents_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5493 (class 0 OID 0)
-- Dependencies: 238
-- Name: documents_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.documents_id_seq OWNED BY public.documents.id;


--
-- TOC entry 273 (class 1259 OID 31880)
-- Name: hr_catalog_grants; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.hr_catalog_grants (
    company_id bigint NOT NULL,
    operator_id bigint NOT NULL,
    items jsonb NOT NULL,
    CONSTRAINT hr_catalog_grants_items_check CHECK (((jsonb_typeof(items) = 'array'::text) AND (jsonb_array_length(items) <= 150)))
);


--
-- TOC entry 243 (class 1259 OID 19050)
-- Name: inquiries; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.inquiries (
    id bigint NOT NULL,
    reference_no text NOT NULL,
    first_name text NOT NULL,
    last_name text,
    email text NOT NULL,
    phone text NOT NULL,
    message text,
    status text DEFAULT 'new'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT inquiries_email_check CHECK (((char_length(btrim(email)) >= 1) AND (char_length(btrim(email)) <= 254))),
    CONSTRAINT inquiries_first_name_check CHECK (((char_length(btrim(first_name)) >= 1) AND (char_length(btrim(first_name)) <= 80))),
    CONSTRAINT inquiries_last_name_check CHECK ((char_length(last_name) <= 80)),
    CONSTRAINT inquiries_message_check CHECK ((char_length(message) <= 2000)),
    CONSTRAINT inquiries_phone_check CHECK ((phone ~ '^[0-9]{10}$'::text))
);


--
-- TOC entry 242 (class 1259 OID 19049)
-- Name: inquiries_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.inquiries ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.inquiries_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 277 (class 1259 OID 31949)
-- Name: invoice_counters; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.invoice_counters (
    financial_year text NOT NULL,
    last_number integer DEFAULT 0 NOT NULL
);


--
-- TOC entry 279 (class 1259 OID 31958)
-- Name: invoices; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.invoices (
    id bigint NOT NULL,
    order_id bigint NOT NULL,
    user_id bigint NOT NULL,
    invoice_no text NOT NULL,
    financial_year text NOT NULL,
    issued_at timestamp with time zone DEFAULT now() NOT NULL,
    subtotal numeric(12,2) NOT NULL,
    discount numeric(12,2) DEFAULT 0 NOT NULL,
    taxable_value numeric(12,2) NOT NULL,
    tax_pct numeric(5,2) NOT NULL,
    tax_amount numeric(12,2) NOT NULL,
    total numeric(12,2) NOT NULL,
    currency text DEFAULT 'INR'::text NOT NULL,
    seller_name text NOT NULL,
    seller_gstin text,
    seller_address text,
    seller_state text,
    buyer_name text,
    buyer_email text,
    buyer_gstin text,
    buyer_state text,
    line_items jsonb DEFAULT '[]'::jsonb NOT NULL,
    payment_ref text,
    payment_mode text,
    CONSTRAINT invoices_taxable_adds_up CHECK ((taxable_value = (subtotal - discount))),
    CONSTRAINT invoices_total_adds_up CHECK ((total = (taxable_value + tax_amount)))
);


--
-- TOC entry 278 (class 1259 OID 31957)
-- Name: invoices_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.invoices_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5494 (class 0 OID 0)
-- Dependencies: 278
-- Name: invoices_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.invoices_id_seq OWNED BY public.invoices.id;


--
-- TOC entry 267 (class 1259 OID 28846)
-- Name: onboarding_assignments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.onboarding_assignments (
    id bigint NOT NULL,
    company_id bigint NOT NULL,
    workflow_id bigint NOT NULL,
    workflow_version_id bigint NOT NULL,
    user_id bigint NOT NULL,
    assigned_by bigint NOT NULL,
    assigned_at timestamp with time zone DEFAULT now() NOT NULL,
    status text DEFAULT 'active'::text NOT NULL,
    CONSTRAINT onboarding_assignments_status_check CHECK ((status = ANY (ARRAY['active'::text, 'cancelled'::text])))
);


--
-- TOC entry 266 (class 1259 OID 28845)
-- Name: onboarding_assignments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.onboarding_assignments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5495 (class 0 OID 0)
-- Dependencies: 266
-- Name: onboarding_assignments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.onboarding_assignments_id_seq OWNED BY public.onboarding_assignments.id;


--
-- TOC entry 268 (class 1259 OID 28881)
-- Name: onboarding_step_progress; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.onboarding_step_progress (
    assignment_id bigint NOT NULL,
    workflow_version_id bigint NOT NULL,
    "position" integer NOT NULL,
    status text DEFAULT 'pending'::text NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    verification_request_id bigint,
    CONSTRAINT onboarding_step_progress_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'submitted'::text, 'completed'::text, 'review_required'::text])))
);


--
-- TOC entry 237 (class 1259 OID 18967)
-- Name: verification_checks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.verification_checks (
    id bigint NOT NULL,
    request_id bigint NOT NULL,
    check_type_id bigint,
    check_slug text NOT NULL,
    status text DEFAULT 'pending'::text NOT NULL,
    vendor text,
    vendor_ref text,
    result jsonb,
    started_at timestamp with time zone,
    completed_at timestamp with time zone
);


--
-- TOC entry 235 (class 1259 OID 18938)
-- Name: verification_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.verification_requests (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    order_id bigint,
    service_id bigint,
    reference_no text NOT NULL,
    status text DEFAULT 'pending'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    digest text
);


--
-- TOC entry 272 (class 1259 OID 29812)
-- Name: onboarding_effective_progress; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.onboarding_effective_progress AS
 SELECT p.assignment_id,
    p.workflow_version_id,
    p."position",
        CASE
            WHEN (r.status = 'review_required'::text) THEN 'review_required'::text
            WHEN ((r.status = 'completed'::text) AND (EXISTS ( SELECT 1
               FROM public.verification_checks c
              WHERE ((c.request_id = r.id) AND (c.status <> 'verified'::text))))) THEN 'review_required'::text
            WHEN (r.status = 'completed'::text) THEN 'completed'::text
            ELSE p.status
        END AS status,
    r.reference_no
   FROM (public.onboarding_step_progress p
     LEFT JOIN public.verification_requests r ON ((r.id = p.verification_request_id)));


--
-- TOC entry 275 (class 1259 OID 31894)
-- Name: onboarding_email_assignments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.onboarding_email_assignments (
    id bigint NOT NULL,
    company_id bigint NOT NULL,
    workflow_version_id bigint NOT NULL,
    assigned_by bigint NOT NULL,
    email text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    assignment_id bigint,
    cancelled_at timestamp with time zone,
    CONSTRAINT onboarding_email_assignments_email_check CHECK ((email = lower(btrim(email))))
);


--
-- TOC entry 274 (class 1259 OID 31893)
-- Name: onboarding_email_assignments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.onboarding_email_assignments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5496 (class 0 OID 0)
-- Dependencies: 274
-- Name: onboarding_email_assignments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.onboarding_email_assignments_id_seq OWNED BY public.onboarding_email_assignments.id;


--
-- TOC entry 252 (class 1259 OID 27503)
-- Name: onboarding_invitations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.onboarding_invitations (
    id bigint NOT NULL,
    company_id bigint NOT NULL,
    email text NOT NULL,
    token_hash text NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    accepted_by bigint,
    accepted_at timestamp with time zone,
    revoked_at timestamp with time zone,
    CONSTRAINT onboarding_invitations_email_check CHECK ((email = lower(btrim(email))))
);


--
-- TOC entry 251 (class 1259 OID 27502)
-- Name: onboarding_invitations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.onboarding_invitations_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5497 (class 0 OID 0)
-- Dependencies: 251
-- Name: onboarding_invitations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.onboarding_invitations_id_seq OWNED BY public.onboarding_invitations.id;


--
-- TOC entry 265 (class 1259 OID 28828)
-- Name: onboarding_workflow_steps; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.onboarding_workflow_steps (
    workflow_version_id bigint NOT NULL,
    "position" integer NOT NULL,
    item_type text NOT NULL,
    item_code text NOT NULL,
    required boolean DEFAULT true NOT NULL,
    CONSTRAINT onboarding_workflow_steps_item_type_check CHECK ((item_type = ANY (ARRAY['check'::text, 'package'::text]))),
    CONSTRAINT onboarding_workflow_steps_position_check CHECK ((("position" >= 1) AND ("position" <= 100)))
);


--
-- TOC entry 264 (class 1259 OID 28794)
-- Name: onboarding_workflow_versions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.onboarding_workflow_versions (
    id bigint NOT NULL,
    workflow_id bigint NOT NULL,
    version integer NOT NULL,
    name text NOT NULL,
    mode text NOT NULL,
    status text DEFAULT 'draft'::text NOT NULL,
    price_book_id bigint,
    created_by bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT onboarding_workflow_versions_mode_check CHECK ((mode = ANY (ARRAY['display'::text, 'strict'::text]))),
    CONSTRAINT onboarding_workflow_versions_name_check CHECK (((char_length(btrim(name)) >= 2) AND (char_length(btrim(name)) <= 120))),
    CONSTRAINT onboarding_workflow_versions_status_check CHECK ((status = ANY (ARRAY['draft'::text, 'published'::text, 'retired'::text]))),
    CONSTRAINT onboarding_workflow_versions_version_check CHECK ((version > 0))
);


--
-- TOC entry 263 (class 1259 OID 28793)
-- Name: onboarding_workflow_versions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.onboarding_workflow_versions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5498 (class 0 OID 0)
-- Dependencies: 263
-- Name: onboarding_workflow_versions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.onboarding_workflow_versions_id_seq OWNED BY public.onboarding_workflow_versions.id;


--
-- TOC entry 262 (class 1259 OID 28775)
-- Name: onboarding_workflows; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.onboarding_workflows (
    id bigint NOT NULL,
    company_id bigint NOT NULL,
    code text NOT NULL,
    CONSTRAINT onboarding_workflows_code_check CHECK ((code ~ '^[a-z0-9][a-z0-9-]{1,39}$'::text))
);


--
-- TOC entry 261 (class 1259 OID 28774)
-- Name: onboarding_workflows_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.onboarding_workflows_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5499 (class 0 OID 0)
-- Dependencies: 261
-- Name: onboarding_workflows_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.onboarding_workflows_id_seq OWNED BY public.onboarding_workflows.id;


--
-- TOC entry 233 (class 1259 OID 18919)
-- Name: order_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_items (
    id bigint NOT NULL,
    order_id bigint NOT NULL,
    service_id bigint,
    name text NOT NULL,
    price numeric(10,2) NOT NULL,
    check_slug text
);


--
-- TOC entry 232 (class 1259 OID 18918)
-- Name: order_items_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.order_items_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5500 (class 0 OID 0)
-- Dependencies: 232
-- Name: order_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.order_items_id_seq OWNED BY public.order_items.id;


--
-- TOC entry 231 (class 1259 OID 18902)
-- Name: orders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.orders (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    amount numeric(10,2) NOT NULL,
    currency text DEFAULT 'INR'::text NOT NULL,
    status text DEFAULT 'created'::text NOT NULL,
    razorpay_order_id text,
    razorpay_payment_id text,
    razorpay_signature text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    paid_at timestamp with time zone,
    payment_mode text,
    taxable_value numeric(12,2),
    tax_pct numeric(5,2),
    tax_amount numeric(12,2),
    customer_gstin text,
    CONSTRAINT orders_customer_gstin_format CHECK (((customer_gstin IS NULL) OR (customer_gstin ~ '^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$'::text))),
    CONSTRAINT orders_payment_mode_check CHECK ((payment_mode = ANY (ARRAY['mock'::text, 'test'::text, 'live'::text])))
);


--
-- TOC entry 230 (class 1259 OID 18901)
-- Name: orders_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.orders_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5501 (class 0 OID 0)
-- Dependencies: 230
-- Name: orders_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.orders_id_seq OWNED BY public.orders.id;


--
-- TOC entry 222 (class 1259 OID 18830)
-- Name: otp_codes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.otp_codes (
    id bigint NOT NULL,
    email text NOT NULL,
    code_hash text NOT NULL,
    purpose text NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    consumed boolean DEFAULT false NOT NULL,
    attempts integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    code_plain text
);


--
-- TOC entry 221 (class 1259 OID 18829)
-- Name: otp_codes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.otp_codes_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5502 (class 0 OID 0)
-- Dependencies: 221
-- Name: otp_codes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.otp_codes_id_seq OWNED BY public.otp_codes.id;


--
-- TOC entry 271 (class 1259 OID 29787)
-- Name: postpaid_billing_ledger; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.postpaid_billing_ledger (
    id bigint NOT NULL,
    order_id bigint NOT NULL,
    event_type text NOT NULL,
    amount_paise bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT postpaid_billing_ledger_amount_paise_check CHECK ((amount_paise >= 0)),
    CONSTRAINT postpaid_billing_ledger_event_type_check CHECK ((event_type = ANY (ARRAY['authorized'::text, 'charged'::text, 'voided'::text])))
);


--
-- TOC entry 270 (class 1259 OID 29786)
-- Name: postpaid_billing_ledger_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.postpaid_billing_ledger_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5503 (class 0 OID 0)
-- Dependencies: 270
-- Name: postpaid_billing_ledger_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.postpaid_billing_ledger_id_seq OWNED BY public.postpaid_billing_ledger.id;


--
-- TOC entry 269 (class 1259 OID 29747)
-- Name: postpaid_order_authorizations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.postpaid_order_authorizations (
    order_id bigint NOT NULL,
    user_id bigint NOT NULL,
    billing_account_id bigint NOT NULL,
    price_book_id bigint NOT NULL,
    idempotency_key text NOT NULL,
    request_hash character(64) NOT NULL,
    pricing_snapshot jsonb NOT NULL,
    amount_paise bigint NOT NULL,
    assignment_id bigint,
    step_position integer,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT postpaid_order_authorizations_amount_paise_check CHECK ((amount_paise >= 0)),
    CONSTRAINT postpaid_order_authorizations_check CHECK (((assignment_id IS NULL) = (step_position IS NULL)))
);


--
-- TOC entry 260 (class 1259 OID 28013)
-- Name: price_book_discounts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.price_book_discounts (
    price_book_id bigint NOT NULL,
    min_checks integer NOT NULL,
    basis_points integer NOT NULL,
    CONSTRAINT price_book_discounts_basis_points_check CHECK (((basis_points >= 1) AND (basis_points <= 9000))),
    CONSTRAINT price_book_discounts_min_checks_check CHECK (((min_checks >= 2) AND (min_checks <= 100)))
);


--
-- TOC entry 257 (class 1259 OID 27961)
-- Name: price_book_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.price_book_items (
    price_book_id bigint NOT NULL,
    check_slug text NOT NULL,
    amount_paise integer NOT NULL,
    CONSTRAINT price_book_items_amount_paise_check CHECK (((amount_paise >= 0) AND (amount_paise <= 100000000)))
);


--
-- TOC entry 259 (class 1259 OID 27995)
-- Name: price_book_package_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.price_book_package_items (
    price_book_id bigint NOT NULL,
    package_code text NOT NULL,
    check_slug text NOT NULL,
    quantity integer NOT NULL,
    CONSTRAINT price_book_package_items_quantity_check CHECK (((quantity >= 1) AND (quantity <= 100)))
);


--
-- TOC entry 258 (class 1259 OID 27979)
-- Name: price_book_packages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.price_book_packages (
    price_book_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    amount_paise integer NOT NULL,
    discount_eligible boolean DEFAULT false NOT NULL,
    CONSTRAINT price_book_packages_amount_paise_check CHECK (((amount_paise >= 0) AND (amount_paise <= 100000000))),
    CONSTRAINT price_book_packages_code_check CHECK ((code ~ '^[a-z0-9][a-z0-9-]{1,39}$'::text)),
    CONSTRAINT price_book_packages_name_check CHECK (((char_length(btrim(name)) >= 2) AND (char_length(btrim(name)) <= 120)))
);


--
-- TOC entry 256 (class 1259 OID 27934)
-- Name: price_books; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.price_books (
    id bigint NOT NULL,
    billing_account_id bigint NOT NULL,
    version integer NOT NULL,
    status text DEFAULT 'draft'::text NOT NULL,
    currency text DEFAULT 'INR'::text NOT NULL,
    created_by bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    published_at timestamp with time zone,
    CONSTRAINT price_books_currency_check CHECK ((currency = 'INR'::text)),
    CONSTRAINT price_books_status_check CHECK ((status = ANY (ARRAY['draft'::text, 'published'::text, 'retired'::text]))),
    CONSTRAINT price_books_version_check CHECK ((version > 0))
);


--
-- TOC entry 255 (class 1259 OID 27933)
-- Name: price_books_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.price_books_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5504 (class 0 OID 0)
-- Dependencies: 255
-- Name: price_books_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.price_books_id_seq OWNED BY public.price_books.id;


--
-- TOC entry 244 (class 1259 OID 27257)
-- Name: report_email_deliveries; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.report_email_deliveries (
    verification_request_id bigint NOT NULL,
    recipient_email text NOT NULL,
    status text DEFAULT 'queued'::text NOT NULL,
    attempt_count integer DEFAULT 0 NOT NULL,
    last_attempt_at timestamp with time zone,
    next_retry_at timestamp with time zone DEFAULT now(),
    last_error_code text,
    sent_at timestamp with time zone,
    message_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT report_email_deliveries_attempt_count_check CHECK ((attempt_count >= 0)),
    CONSTRAINT report_email_deliveries_status_check CHECK ((status = ANY (ARRAY['queued'::text, 'sending'::text, 'sent'::text, 'failed'::text, 'delivery_unknown'::text])))
);


--
-- TOC entry 276 (class 1259 OID 31927)
-- Name: schema_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.schema_migrations (
    filename text NOT NULL,
    checksum text NOT NULL,
    applied_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- TOC entry 224 (class 1259 OID 18843)
-- Name: service_categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.service_categories (
    id bigint NOT NULL,
    slug text NOT NULL,
    name text NOT NULL,
    icon text,
    sort_order integer DEFAULT 0
);


--
-- TOC entry 223 (class 1259 OID 18842)
-- Name: service_categories_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.service_categories_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5505 (class 0 OID 0)
-- Dependencies: 223
-- Name: service_categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.service_categories_id_seq OWNED BY public.service_categories.id;


--
-- TOC entry 229 (class 1259 OID 18886)
-- Name: service_checks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.service_checks (
    service_id bigint NOT NULL,
    check_type_id bigint NOT NULL
);


--
-- TOC entry 226 (class 1259 OID 18855)
-- Name: services; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.services (
    id bigint NOT NULL,
    slug text NOT NULL,
    category_id bigint,
    name text NOT NULL,
    description text,
    price numeric(10,2) DEFAULT 0 NOT NULL,
    icon text,
    active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- TOC entry 225 (class 1259 OID 18854)
-- Name: services_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.services_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5506 (class 0 OID 0)
-- Dependencies: 225
-- Name: services_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.services_id_seq OWNED BY public.services.id;


--
-- TOC entry 250 (class 1259 OID 27482)
-- Name: user_access_assignments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_access_assignments (
    billing_account_id bigint NOT NULL,
    user_id bigint NOT NULL,
    status text DEFAULT 'active'::text NOT NULL,
    CONSTRAINT user_access_assignments_status_check CHECK ((status = ANY (ARRAY['active'::text, 'inactive'::text])))
);


--
-- TOC entry 220 (class 1259 OID 18811)
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    name text,
    email text,
    phone text,
    password_hash text,
    role text DEFAULT 'client'::text NOT NULL,
    avatar text,
    google_id text,
    email_verified boolean DEFAULT false NOT NULL,
    phone_verified boolean DEFAULT false NOT NULL,
    status text DEFAULT 'active'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- TOC entry 219 (class 1259 OID 18810)
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5507 (class 0 OID 0)
-- Dependencies: 219
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- TOC entry 241 (class 1259 OID 19028)
-- Name: vendor_api_calls; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.vendor_api_calls (
    id bigint NOT NULL,
    verification_check_id bigint,
    vendor text NOT NULL,
    operation text NOT NULL,
    environment text NOT NULL,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    finished_at timestamp with time zone,
    duration_ms integer,
    outcome text DEFAULT 'started'::text NOT NULL,
    http_status smallint,
    provider_ref text,
    submission_id uuid,
    trigger text,
    previous_attempt_id bigint,
    retry_reason text,
    vendor_request_id text,
    verification_outcome text,
    vendor_error_code text,
    billing_status text DEFAULT 'unknown'::text NOT NULL,
    billing_source text,
    billing_checked_at timestamp with time zone,
    CONSTRAINT vendor_api_calls_duration_ms_check CHECK ((duration_ms >= 0)),
    CONSTRAINT vendor_api_calls_environment_check CHECK ((environment = ANY (ARRAY['sandbox'::text, 'production'::text]))),
    CONSTRAINT vendor_api_calls_http_status_check CHECK (((http_status >= 100) AND (http_status <= 599))),
    CONSTRAINT vendor_api_calls_outcome_check CHECK ((outcome = ANY (ARRAY['started'::text, 'response_received'::text, 'timeout'::text, 'network_error'::text])))
);


--
-- TOC entry 240 (class 1259 OID 19027)
-- Name: vendor_api_calls_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.vendor_api_calls_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5508 (class 0 OID 0)
-- Dependencies: 240
-- Name: vendor_api_calls_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.vendor_api_calls_id_seq OWNED BY public.vendor_api_calls.id;


--
-- TOC entry 236 (class 1259 OID 18966)
-- Name: verification_checks_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.verification_checks_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5509 (class 0 OID 0)
-- Dependencies: 236
-- Name: verification_checks_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.verification_checks_id_seq OWNED BY public.verification_checks.id;


--
-- TOC entry 234 (class 1259 OID 18937)
-- Name: verification_requests_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.verification_requests_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5510 (class 0 OID 0)
-- Dependencies: 234
-- Name: verification_requests_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.verification_requests_id_seq OWNED BY public.verification_requests.id;


--
-- TOC entry 4973 (class 2604 OID 27529)
-- Name: admin_activity_log id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admin_activity_log ALTER COLUMN id SET DEFAULT nextval('public.admin_activity_log_id_seq'::regclass);


--
-- TOC entry 4918 (class 2604 OID 18804)
-- Name: audit_log id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_log ALTER COLUMN id SET DEFAULT nextval('public.audit_log_id_seq'::regclass);


--
-- TOC entry 4969 (class 2604 OID 27460)
-- Name: billing_accounts id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.billing_accounts ALTER COLUMN id SET DEFAULT nextval('public.billing_accounts_id_seq'::regclass);


--
-- TOC entry 4937 (class 2604 OID 18877)
-- Name: check_types id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.check_types ALTER COLUMN id SET DEFAULT nextval('public.check_types_id_seq'::regclass);


--
-- TOC entry 4965 (class 2604 OID 27423)
-- Name: companies id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.companies ALTER COLUMN id SET DEFAULT nextval('public.companies_id_seq'::regclass);


--
-- TOC entry 4951 (class 2604 OID 18990)
-- Name: documents id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.documents ALTER COLUMN id SET DEFAULT nextval('public.documents_id_seq'::regclass);


--
-- TOC entry 4998 (class 2604 OID 31961)
-- Name: invoices id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices ALTER COLUMN id SET DEFAULT nextval('public.invoices_id_seq'::regclass);


--
-- TOC entry 4986 (class 2604 OID 28849)
-- Name: onboarding_assignments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_assignments ALTER COLUMN id SET DEFAULT nextval('public.onboarding_assignments_id_seq'::regclass);


--
-- TOC entry 4994 (class 2604 OID 31897)
-- Name: onboarding_email_assignments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_email_assignments ALTER COLUMN id SET DEFAULT nextval('public.onboarding_email_assignments_id_seq'::regclass);


--
-- TOC entry 4972 (class 2604 OID 27506)
-- Name: onboarding_invitations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_invitations ALTER COLUMN id SET DEFAULT nextval('public.onboarding_invitations_id_seq'::regclass);


--
-- TOC entry 4982 (class 2604 OID 28797)
-- Name: onboarding_workflow_versions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_workflow_versions ALTER COLUMN id SET DEFAULT nextval('public.onboarding_workflow_versions_id_seq'::regclass);


--
-- TOC entry 4981 (class 2604 OID 28778)
-- Name: onboarding_workflows id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_workflows ALTER COLUMN id SET DEFAULT nextval('public.onboarding_workflows_id_seq'::regclass);


--
-- TOC entry 4944 (class 2604 OID 18922)
-- Name: order_items id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items ALTER COLUMN id SET DEFAULT nextval('public.order_items_id_seq'::regclass);


--
-- TOC entry 4940 (class 2604 OID 18905)
-- Name: orders id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders ALTER COLUMN id SET DEFAULT nextval('public.orders_id_seq'::regclass);


--
-- TOC entry 4927 (class 2604 OID 18833)
-- Name: otp_codes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.otp_codes ALTER COLUMN id SET DEFAULT nextval('public.otp_codes_id_seq'::regclass);


--
-- TOC entry 4992 (class 2604 OID 29790)
-- Name: postpaid_billing_ledger id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.postpaid_billing_ledger ALTER COLUMN id SET DEFAULT nextval('public.postpaid_billing_ledger_id_seq'::regclass);


--
-- TOC entry 4976 (class 2604 OID 27937)
-- Name: price_books id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_books ALTER COLUMN id SET DEFAULT nextval('public.price_books_id_seq'::regclass);


--
-- TOC entry 4931 (class 2604 OID 18846)
-- Name: service_categories id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.service_categories ALTER COLUMN id SET DEFAULT nextval('public.service_categories_id_seq'::regclass);


--
-- TOC entry 4933 (class 2604 OID 18858)
-- Name: services id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.services ALTER COLUMN id SET DEFAULT nextval('public.services_id_seq'::regclass);


--
-- TOC entry 4920 (class 2604 OID 18814)
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- TOC entry 4954 (class 2604 OID 19031)
-- Name: vendor_api_calls id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vendor_api_calls ALTER COLUMN id SET DEFAULT nextval('public.vendor_api_calls_id_seq'::regclass);


--
-- TOC entry 4949 (class 2604 OID 18970)
-- Name: verification_checks id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.verification_checks ALTER COLUMN id SET DEFAULT nextval('public.verification_checks_id_seq'::regclass);


--
-- TOC entry 4945 (class 2604 OID 18941)
-- Name: verification_requests id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.verification_requests ALTER COLUMN id SET DEFAULT nextval('public.verification_requests_id_seq'::regclass);


--
-- TOC entry 5458 (class 0 OID 27526)
-- Dependencies: 254
-- Data for Name: admin_activity_log; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.admin_activity_log (id, actor_user_id, action, company_id, target_user_id, target_id, details, created_at) FROM stdin;
1	2	company_created	1	\N	1	{}	2026-11-30 16:10:32.466812+05:30
2	2	membership_changed	1	3	\N	{"role": "operator", "status": "active"}	2026-11-30 16:11:45.36609+05:30
3	2	membership_changed	1	4	\N	{"role": "onboarding_user", "status": "active"}	2026-11-30 16:12:05.43031+05:30
4	2	postpaid_assignment_changed	1	4	1	{"status": "active"}	2026-11-30 16:12:34.918952+05:30
5	2	price_book_created	1	\N	1	{"version": 1, "billingAccountId": "1"}	2026-11-30 16:15:52.415085+05:30
6	2	price_book_published	1	\N	1	{"version": 1, "billingAccountId": "1"}	2026-11-30 16:23:42.680136+05:30
7	3	onboarding_workflow_drafted	1	\N	1	{}	2026-11-30 16:34:04.701266+05:30
8	3	onboarding_workflow_published	1	\N	1	{}	2026-11-30 16:36:16.704827+05:30
9	3	onboarding_user_assigned	1	4	1	{}	2026-11-30 16:57:16.009237+05:30
10	2	onboarding_invite_created	1	\N	1	{}	2026-12-17 17:29:40.916772+05:30
11	2	price_book_created	1	\N	2	{"version": 2, "billingAccountId": "1"}	2026-12-17 17:31:13.663078+05:30
12	2	check_status_changed	\N	\N	14	{"slug": "academic-record-check", "active": true}	2026-12-17 17:31:29.685058+05:30
13	2	onboarding_invite_created	1	\N	2	{}	2026-12-17 17:48:24.756703+05:30
14	2	billing_account_status_changed	1	\N	1	{"status": "inactive"}	2026-12-17 17:48:37.383728+05:30
15	2	billing_account_status_changed	1	\N	1	{"status": "active"}	2026-12-17 17:48:40.670324+05:30
16	2	price_book_created	1	\N	3	{"version": 3, "billingAccountId": "1"}	2026-12-17 17:49:19.619736+05:30
17	2	check_status_changed	\N	\N	4	{"slug": "aadhar-check", "active": false}	2026-12-17 17:49:29.807402+05:30
18	2	check_status_changed	\N	\N	14	{"slug": "academic-record-check", "active": false}	2026-12-17 17:49:31.482534+05:30
19	2	check_status_changed	\N	\N	7	{"slug": "voter-id-check", "active": false}	2026-12-17 17:49:34.94556+05:30
20	2	check_status_changed	\N	\N	20	{"slug": "gst-through-pan-check", "active": false}	2026-12-17 17:49:36.062591+05:30
21	2	check_status_changed	\N	\N	6	{"slug": "driving-license-check", "active": false}	2026-12-17 17:49:37.665907+05:30
22	2	check_status_changed	\N	\N	16	{"slug": "employment-check", "active": false}	2026-12-17 17:49:38.472588+05:30
23	2	check_status_changed	\N	\N	8	{"slug": "face-match-check", "active": false}	2026-12-17 17:49:39.174303+05:30
24	2	check_status_changed	\N	\N	9	{"slug": "global-database-check", "active": false}	2026-12-17 17:49:39.814983+05:30
25	2	check_status_changed	\N	\N	19	{"slug": "din-through-pan-check", "active": false}	2026-12-17 17:49:40.663481+05:30
26	2	check_status_changed	\N	\N	10	{"slug": "criminal-court-record-check", "active": false}	2026-12-17 17:49:41.763318+05:30
27	2	check_status_changed	\N	\N	11	{"slug": "credit-history-check", "active": false}	2026-12-17 17:49:42.538471+05:30
38	2	onboarding_invite_created	1	\N	3	{}	2026-12-18 12:23:04.610986+05:30
39	2	price_book_created	1	\N	5	{"version": 4, "billingAccountId": "1"}	2026-12-18 12:25:08.753942+05:30
40	2	company_created	3	\N	3	{}	2026-12-18 12:53:56.221178+05:30
41	2	company_status_changed	3	\N	3	{"to": "active", "from": "active"}	2026-12-18 13:09:54.82572+05:30
42	2	price_book_created	3	\N	6	{"version": 1, "billingAccountId": "3"}	2026-12-18 13:56:55.573517+05:30
43	2	billing_account_status_changed	3	\N	3	{"status": "inactive"}	2026-12-18 13:58:38.743954+05:30
44	2	billing_account_status_changed	3	\N	3	{"status": "active"}	2026-12-18 14:01:28.476903+05:30
45	2	price_book_published	3	\N	6	{"version": 1, "billingAccountId": "3"}	2026-12-18 14:01:37.462487+05:30
46	2	company_status_changed	3	\N	3	{"to": "active", "from": "active"}	2026-12-18 14:06:51.542547+05:30
47	2	hr_account_added	3	14	\N	{}	2026-12-18 14:07:27.44105+05:30
48	2	hr_catalog_updated	3	14	14	{}	2026-12-18 14:07:59.537696+05:30
49	2	price_book_created	3	\N	7	{"version": 2, "billingAccountId": "3"}	2026-12-18 14:08:25.340356+05:30
50	2	price_book_published	3	\N	7	{"version": 2, "billingAccountId": "3"}	2026-12-18 14:08:29.917631+05:30
51	14	onboarding_workflow_drafted	3	\N	3	{}	2026-12-18 14:11:31.878035+05:30
52	14	onboarding_workflow_published	3	\N	3	{}	2026-12-18 14:11:45.871071+05:30
53	14	onboarding_email_assigned	3	\N	2	{}	2026-12-18 14:13:22.221952+05:30
54	14	onboarding_user_assigned	3	15	3	{}	2026-12-18 14:17:29.561218+05:30
\.


--
-- TOC entry 5422 (class 0 OID 18801)
-- Dependencies: 218
-- Data for Name: audit_log; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.audit_log (id, user_id, action, detail, ip, created_at) FROM stdin;
\.


--
-- TOC entry 5453 (class 0 OID 27457)
-- Dependencies: 249
-- Data for Name: billing_accounts; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.billing_accounts (id, company_id, owner_user_id, status) FROM stdin;
1	1	\N	active
3	3	\N	active
\.


--
-- TOC entry 5432 (class 0 OID 18874)
-- Dependencies: 228
-- Data for Name: check_types; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.check_types (id, slug, name, price, description, active, category, category_label, tat, icon, badge, source, features, required_doc_type, allowed_doc_types) FROM stdin;
5	pan-card-check	Pan Card Check	299.00	Live ITD database query verifying active PAN status, legal holder name, and authenticity.	t	identity	Identity & KYC	⚡  30s	💳	Income Tax	NSDL & Income Tax Dept.	["ITD / NSDL Live Query", "Active Status Match", "Legal Holder Name"]	pan	["pan"]
1	identity-check	Identity Check	299.00	Algorithmic cross-scan verifying identity credentials and eliminating synthetic fraud.	f	identity	Identity & KYC	⚡  2 Mins	🪪	Triangulated KYC	National ID Repositories	["Triangulated KYC Query", "Biometric & Data Congruence", "Tamper-Proof Dossier"]	aadhaar	["aadhaar", "pan", "voter_id", "passport"]
2	address-proof-check	Address Proof Check	299.00	Validates residential address against state electricity, municipal water & telecom records.	f	address	Address	⚡ Same Day	🏠	Utility Match	State Utility & Telecom Reg.	["Electricity Board Match", "Municipal Tenure Check", "Address Integrity Score"]	utility_bill	["utility_bill", "aadhaar", "voter_id", "driving_license"]
3	digital-address-verification	Digital Address Verification	299.00	Digital selfie capture with sub-5m GPS coordinates, building facade & cellular radius.	f	address	Address	⏱️  2 Hours	📍	GPS & Geo-Tag	Automated GPS & Photo Proof	["Sub-5m GPS Precision", "Live Timestamped Facade", "Cellular Radius Check"]	aadhaar	["aadhaar", "voter_id"]
4	aadhar-check	Aadhar Check	299.00	Direct algorithmic cross-query with UIDAI validating demographic data and biometric linkage.	t	identity	Identity & KYC	⚡  30s	🪪	Govt. UIDAI	UIDAI Central Gateway	["UIDAI Real-time API", "Demographic & Age Match", "Synthetic Fraud Shield"]	aadhaar	["aadhaar"]
7	voter-id-check	Voter ID Check	299.00	Validates EPIC number against national electoral databases, retrieving constituency & polling.	t	identity	Identity & KYC	⚡  1 Min	🗳️	ECI Electoral	Election Commission of India	["National Electoral Roll", "Assembly & District Match", "EPIC Authenticity"]	voter_id	["voter_id"]
6	driving-license-check	Driving License Check	299.00	Sarathi National Register query authenticating vehicle authorizations, RTO, and validity.	t	identity	Identity & KYC	⚡  1 Min	🚗	MoRTH Sarathi	Ministry of Road Transport	["MoRTH Sarathi Registry", "LMV/HMV Class Auth", "RTO Issuing Authority"]	driving_license	["driving_license"]
12	social-media-check	Social Media Check	299.00	Automated digital footprint analysis screening public social profiles for risk signals.	f	identity	Identity & KYC	⏱️ 2-4 Hours	📱	Digital Footprint	Public Web & Social Profiles	["Digital Footprint Audit", "Public Sentiment Scan", "Behavioral Risk Signals"]	aadhaar	["aadhaar", "pan"]
13	reference-check	Reference Check	299.00	Structured interviews with past reporting managers assessing integrity and workplace conduct.	f	employment	Employment	⏱️ 1-2 Days	🤝	Supervisor Audit	Past Managers & Supervisors	["Supervisory Interview", "Integrity Assessment", "Reference Audit Report"]	aadhaar	["aadhaar", "pan"]
15	address-proof-check-kyc	Address Proof Check-KYC	299.00	Real-time algorithmic KYC address validation cross-referencing multi-document registers.	f	address	Address	⚡  2 Mins	📜	Instant KYC	Govt. KYC Address Registry	["Real-Time KYC Registry", "Multi-Document Address Match", "Instant Verification PDF"]	utility_bill	["utility_bill", "aadhaar", "voter_id"]
17	passport-check	Passport Check	299.00	Authenticates Indian passport booklet genuineness, issuance dates, and MEA status.	f	identity	Identity & KYC	⚡  2 Mins	🛂	MEA Ledger	Ministry of External Affairs	["MEA Central Database Scan", "Booklet Validity & Expiry", "File Number Verification"]	passport	["passport"]
18	police-clearance-certificate	Police Clearance Certificate	299.00	Jurisdictional police verification docket submitted to local police station checking FIRs.	f	legal	Criminal & Legal	⏱️ 2-4 Days	👮‍♂️	PCC Clearance	Local Police Station Docket	["Local Police Station Docket", "Pending FIRs & Summons Search", "Official Clearance Stamp"]	aadhaar	["aadhaar", "voter_id"]
20	gst-through-pan-check	GST Check- Through PAN	299.00	Find GST registrations linked to a PAN in demo mode.	t	identity	Identity & KYC	Demo	GST	Mock	Digitap (simulated)	["PAN required", "Simulated lookup"]	pan	["pan"]
8	face-match-check	Face Match Check	299.00	Compares a selfie with the portrait on the submitted photo ID.	t	identity	Identity & KYC	⚡ Instant	👤	Selfie-to-ID	VerifyA2Z	["Selfie-to-ID photo comparison"]	aadhaar	["aadhaar", "pan", "driving_license", "passport"]
19	din-through-pan-check	DIN Check- Through PAN	299.00	Find director identification records linked to a PAN in demo mode.	t	identity	Identity & KYC	Demo	DIN	Mock	Digitap (simulated)	["PAN required", "Simulated lookup"]	pan	["pan"]
23	video-liveness-check	Video Liveness Check	199.00	Candidate records a short video and uploads an ID photo; both liveness and face match are verified.	t	identity	Identity & KYC	⚡ 2 Mins	🎥	Liveness + Face Match	Karza	["Active liveness detection", "Face match against ID photo", "Spoken code challenge"]	\N	[]
14	academic-record-check	Academic Record Check	299.00	Direct registrar inquiry with accredited universities verifying roll number & credentials.	f	education	Education	⏱️ 3-5 Days	🎓	UGC University	Accredited University Registrars	["UGC/AICTE University Match", "Transcript Verification", "Degree Authenticity"]	academic_cert	["academic_cert"]
16	employment-check	Employment Check	299.00	Validates past employment tenures, designation, monthly PF contributions, and rehire status.	t	employment	Employment	⏱️ 2-3 Days	💼	EPFO & HR Audit	EPFO / UAN & Past HR Records	["EPFO Passbook Audit", "HR Designation Confirmation", "Rehire Eligibility Status"]	pan	["pan", "aadhaar"]
9	global-database-check	Global Database Check	299.00	Global law enforcement screening against Interpol Red Notices, OFAC sanctions, and PEP.	t	legal	Criminal & Legal	⚡ Instant	🌐	Interpol & OFAC	Interpol, FBI, SEBI & OFAC	["Interpol Red Notices", "PEP Registry Scan", "SEBI / CBI Blacklists"]	passport	["passport", "pan"]
10	criminal-court-record-check	Criminal Court Record Check	299.00	AI search across 20,000+ district, session, High Courts, and Supreme Court filings.	t	legal	Criminal & Legal	⚡ Same Day	⚖️	20,000+ Courts	e-Courts & District Registries	["District & Sessions Scan", "High Court Appeals", "CNR Number Query"]	aadhaar	["aadhaar", "pan", "voter_id"]
11	credit-history-check	Credit History Check	299.00	Comprehensive financial credit score evaluation, liability profile, and repayment history.	t	health	Drug & Health	⚡  2 Mins	📊	Credit Bureau	Authorized National Credit Bureaus	["Credit Score Rating Band", "36-Month Repayment Track", "Active Liability Exposure"]	pan	["pan"]
\.


--
-- TOC entry 5450 (class 0 OID 27420)
-- Dependencies: 246
-- Data for Name: companies; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.companies (id, code, name, status, created_at) FROM stdin;
1	rbac-test-company	RBAC Test Company	active	2026-11-30 16:10:32.466812+05:30
3	qa-onboarding-company	QA Onboarding Company	active	2026-12-18 12:53:56.221178+05:30
\.


--
-- TOC entry 5451 (class 0 OID 27435)
-- Dependencies: 247
-- Data for Name: company_memberships; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.company_memberships (company_id, user_id, role, status) FROM stdin;
1	3	operator	active
1	4	onboarding_user	active
3	14	operator	active
3	15	onboarding_user	active
\.


--
-- TOC entry 5443 (class 0 OID 18987)
-- Dependencies: 239
-- Data for Name: documents; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.documents (id, user_id, request_id, doc_type, file_path, ocr_text, ocr_data, status, uploaded_at) FROM stdin;
1	4	3	aadhaar	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "House C-32 near metro 203001", "docType": "aadhaar", "fullName": "Shivam Shukla", "idNumber": "3932 3537 1858", "confidence": 95, "validUntil": "", "guardianName": "Aman"}	uploaded	2026-11-21 19:58:39.929545+05:30
2	4	4	aadhaar	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "house c-45 near 203001", "docType": "aadhaar", "fullName": "Shivam Shukla", "idNumber": "3932 3537 1858", "confidence": 95, "validUntil": "", "guardianName": "aman"}	uploaded	2026-11-21 21:01:12.456068+05:30
3	4	5	aadhaar	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "New house 32 near 203001", "docType": "aadhaar", "fullName": "Shivam Shukla", "idNumber": "3932 3537 1858", "confidence": 95, "validUntil": "", "guardianName": "Nova"}	uploaded	2026-11-23 12:17:03.04034+05:30
4	4	6	aadhaar	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "new House 45 near 203001", "docType": "aadhaar", "fullName": "Shivam Shukla", "idNumber": "3932 3537 1858", "confidence": 95, "validUntil": "", "guardianName": "Sunny"}	uploaded	2026-11-23 12:23:28.563941+05:30
5	4	7	aadhaar	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "new house 78 sunny 203001", "docType": "aadhaar", "fullName": "Shivam Shukla", "idNumber": "3932 3537 1858", "confidence": 95, "validUntil": "", "guardianName": "aman"}	uploaded	2026-11-23 12:32:18.467338+05:30
6	5	8	aadhaar	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "sunny near 203001", "docType": "aadhaar", "fullName": "Shivam Shukla", "idNumber": "3932 3537 1858", "confidence": 95, "validUntil": "", "guardianName": "aman"}	uploaded	2026-11-23 17:41:35.311941+05:30
88	5	58	aadhaar	\N	\N	{"dob": "12/12/2001", "gender": "Male", "address": "Aman 23 near 203001", "docType": "aadhaar", "fullName": "Sunny kumar", "idNumber": "2521 7694 7030", "confidence": 60, "validUntil": "", "guardianName": "Nanak", "vendorConsent": false, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-11-25 17:43:05.29691+05:30
91	5	61	pan	\N	\N	{"dob": "12/12/2001", "gender": "Male", "address": "", "docType": "pan", "fullName": "Aditya Raghav", "idNumber": "JSDHG2345Q", "confidence": 0, "validUntil": "", "guardianName": "Aman", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-11-26 13:49:06.834684+05:30
97	5	70	aadhaar	\N	\N	{"dob": "12/12/2001", "gender": "Male", "address": "kashiram Aawas Tanda-2 Bulandshahr 203001", "docType": "aadhaar", "fullName": "Sunny Kumar", "idNumber": "2521 7694 7030", "confidence": 60, "validUntil": "", "guardianName": "Nanak Chand", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-11-27 10:07:25.829544+05:30
12	5	18	aadhaar	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "new house 32 near 203001", "docType": "aadhaar", "fullName": "Shivam Shukla", "idNumber": "3932 3537 1858", "confidence": 95, "validUntil": "", "guardianName": "Aman", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": true}	uploaded	2026-11-24 14:54:10.976948+05:30
13	5	18	aadhaar	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "new house 32 near 203001", "docType": "aadhaar", "fullName": "Shivam Shukla", "idNumber": "3932 3537 1858", "confidence": 95, "validUntil": "", "guardianName": "Aman", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": true}	uploaded	2026-11-24 14:54:16.713908+05:30
14	5	18	pan	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "New house 56 near 203001", "docType": "pan", "fullName": "Raters Se Sanjay Kumar Shukla Te", "idNumber": "RBHPS5093E", "confidence": 99.6, "validUntil": "", "guardianName": "RATERS Se\\nSANJAY KUMAR SHUKLA", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-11-24 14:54:54.322118+05:30
15	5	18	pan	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "New house 56 near 203001", "docType": "pan", "fullName": "Raters Se Sanjay Kumar Shukla Te", "idNumber": "RBHPS5093E", "confidence": 99.6, "validUntil": "", "guardianName": "RATERS Se\\nSANJAY KUMAR SHUKLA", "vendorConsent": true, "screeningConsent": true, "verificationMobile": "7457098366", "additionalProviderConsent": true}	uploaded	2026-11-24 14:55:28.127472+05:30
16	5	18	pan	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "New house 56 near 203001", "docType": "pan", "fullName": "Raters Se Sanjay Kumar Shukla Te", "idNumber": "RBHPS5093E", "confidence": 99.6, "validUntil": "", "guardianName": "RATERS Se\\nSANJAY KUMAR SHUKLA", "vendorConsent": true, "screeningConsent": true, "verificationMobile": "7457098366", "additionalProviderConsent": true}	uploaded	2026-11-24 14:55:40.654878+05:30
17	5	18	pan	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "New house 56 near 203001", "docType": "pan", "fullName": "Raters Se Sanjay Kumar Shukla Te", "idNumber": "RBHPS5093E", "confidence": 99.6, "validUntil": "", "guardianName": "RATERS Se\\nSANJAY KUMAR SHUKLA", "vendorConsent": true, "screeningConsent": true, "verificationMobile": "7457098366", "additionalProviderConsent": true}	uploaded	2026-11-24 14:56:01.548472+05:30
21	5	20	aadhaar	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "new house 32 203001", "docType": "aadhaar", "fullName": "Shivam Shukla", "idNumber": "3932 3537 1858", "confidence": 95, "validUntil": "", "guardianName": "aman", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": true}	uploaded	2026-11-24 15:02:18.292161+05:30
22	5	20	pan	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "new 45 near 203001", "docType": "pan", "fullName": "Raters Se Sanjay Kumar Shukla Te", "idNumber": "RBHPS5093E", "confidence": 99.6, "validUntil": "", "guardianName": "RATERS Se\\nSANJAY KUMAR SHUKLA", "vendorConsent": true, "screeningConsent": true, "verificationMobile": "7457098366", "additionalProviderConsent": true}	uploaded	2026-11-24 15:03:14.245641+05:30
23	5	21	aadhaar	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "House 23 near 203001", "docType": "aadhaar", "fullName": "Shivam Shukla", "idNumber": "3932 3537 1858", "confidence": 95, "validUntil": "", "guardianName": "Aman", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": true}	uploaded	2026-11-24 15:10:40.467203+05:30
24	5	22	aadhaar	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "Neear 45 aman 203001", "docType": "aadhaar", "fullName": "Shivam Shukla", "idNumber": "3932 3537 1858", "confidence": 95, "validUntil": "", "guardianName": "RATERS Se\\nSANJAY KUMAR SHUKLA", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": true}	uploaded	2026-11-24 15:12:39.388671+05:30
25	5	22	pan	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "near 36 aman 203001", "docType": "pan", "fullName": "Raters Se Sanjay Kumar Shukla Te", "idNumber": "RBHPS5093E", "confidence": 99.6, "validUntil": "", "guardianName": "RATERS Se\\nSANJAY KUMAR SHUKLA", "vendorConsent": true, "screeningConsent": true, "verificationMobile": "7457098776", "additionalProviderConsent": true}	uploaded	2026-11-24 15:13:27.450898+05:30
26	5	23	pan	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "new aman 43 near 203001", "docType": "pan", "fullName": "Raters Se Sanjay Kumar Shukla Te", "idNumber": "RBHPS5093E", "confidence": 99.6, "validUntil": "", "guardianName": "RATERS Se\\nSANJAY KUMAR SHUKLA", "vendorConsent": false, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-11-24 16:08:04.105983+05:30
89	5	59	pan	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "New gandhi 23 aman 203001", "docType": "pan", "fullName": "Shivam Shukla", "idNumber": "JHDKS8976S", "confidence": 55, "validUntil": "", "guardianName": "Mahesh", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-11-26 13:04:41.436033+05:30
98	5	70	aadhaar	\N	\N	{"dob": "12/12/2001", "gender": "Male", "address": "Kashiram Awas tanda -2 bulandshahr 203001", "docType": "aadhaar", "fullName": "Sunny Kumar", "idNumber": "2521 7694 7030", "confidence": 60, "validUntil": "", "guardianName": "Nanak Chand", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-11-27 10:14:19.682401+05:30
100	5	70	aadhaar	\N	\N	{"dob": "12/12/2001", "gender": "Male", "address": "kashiram aawas tanda-2 bulandshahr 203001", "docType": "aadhaar", "fullName": "Sunny kumar", "idNumber": "2521 7694 7030", "confidence": 60, "validUntil": "", "guardianName": "Nanak Chand", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-11-27 10:25:41.838833+05:30
102	5	78	aadhaar	\N	\N	{"dob": "12/12/2001", "gender": "Male", "address": "Kashiram Awas Tanda-2 Bulandshahr 203001", "docType": "aadhaar", "fullName": "Sunny Kumar", "idNumber": "2521 7694 7030", "confidence": 60, "validUntil": "", "guardianName": "Nanak Chand", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-11-27 14:33:26.347161+05:30
103	5	90	aadhaar	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "House NO C- 32 Bulandshahr 230201", "docType": "aadhaar", "fullName": "Shivam Shukla", "idNumber": "3932 3537 1858", "confidence": 95, "validUntil": "", "guardianName": "S V Shukla", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-12-14 17:27:56.89284+05:30
104	5	102	driving_license	\N	\N	{"dob": "11/08/1977", "gender": "Male", "address": "", "docType": "driving_license", "fullName": "Bharat Sinha", "idNumber": "UP1420120027881", "confidence": 55, "validUntil": "10/08/2027", "guardianName": "", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-12-16 14:54:25.889395+05:30
106	5	104	driving_license	\N	\N	{"dob": "11/08/1977", "gender": "Male", "address": "", "docType": "driving_license", "fullName": "Bharat Sinha", "idNumber": "UP1420130027881", "confidence": 55, "validUntil": "10/08/2027", "guardianName": "", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-12-16 20:45:00.836375+05:30
108	5	106	aadhaar	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "House no C 32 203001", "docType": "aadhaar", "fullName": "Shivam Shukla", "idNumber": "3932 3537 1858", "confidence": 95, "validUntil": "", "guardianName": "", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-12-17 10:32:06.52194+05:30
110	5	112	pan	\N	\N	{"dob": "12/12/2001", "gender": "Male", "address": "", "docType": "pan", "fullName": "SUNNY KUMAR", "idNumber": "JFDPK7836D", "confidence": 40, "validUntil": "", "guardianName": "NANAK CHAND", "vendorConsent": false, "screeningConsent": false, "verificationMobile": "7457098366", "additionalProviderConsent": true}	uploaded	2026-12-17 11:53:10.610616+05:30
112	5	120	pan	\N	\N	{"dob": "07/02/1991", "gender": "Male", "address": "", "docType": "pan", "fullName": "Rakesh Panday", "idNumber": "BVIPP0525K", "confidence": 40, "validUntil": "", "guardianName": "BIDHUR PRAKESH PANDEY", "vendorConsent": false, "screeningConsent": false, "verificationMobile": "8447346429", "additionalProviderConsent": true}	uploaded	2026-12-17 15:36:37.911178+05:30
114	5	122	aadhaar	\N	\N	{"dob": "12/12/2001", "gender": "Male", "address": "House no C 32 203001", "docType": "aadhaar", "fullName": "Sunny kumar", "idNumber": "252176947030", "confidence": 95, "validUntil": "", "guardianName": "Nanak Chand", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-12-18 10:49:18.54276+05:30
116	5	126	aadhaar	uploads\\5\\125b0deb-e21e-41be-9c5b-b1b03c53fc09.face	\N	{"dob": "12/12/2001", "gender": "Male", "address": "House no C -32 203001", "docType": "aadhaar", "fullName": "Sunny kumar", "idNumber": "2521 7694 7030", "confidence": 60, "validUntil": "", "guardianName": "Nanak Chand", "vendorConsent": false, "screeningConsent": false, "additionalProviderConsent": true}	uploaded	2026-12-21 12:00:17.912952+05:30
118	5	128	aadhaar	uploads\\5\\7797c434-67af-431f-a69d-1df69c72bc14.face	\N	{"dob": "12/12/2001", "gender": "Male", "address": "House no C-32 203001", "docType": "aadhaar", "fullName": "Sunny Kumar", "idNumber": "2521 7694 7030", "confidence": 60, "validUntil": "", "guardianName": "Nanak Chand", "vendorConsent": false, "screeningConsent": false, "additionalProviderConsent": true}	uploaded	2026-12-21 12:11:27.398982+05:30
120	5	130	aadhaar	uploads\\5\\83ef43ee-f4fa-4be8-a634-9f3e861fc105.face	\N	{"dob": "12/12/2001", "gender": "Male", "address": "House no C-32 203001", "docType": "aadhaar", "fullName": "Sunny kumar", "idNumber": "2521 7694 7030", "confidence": 60, "validUntil": "", "guardianName": "Nanak Chand", "vendorConsent": false, "screeningConsent": false, "additionalProviderConsent": true}	uploaded	2026-12-21 12:23:23.076935+05:30
122	5	132	aadhaar	\N	\N	{"dob": "12/12/2001", "gender": "Male", "address": "House no c -32 203001", "docType": "aadhaar", "fullName": "Sunny Kumar", "idNumber": "2521 7694 7030", "confidence": 60, "validUntil": "", "guardianName": "Nanak Chand", "vendorConsent": false, "screeningConsent": false, "additionalProviderConsent": true}	uploaded	2026-12-21 12:54:04.346167+05:30
124	5	134	aadhaar	\N	\N	{"dob": "12/12/2001", "gender": "Male", "address": "house no 32 203001", "docType": "aadhaar", "fullName": "Sunny kumar", "idNumber": "2521 7694 7030", "confidence": 60, "validUntil": "", "guardianName": "nanak Chad", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-12-21 15:28:37.831052+05:30
54	5	24	aadhaar	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "Aman 23 near 203001", "docType": "aadhaar", "fullName": "Shivam Shukla", "idNumber": "3932 3537 1858", "confidence": 95, "validUntil": "", "guardianName": "", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": true}	uploaded	2026-11-25 11:56:54.115552+05:30
90	5	60	pan	\N	\N	{"dob": "12/12/2001", "gender": "Male", "address": "Sunny 23 new 203001", "docType": "pan", "fullName": "Hid Reece", "idNumber": "RBHPS5093E", "confidence": 80, "validUntil": "", "guardianName": "Hid REECE", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-11-26 13:22:07.474178+05:30
93	5	63	pan	\N	\N	{"dob": "12/11/2008", "gender": "Male", "address": "", "docType": "pan", "fullName": "Shivam Shukla", "idNumber": "RBHPS5093E", "confidence": 40, "validUntil": "", "guardianName": "Aman", "vendorConsent": false, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-11-26 16:15:00.263779+05:30
96	5	69	aadhaar	\N	\N	{"dob": "12/12/2001", "gender": "Male", "address": "kashiram aawas tanda -2 bulandshahr 203001", "docType": "aadhaar", "fullName": "Sunny kumar", "idNumber": "2521 7694 7030", "confidence": 60, "validUntil": "", "guardianName": "Nanak Chand", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-11-27 10:04:11.063544+05:30
99	5	70	aadhaar	\N	\N	{"dob": "12/12/2001", "gender": "Male", "address": "kashiram Awas tanda-2 bulandshahr 203001", "docType": "aadhaar", "fullName": "Sunny Kumar", "idNumber": "2521 7694 7030", "confidence": 60, "validUntil": "", "guardianName": "Nanak Chand", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-11-27 10:21:29.779734+05:30
101	5	70	aadhaar	\N	\N	{"dob": "12/12/2001", "gender": "Male", "address": "Kashiram Awas Tanda-2 Bulandshahr 203001", "docType": "aadhaar", "fullName": "Sunny kumar", "idNumber": "2521 7694 7030", "confidence": 60, "validUntil": "", "guardianName": "nanak Chand", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-11-27 10:29:12.417039+05:30
105	5	103	driving_license	\N	\N	{"dob": "11/08/1977", "gender": "Male", "address": "", "docType": "driving_license", "fullName": "Bharat Sinha", "idNumber": "UP1420130027881", "confidence": 55, "validUntil": "10/08/2027", "guardianName": "", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-12-16 17:16:56.866731+05:30
107	5	105	aadhaar	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "House no C 32 203001", "docType": "aadhaar", "fullName": "Shivam Shukla", "idNumber": "3932 3537 1858", "confidence": 95, "validUntil": "", "guardianName": "", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-12-16 21:01:06.552353+05:30
109	5	111	pan	\N	\N	{"dob": "12/12/2001", "gender": "Male", "address": "", "docType": "pan", "fullName": "SUNNY KUMAR", "idNumber": "JFDPK7836D", "confidence": 40, "validUntil": "", "guardianName": "NANAk CHAND", "vendorConsent": false, "screeningConsent": false, "verificationMobile": "7457098366", "additionalProviderConsent": true}	uploaded	2026-12-17 11:47:34.306169+05:30
111	5	113	pan	\N	\N	{"dob": "25/02/1998", "gender": "Male", "address": "", "docType": "pan", "fullName": "PRANAV KUMAR", "idNumber": "HPYPK5604G", "confidence": 40, "validUntil": "", "guardianName": "VISHWANATH TRIPATHI", "vendorConsent": false, "screeningConsent": false, "verificationMobile": "9887188937", "additionalProviderConsent": true}	uploaded	2026-12-17 12:07:53.8098+05:30
71	5	24	aadhaar	\N	\N	{"dob": "12/12/2001", "gender": "Male", "address": "New 56 near 203001", "docType": "aadhaar", "fullName": "Sunny kumar", "idNumber": "2521 7694 7030", "confidence": 60, "validUntil": "", "guardianName": "Nanak", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": true}	uploaded	2026-11-25 12:34:14.313782+05:30
72	5	24	driving_license	\N	\N	{"dob": "14/05/2001", "gender": "Male", "address": "new 23 address 203001", "docType": "driving_license", "fullName": "Nivrutti Bodake ", "idNumber": "MH12-20010149313", "confidence": 85, "validUntil": "25/03/2027", "guardianName": "AMan", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-11-25 12:51:07.958545+05:30
73	5	24	pan	\N	\N	{"dob": "14/05/2001", "gender": "Male", "address": "aman 21 suny 203001", "docType": "pan", "fullName": "Srl Dre", "idNumber": "JKJHK7655D", "confidence": 55, "validUntil": "", "guardianName": "Sunny", "vendorConsent": false, "screeningConsent": false, "additionalProviderConsent": true}	uploaded	2026-11-25 12:53:04.058555+05:30
113	5	121	pan	\N	\N	{"dob": "07/02/1991", "gender": "Male", "address": "", "docType": "pan", "fullName": "RAKESH PANDEY", "idNumber": "BVIPP0525K", "confidence": 40, "validUntil": "", "guardianName": "BIDHUR PRAKESH PANDEY", "vendorConsent": false, "screeningConsent": false, "verificationMobile": "8447346429", "additionalProviderConsent": true}	uploaded	2026-12-17 15:40:39.825043+05:30
115	5	125	aadhaar	\N	\N	{"dob": "07/06/2003", "gender": "Male", "address": "House no C-32 203001", "docType": "aadhaar", "fullName": "Dikshant kumar singh", "idNumber": "860411168143", "confidence": 95, "validUntil": "", "guardianName": "Dharmendra kumar", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-12-19 10:30:34.769986+05:30
117	5	127	aadhaar	uploads\\5\\bcafd746-1367-464a-96cd-07f60d9bd940.face	\N	{"dob": "12/12/2001", "gender": "Male", "address": "House No C-32 203001", "docType": "aadhaar", "fullName": "Sunny kumar", "idNumber": "2521 7694 7030", "confidence": 60, "validUntil": "", "guardianName": "Nanak Chand", "vendorConsent": false, "screeningConsent": false, "additionalProviderConsent": true}	uploaded	2026-12-21 12:04:43.449699+05:30
119	5	129	aadhaar	uploads\\5\\c712cfb8-7a87-4c14-8305-9b784e2b2e59.face	\N	{"dob": "12/12/2001", "gender": "Male", "address": "House No c-32 203001", "docType": "aadhaar", "fullName": "Sunny kumar", "idNumber": "2521 7694 7030", "confidence": 60, "validUntil": "", "guardianName": "Nanak Chand", "vendorConsent": false, "screeningConsent": false, "additionalProviderConsent": true}	uploaded	2026-12-21 12:16:57.930085+05:30
121	5	131	aadhaar	\N	\N	{"dob": "12/12/2001", "gender": "Male", "address": "House no c-32 203001", "docType": "aadhaar", "fullName": "Sunny kumar", "idNumber": "2521 7694 7030", "confidence": 60, "validUntil": "", "guardianName": "Nanak Chand", "vendorConsent": false, "screeningConsent": false, "additionalProviderConsent": true}	uploaded	2026-12-21 12:26:56.887651+05:30
123	5	133	aadhaar	\N	\N	{"dob": "12/12/2001", "gender": "Male", "address": "House no 32 203001", "docType": "aadhaar", "fullName": "Sunny kumar", "idNumber": "2521 7694 7030", "confidence": 60, "validUntil": "", "guardianName": "Nanak Chand", "vendorConsent": false, "screeningConsent": false, "additionalProviderConsent": true}	uploaded	2026-12-21 13:16:05.025867+05:30
125	5	135	aadhaar	\N	\N	{"dob": "12/12/2001", "gender": "Male", "address": "House no c-32 203001", "docType": "aadhaar", "fullName": "Sunny kumar", "idNumber": "2521 7694 7030", "confidence": 60, "validUntil": "", "guardianName": "Nanak Chand", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-12-21 16:58:03.724089+05:30
126	5	136	aadhaar	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "House no C 32 203001", "docType": "aadhaar", "fullName": "Shivam Shukla", "idNumber": "3932 3537 1858", "confidence": 95, "validUntil": "", "guardianName": "", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-12-22 11:53:58.586217+05:30
127	5	138	aadhaar	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "House No C-32 203001", "docType": "aadhaar", "fullName": "Shivam Shukla", "idNumber": "3932 3537 1858", "confidence": 95, "validUntil": "", "guardianName": "", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-12-22 12:21:39.618219+05:30
128	5	139	aadhaar	\N	\N	{"dob": "02/10/2004", "gender": "Male", "address": "House 32 203001", "docType": "aadhaar", "fullName": "Shivam Shukla", "idNumber": "3932 3537 1858", "confidence": 95, "validUntil": "", "guardianName": "Sanjay Shukla", "vendorConsent": true, "screeningConsent": false, "additionalProviderConsent": false}	uploaded	2026-12-22 12:25:39.838994+05:30
\.


--
-- TOC entry 5476 (class 0 OID 31880)
-- Dependencies: 273
-- Data for Name: hr_catalog_grants; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.hr_catalog_grants (company_id, operator_id, items) FROM stdin;
3	14	[{"code": "aadhar-check", "type": "check"}]
\.


--
-- TOC entry 5447 (class 0 OID 19050)
-- Dependencies: 243
-- Data for Name: inquiries; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.inquiries (id, reference_no, first_name, last_name, email, phone, message, status, created_at) FROM stdin;
3	INQ-2c23f5cb-be6c-44dc-931c-77de9f8bfeed	Sunny	Kumar	amansunny865@gmail.com	8765454564	New tell	new	2026-11-24 13:13:20.080304+05:30
4	INQ-356428c2-4ac4-4754-a1b9-7f6b4ca93f84	Sunny	kumar	amansunny865@gmail.com	7687687687	12ka 4 new	new	2026-11-24 13:25:23.018532+05:30
6	INQ-2d492b0d-b914-4c6b-a287-5e7dc8dea037	Aman	Sunny	aman888.12@gmail.com	7672671131	New can Tell	new	2026-11-25 17:40:34.814267+05:30
7	INQ-28e3b785-53a8-4c9b-bd24-769498438a5d	aman	Sunny	amansunny865@gmail.com	7457098366	Chatbot callback request for Office Boy & Workplace Staff Pack. Checks: Criminal Court Record Check	new	2026-12-15 12:39:01.457504+05:30
\.


--
-- TOC entry 5480 (class 0 OID 31949)
-- Dependencies: 277
-- Data for Name: invoice_counters; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.invoice_counters (financial_year, last_number) FROM stdin;
2026-27	7
\.


--
-- TOC entry 5482 (class 0 OID 31958)
-- Dependencies: 279
-- Data for Name: invoices; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.invoices (id, order_id, user_id, invoice_no, financial_year, issued_at, subtotal, discount, taxable_value, tax_pct, tax_amount, total, currency, seller_name, seller_gstin, seller_address, seller_state, buyer_name, buyer_email, buyer_gstin, buyer_state, line_items, payment_ref, payment_mode) FROM stdin;
1	134	5	WV/2026-27/0001	2026-27	2026-12-21 16:56:16.235399+05:30	299.00	0.00	299.00	18.00	53.82	352.82	INR	Walsons Verify Private Limited	\N	\N	\N	WaltosVoiceAgent	waltosvoiceagent@gmail.com	\N	\N	[{"qty": 1, "name": "Aadhar Check", "slug": "aadhar-check", "price": 299, "description": "UIDAI registry validation"}]	pay_UEgD02vpxy6xIf	test
2	133	5	WV/2026-27/0002	2026-27	2026-12-22 10:18:05.111552+05:30	760.17	114.41	645.76	18.00	116.24	762.00	INR	Walsons Verify Private Limited	\N	\N	\N	WaltosVoiceAgent	waltosvoiceagent@gmail.com	\N	\N	[{"qty": 1, "name": "Credit History Check", "slug": "credit-history-check", "price": 253.39, "description": "Credit bureau history check"}, {"qty": 1, "name": "Aadhar Check", "slug": "aadhar-check", "price": 253.39, "description": "UIDAI registry validation"}, {"qty": 1, "name": "Driving License Check", "slug": "driving-license-check", "price": 253.39, "description": "Parivahan Sarathi licence authenticity check"}]	pay_UEecPBRjrT8MPZ	test
3	132	5	WV/2026-27/0003	2026-27	2026-12-22 11:07:03.75912+05:30	253.39	0.00	253.39	18.00	45.61	299.00	INR	Walsons Verify Private Limited	\N	\N	\N	WaltosVoiceAgent	waltosvoiceagent@gmail.com	\N	\N	[{"qty": 1, "name": "Criminal Court Record Check", "slug": "criminal-court-record-check", "price": 253.39, "description": "Judicial docket and court record screening"}]	pay_UEcPQDGRcrlZXt	test
4	135	5	WV/2026-27/0004	2026-27	2026-12-22 11:52:59.1325+05:30	299.00	0.00	299.00	18.00	53.82	352.82	INR	Walsons Verify Private Limited	\N	\N	\N	WaltosVoiceAgent	waltosvoiceagent@gmail.com	\N	\N	[{"qty": 1, "name": "Aadhar Check", "slug": "aadhar-check", "price": 299, "description": "UIDAI registry validation"}]	pay_UEzZlYZxAzgMLr	test
5	136	5	WV/2026-27/0005	2026-27	2026-12-22 12:18:34.243021+05:30	299.00	0.00	299.00	18.00	53.82	352.82	INR	Walsons Verify Private Limited	\N	\N	\N	WaltosVoiceAgent	waltosvoiceagent@gmail.com	\N	\N	[{"qty": 1, "name": "Aadhar Check", "slug": "aadhar-check", "price": 299, "description": "UIDAI registry validation"}]	pay_UF00nRTeJzL0x3	test
6	137	5	WV/2026-27/0006	2026-27	2026-12-22 12:20:37.633972+05:30	598.00	0.00	598.00	18.00	107.64	705.64	INR	Walsons Verify Private Limited	\N	\N	\N	WaltosVoiceAgent	waltosvoiceagent@gmail.com	\N	\N	[{"qty": 1, "name": "Aadhar Check", "slug": "aadhar-check", "price": 299, "description": "UIDAI registry validation"}, {"qty": 1, "name": "Credit History Check", "slug": "credit-history-check", "price": 299, "description": "Credit bureau history check"}]	pay_UF02xsOPxGTB1q	test
7	138	5	WV/2026-27/0007	2026-27	2026-12-22 12:25:01.940424+05:30	299.00	0.00	299.00	18.00	53.82	352.82	INR	Walsons Verify Private Limited	\N	\N	\N	WaltosVoiceAgent	waltosvoiceagent@gmail.com	\N	\N	[{"qty": 1, "name": "Aadhar Check", "slug": "aadhar-check", "price": 299, "description": "UIDAI registry validation"}]	pay_UF07cPR3BCDQ1K	test
\.


--
-- TOC entry 5471 (class 0 OID 28846)
-- Dependencies: 267
-- Data for Name: onboarding_assignments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.onboarding_assignments (id, company_id, workflow_id, workflow_version_id, user_id, assigned_by, assigned_at, status) FROM stdin;
1	1	1	1	4	3	2026-11-30 16:57:16.009237+05:30	active
3	3	3	3	15	14	2026-12-18 14:17:29.561218+05:30	active
\.


--
-- TOC entry 5478 (class 0 OID 31894)
-- Dependencies: 275
-- Data for Name: onboarding_email_assignments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.onboarding_email_assignments (id, company_id, workflow_version_id, assigned_by, email, created_at, assignment_id, cancelled_at) FROM stdin;
2	3	3	14	amansunny866@gmail.com	2026-12-18 14:13:22.221952+05:30	3	\N
\.


--
-- TOC entry 5456 (class 0 OID 27503)
-- Dependencies: 252
-- Data for Name: onboarding_invitations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.onboarding_invitations (id, company_id, email, token_hash, expires_at, accepted_by, accepted_at, revoked_at) FROM stdin;
1	1	dikshant.kumar@securitas-india.com	c3b2dba3d1aef65bf8037f2fe5a98b0003ca31678366386171e8383550aa99c5	2026-12-19 17:29:40.916772+05:30	\N	\N	\N
2	1	dikshant.singh@securitas-india.com	7b4b7f437383c87af8c39a041e3ba2aa3117d5c3eef38d6c97f21b6101cd448a	2026-12-19 17:48:24.756703+05:30	\N	\N	\N
3	1	anuj.thakur@securitas-india.com	9acbf9f91448ce882e9a259abc018a10b654d67429e765b39477711a5bc80a60	2026-12-20 12:23:04.610986+05:30	\N	\N	\N
\.


--
-- TOC entry 5472 (class 0 OID 28881)
-- Dependencies: 268
-- Data for Name: onboarding_step_progress; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.onboarding_step_progress (assignment_id, workflow_version_id, "position", status, updated_at, verification_request_id) FROM stdin;
1	1	1	submitted	2026-11-30 17:00:10.151642+05:30	80
3	3	1	submitted	2026-12-18 14:20:13.776539+05:30	124
\.


--
-- TOC entry 5469 (class 0 OID 28828)
-- Dependencies: 265
-- Data for Name: onboarding_workflow_steps; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.onboarding_workflow_steps (workflow_version_id, "position", item_type, item_code, required) FROM stdin;
1	1	check	aadhar-check	t
3	1	check	aadhar-check	t
\.


--
-- TOC entry 5468 (class 0 OID 28794)
-- Dependencies: 264
-- Data for Name: onboarding_workflow_versions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.onboarding_workflow_versions (id, workflow_id, version, name, mode, status, price_book_id, created_by, created_at) FROM stdin;
1	1	1	Aadhaar Onboarding	strict	published	1	3	2026-11-30 16:34:04.701266+05:30
3	3	1	QA Aadhaar Onboarding	strict	published	7	14	2026-12-18 14:11:31.878035+05:30
\.


--
-- TOC entry 5466 (class 0 OID 28775)
-- Dependencies: 262
-- Data for Name: onboarding_workflows; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.onboarding_workflows (id, company_id, code) FROM stdin;
1	1	aadhaar-onboarding
3	3	qa-aadhaar-onboarding
\.


--
-- TOC entry 5437 (class 0 OID 18919)
-- Dependencies: 233
-- Data for Name: order_items; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.order_items (id, order_id, service_id, name, price, check_slug) FROM stdin;
1	1	\N	Identity Check	299.00	identity-check
2	2	\N	Identity Check	299.00	identity-check
3	3	\N	Identity Check	299.00	identity-check
4	4	\N	Address Proof Check	299.00	address-proof-check
5	5	\N	Aadhar Check	299.00	aadhar-check
6	6	\N	Address Proof Check	299.00	address-proof-check
7	7	\N	Digital Address Verification	299.00	digital-address-verification
8	8	\N	Identity Check	299.00	identity-check
9	9	\N	Aadhar Check	299.00	aadhar-check
13	17	\N	Aadhar Check	299.00	aadhar-check
14	17	\N	Pan Card Check	299.00	pan-card-check
15	19	\N	Aadhar Check	299.00	aadhar-check
16	19	\N	Pan Card Check	299.00	pan-card-check
17	20	\N	Aadhar Check	299.00	aadhar-check
18	20	\N	Pan Card Check	299.00	pan-card-check
19	21	\N	Aadhar Check	299.00	aadhar-check
20	21	\N	Pan Card Check	299.00	pan-card-check
21	22	\N	Pan Card Check	299.00	pan-card-check
22	23	\N	Driving License Check	299.00	driving-license-check
23	23	\N	Criminal Court Record Check	299.00	criminal-court-record-check
24	23	\N	Aadhar Check	299.00	aadhar-check
64	57	\N	Aadhar Check	299.00	aadhar-check
65	58	\N	Pan Card Check	299.00	pan-card-check
66	59	\N	Pan Card Check	299.00	pan-card-check
67	60	\N	Pan Card Check	299.00	pan-card-check
68	62	\N	GST Check- Through PAN	299.00	gst-through-pan-check
71	64	\N	DIN Check- Through PAN	0.00	din-through-pan-check
74	67	\N	Aadhar Check	0.00	aadhar-check
75	68	\N	Aadhar Check	0.00	aadhar-check
76	69	\N	Aadhar Check	0.00	aadhar-check
77	70	\N	Aadhar Check	0.00	aadhar-check
78	71	\N	Voter ID Check	0.00	voter-id-check
79	72	\N	Criminal Court Record Check	0.00	criminal-court-record-check
80	73	\N	Global Database Check	0.00	global-database-check
81	74	\N	Global Database Check	0.00	global-database-check
82	75	\N	DIN Check- Through PAN	0.00	din-through-pan-check
83	76	\N	Credit History Check	0.00	credit-history-check
84	77	\N	Aadhar Check	0.00	aadhar-check
85	78	\N	Employment Check	0.00	employment-check
86	78	\N	Credit History Check	0.00	credit-history-check
87	79	\N	Aadhar Check	0.00	aadhar-check
88	80	\N	Aadhar Check	0.00	aadhar-check
89	80	\N	Criminal Court Record Check	0.00	criminal-court-record-check
90	81	\N	Video Liveness Check	0.00	video-liveness-check
91	82	\N	Video Liveness Check	0.00	video-liveness-check
92	83	\N	Video Liveness Check	0.00	video-liveness-check
93	84	\N	Video Liveness Check	0.00	video-liveness-check
94	85	\N	Video Liveness Check	0.00	video-liveness-check
95	86	\N	Video Liveness Check	0.00	video-liveness-check
96	87	\N	Video Liveness Check	0.00	video-liveness-check
97	88	\N	Video Liveness Check	0.00	video-liveness-check
98	89	\N	Aadhar Check	0.00	aadhar-check
99	90	\N	Aadhar Check	0.00	aadhar-check
100	90	\N	Pan Card Check	0.00	pan-card-check
101	91	\N	Video Liveness Check	0.00	video-liveness-check
102	92	\N	Video Liveness Check	0.00	video-liveness-check
103	93	\N	Video Liveness Check	0.00	video-liveness-check
104	94	\N	Video Liveness Check	0.00	video-liveness-check
105	95	\N	Video Liveness Check	0.00	video-liveness-check
106	96	\N	Video Liveness Check	0.00	video-liveness-check
107	97	\N	Video Liveness Check	0.00	video-liveness-check
108	98	\N	Video Liveness Check	0.00	video-liveness-check
109	99	\N	Video Liveness Check	0.00	video-liveness-check
110	100	\N	Video Liveness Check	0.00	video-liveness-check
111	101	\N	Driving License Check	0.00	driving-license-check
112	102	\N	Driving License Check	0.00	driving-license-check
113	103	\N	Driving License Check	0.00	driving-license-check
114	104	\N	Aadhar Check	0.00	aadhar-check
115	105	\N	Aadhar Check	0.00	aadhar-check
116	106	\N	Credit History Check	0.00	credit-history-check
117	107	\N	Credit History Check	0.00	credit-history-check
118	108	\N	Credit History Check	0.00	credit-history-check
119	109	\N	Credit History Check	0.00	credit-history-check
120	110	\N	Credit History Check	0.00	credit-history-check
121	111	\N	Credit History Check	0.00	credit-history-check
122	112	\N	Credit History Check	0.00	credit-history-check
123	113	\N	Video Liveness Check	0.00	video-liveness-check
124	114	\N	Video Liveness Check	0.00	video-liveness-check
125	115	\N	Video Liveness Check	0.00	video-liveness-check
126	116	\N	Video Liveness Check	0.00	video-liveness-check
127	117	\N	Video Liveness Check	0.00	video-liveness-check
128	118	\N	Video Liveness Check	0.00	video-liveness-check
129	119	\N	Credit History Check	0.00	credit-history-check
130	120	\N	Credit History Check	0.00	credit-history-check
131	121	\N	Aadhar Check	299.00	aadhar-check
133	123	\N	Aadhar Check	0.00	aadhar-check
134	124	\N	Aadhar Check	299.00	aadhar-check
135	125	\N	Face Match Check	299.00	face-match-check
136	126	\N	Face Match Check	299.00	face-match-check
137	127	\N	Face Match Check	299.00	face-match-check
138	128	\N	Face Match Check	299.00	face-match-check
139	129	\N	Face Match Check	299.00	face-match-check
140	130	\N	Criminal Court Record Check	299.00	criminal-court-record-check
141	131	\N	Criminal Court Record Check	299.00	criminal-court-record-check
142	132	\N	Criminal Court Record Check	299.00	criminal-court-record-check
143	133	\N	Credit History Check	299.00	credit-history-check
144	133	\N	Aadhar Check	299.00	aadhar-check
145	133	\N	Driving License Check	299.00	driving-license-check
146	134	\N	Aadhar Check	299.00	aadhar-check
147	135	\N	Aadhar Check	299.00	aadhar-check
148	136	\N	Aadhar Check	299.00	aadhar-check
149	137	\N	Aadhar Check	299.00	aadhar-check
150	137	\N	Credit History Check	299.00	credit-history-check
151	138	\N	Aadhar Check	299.00	aadhar-check
\.


--
-- TOC entry 5435 (class 0 OID 18902)
-- Dependencies: 231
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.orders (id, user_id, amount, currency, status, razorpay_order_id, razorpay_payment_id, razorpay_signature, created_at, paid_at, payment_mode, taxable_value, tax_pct, tax_amount, customer_gstin) FROM stdin;
1	2	299.00	INR	paid	order_U2qXw6dLLB7h9r	pay_U2qYhRs2h2khTA	f6e4582217060572459b3f5142cb051486387e3eadc42388911a7041bd0429c7	2026-11-21 19:14:47.554671+05:30	2026-11-21 19:15:48.499981+05:30	\N	\N	\N	\N	\N
2	4	299.00	INR	paid	order_U2r6duobkdJTLy	pay_U2r78jSCKz9dS9	c57873064c44c4ed9f504f08d6ba76c31708d8dea922265aa081361cd1c2e1ec	2026-11-21 19:47:38.839222+05:30	2026-11-21 19:48:23.511474+05:30	\N	\N	\N	\N	\N
3	4	299.00	INR	paid	order_U2rHACnKxxiUtI	pay_U2rHH92KddxnQv	7836c991a5fd36f664f5c7e1d13dfef2ec3af77ff7a70123e59a740f8a206220	2026-11-21 19:57:36.425841+05:30	2026-11-21 19:57:59.231784+05:30	\N	\N	\N	\N	\N
4	4	299.00	INR	paid	order_U2sKVfwCono0Jf	pay_U2sL62BFmOSjDf	7d7bf0f395b0e5404568d5c5f9f632a462881b513902822b56d7b4677d7a0d50	2026-11-21 20:59:28.095286+05:30	2026-11-21 21:00:18.030766+05:30	\N	\N	\N	\N	\N
5	4	299.00	INR	paid	order_U3WTI93CuryGar	pay_U3WTRoTjBTsbT6	f2ec85fff4060c0880d9d6260884941447d8b7a9c099b1d5f941350119314afc	2026-11-23 12:15:33.410914+05:30	2026-11-23 12:15:59.003018+05:30	\N	\N	\N	\N	\N
6	4	299.00	INR	paid	order_U3Wa0QHMGhYUlE	pay_U3WaDU4UpAhVu9	cf6ee37a566a73e160fcd59beb8016753ee9a01196176516481de64fd1dc99e5	2026-11-23 12:21:54.729841+05:30	2026-11-23 12:22:23.097737+05:30	\N	\N	\N	\N	\N
7	4	299.00	INR	paid	order_U3Wk53QBrtSd6Y	pay_U3WkAyl5xt8oVN	4b3be833d6a7dc4c3f8fdf5fd1c9b0d7593bb445bba4b8a47d6c7556926f6ea9	2026-11-23 12:31:26.94913+05:30	2026-11-23 12:31:49.687246+05:30	\N	\N	\N	\N	\N
8	5	299.00	INR	created	order_U3bltkScMjZ6AX	\N	\N	2026-11-23 17:26:38.081363+05:30	\N	\N	\N	\N	\N	\N
9	5	299.00	INR	paid	order_U3c0qUPOkT8QZX	pay_U3c0zLltceKFGa	1f5ca2187c8632e20eff30af9bbd70c528f37b5a49c15fc1544f5a1e1a31925b	2026-11-23 17:40:47.032783+05:30	2026-11-23 17:41:11.830213+05:30	\N	\N	\N	\N	\N
57	5	299.00	INR	paid	order_U4P6ESdzqrdPns	pay_U4P6M76OngLGdC	624bc9e049bc12cdba20bf8b6083d2035200567fff14d4476fad4cc9fbcd27c7	2026-11-25 17:41:49.880741+05:30	2026-11-25 17:42:13.284644+05:30	test	\N	\N	\N	\N
58	5	299.00	INR	paid	order_U4issh73CvO6lV	pay_U4it1LiuX0ZpyY	624ad82bdca8e55d4955f0b4e8e3b482d0b9867b0f695f5d4efbc183a35ae090	2026-11-26 13:03:02.881909+05:30	2026-11-26 13:03:27.430158+05:30	test	\N	\N	\N	\N
59	5	299.00	INR	paid	order_U4jA79RaEv3DTy	pay_U4jAEHBDFpyW1t	c85836934eb5cbf85b72477a6473b3fbc657b3b4acd2c260fd9042acfb264a90	2026-11-26 13:19:21.672405+05:30	2026-11-26 13:19:44.71364+05:30	test	\N	\N	\N	\N
60	5	299.00	INR	paid	order_U4jTgQQdRPSPwU	pay_U4jTpGYBIsu0wv	29840010e36939e37bab638bff6d2233aae706287c2cfb8345864e294e499914	2026-11-26 13:37:53.187404+05:30	2026-11-26 13:38:17.749003+05:30	test	\N	\N	\N	\N
62	5	299.00	INR	paid	order_U4m7OzgmIDgGSf	pay_U4m7YkDY9nCK3c	56dfba14394e90e35d89d761dce5e134b94c966f54314a9702af279896687e5a	2026-11-26 16:12:52.413465+05:30	2026-11-26 16:13:17.76833+05:30	test	\N	\N	\N	\N
64	5	0.00	INR	paid	\N	\N	\N	2026-11-26 17:16:11.784613+05:30	\N	mock	\N	\N	\N	\N
17	5	598.00	INR	paid	order_U3xgan2wnTgQDc	pay_U3xgjNJbRWYaLk	704dff60223960dbb1e5b16373c227bb9241d7d8fc7d1f3e6b95c97d57f221ed	2026-11-24 14:52:51.182288+05:30	2026-11-24 14:53:15.466704+05:30	test	\N	\N	\N	\N
19	5	598.00	INR	paid	order_U3xpLyPWdzyUxr	pay_U3xpTj3uNKjZYZ	a0454618105a8029961eea0433addd9922da32847c208d8faac8bc83f4a85855	2026-11-24 15:01:08.796897+05:30	2026-11-24 15:01:32.306359+05:30	test	\N	\N	\N	\N
67	5	0.00	INR	paid	\N	\N	\N	2026-11-26 18:59:06.116115+05:30	\N	mock	\N	\N	\N	\N
20	5	598.00	INR	paid	order_U3xxshpVtTMRRe	pay_U3xxzqddayvnvu	a9ae4133691f732b301aea82791bed7020eb7f4c81da572c5b361f204833d9dc	2026-11-24 15:09:13.184019+05:30	2026-11-24 15:09:36.335844+05:30	test	\N	\N	\N	\N
68	5	0.00	INR	paid	\N	\N	\N	2026-11-27 10:03:07.308444+05:30	\N	mock	\N	\N	\N	\N
21	5	598.00	INR	paid	order_U3y06PmKGLVVhw	pay_U3y0CCz7KbkMRD	c74147b545645f5e0a320c0888a70341888f6e2748d9b547795b7a7477ac8d3d	2026-11-24 15:11:19.318603+05:30	2026-11-24 15:11:41.083563+05:30	test	\N	\N	\N	\N
69	5	0.00	INR	paid	\N	\N	\N	2026-11-27 10:06:01.641203+05:30	\N	mock	\N	\N	\N	\N
22	5	299.00	INR	paid	order_U3yoccxIugv7GS	pay_U3yokSDBtEgbct	9a215e605e92b1a2999983820d3fe96d4b74a983a7ca7f4dfd2aa19393560779	2026-11-24 15:59:08.858941+05:30	2026-11-24 15:59:32.983633+05:30	test	\N	\N	\N	\N
70	5	0.00	INR	paid	\N	\N	\N	2026-11-27 10:36:43.044523+05:30	\N	mock	\N	\N	\N	\N
23	5	762.00	INR	paid	order_U40iAk1HzWziwv	pay_U40iIPPjTwEf9P	7d4207e82cf1988495242d795ad0f8eb8bad29aa955f1cdbcd521f94c916a574	2026-11-24 17:50:25.614134+05:30	2026-11-24 17:50:48.919357+05:30	test	\N	\N	\N	\N
71	5	0.00	INR	paid	\N	\N	\N	2026-11-27 11:11:15.865508+05:30	\N	mock	\N	\N	\N	\N
72	5	0.00	INR	paid	\N	\N	\N	2026-11-27 11:11:36.609647+05:30	\N	mock	\N	\N	\N	\N
73	5	0.00	INR	paid	\N	\N	\N	2026-11-27 11:56:32.621876+05:30	\N	mock	\N	\N	\N	\N
74	5	0.00	INR	paid	\N	\N	\N	2026-11-27 11:57:06.230613+05:30	\N	mock	\N	\N	\N	\N
75	5	0.00	INR	paid	\N	\N	\N	2026-11-27 11:58:55.792036+05:30	\N	mock	\N	\N	\N	\N
76	5	0.00	INR	paid	\N	\N	\N	2026-11-27 12:22:32.447192+05:30	\N	mock	\N	\N	\N	\N
77	5	0.00	INR	paid	\N	\N	\N	2026-11-27 14:31:50.320288+05:30	\N	mock	\N	\N	\N	\N
78	5	0.00	INR	paid	\N	\N	\N	2026-11-30 12:21:08.767052+05:30	\N	mock	\N	\N	\N	\N
79	4	0.00	INR	postpaid_authorized	\N	\N	\N	2026-11-30 17:00:10.151642+05:30	\N	\N	\N	\N	\N	\N
80	5	0.00	INR	paid	\N	\N	\N	2026-12-01 17:12:45.19607+05:30	\N	mock	\N	\N	\N	\N
81	5	0.00	INR	paid	\N	\N	\N	2026-12-14 13:02:17.221224+05:30	\N	mock	\N	\N	\N	\N
82	5	0.00	INR	paid	\N	\N	\N	2026-12-14 14:48:13.572814+05:30	\N	mock	\N	\N	\N	\N
83	5	0.00	INR	paid	\N	\N	\N	2026-12-14 14:50:26.99153+05:30	\N	mock	\N	\N	\N	\N
84	5	0.00	INR	paid	\N	\N	\N	2026-12-14 14:51:22.075568+05:30	\N	mock	\N	\N	\N	\N
85	5	0.00	INR	paid	\N	\N	\N	2026-12-14 14:52:15.74122+05:30	\N	mock	\N	\N	\N	\N
86	5	0.00	INR	paid	\N	\N	\N	2026-12-14 17:03:16.219045+05:30	\N	mock	\N	\N	\N	\N
87	5	0.00	INR	paid	\N	\N	\N	2026-12-14 17:12:10.066939+05:30	\N	mock	\N	\N	\N	\N
88	5	0.00	INR	paid	\N	\N	\N	2026-12-14 17:22:53.548608+05:30	\N	mock	\N	\N	\N	\N
89	5	0.00	INR	paid	\N	\N	\N	2026-12-14 17:26:19.494214+05:30	\N	mock	\N	\N	\N	\N
90	5	0.00	INR	paid	\N	\N	\N	2026-12-14 17:28:48.171616+05:30	\N	mock	\N	\N	\N	\N
91	5	0.00	INR	paid	\N	\N	\N	2026-12-15 10:48:35.725402+05:30	\N	mock	\N	\N	\N	\N
92	5	0.00	INR	paid	\N	\N	\N	2026-12-15 10:56:41.793306+05:30	\N	mock	\N	\N	\N	\N
93	5	0.00	INR	paid	\N	\N	\N	2026-12-15 10:57:47.144844+05:30	\N	mock	\N	\N	\N	\N
94	5	0.00	INR	paid	\N	\N	\N	2026-12-15 11:18:05.884263+05:30	\N	mock	\N	\N	\N	\N
95	5	0.00	INR	paid	\N	\N	\N	2026-12-15 11:18:33.483676+05:30	\N	mock	\N	\N	\N	\N
96	5	0.00	INR	paid	\N	\N	\N	2026-12-15 11:41:47.206636+05:30	\N	mock	\N	\N	\N	\N
97	5	0.00	INR	paid	\N	\N	\N	2026-12-15 11:58:24.591527+05:30	\N	mock	\N	\N	\N	\N
98	5	0.00	INR	paid	\N	\N	\N	2026-12-15 12:01:32.536836+05:30	\N	mock	\N	\N	\N	\N
99	5	0.00	INR	paid	\N	\N	\N	2026-12-15 12:13:53.772207+05:30	\N	mock	\N	\N	\N	\N
100	5	0.00	INR	paid	\N	\N	\N	2026-12-15 14:44:40.898629+05:30	\N	mock	\N	\N	\N	\N
101	5	0.00	INR	paid	\N	\N	\N	2026-12-16 14:47:14.115783+05:30	\N	mock	\N	\N	\N	\N
102	5	0.00	INR	paid	\N	\N	\N	2026-12-16 17:15:52.560952+05:30	\N	mock	\N	\N	\N	\N
103	5	0.00	INR	paid	\N	\N	\N	2026-12-16 20:43:48.812749+05:30	\N	mock	\N	\N	\N	\N
104	5	0.00	INR	paid	\N	\N	\N	2026-12-16 20:59:33.473322+05:30	\N	mock	\N	\N	\N	\N
105	5	0.00	INR	paid	\N	\N	\N	2026-12-17 10:31:17.982021+05:30	\N	mock	\N	\N	\N	\N
106	5	0.00	INR	paid	\N	\N	\N	2026-12-17 11:02:11.340134+05:30	\N	mock	\N	\N	\N	\N
107	5	0.00	INR	paid	\N	\N	\N	2026-12-17 11:27:43.377135+05:30	\N	mock	\N	\N	\N	\N
108	5	0.00	INR	paid	\N	\N	\N	2026-12-17 11:37:26.008278+05:30	\N	mock	\N	\N	\N	\N
109	5	0.00	INR	paid	\N	\N	\N	2026-12-17 11:38:51.008426+05:30	\N	mock	\N	\N	\N	\N
110	5	0.00	INR	paid	\N	\N	\N	2026-12-17 11:46:41.786695+05:30	\N	mock	\N	\N	\N	\N
111	5	0.00	INR	paid	\N	\N	\N	2026-12-17 11:52:19.650084+05:30	\N	mock	\N	\N	\N	\N
112	5	0.00	INR	paid	\N	\N	\N	2026-12-17 12:03:06.94763+05:30	\N	mock	\N	\N	\N	\N
113	5	0.00	INR	paid	\N	\N	\N	2026-12-17 12:20:27.842722+05:30	\N	mock	\N	\N	\N	\N
114	5	0.00	INR	paid	\N	\N	\N	2026-12-17 13:05:12.389988+05:30	\N	mock	\N	\N	\N	\N
115	5	0.00	INR	paid	\N	\N	\N	2026-12-17 14:41:46.584516+05:30	\N	mock	\N	\N	\N	\N
116	5	0.00	INR	paid	\N	\N	\N	2026-12-17 14:53:16.225962+05:30	\N	mock	\N	\N	\N	\N
117	5	0.00	INR	paid	\N	\N	\N	2026-12-17 15:08:37.590474+05:30	\N	mock	\N	\N	\N	\N
118	5	0.00	INR	paid	\N	\N	\N	2026-12-17 15:25:17.428306+05:30	\N	mock	\N	\N	\N	\N
119	5	0.00	INR	paid	\N	\N	\N	2026-12-17 15:34:21.121726+05:30	\N	mock	\N	\N	\N	\N
120	5	0.00	INR	paid	\N	\N	\N	2026-12-17 15:38:17.270559+05:30	\N	mock	\N	\N	\N	\N
121	5	299.00	INR	paid	order_UDOJt6QgCVFxjy	pay_UDOK0k7f89sLlU	07844813f48c5aa38cf56ad14600f449563a966f80ebf3d495e586ab8fd75c5a	2026-12-18 10:47:05.755825+05:30	2026-12-18 10:47:28.895274+05:30	test	\N	\N	\N	\N
123	15	0.00	INR	postpaid_authorized	\N	\N	\N	2026-12-18 14:20:13.776539+05:30	\N	\N	\N	\N	\N	\N
124	5	299.00	INR	paid	order_UDmW7ajmAnejiX	pay_UDmWF1GzczOggK	ce404be92de235ec8c4f5a2403bdafa2db3fcae0f6df3f33bd8c349f8fdb9864	2026-12-19 10:27:18.289046+05:30	2026-12-19 10:27:41.911713+05:30	test	\N	\N	\N	\N
125	5	299.00	INR	paid	order_UEb9E0O8DVCfRw	pay_UEb9KVUh3Djv2p	5361119ec3404fbac147088486e835afbeb17b768eddd2310e4c711ac41f14dc	2026-12-21 11:58:57.769809+05:30	2026-12-21 11:59:23.174994+05:30	test	\N	\N	\N	\N
126	5	299.00	INR	paid	order_UEbE6Hi38XltCZ	pay_UEbEGO7GLkfm4d	2e531a01cb3db1e175920089cb104a66ee12aba114f151772bb1f8d1c28eaa83	2026-12-21 12:03:34.656796+05:30	2026-12-21 12:03:59.981947+05:30	test	\N	\N	\N	\N
127	5	299.00	INR	paid	order_UEbLLUJz6NQ9h2	pay_UEbLQEHPGayf2Y	f728c2cd71ac53896278324a1ade77d58f8bd93679d3e54426bdb10b96ed5c9b	2026-12-21 12:10:26.173113+05:30	2026-12-21 12:10:47.138571+05:30	test	\N	\N	\N	\N
128	5	299.00	INR	paid	order_UEbRBGIeil4nil	pay_UEbRFe7RVkK2fJ	c24794b42008c5558fa162d40bc0f4f23733fa11dbb44719efe09d73074d8116	2026-12-21 12:15:57.59945+05:30	2026-12-21 12:16:17.766677+05:30	test	\N	\N	\N	\N
129	5	299.00	INR	paid	order_UEbXrLARbfsxUE	pay_UEbXvrrNlOLy67	48526bb93681e4ff6a75b77474a5b90149410963a15363038c9a046b68bc4d01	2026-12-21 12:22:16.903979+05:30	2026-12-21 12:22:37.24572+05:30	test	\N	\N	\N	\N
130	5	299.00	INR	paid	order_UEbbOUUoaw5fTC	pay_UEbbTp6pIWqtyy	148dcff3e84e6297bb9cee2c129e9af0facc85dd3f044e38d7560780dbb82360	2026-12-21 12:25:37.669766+05:30	2026-12-21 12:25:59.307565+05:30	test	\N	\N	\N	\N
131	5	299.00	INR	paid	order_UEc3zDss7xHZVx	pay_UEc44DcTEtNlSl	f86d5739544dcfa1274961b31477fc2ad30905fd0702a4dcc6fbd84728bf0310	2026-12-21 12:52:41.701952+05:30	2026-12-21 12:53:02.557606+05:30	test	\N	\N	\N	\N
132	5	299.00	INR	paid	order_UEcPLRPfWDukf0	pay_UEcPQDGRcrlZXt	2aaf61938aa5ef886ef8bba0093e37c73e54bd6a544c88d60f04f478d96fa9fc	2026-12-21 13:12:54.877861+05:30	2026-12-21 13:13:15.44116+05:30	test	\N	\N	\N	\N
133	5	762.00	INR	paid	order_UEecDG611jn3wc	pay_UEecPBRjrT8MPZ	e9aa159d538bac2f00a4bc6e433800bad79cae7f0a1d3db7346d5d738a2f0269	2026-12-21 15:22:28.766625+05:30	2026-12-21 15:22:56.172573+05:30	test	\N	\N	\N	\N
134	5	352.82	INR	paid	order_UEgCthIkD3cg9X	pay_UEgD02vpxy6xIf	a27274702cf9f996874dd049fd3b4cb014e4b6e922f665af200a720fb9728575	2026-12-21 16:55:54.16594+05:30	2026-12-21 16:56:16.235399+05:30	test	299.00	18.00	53.82	\N
135	5	352.82	INR	paid	order_UEzZbV1mVeRS3J	pay_UEzZlYZxAzgMLr	5685e932bf92f9b9a23e8d77dfb574a51a1c77dcbcd9f25f4ef55bd79d9b240a	2026-12-22 11:52:33.74416+05:30	2026-12-22 11:52:59.1325+05:30	test	299.00	18.00	53.82	\N
136	5	352.82	INR	paid	order_UF00avzXUDC6IL	pay_UF00nRTeJzL0x3	d433f47abbda7251d37ff9d6201b1eeb3c9dba9361d361bacb887f74d4edf095	2026-12-22 12:18:06.699582+05:30	2026-12-22 12:18:34.243021+05:30	test	299.00	18.00	53.82	\N
137	5	705.64	INR	paid	order_UF02m7QxhvcGOz	pay_UF02xsOPxGTB1q	e9c1e8d22cf779b38571ce58fa451873626d146424055a9ec84b0d34c4865175	2026-12-22 12:20:10.528883+05:30	2026-12-22 12:20:37.633972+05:30	test	598.00	18.00	107.64	\N
138	5	352.82	INR	paid	order_UF07VywwPrTesm	pay_UF07cPR3BCDQ1K	47b8b41ea5c42542e5916541c6ff6bd34f66371666bde38489b794eb27ac8f1d	2026-12-22 12:24:39.747048+05:30	2026-12-22 12:25:01.940424+05:30	test	299.00	18.00	53.82	\N
\.


--
-- TOC entry 5426 (class 0 OID 18830)
-- Dependencies: 222
-- Data for Name: otp_codes; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.otp_codes (id, email, code_hash, purpose, expires_at, consumed, attempts, created_at, code_plain) FROM stdin;
1	sunny.kumar@securitas-india.com	$2a$08$1VzE6nLq7jJoWOBv5YyJj.JWwenq56Y/H/zFR9wCL8rRVRCOeOede	login	2026-11-20 16:54:16.697+05:30	t	0	2026-11-20 16:44:17.124523+05:30	\N
3	sunny.kumar@securitas-india.com	$2a$08$YP86LSMd1t/2mTEGE/mQM.gS/iGY7OIO/hrtHaCqJ7rSbDnIkPn4a	login	2026-11-21 11:04:02.034+05:30	t	0	2026-11-21 10:54:02.41738+05:30	\N
4	sunny.kumar@securitas-india.com	$2a$08$BHsMeGxpQVAg5oSYKx34xuCqTAREmM30IFpdaLuiFOhXn7c8wUVhe	login	2026-11-21 11:04:16.996+05:30	t	0	2026-11-21 10:54:17.198515+05:30	\N
5	sunny.kumar@securitas-india.com	$2a$08$bv4UTePqgeW8Lv8Z/VdQtuHn6jwxPCbe4yxEZikZEDEqivpmNc346	login	2026-11-21 11:06:36.021+05:30	t	0	2026-11-21 10:56:36.215144+05:30	\N
6	amanselfish413@gmail.com	$2a$08$6gGyxM85s5QlL6Pww8e9teO33lxVxFFrFA9EyPO7h2TpMo98SufNi	login	2026-11-21 11:08:23.246+05:30	t	0	2026-11-21 10:58:23.420988+05:30	\N
7	amanselfish413@gmail.com	$2a$08$Qfq1u237AsZSA514lQs79uwUusbWqx4Ud.tSdkiSWU/F4QImt4hY.	login	2026-11-21 11:08:35.006+05:30	t	0	2026-11-21 10:58:35.202245+05:30	\N
8	amanselfish413@gmail.com	$2a$08$o7GMREu7AUsbeezKpt4Nw.aHZ5pFdBOHusuy1k5W/1qU64WulFAMy	login	2026-11-21 11:31:27.106+05:30	t	0	2026-11-21 11:21:27.663387+05:30	\N
2	amansunny865@gmail.com	$2a$08$rF9hAFhAYeBq9uQUZDkZJ.Ss7awOFfPik7XqdGcn.ZurV3LbUM9Gi	login	2026-11-20 16:55:35.138+05:30	t	0	2026-11-20 16:45:35.356114+05:30	\N
9	amansunny865@gmail.com	$2a$08$/Qxv0DrDBbYkaiyS4un2juTDobCxydj0r2tzDxB7LKLb/IYrdsoKO	login	2026-11-21 11:38:18.11+05:30	t	1	2026-11-21 11:28:18.299131+05:30	\N
10	amansunny865@gmail.com	$2a$08$.ChrjGPp8rgJpHDGt7E32OCEkrS7P1KxqDv7ZML78QjznQHWa69FS	login	2026-11-21 13:47:24.087+05:30	t	0	2026-11-21 13:37:24.376824+05:30	247033
11	amansunny865@gmail.com	$2a$08$VFPTEiFA09OfgKtz.MNt0.TXRONjvBxys0DYw3uHGKheem0YoKl4G	login	2026-11-21 14:30:44.492+05:30	t	0	2026-11-21 14:20:44.680851+05:30	630459
12	amansunny865@gmail.com	$2a$08$spiXPDe1bTPyX/n.QojtROoyeC/.p3xXgf1qX7F0RneA4d3.CibQC	login	2026-11-21 14:35:49.415+05:30	t	0	2026-11-21 14:25:49.644191+05:30	766566
13	sunny.kumar@securitas-india.com	$2a$08$rlMfn6M9wHoBHiuV3wNTg.oM92NgQ.DGWMgl243lZqX.Zwm2Eozni	login	2026-11-21 19:23:42.29+05:30	t	0	2026-11-21 19:13:42.499294+05:30	803702
14	amansunny865@gmail.com	$2a$08$Pp3aAD36AtvJScSfzXyuteGN/pSCzkDS0movhxLenYduZZ4GUeBkG	login	2026-11-21 19:55:13.032+05:30	t	0	2026-11-21 19:45:13.337256+05:30	456680
15	amansunny865@gmail.com	$2a$08$qDFjrfxuCYY6RqKiIOCGrulIH.kd5MjpZ5WYYPPewPhqsqvjqiDqC	login	2026-11-21 20:34:25.945+05:30	t	0	2026-11-21 20:24:26.163167+05:30	888973
16	amansunny865@gmail.com	$2a$08$3cAyJlZczq/ReNXetu5WVOSREdb1W6fhSJqlQOmCyeyMjknd6V1Lq	login	2026-11-21 20:38:11.329+05:30	t	0	2026-11-21 20:28:11.56472+05:30	337057
17	amansunny865@gmail.com	$2a$08$kZ3j2UbgnKMlCyscKIhzqeKjrbRZzjVbRrRe0g2KPTU3VAjOoqu0.	login	2026-11-21 21:08:14.078+05:30	t	0	2026-11-21 20:58:14.50261+05:30	271542
18	amansunny865@gmail.com	$2a$08$KCCnRA0EmtTqRWunAyjxSevKT1HJqSjub4G3JtzUVqUtSZ7LNZr7e	login	2026-11-23 10:58:34.291+05:30	t	0	2026-11-23 10:48:34.570202+05:30	228575
19	old@example.com	$2a$08$onqsXCjyjtKDeWroPq9MTu9d7hsamxjjftHO3zftYhBc6vJaMge2u	login	2026-11-26 16:14:54.633+05:30	t	0	2026-11-26 16:04:54.646368+05:30	137844
20	test@example.com	$2a$08$mDIZ43FLQi5iYIW1ZXs7LOc0UzWPQBNc2plHxVX7ZubDKhhSoPnym	login	2026-11-26 16:14:58.441+05:30	t	0	2026-11-26 16:04:58.443827+05:30	689203
22	test@example.com	$2a$08$z62ASj7F5P4KsLk30FZttuQ7NC1QyqebZ8.qFLw95z4yspJ2pwDKe	login	2026-11-26 16:17:20.343+05:30	f	1	2026-11-26 16:07:20.347967+05:30	848013
21	old@example.com	$2a$08$El0sHG5WX54gaj2OtPLK8.pTU0s9DRVSfD2q2ahzlnpG8Rz/0CP6m	login	2026-11-26 16:17:16.305+05:30	t	0	2026-11-26 16:07:16.327209+05:30	776143
23	old@example.com	$2a$08$LelKPeRhwCxbomOWHcK24.Pu3wu1lruGlTWxSWHwn16QX/Ku5059G	login	2026-11-26 16:18:42.66+05:30	f	0	2026-11-26 16:08:42.665314+05:30	506512
24	waltosvoiceagent@gmail.com	$2a$08$ilZNwJVUa.ygBbk8C5l4yeEl2YIZAnHXwl7w3bGRpHjW0pLcFWePm	login	2026-11-27 14:39:37.855+05:30	t	0	2026-11-27 14:29:38.634628+05:30	580390
25	waltosvoiceagent@gmail.com	$2a$08$x23zu6Lx3r19JGZ1s8YAtu0MsQPMs5oQ7.Djm0LJF78HmPmh.wQDy	login	2026-11-27 14:40:51.615+05:30	t	0	2026-11-27 14:30:52.524847+05:30	264477
26	sunny.kumar@securitas-india.com	$2a$08$apd9Bj.1zng50hRNgE6yHOOR5hQ4FjlUrtwjUfLrSgYnMV1ryDaje	login	2026-11-30 16:06:15.488+05:30	t	0	2026-11-30 15:56:15.505868+05:30	608609
27	amansunny865@gmail.com	$2a$08$elUshGm9/lN.ic1ngTs4XuvScvqBY0UzE2FDyc0HN33S.3fZsFybm	login	2026-11-30 16:34:44.346+05:30	t	0	2026-11-30 16:24:44.351615+05:30	797466
28	amanselfish413@gmail.com	$2a$08$07tEOMyE07AGWg9b1x1LOOOqhSDXVWoPXvzXQV.EL9.kv1eEglMZC	login	2026-11-30 16:43:08.704+05:30	t	0	2026-11-30 16:33:08.827725+05:30	525183
29	amansunny865@gmail.com	$2a$08$DLPFcwRADDBx1HAJ5wWinOugZyG7LsjwMSbIZpGtap0zBDf3/4bce	login	2026-11-30 17:03:50.654+05:30	t	0	2026-11-30 16:53:50.657863+05:30	587571
30	amansunny865@gmail.com	$2a$08$iYezFymVkoxBjAe3eAIU/eAyARZf6n8RrhuvXZpr7tF8WZb9op4SO	login	2026-11-30 17:04:54.949+05:30	t	0	2026-11-30 16:54:54.956259+05:30	735834
31	walsonvoiceagent@gmail.com	$2a$08$ZvYiUchsjGP5sQO0gX2qFO/TZx3vkqiyAUdou9Z0v34p0hjUWLjre	login	2026-12-14 12:41:18.214+05:30	f	0	2026-12-14 12:31:18.239218+05:30	590003
32	waltosvoiceagent@gmail.com	$2a$08$KXM6pB7sosFYHRby2IKPCOi3EXj.VBdJRcvq5iiTTS7I12S/DfZDi	login	2026-12-14 12:41:56.687+05:30	t	0	2026-12-14 12:31:56.6951+05:30	483761
33	waltosvoiceagent@gmail.com	$2a$08$720XRV5ffcQMmg772xoNDOtCIW/ytQ0dVZusY9I/WTzzNXPs6jO52	login	2026-12-14 14:57:38.378+05:30	t	0	2026-12-14 14:47:38.386719+05:30	927017
34	waltosvoiceagent@gmail.com	$2a$08$LVjEYMAEu4XKcwef.5Moxe93UWifnYxvHRKq.YuVKsKY/9NA8L1ZW	login	2026-12-14 17:12:41.604+05:30	t	0	2026-12-14 17:02:41.613773+05:30	112233
35	sunny.kumar@securitas-india.com	$2a$08$QNGFNrzeU2p2HcsHA1o9q.B0CTojg/M6fdo5bHvrzKUMWr8wTKGNm	login	2026-12-17 17:28:43.113+05:30	t	0	2026-12-17 17:18:43.13468+05:30	976364
36	dikshant.kumar@securitas-india.com	$2a$08$H1yyYx6JCzm0SZ1PIyfpMu/hLa8TlxMnW8r8UbH0jJ1GIJXrabfFi	login	2026-12-17 17:42:55.189+05:30	t	0	2026-12-17 17:32:55.192285+05:30	378069
37	amanselfish413@gmail.com	$2a$08$mLN2glMs92Hbz0u680oU/Ov54PQDQiiE2j3t773PY4ucyXZWuvL2a	login	2026-12-17 17:54:10.879+05:30	t	0	2026-12-17 17:44:10.883989+05:30	399221
38	sunny.kumar@securitas-india.com	$2a$08$wm47q.ImWPw1Lv7gUAAriew863gP2.tBZYBHaXvMxSHcr7CGcc9ku	login	2026-12-17 17:55:49.106+05:30	t	0	2026-12-17 17:45:49.114102+05:30	890887
39	sunny.kumar@securitas-india.com	$2a$08$vjDYDL53X7KJmMoo./ddeOlPWfvxLnXYiImuvPcS.mNdgGfl3/eXK	login	2026-12-17 18:00:53.787+05:30	t	0	2026-12-17 17:50:53.942854+05:30	654699
40	amansunny865@gmail.com	$2a$08$pdHK1swocpNVaj74KWrgAu2vKnMl5vqMCbPrqRUAmQc32m79zpZPm	login	2026-12-17 18:02:15.865+05:30	t	0	2026-12-17 17:52:15.868958+05:30	355866
41	dikshant.singh@securitas-india.com	$2a$08$WBtHwGIGYTWwUzudGmuo3ukRWRhpfIlFLAYsGGLrXsMMI5ZsIBJ7O	login	2026-12-18 10:36:42.732+05:30	t	0	2026-12-18 10:26:42.741238+05:30	189594
42	aditya.raghav@securitas-india.com	$2a$08$17OOq5afw0KV8tojMFtUMeYtlZDHtechgtMpQQUXitFwwRmBUxJzG	login	2026-12-18 10:46:20.191+05:30	t	0	2026-12-18 10:36:20.389+05:30	547390
43	sunny.kumar@securitas-india.com	$2a$08$/cQSqfy.EsxwObw8mHEwVeU3NEqrn5xc5CJ8Fk3PHav9Kx.XjWX6m	login	2026-12-18 12:27:08.623+05:30	t	0	2026-12-18 12:17:08.631775+05:30	179599
44	hemant.chauhan@securitas-india.com	$2a$08$WU7pij2Hw8XisZ0kQn/aneQuSUHkEq/IdGhqkJ47Uzdpnai8tRyAC	login	2026-12-18 12:35:51.543+05:30	t	0	2026-12-18 12:25:51.695644+05:30	462194
45	sunny.kumar@securitas-india.com	$2a$08$Dn6acKaS/q/2/e8UR.IpSueAnfWIowlikXMkHsKg5yDTf1xYorfSy	login	2026-12-18 12:38:19.389+05:30	t	0	2026-12-18 12:28:19.395073+05:30	680680
46	sunny.kumar@securitas-india.com	$2a$08$ZA/rgdr09DaJBLvRMGFXWevcHtLIMPxw3XtFSv.IY6pAWhlLNAsZO	login	2026-12-18 12:41:40.683+05:30	t	0	2026-12-18 12:31:40.691056+05:30	419061
47	shivam.shukla@securitas-india.com	$2a$08$6gUIBlL1MMs/4nKQEUHHQepw8SeIqC7i8m2iy4Iemkw6v/4C8/l2C	login	2026-12-18 14:19:51.142+05:30	t	0	2026-12-18 14:09:51.620768+05:30	454628
48	amansunny866@gmail.com	$2a$08$JGgphB5MUNEnJ9poanxzuOdEpIP718pkD18KeYjzOHgTb9XR2cF0.	login	2026-12-18 14:24:00.566+05:30	t	0	2026-12-18 14:14:00.58421+05:30	801002
49	amansunny866@gmail.com	$2a$08$N/N3NU7ifDrjqBnVkLOut.Qy3scMn5TS.owrmf4.TycTP9xhtS/pK	login	2026-12-18 14:29:45.512+05:30	t	0	2026-12-18 14:19:45.544862+05:30	483479
50	aditya.raghav@securitas-india.com	$2a$08$0f4kI283d3GVjm.FecDcUetQGEhkiIAPMCyeoeICQ0Mo9QD6Q9.Ny	login	2026-12-18 14:47:36.173+05:30	t	0	2026-12-18 14:37:36.907073+05:30	348896
51	amansunny866@gmail.com	$2a$08$qux7zdZx0LZXrkL6HIUyj.AIpM4UnjWi9JvSksd07wXGUmtBUdit6	login	2026-12-18 14:58:06.753+05:30	t	0	2026-12-18 14:48:06.770243+05:30	017829
52	sunny.kumar@securitas-india.com	$2a$08$6FxPHgZ9.dJ8WTdaUZBp1uzS5OFD9vCAur44OxI3.lJr8b32C4qqu	login	2026-12-18 14:58:48.473+05:30	t	0	2026-12-18 14:48:48.489625+05:30	460983
53	shivam.shukla@securitas-india.com	$2a$08$57gyoJNmqO7HiqbJ9mFt6.Fcc.vnQqoIEzyU8v143xHRKxTXargGi	login	2026-12-18 15:17:17.093+05:30	t	0	2026-12-18 15:07:17.099609+05:30	293564
54	amansunny866@gmail.com	$2a$08$y.p2EfXEt21JV0/STdHyOeXIxxpplNoWObM1yjLNTFXM9LTUBaqQS	login	2026-12-18 15:25:02.972+05:30	t	0	2026-12-18 15:15:02.985566+05:30	718797
55	sunny.kumar@securitas-india.com	$2a$08$OHHq7W0PpDpvLKOPxKm5m.OGJALkJA7lqOyNprQ4/XtV9JjkLvKPi	login	2026-12-18 15:25:42.942+05:30	t	0	2026-12-18 15:15:43.562264+05:30	648889
56	shivam.shukla@securitas-india.com	$2a$08$6mcvsjxIHIBGlsDas8GSXOvaIlXCI9knZwiai6uiEsbh4OjITJDke	login	2026-12-18 15:32:59.604+05:30	t	1	2026-12-18 15:22:59.618897+05:30	828199
\.


--
-- TOC entry 5475 (class 0 OID 29787)
-- Dependencies: 271
-- Data for Name: postpaid_billing_ledger; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.postpaid_billing_ledger (id, order_id, event_type, amount_paise, created_at) FROM stdin;
1	79	authorized	9900	2026-11-30 17:00:10.151642+05:30
3	123	authorized	9900	2026-12-18 14:20:13.776539+05:30
\.


--
-- TOC entry 5473 (class 0 OID 29747)
-- Dependencies: 269
-- Data for Name: postpaid_order_authorizations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.postpaid_order_authorizations (order_id, user_id, billing_account_id, price_book_id, idempotency_key, request_hash, pricing_snapshot, amount_paise, assignment_id, step_position, created_at) FROM stdin;
79	4	1	1	rbac-aadhaar-test-001	8526a3e8c8c5eb03a710231d128cb891741b58b9fdecb0867930d67aabbbc4a1	{"lines": [{"code": "aadhar-check", "type": "check", "quantity": 1, "linePaise": 9900, "unitPaise": 9900, "checkCount": 1}], "checks": [{"name": "Aadhar Check", "slug": "aadhar-check"}], "version": 1, "currency": "INR", "checkCount": 1, "totalPaise": 9900, "priceBookId": "1", "discountPaise": 0, "subtotalPaise": 9900, "discountBasisPoints": 0}	9900	1	1	2026-11-30 17:00:10.151642+05:30
123	15	3	7	c1e2be5c-cc61-4207-8857-f9ed09fc0dec	797d2038a59e85b81b188a4473693317865493f46f1bcae1cb94bdc1cd5d951d	{"lines": [{"code": "aadhar-check", "type": "check", "quantity": 1, "linePaise": 9900, "unitPaise": 9900, "checkCount": 1}], "checks": [{"name": "Aadhar Check", "slug": "aadhar-check"}], "version": 2, "currency": "INR", "checkCount": 1, "totalPaise": 9900, "priceBookId": "7", "discountPaise": 0, "subtotalPaise": 9900, "discountBasisPoints": 0}	9900	3	1	2026-12-18 14:20:13.776539+05:30
\.


--
-- TOC entry 5464 (class 0 OID 28013)
-- Dependencies: 260
-- Data for Name: price_book_discounts; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.price_book_discounts (price_book_id, min_checks, basis_points) FROM stdin;
\.


--
-- TOC entry 5461 (class 0 OID 27961)
-- Dependencies: 257
-- Data for Name: price_book_items; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.price_book_items (price_book_id, check_slug, amount_paise) FROM stdin;
1	aadhar-check	9900
2	aadhar-check	30000
2	credit-history-check	40000
3	aadhar-check	200000
3	credit-history-check	29900
3	din-through-pan-check	29900
3	driving-license-check	29900
3	global-database-check	29900
5	aadhar-check	50000
6	aadhar-check	9900
7	aadhar-check	9900
\.


--
-- TOC entry 5463 (class 0 OID 27995)
-- Dependencies: 259
-- Data for Name: price_book_package_items; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.price_book_package_items (price_book_id, package_code, check_slug, quantity) FROM stdin;
2	1052	aadhar-check	1
2	1052	credit-history-check	1
\.


--
-- TOC entry 5462 (class 0 OID 27979)
-- Dependencies: 258
-- Data for Name: price_book_packages; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.price_book_packages (price_book_id, code, name, amount_paise, discount_eligible) FROM stdin;
2	1052	New ALL	100000	t
\.


--
-- TOC entry 5460 (class 0 OID 27934)
-- Dependencies: 256
-- Data for Name: price_books; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.price_books (id, billing_account_id, version, status, currency, created_by, created_at, published_at) FROM stdin;
1	1	1	published	INR	2	2026-11-30 16:15:52.415085+05:30	2026-11-30 16:23:42.680136+05:30
2	1	2	draft	INR	2	2026-12-17 17:31:13.663078+05:30	\N
3	1	3	draft	INR	2	2026-12-17 17:49:19.619736+05:30	\N
5	1	4	draft	INR	2	2026-12-18 12:25:08.753942+05:30	\N
6	3	1	retired	INR	2	2026-12-18 13:56:55.573517+05:30	2026-12-18 14:01:37.462487+05:30
7	3	2	published	INR	2	2026-12-18 14:08:25.340356+05:30	2026-12-18 14:08:29.917631+05:30
\.


--
-- TOC entry 5448 (class 0 OID 27257)
-- Dependencies: 244
-- Data for Name: report_email_deliveries; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.report_email_deliveries (verification_request_id, recipient_email, status, attempt_count, last_attempt_at, next_retry_at, last_error_code, sent_at, message_id, created_at, updated_at) FROM stdin;
104	waltosvoiceagent@gmail.com	sent	1	2026-12-16 20:45:10.582096+05:30	\N	\N	2026-12-16 20:45:37.469354+05:30	<0fdd2285-372c-037e-62af-6808c3a6ee81@gmail.com>	2026-12-16 20:45:07.722318+05:30	2026-12-16 20:45:37.469354+05:30
106	waltosvoiceagent@gmail.com	sent	1	2026-12-17 10:32:20.766034+05:30	\N	\N	2026-12-17 10:32:25.341014+05:30	<6dae9e6e-f6af-5dea-9c4b-1e93e3132526@gmail.com>	2026-12-17 10:32:09.25972+05:30	2026-12-17 10:32:25.341014+05:30
113	waltosvoiceagent@gmail.com	sent	1	2026-12-17 12:08:15.249823+05:30	\N	\N	2026-12-17 12:08:19.713232+05:30	<1cfc5af5-ff80-3781-580a-5b928dfe569d@gmail.com>	2026-12-17 12:08:05.66805+05:30	2026-12-17 12:08:19.713232+05:30
119	waltosvoiceagent@gmail.com	sent	1	2026-12-17 15:26:54.669996+05:30	\N	\N	2026-12-17 15:26:59.444525+05:30	<5b95f6fd-e3b8-f639-26a9-b1f0d19f5d65@gmail.com>	2026-12-17 15:26:40.237351+05:30	2026-12-17 15:26:59.444525+05:30
121	waltosvoiceagent@gmail.com	sent	1	2026-12-17 15:40:54.975899+05:30	\N	\N	2026-12-17 15:40:59.124288+05:30	<92ec078f-895d-54ed-4001-63c8b5d33b7a@gmail.com>	2026-12-17 15:40:45.85958+05:30	2026-12-17 15:40:59.124288+05:30
125	waltosvoiceagent@gmail.com	sent	1	2026-12-19 10:31:11.409107+05:30	\N	\N	2026-12-19 10:31:16.102487+05:30	<82bf1844-aadd-fd87-2350-85bcf5a8120f@gmail.com>	2026-12-19 10:31:01.620156+05:30	2026-12-19 10:31:16.102487+05:30
130	waltosvoiceagent@gmail.com	sent	2	2026-12-21 12:24:46.009345+05:30	\N	\N	2026-12-21 12:24:49.442323+05:30	<108de2d1-00db-43d1-31a9-ef1b497c6cb3@gmail.com>	2026-12-21 12:23:25.931347+05:30	2026-12-21 12:24:49.442323+05:30
135	waltosvoiceagent@gmail.com	sent	1	2026-12-21 16:58:31.388465+05:30	\N	\N	2026-12-21 16:58:35.680113+05:30	<80455fd2-c7ee-59b9-89e3-cc35ad7049a6@gmail.com>	2026-12-21 16:58:29.281169+05:30	2026-12-21 16:58:35.680113+05:30
136	waltosvoiceagent@gmail.com	sent	1	2026-12-22 11:54:12.824466+05:30	\N	\N	2026-12-22 11:54:17.145897+05:30	<efcd5019-4204-2ff8-80bf-9ca472380908@gmail.com>	2026-12-22 11:54:02.411364+05:30	2026-12-22 11:54:17.145897+05:30
139	waltosvoiceagent@gmail.com	sent	1	2026-12-22 12:25:43.846071+05:30	\N	\N	2026-12-22 12:25:47.789585+05:30	<8f8a160f-5f52-9fd1-4760-835e830cb703@gmail.com>	2026-12-22 12:25:41.945796+05:30	2026-12-22 12:25:47.789585+05:30
\.


--
-- TOC entry 5479 (class 0 OID 31927)
-- Dependencies: 276
-- Data for Name: schema_migrations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.schema_migrations (filename, checksum, applied_at) FROM stdin;
000_catalog_columns.sql	ba08b081662e	2026-12-18 16:57:43.573555+05:30
001_unique_verification_order.sql	b96fb281bf8a	2026-12-18 16:57:43.579543+05:30
002_order_payment_mode.sql	951334735f1d	2026-12-18 16:57:43.583898+05:30
003_mock_pan_lookups.sql	8a5db27f74be	2026-12-18 16:57:43.586432+05:30
004_company_rbac.sql	a876e2884490	2026-12-18 16:57:43.600454+05:30
005_postpaid_pricing.sql	f42aeb3f0ec8	2026-12-18 16:57:43.60406+05:30
006_company_onboarding.sql	2ee327891bf7	2026-12-18 16:57:43.608509+05:30
007_postpaid_orders.sql	fb55942424d2	2026-12-18 16:57:43.622325+05:30
008_video_liveness_catalog.sql	d1b76fed6468	2026-12-18 16:57:43.62353+05:30
009_hr_candidate_scope.sql	7babf06c7b15	2026-12-18 16:57:43.629782+05:30
010_missing_objects.sql	7359617198e2	2026-12-18 16:57:43.649507+05:30
011_invoices.sql	2045c7f02e67	2026-12-21 16:50:56.40158+05:30
\.


--
-- TOC entry 5428 (class 0 OID 18843)
-- Dependencies: 224
-- Data for Name: service_categories; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.service_categories (id, slug, name, icon, sort_order) FROM stdin;
\.


--
-- TOC entry 5433 (class 0 OID 18886)
-- Dependencies: 229
-- Data for Name: service_checks; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.service_checks (service_id, check_type_id) FROM stdin;
\.


--
-- TOC entry 5430 (class 0 OID 18855)
-- Dependencies: 226
-- Data for Name: services; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.services (id, slug, category_id, name, description, price, icon, active, created_at) FROM stdin;
\.


--
-- TOC entry 5454 (class 0 OID 27482)
-- Dependencies: 250
-- Data for Name: user_access_assignments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_access_assignments (billing_account_id, user_id, status) FROM stdin;
1	4	active
3	15	active
\.


--
-- TOC entry 5424 (class 0 OID 18811)
-- Dependencies: 220
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, name, email, phone, password_hash, role, avatar, google_id, email_verified, phone_verified, status, created_at, updated_at) FROM stdin;
1	Sunny Kumar	sunny@test.com	\N	$2a$10$5XA78TZrdytPcndArRb/cuci9SYouBqSMhuF6B/63EeWP6tBVP4Zq	client	SK	\N	f	f	active	2026-11-20 13:22:27.356527+05:30	2026-11-20 13:22:27.356527+05:30
3	\N	amanselfish413@gmail.com	\N	\N	client	A	\N	t	f	active	2026-11-21 11:22:05.950205+05:30	2026-11-21 11:22:05.950205+05:30
4	\N	amansunny865@gmail.com	\N	\N	client	A	\N	t	f	active	2026-11-21 11:29:15.341692+05:30	2026-11-21 11:29:15.341692+05:30
5	WaltosVoiceAgent	waltosvoiceagent@gmail.com	\N	\N	client	W	103826944155399747909	t	f	active	2026-11-23 16:01:54.832978+05:30	2026-11-23 16:01:54.832978+05:30
2	\N	sunny.kumar@securitas-india.com	\N	\N	admin	S	\N	t	f	active	2026-11-21 10:57:04.068291+05:30	2026-11-30 15:50:58.987612+05:30
6	\N	dikshant.kumar@securitas-india.com	\N	\N	client	D	\N	t	f	active	2026-12-17 17:38:41.356592+05:30	2026-12-17 17:38:41.356592+05:30
7	\N	dikshant.singh@securitas-india.com	\N	\N	client	D	\N	t	f	active	2026-12-18 10:28:14.535954+05:30	2026-12-18 10:28:14.535954+05:30
8	\N	aditya.raghav@securitas-india.com	\N	\N	client	A	\N	t	f	active	2026-12-18 10:36:51.555+05:30	2026-12-18 10:36:51.555+05:30
13	\N	hemant.chauhan@securitas-india.com	\N	\N	client	H	\N	t	f	active	2026-12-18 12:26:30.450578+05:30	2026-12-18 12:26:30.450578+05:30
14	Lokesh	shivam.shukla@securitas-india.com	\N	\N	client	\N	\N	t	f	active	2026-12-18 14:07:27.44105+05:30	2026-12-18 14:10:17.483273+05:30
15	\N	amansunny866@gmail.com	\N	\N	client	A	\N	t	f	active	2026-12-18 14:14:16.132254+05:30	2026-12-18 14:14:16.132254+05:30
\.


--
-- TOC entry 5445 (class 0 OID 19028)
-- Dependencies: 241
-- Data for Name: vendor_api_calls; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.vendor_api_calls (id, verification_check_id, vendor, operation, environment, started_at, finished_at, duration_ms, outcome, http_status, provider_ref, submission_id, trigger, previous_attempt_id, retry_reason, vendor_request_id, verification_outcome, vendor_error_code, billing_status, billing_source, billing_checked_at) FROM stdin;
26	133	karza-liveness	liveness_submit	production	2026-12-15 11:42:31.790118+05:30	2026-12-15 11:42:36.775514+05:30	4976	response_received	400	\N	e4e58e02-fb94-4287-aac2-b32e5d048182	initial_submit	\N	\N	\N	provider_error	HTTP_400	unknown	\N	\N
27	134	karza-liveness	liveness_submit	production	2026-12-15 11:59:08.007222+05:30	2026-12-15 11:59:08.168327+05:30	158	network_error	\N	\N	f998f7e9-aa5b-4843-a06a-c96e5f91e001	initial_submit	\N	\N	\N	provider_error	NETWORK_ERROR	unknown	\N	\N
36	148	llmtech	credit_history	production	2026-12-17 11:53:15.306795+05:30	2026-12-17 11:53:22.508145+05:30	7195	response_received	200	\N	7ebb06a2-aee0-4ec6-b85e-27127abfcd23	initial_submit	\N	\N	a3728362-7cdb-46f1-83de-9f102d4b64b1-1797488641895	review_required	\N	unknown	\N	\N
28	135	karza-liveness	liveness_submit	production	2026-12-15 12:02:09.008277+05:30	2026-12-15 12:02:11.829808+05:30	2818	response_received	400	\N	83acc042-e3c1-4b04-8d08-9b6f36acf4db	initial_submit	\N	\N	aabaeb8e-7671-47b4-9bb1-3ae009173a62	provider_error	HTTP_400	unknown	\N	\N
29	136	karza-liveness	liveness_submit	production	2026-12-15 12:14:33.940887+05:30	2026-12-15 12:14:36.47559+05:30	2530	response_received	400	\N	2e8d1cc1-a04e-410a-a76d-afa3629f1b3f	initial_submit	\N	\N	07ed7c8d-c90d-4ff5-8df2-674619ae66a1	provider_error	HTTP_400	unknown	\N	\N
41	150	karza-liveness	status	production	2026-12-17 12:50:33.076042+05:30	2026-12-17 12:50:33.639974+05:30	542	response_received	200	05943800-a028-49ed-8c2a-c96f7b437bb2	5ab01b0b-baca-4108-a9d3-ac2cd2eb1648	status_poll	40	\N	f47cb706-089a-47fc-a26a-87f2e2a7f098	review_required	\N	unknown	\N	\N
14	102	llmtech	aadhaar_validate	production	2026-11-27 10:04:12.302088+05:30	2026-11-27 10:04:12.810448+05:30	472	network_error	\N	\N	\N	\N	\N	\N	\N	\N	\N	unknown	\N	\N
15	103	llmtech	aadhaar_validate	production	2026-11-27 10:07:27.204728+05:30	2026-11-27 10:07:27.45624+05:30	239	network_error	\N	\N	\N	\N	\N	\N	\N	\N	\N	unknown	\N	\N
16	103	llmtech	aadhaar_validate	production	2026-11-27 10:14:25.390463+05:30	2026-11-27 10:14:25.884324+05:30	485	network_error	\N	\N	\N	\N	\N	\N	\N	\N	\N	unknown	\N	\N
17	103	llmtech	aadhaar_validate	production	2026-11-27 10:21:31.619657+05:30	2026-11-27 10:21:32.098839+05:30	471	response_received	200	\N	\N	\N	\N	\N	\N	\N	\N	unknown	\N	\N
18	103	llmtech	aadhaar_validate	production	2026-11-27 10:25:43.032965+05:30	2026-11-27 10:25:43.486225+05:30	449	response_received	200	\N	\N	\N	\N	\N	\N	\N	\N	unknown	\N	\N
19	103	llmtech	aadhaar_validate	production	2026-11-27 10:29:13.656114+05:30	2026-11-27 10:29:14.246824+05:30	582	response_received	200	\N	\N	\N	\N	\N	\N	\N	\N	unknown	\N	\N
20	111	llmtech	aadhaar_validate	production	2026-11-27 14:33:30.792316+05:30	2026-11-27 14:33:32.428853+05:30	1607	response_received	200	\N	\N	\N	\N	\N	\N	\N	\N	unknown	\N	\N
30	138	karza	driving_licence_verify	production	2026-12-16 14:54:28.165798+05:30	2026-12-16 14:54:32.836626+05:30	4657	response_received	200	\N	10a955ec-f2a8-4049-b23d-934708ff782e	initial_submit	\N	\N	e5ffcd62-0e2e-40c7-a28f-ed6bfc34e7bc	provider_error	\N	unknown	\N	\N
21	123	karza-liveness	liveness_submit	production	2026-12-14 17:13:58.784499+05:30	2026-12-14 17:13:59.305405+05:30	512	network_error	\N	\N	883d38cd-2f6e-44c5-b187-8dd1519a0c8e	initial_submit	\N	\N	\N	provider_error	NETWORK_ERROR	unknown	\N	\N
22	124	karza-liveness	liveness_submit	production	2026-12-14 17:24:11.80526+05:30	2026-12-14 17:24:11.870325+05:30	55	network_error	\N	\N	96099733-0647-49db-acdb-34a07e1140fe	initial_submit	\N	\N	\N	provider_error	NETWORK_ERROR	unknown	\N	\N
37	149	llmtech	credit_history	production	2026-12-17 12:07:55.688542+05:30	2026-12-17 12:08:05.639082+05:30	9943	response_received	200	\N	31103fe2-6b47-40d0-9cec-b95658abda37	initial_submit	\N	\N	1e86a4e4-8c94-4fce-b46f-61183e5b7228-1797489525035	verified	\N	unknown	\N	\N
23	125	llmtech	aadhaar_validate	production	2026-12-14 17:28:00.470669+05:30	2026-12-14 17:28:00.961089+05:30	487	network_error	\N	\N	4e855450-1b9a-49d9-9160-2f2f7c654daf	initial_submit	\N	\N	\N	provider_error	NETWORK_ERROR	unknown	\N	\N
31	139	karza	driving_licence_verify	production	2026-12-16 17:16:58.636331+05:30	2026-12-16 17:17:10.822255+05:30	12009	timeout	\N	\N	a314e6bd-3de3-4049-b59b-94cfb0b16b05	initial_submit	\N	\N	\N	provider_error	TIMEOUT	unknown	\N	\N
24	128	karza-liveness	liveness_submit	production	2026-12-15 10:50:30.824141+05:30	2026-12-15 10:50:31.152318+05:30	322	network_error	\N	\N	b41ea1c9-23d5-4a5d-8630-1d6b8f4421c7	initial_submit	\N	\N	\N	provider_error	NETWORK_ERROR	unknown	\N	\N
25	130	karza-liveness	liveness_submit	production	2026-12-15 10:58:29.067701+05:30	2026-12-15 10:58:31.937013+05:30	2864	response_received	401	\N	504cc46f-2ade-4317-8898-36157bd30e1f	initial_submit	\N	\N	\N	provider_error	HTTP_401	unknown	\N	\N
32	140	karza	driving_licence_verify	production	2026-12-16 20:45:03.058612+05:30	2026-12-16 20:45:07.672405+05:30	4602	response_received	200	\N	bda8df8c-bc5c-4082-a49c-b0a64433d555	initial_submit	\N	\N	a5712a6f-4504-49c6-bfae-fdbebaca1409	verified	\N	unknown	\N	\N
33	141	llmtech	aadhaar_validate	production	2026-12-16 21:01:08.098118+05:30	2026-12-16 21:01:20.114399+05:30	12010	timeout	\N	\N	d62d0676-d7d1-47f3-9499-a14a297ad7a8	initial_submit	\N	\N	\N	provider_error	TIMEOUT	unknown	\N	\N
38	150	karza-liveness	liveness_submit	production	2026-12-17 12:21:24.502597+05:30	2026-12-17 12:21:26.695228+05:30	2187	response_received	200	\N	6e3c0f6b-8613-4c4d-b6d6-219381601dd5	initial_submit	\N	\N	05943800-a028-49ed-8c2a-c96f7b437bb2	processing	\N	unknown	\N	\N
34	142	llmtech	aadhaar_validate	production	2026-12-17 10:32:08.318653+05:30	2026-12-17 10:32:09.23819+05:30	902	response_received	200	\N	5ac95152-3f65-4a28-beb4-b7e696d166f0	initial_submit	\N	\N	016c6255-3c21-4197-b824-fe68479be702-1797483768594	verified	\N	unknown	\N	\N
35	147	llmtech	credit_history	production	2026-12-17 11:47:37.560839+05:30	2026-12-17 11:47:37.70005+05:30	129	network_error	\N	\N	e10ebdd3-4b66-428c-8ca8-4cf239014b9a	initial_submit	\N	\N	\N	provider_error	NETWORK_ERROR	unknown	\N	\N
39	150	karza-liveness	status	production	2026-12-17 12:38:38.441897+05:30	2026-12-17 12:38:38.865456+05:30	410	response_received	200	05943800-a028-49ed-8c2a-c96f7b437bb2	e49bd534-3126-49ab-8224-94d512a37190	status_poll	\N	\N	20fc4e8b-84b4-4b73-a0e4-4de2afa2e276	review_required	\N	unknown	\N	\N
42	150	karza-liveness	status	production	2026-12-17 12:58:36.775432+05:30	2026-12-17 12:58:37.381813+05:30	576	response_received	200	05943800-a028-49ed-8c2a-c96f7b437bb2	7ab0bf2e-23cd-4caf-a3a0-a07d298b2457	status_poll	41	\N	509f11f3-6937-44e4-8635-58eb9c500a65	review_required	\N	unknown	\N	\N
40	150	karza-liveness	status	production	2026-12-17 12:44:39.484436+05:30	2026-12-17 12:44:40.255035+05:30	761	response_received	200	05943800-a028-49ed-8c2a-c96f7b437bb2	4bbb50ea-ffe3-4f07-8938-1ce2b8882fa6	status_poll	39	\N	c456d296-a6ef-44ec-ab80-a8bb1884c0dd	review_required	\N	unknown	\N	\N
44	151	karza-liveness	status	production	2026-12-17 13:06:36.927168+05:30	2026-12-17 13:06:37.693693+05:30	760	response_received	200	17433f81-e141-49eb-a1ed-d2831ec5138e	a0992e21-1b5e-45ca-9b2e-e31aed8c48f8	status_poll	\N	\N	4faf7115-e757-4973-9214-bf75d9b684b7	review_required	\N	unknown	\N	\N
43	151	karza-liveness	liveness_submit	production	2026-12-17 13:06:07.17826+05:30	2026-12-17 13:06:09.825768+05:30	2639	response_received	200	\N	65fbea15-d6af-402b-be66-92c68dfdf7d0	initial_submit	\N	\N	17433f81-e141-49eb-a1ed-d2831ec5138e	processing	\N	unknown	\N	\N
45	152	karza-liveness	liveness_submit	production	2026-12-17 14:42:33.161981+05:30	2026-12-17 14:42:34.815745+05:30	1643	response_received	200	\N	91c9d6a3-730d-4f11-8d58-75f286600fa2	initial_submit	\N	\N	e437af12-8dd4-4ca0-822c-2c5a045c1f90	processing	\N	unknown	\N	\N
46	152	karza-liveness	status	production	2026-12-17 14:42:36.749765+05:30	2026-12-17 14:42:36.986279+05:30	234	response_received	200	e437af12-8dd4-4ca0-822c-2c5a045c1f90	b9e655e6-836a-4605-a184-464f33c6a843	status_poll	\N	\N	20919ddb-dfdb-494c-ad77-5c1e29bbf2d4	review_required	\N	unknown	\N	\N
47	153	karza-liveness	liveness_submit	production	2026-12-17 14:54:06.517795+05:30	2026-12-17 14:54:10.308208+05:30	3785	response_received	200	\N	544320dc-11ad-4333-93be-c0fe9a1dbc90	initial_submit	\N	\N	3d014ceb-8d49-41d6-9d64-998902252c9d	processing	\N	unknown	\N	\N
48	153	karza-liveness	status	production	2026-12-17 14:54:12.67941+05:30	2026-12-17 14:54:12.806775+05:30	124	response_received	200	3d014ceb-8d49-41d6-9d64-998902252c9d	ffe31b8b-5d7b-4190-bdbf-591e2e13b3ed	status_poll	\N	\N	afac0c0a-8cff-4a90-8113-c84d1fa9acda	review_required	\N	unknown	\N	\N
49	154	karza-liveness	liveness_submit	production	2026-12-17 15:10:17.454733+05:30	2026-12-17 15:10:25.535297+05:30	8066	response_received	200	\N	1e04059b-77bf-479c-8722-05030a7e3786	initial_submit	\N	\N	6c341a7a-cf64-48d9-9e5e-9a9222e59bf1	processing	\N	unknown	\N	\N
50	154	karza-liveness	status	production	2026-12-17 15:10:53.012898+05:30	2026-12-17 15:10:53.439525+05:30	420	response_received	200	6c341a7a-cf64-48d9-9e5e-9a9222e59bf1	6cc583bd-ff5e-4204-ba9b-5e2f22a2084f	status_poll	\N	\N	5713e66e-8bb8-4b5d-aa75-828b7e83f2f4	review_required	\N	unknown	\N	\N
63	167	coincircle	status	production	2026-12-21 12:28:00.904465+05:30	2026-12-21 12:28:01.27686+05:30	368	response_received	200	WV-CHECK-167	f9360722-6fb0-4816-972b-644ab4468ac5	status_poll	62	\N	\N	processing	\N	unknown	\N	\N
51	155	karza-liveness	liveness_submit	production	2026-12-17 15:26:01.860566+05:30	2026-12-17 15:26:04.56764+05:30	2701	response_received	200	\N	7db7d14b-51d9-49a0-b164-819c2dfdd6cf	initial_submit	\N	\N	590a42b9-b746-4ac6-9dbc-40c739a32a4f	processing	\N	unknown	\N	\N
52	155	karza-liveness	status	production	2026-12-17 15:26:09.572586+05:30	2026-12-17 15:26:10.005504+05:30	430	response_received	200	590a42b9-b746-4ac6-9dbc-40c739a32a4f	9242f3c9-f265-4ddc-aaa7-c9acae8c93ab	status_poll	\N	\N	aace2d73-518a-4cab-b58f-418a61baea54	processing	\N	unknown	\N	\N
53	155	karza-liveness	status	production	2026-12-17 15:26:39.721357+05:30	2026-12-17 15:26:40.184164+05:30	458	response_received	200	590a42b9-b746-4ac6-9dbc-40c739a32a4f	fa6af4e9-b30a-497c-933e-26c342b426d9	status_poll	52	\N	046cbf30-1d19-4d6e-b90f-f5b32c686a8c	verified	\N	unknown	\N	\N
64	167	coincircle	status	production	2026-12-21 12:28:30.942125+05:30	2026-12-21 12:28:31.18406+05:30	236	response_received	200	WV-CHECK-167	41873788-ce08-448a-a0f1-ed77806388f8	status_poll	63	\N	\N	processing	\N	unknown	\N	\N
54	156	llmtech	credit_history	production	2026-12-17 15:36:39.688478+05:30	2026-12-17 15:36:40.371902+05:30	680	network_error	\N	\N	bd1c0822-d547-49db-9964-075f233ff011	initial_submit	\N	\N	\N	provider_error	NETWORK_ERROR	unknown	\N	\N
55	157	llmtech	credit_history	production	2026-12-17 15:40:43.66947+05:30	2026-12-17 15:40:45.836566+05:30	2163	response_received	200	\N	641f9db1-5318-49dd-9344-06a818975931	initial_submit	\N	\N	a2ee0d61-bb86-4db8-a343-aa99c7f03c52-1797502285257	verified	\N	unknown	\N	\N
56	158	llmtech	aadhaar_validate	production	2026-12-18 10:49:20.707662+05:30	2026-12-18 10:49:21.023232+05:30	310	network_error	\N	\N	7e282327-509b-4f1f-895e-671964f04462	initial_submit	\N	\N	\N	provider_error	NETWORK_ERROR	unknown	\N	\N
65	167	coincircle	status	production	2026-12-21 12:29:00.945298+05:30	2026-12-21 12:29:01.219562+05:30	270	response_received	200	WV-CHECK-167	d3795c73-f7be-4626-8da8-b100aa74e8d9	status_poll	64	\N	\N	processing	\N	unknown	\N	\N
57	161	llmtech	aadhaar_validate	production	2026-12-19 10:30:37.803663+05:30	2026-12-19 10:31:01.610152+05:30	23801	response_received	200	\N	6240b1ba-0c14-40c0-99c2-c7e2511faeb3	initial_submit	\N	\N	a6d392ad-bc64-4357-a3c9-13d6510ee773-1797656503235	verified	\N	unknown	\N	\N
58	165	verifya2z	face_match	production	2026-12-21 12:17:00.178693+05:30	2026-12-21 12:17:01.044832+05:30	851	response_received	201	\N	e5de2803-6064-4d0c-8ca9-8f7db11610b8	initial_submit	\N	\N	\N	review_required	\N	unknown	\N	\N
72	169	coincircle	status	production	2026-12-21 13:16:36.935447+05:30	2026-12-21 13:16:37.26499+05:30	325	response_received	200	WV-CHECK-169	c826857e-131d-472f-8131-858412714cd0	status_poll	\N	\N	\N	processing	\N	unknown	\N	\N
59	166	verifya2z	face_match	production	2026-12-21 12:23:25.013315+05:30	2026-12-21 12:23:25.923082+05:30	904	response_received	200	\N	676e2401-3556-4681-9146-a2160120a5d6	initial_submit	\N	\N	\N	verified	\N	unknown	\N	\N
66	167	coincircle	status	production	2026-12-21 12:29:30.956586+05:30	2026-12-21 12:29:31.360178+05:30	397	response_received	200	WV-CHECK-167	b93cd7ce-b80e-4b08-8b59-4fb0b0ad37f8	status_poll	65	\N	\N	review_required	\N	unknown	\N	\N
60	167	coincircle	submit	production	2026-12-21 12:26:58.651897+05:30	2026-12-21 12:26:59.060873+05:30	406	response_received	202	\N	81df4ee7-693e-4db8-add9-ad3592bae777	initial_submit	\N	\N	\N	processing	\N	unknown	\N	\N
61	167	coincircle	status	production	2026-12-21 12:27:00.775332+05:30	2026-12-21 12:27:00.892661+05:30	112	response_received	200	WV-CHECK-167	8d7f2ca6-b78a-410c-9264-4bcf7f5e02a0	status_poll	\N	\N	\N	processing	\N	unknown	\N	\N
62	167	coincircle	status	production	2026-12-21 12:27:30.926161+05:30	2026-12-21 12:27:31.292476+05:30	361	response_received	200	WV-CHECK-167	9db147bf-d2ba-4460-9008-2e6ab364ba66	status_poll	61	\N	\N	processing	\N	unknown	\N	\N
67	168	coincircle	submit	production	2026-12-21 12:54:05.856779+05:30	2026-12-21 12:54:06.306845+05:30	443	response_received	202	\N	7252249c-074d-429c-bcd2-9ec9d0a8ce21	initial_submit	\N	\N	\N	processing	\N	unknown	\N	\N
73	169	coincircle	status	production	2026-12-21 13:17:06.936054+05:30	2026-12-21 13:17:07.328995+05:30	389	response_received	200	WV-CHECK-169	e9219660-96c6-4ac1-8130-e4527945bffa	status_poll	72	\N	\N	review_required	\N	unknown	\N	\N
68	168	coincircle	status	production	2026-12-21 12:54:31.205975+05:30	2026-12-21 12:54:31.487199+05:30	276	response_received	200	WV-CHECK-168	34e266b2-7473-4ade-b5ee-2458a1617d66	status_poll	\N	\N	\N	processing	\N	unknown	\N	\N
69	168	coincircle	status	production	2026-12-21 12:55:01.223494+05:30	2026-12-21 12:55:01.509966+05:30	277	response_received	200	WV-CHECK-168	fd738117-123c-43a7-938b-ce9bc181d722	status_poll	68	\N	\N	processing	\N	unknown	\N	\N
77	178	llmtech	aadhaar_validate	production	2026-12-22 12:25:41.489963+05:30	2026-12-22 12:25:41.929726+05:30	425	response_received	200	\N	93800078-8b3d-4e35-9dd5-380d4dc38d5e	initial_submit	\N	\N	d8aac942-ad81-4b61-811f-c932c77e5eb2-1797922587088	verified	\N	unknown	\N	\N
70	168	coincircle	status	production	2026-12-21 12:55:31.226881+05:30	2026-12-21 12:55:31.64478+05:30	414	response_received	200	WV-CHECK-168	62ee7a29-c0a1-4f4b-a3cb-1e71e11ca638	status_poll	69	\N	\N	review_required	\N	unknown	\N	\N
74	169	coincircle	status	production	2026-12-21 14:57:01.720353+05:30	2026-12-21 14:57:02.344302+05:30	609	response_received	200	WV-CHECK-169	a63216c7-c50e-4ce0-ba99-9b4b2cf3b5a3	status_poll	73	\N	\N	review_required	\N	unknown	\N	\N
71	169	coincircle	submit	production	2026-12-21 13:16:06.892309+05:30	2026-12-21 13:16:07.795815+05:30	894	response_received	202	\N	32f6b1ca-70e8-4c0d-8c09-c1e216b50f2a	initial_submit	\N	\N	\N	processing	\N	unknown	\N	\N
75	173	llmtech	aadhaar_validate	production	2026-12-21 16:58:05.158168+05:30	2026-12-21 16:58:29.267112+05:30	23949	response_received	200	\N	860385e1-e758-4211-b0e8-9b434dd7e37b	initial_submit	\N	\N	0360c9cf-0045-4dc4-8a56-bb58324322fe-1797852553302	verified	\N	unknown	\N	\N
76	174	llmtech	aadhaar_validate	production	2026-12-22 11:54:01.334127+05:30	2026-12-22 11:54:02.371615+05:30	1031	response_received	200	\N	f33ed50b-9de0-482d-8dc9-593d8306cc84	initial_submit	\N	\N	b24b6905-6029-4a56-bd66-705765630ba9-1797920687482	verified	\N	unknown	\N	\N
\.


--
-- TOC entry 5441 (class 0 OID 18967)
-- Dependencies: 237
-- Data for Name: verification_checks; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.verification_checks (id, request_id, check_type_id, check_slug, status, vendor, vendor_ref, result, started_at, completed_at) FROM stdin;
1	1	\N	identity-check	pending	\N	\N	\N	\N	\N
2	2	\N	identity-check	pending	\N	\N	\N	\N	\N
143	107	\N	credit-history-check	pending	\N	\N	\N	\N	\N
3	3	\N	identity-check	verified	mock	MOCK-87DE328D29	{"remark": "Record found and matched (MOCK). Replace with real vendor result.", "product": "identity", "idNumber": "3932 3537 1858", "verified": true, "checkedAt": "2026-11-21T15:09:15.900Z", "matchedName": "Shivam Shukla"}	2026-11-21 20:39:15.897104+05:30	2026-11-21 20:39:15.90151+05:30
89	58	\N	aadhar-check	verified	mock	MOCK-CB7BA6CE7D	{"remark": "Record found and matched (MOCK). Replace with real vendor result.", "product": "aadhaar", "evidence": {"lastFour": "7030", "documentType": "aadhaar"}, "idNumber": "2521 7694 7030", "verified": true, "checkedAt": "2026-11-25T12:13:17.651Z", "matchedName": "Sunny kumar"}	2026-11-25 17:43:17.655182+05:30	2026-11-25 17:43:17.658479+05:30
4	4	\N	address-proof-check	verified	mock	MOCK-034C398978	{"remark": "Record found and matched (MOCK). Replace with real vendor result.", "product": "address", "idNumber": "3932 3537 1858", "verified": true, "checkedAt": "2026-11-21T15:31:17.753Z", "matchedName": "Shivam Shukla"}	2026-11-21 21:01:17.752844+05:30	2026-11-21 21:01:17.754718+05:30
90	59	\N	pan-card-check	verified	mock	MOCK-ADA0EC97C5	{"remark": "Record found and matched (MOCK). Replace with real vendor result.", "product": "pan", "evidence": {"lastFour": "976S", "documentType": "pan"}, "idNumber": "JHDKS8976S", "verified": true, "checkedAt": "2026-11-26T07:34:43.448Z", "matchedName": "Shivam Shukla"}	2026-11-26 13:04:43.439026+05:30	2026-11-26 13:04:43.451176+05:30
5	5	\N	aadhar-check	verified	mock	MOCK-8EAA141453	{"remark": "Record found and matched (MOCK). Replace with real vendor result.", "product": "aadhaar", "idNumber": "3932 3537 1858", "verified": true, "checkedAt": "2026-11-23T06:47:08.311Z", "matchedName": "Shivam Shukla"}	2026-11-23 12:17:08.308585+05:30	2026-11-23 12:17:08.311888+05:30
6	6	\N	address-proof-check	verified	mock	MOCK-7694A74B20	{"remark": "Record found and matched (MOCK). Replace with real vendor result.", "product": "address", "idNumber": "3932 3537 1858", "verified": true, "checkedAt": "2026-11-23T06:53:33.805Z", "matchedName": "Shivam Shukla"}	2026-11-23 12:23:33.798694+05:30	2026-11-23 12:23:33.805879+05:30
91	60	\N	pan-card-check	verified	mock	MOCK-2AEBB0D41C	{"remark": "Record found and matched (MOCK). Replace with real vendor result.", "product": "pan", "evidence": {"lastFour": "093E", "documentType": "pan"}, "idNumber": "RBHPS5093E", "verified": true, "checkedAt": "2026-11-26T07:52:10.666Z", "matchedName": "Hid Reece"}	2026-11-26 13:22:10.628604+05:30	2026-11-26 13:22:10.673175+05:30
7	7	\N	digital-address-verification	verified	mock	MOCK-D40C16639D	{"remark": "Record found and matched (MOCK). Replace with real vendor result.", "product": "address_digital", "idNumber": "3932 3537 1858", "verified": true, "checkedAt": "2026-11-23T07:02:23.763Z", "matchedName": "Shivam Shukla"}	2026-11-23 12:32:23.731228+05:30	2026-11-23 12:32:23.763726+05:30
92	61	\N	pan-card-check	verified	mock	MOCK-6D1EBF66EB	{"remark": "Record found and matched (MOCK). Replace with real vendor result.", "product": "pan", "evidence": {"lastFour": "345Q", "documentType": "pan"}, "idNumber": "JSDHG2345Q", "verified": true, "checkedAt": "2026-11-26T08:19:08.734Z", "matchedName": "Aditya Raghav"}	2026-11-26 13:49:08.701792+05:30	2026-11-26 13:49:08.73536+05:30
8	8	\N	aadhar-check	verified	mock	MOCK-115A50F892	{"remark": "Record found and matched (MOCK). Replace with real vendor result.", "product": "aadhaar", "idNumber": "3932 3537 1858", "verified": true, "checkedAt": "2026-11-23T12:11:40.539Z", "matchedName": "Shivam Shukla"}	2026-11-23 17:41:40.536935+05:30	2026-11-23 17:41:40.545322+05:30
98	65	\N	din-through-pan-check	pending	\N	\N	\N	\N	\N
101	68	\N	aadhar-check	pending	\N	\N	\N	\N	\N
102	69	\N	aadhar-check	pending	llmtech	\N	{"remark": "Provider unavailable. Retry this check later."}	2026-11-27 10:04:12.279674+05:30	\N
19	18	\N	aadhar-check	pending	\N	\N	\N	\N	\N
20	18	\N	pan-card-check	pending	\N	\N	\N	\N	\N
30	24	\N	driving-license-check	verified	mock	MOCK-EBFCFC34E3	{"remark": "Record found and matched (MOCK). Replace with real vendor result.", "product": "driving_license", "evidence": {"lastFour": "9313", "documentType": "driving_license"}, "idNumber": "MH12-20010149313", "verified": true, "checkedAt": "2026-11-25T07:23:19.023Z", "matchedName": "Nivrutti Bodake "}	2026-11-25 12:53:19.021349+05:30	2026-11-25 12:53:19.025887+05:30
31	24	\N	criminal-court-record-check	verified	mock	MOCK-99C84A4FFB	{"remark": "Record found and matched (MOCK). Replace with real vendor result.", "product": "criminal_court", "evidence": {"lastFour": "655D", "documentType": "pan"}, "idNumber": "JKJHK7655D", "verified": true, "checkedAt": "2026-11-25T07:23:19.028Z", "matchedName": "Srl Dre"}	2026-11-25 12:53:19.027352+05:30	2026-11-25 12:53:19.029892+05:30
32	24	\N	aadhar-check	verified	mock	MOCK-0E50E15C11	{"remark": "Record found and matched (MOCK). Replace with real vendor result.", "product": "aadhaar", "evidence": {"lastFour": "7030", "documentType": "aadhaar"}, "idNumber": "2521 7694 7030", "verified": true, "checkedAt": "2026-11-25T07:23:19.031Z", "matchedName": "Sunny kumar"}	2026-11-25 12:53:19.03129+05:30	2026-11-25 12:53:19.032459+05:30
23	20	\N	aadhar-check	verified	mock	MOCK-02150A4970	{"remark": "Record found and matched (MOCK). Replace with real vendor result.", "product": "aadhaar", "evidence": {"lastFour": "1858", "documentType": "aadhaar"}, "idNumber": "3932 3537 1858", "verified": true, "checkedAt": "2026-11-24T09:33:20.491Z", "matchedName": "Shivam Shukla"}	2026-11-24 15:03:20.489146+05:30	2026-11-24 15:03:20.493679+05:30
24	20	\N	pan-card-check	verified	mock	MOCK-A586AD7ABC	{"remark": "Record found and matched (MOCK). Replace with real vendor result.", "product": "pan", "evidence": {"lastFour": "093E", "documentType": "pan"}, "idNumber": "RBHPS5093E", "verified": true, "checkedAt": "2026-11-24T09:33:20.495Z", "matchedName": "Raters Se Sanjay Kumar Shukla Te"}	2026-11-24 15:03:20.49544+05:30	2026-11-24 15:03:20.496788+05:30
25	21	\N	aadhar-check	pending	\N	\N	\N	\N	\N
26	21	\N	pan-card-check	pending	\N	\N	\N	\N	\N
27	22	\N	aadhar-check	verified	mock	MOCK-1751F0D5D0	{"remark": "Record found and matched (MOCK). Replace with real vendor result.", "product": "aadhaar", "evidence": {"lastFour": "1858", "documentType": "aadhaar"}, "idNumber": "3932 3537 1858", "verified": true, "checkedAt": "2026-11-24T09:43:36.467Z", "matchedName": "Shivam Shukla"}	2026-11-24 15:13:36.464912+05:30	2026-11-24 15:13:36.469559+05:30
28	22	\N	pan-card-check	verified	mock	MOCK-FC0987C114	{"remark": "Record found and matched (MOCK). Replace with real vendor result.", "product": "pan", "evidence": {"lastFour": "093E", "documentType": "pan"}, "idNumber": "RBHPS5093E", "verified": true, "checkedAt": "2026-11-24T09:43:36.472Z", "matchedName": "Raters Se Sanjay Kumar Shukla Te"}	2026-11-24 15:13:36.471753+05:30	2026-11-24 15:13:36.473984+05:30
29	23	\N	pan-card-check	verified	mock	MOCK-EB7628821C	{"remark": "Record found and matched (MOCK). Replace with real vendor result.", "product": "pan", "evidence": {"lastFour": "093E", "documentType": "pan"}, "idNumber": "RBHPS5093E", "verified": true, "checkedAt": "2026-11-24T10:38:07.942Z", "matchedName": "Raters Se Sanjay Kumar Shukla Te"}	2026-11-24 16:08:07.939228+05:30	2026-11-24 16:08:07.943896+05:30
139	103	\N	driving-license-check	review_required	karza	\N	{"remark": "The previous provider outcome is unconfirmed. Contact support with your verification reference before retrying."}	2026-12-16 17:16:58.592593+05:30	\N
95	63	\N	gst-through-pan-check	verified	mock	MOCK-3C14C1DD22	{"remark": "Demo lookup returned one linked GST registration.", "product": "pan_to_gst", "evidence": {"lastFour": "093E", "documentType": "pan"}, "linkedRecords": [{"gstin": "GST-MOCK-001", "registrationName": "Sample Business"}]}	2026-11-26 16:15:05.413019+05:30	2026-11-26 16:15:05.423744+05:30
144	108	\N	credit-history-check	pending	\N	\N	\N	\N	\N
148	112	\N	credit-history-check	review_required	llmtech	\N	{"remark": "The provider did not return a confirmed credit report."}	2026-12-17 11:53:15.292794+05:30	\N
152	116	\N	video-liveness-check	review_required	karza-liveness	e437af12-8dd4-4ca0-822c-2c5a045c1f90	{"remark": "The provider did not return a confirmed liveness result. Contact support with your verification reference."}	2026-12-17 14:42:36.740906+05:30	\N
168	132	\N	criminal-court-record-check	review_required	coincircle	WV-CHECK-168	{"remark": "Possible court record match. Review is required."}	2026-12-21 12:55:31.224349+05:30	\N
156	120	\N	credit-history-check	review_required	llmtech	\N	{"remark": "The previous provider outcome is unconfirmed. Contact support with your verification reference before retrying."}	2026-12-17 15:36:39.675576+05:30	\N
160	124	\N	aadhar-check	pending	\N	\N	\N	\N	\N
165	129	\N	face-match-check	review_required	verifya2z	\N	{"remark": "The provider returned an unknown result."}	2026-12-21 12:17:00.133279+05:30	\N
174	136	\N	aadhar-check	verified	llmtech	\N	{"remark": "Provider confirmed the Aadhaar number.", "outcome": "match", "evidence": {"lastFour": "1858", "documentType": "aadhaar"}, "aadhaarDetails": {"state": "Uttarakhand", "gender": "Male", "ageRange": "20-30", "mobileLinked": true}}	2026-12-22 11:54:01.305402+05:30	2026-12-22 11:54:02.405362+05:30
140	104	\N	driving-license-check	verified	karza	\N	{"remark": "Provider confirmed the driving licence.", "outcome": "match", "evidence": {"lastFour": "7881", "documentType": "driving_license"}, "providerStatus": 101, "providerReportFields": [["Licence status", "Active"], ["Issue date", "16-09-2013"], ["Non-transport validity", "10-08-2027"], ["Vehicle classes", "LMV, MCWG"]]}	2026-12-16 20:45:03.010064+05:30	2026-12-16 20:45:07.715906+05:30
145	109	\N	credit-history-check	pending	\N	\N	\N	\N	\N
149	113	\N	credit-history-check	verified	llmtech	\N	{"remark": "Credit report retrieved. The bureau score is shown in the report.", "outcome": "match", "evidence": {"lastFour": "604G", "documentType": "pan"}, "providerReportFields": [["Credit report", "Retrieved"], ["Bureau score", "766"], ["Credit accounts", "13"], ["Active accounts", "8"], ["Closed accounts", "5"], ["Defaulted accounts", "0"], ["Total outstanding", "Rs. 6,40,860"]]}	2026-12-17 12:07:55.66835+05:30	2026-12-17 12:08:05.661882+05:30
153	117	\N	video-liveness-check	review_required	karza-liveness	3d014ceb-8d49-41d6-9d64-998902252c9d	{"remark": "The provider did not return a confirmed liveness result. Contact support with your verification reference."}	2026-12-17 14:54:12.67581+05:30	\N
169	133	\N	criminal-court-record-check	review_required	coincircle	WV-CHECK-169	{"remark": "Possible court record match. Review is required.", "providerReportFields": [["Court records", "85 name matches found"], ["Search scope", "Bulandshahr, Uttar Pradesh · 5 years"], ["Risk level", "Medium (score 55)"], ["Risk noted", "Multiple pending traffic and minor criminal challans under the Motor Vehicle Act and BNSS"]]}	2026-12-21 14:57:01.710566+05:30	\N
157	121	\N	credit-history-check	verified	llmtech	\N	{"remark": "Credit report retrieved. The bureau score is shown in the report.", "outcome": "match", "evidence": {"lastFour": "525K", "documentType": "pan"}, "providerReportFields": [["Credit report", "Retrieved"], ["Bureau score", "817"], ["Credit accounts", "35"], ["Active accounts", "16"], ["Closed accounts", "19"], ["Defaulted accounts", "0"], ["Total outstanding", "Rs. 6,14,258"]]}	2026-12-17 15:40:43.652552+05:30	2026-12-17 15:40:45.85666+05:30
175	137	\N	aadhar-check	pending	\N	\N	\N	\N	\N
161	125	\N	aadhar-check	verified	llmtech	\N	{"remark": "Valid Authentication", "outcome": "match", "evidence": {"lastFour": "8143", "documentType": "aadhaar"}, "aadhaarDetails": {"state": "Uttar Pradesh", "gender": "Male", "ageRange": "20-30", "mobileLinked": true}}	2026-12-19 10:30:37.768085+05:30	2026-12-19 10:31:01.617608+05:30
162	126	\N	face-match-check	pending	\N	\N	\N	\N	\N
166	130	\N	face-match-check	verified	verifya2z	\N	{"remark": "The submitted faces matched.", "outcome": "match", "evidence": {"lastFour": "7030", "documentType": "aadhaar"}, "faceScore": 97.83}	2026-12-21 12:23:24.976864+05:30	2026-12-21 12:23:25.928308+05:30
141	105	\N	aadhar-check	review_required	llmtech	\N	{"remark": "The previous provider outcome is unconfirmed. Contact support with your verification reference before retrying."}	2026-12-16 21:01:08.084606+05:30	\N
146	110	\N	credit-history-check	pending	\N	\N	\N	\N	\N
167	131	\N	criminal-court-record-check	review_required	coincircle	WV-CHECK-167	{"remark": "Possible court record match. Review is required."}	2026-12-21 12:29:30.952143+05:30	\N
170	134	\N	credit-history-check	pending	\N	\N	\N	\N	\N
171	134	\N	aadhar-check	pending	\N	\N	\N	\N	\N
172	134	\N	driving-license-check	pending	\N	\N	\N	\N	\N
176	138	\N	aadhar-check	pending	\N	\N	\N	\N	\N
177	138	\N	credit-history-check	pending	\N	\N	\N	\N	\N
150	114	\N	video-liveness-check	review_required	karza-liveness	05943800-a028-49ed-8c2a-c96f7b437bb2	{"remark": "The provider did not return a confirmed liveness result. Contact support with your verification reference."}	2026-12-17 12:58:36.762141+05:30	\N
154	118	\N	video-liveness-check	review_required	karza-liveness	6c341a7a-cf64-48d9-9e5e-9a9222e59bf1	{"remark": "The provider did not return a confirmed liveness result. Contact support with your verification reference."}	2026-12-17 15:10:53.009263+05:30	\N
158	122	\N	aadhar-check	review_required	llmtech	\N	{"remark": "The previous provider outcome is unconfirmed. Contact support with your verification reference before retrying."}	2026-12-18 10:49:20.688759+05:30	\N
163	127	\N	face-match-check	pending	\N	\N	\N	\N	\N
142	106	\N	aadhar-check	verified	llmtech	\N	{"remark": "Provider confirmed the Aadhaar number.", "outcome": "match", "evidence": {"lastFour": "1858", "documentType": "aadhaar"}, "aadhaarDetails": {"state": "Uttarakhand", "gender": "Male", "ageRange": "20-30", "mobileLinked": true}}	2026-12-17 10:32:08.290336+05:30	2026-12-17 10:32:09.254145+05:30
173	135	\N	aadhar-check	verified	llmtech	\N	{"remark": "Valid Authentication", "outcome": "match", "evidence": {"lastFour": "7030", "documentType": "aadhaar"}, "aadhaarDetails": {"state": "Uttar Pradesh", "gender": "Male", "ageRange": "20-30", "mobileLinked": true}}	2026-12-21 16:58:05.140508+05:30	2026-12-21 16:58:29.27593+05:30
147	111	\N	credit-history-check	review_required	llmtech	\N	{"remark": "The previous provider outcome is unconfirmed. Contact support with your verification reference before retrying."}	2026-12-17 11:47:37.538488+05:30	\N
178	139	\N	aadhar-check	verified	llmtech	\N	{"remark": "Provider confirmed the Aadhaar number.", "outcome": "match", "evidence": {"lastFour": "1858", "documentType": "aadhaar"}, "aadhaarDetails": {"state": "Uttarakhand", "gender": "Male", "ageRange": "20-30", "mobileLinked": true}}	2026-12-22 12:25:41.448196+05:30	2026-12-22 12:25:41.938994+05:30
103	70	\N	aadhar-check	verified	llmtech	\N	{"remark": "Provider confirmed the Aadhaar number.", "outcome": "match", "evidence": {"lastFour": "7030", "documentType": "aadhaar"}, "aadhaarDetails": {"state": "Uttar Pradesh", "gender": "Male", "ageRange": "20-30", "mobileLinked": true}}	2026-11-27 10:29:13.648987+05:30	2026-11-27 10:29:14.284856+05:30
104	71	\N	aadhar-check	pending	\N	\N	\N	\N	\N
105	72	\N	voter-id-check	pending	\N	\N	\N	\N	\N
106	73	\N	criminal-court-record-check	pending	\N	\N	\N	\N	\N
107	74	\N	global-database-check	pending	\N	\N	\N	\N	\N
108	75	\N	global-database-check	pending	\N	\N	\N	\N	\N
109	76	\N	din-through-pan-check	pending	\N	\N	\N	\N	\N
110	77	\N	credit-history-check	pending	\N	\N	\N	\N	\N
151	115	\N	video-liveness-check	review_required	karza-liveness	17433f81-e141-49eb-a1ed-d2831ec5138e	{"remark": "The provider did not return a confirmed liveness result. Contact support with your verification reference."}	2026-12-17 13:06:36.922304+05:30	\N
111	78	\N	aadhar-check	verified	llmtech	\N	{"remark": "Provider confirmed the Aadhaar number.", "outcome": "match", "evidence": {"lastFour": "7030", "documentType": "aadhaar"}, "aadhaarDetails": {"state": "Uttar Pradesh", "gender": "Male", "ageRange": "20-30", "mobileLinked": true}}	2026-11-27 14:33:30.772946+05:30	2026-11-27 14:33:32.451375+05:30
112	79	\N	employment-check	pending	\N	\N	\N	\N	\N
113	79	\N	credit-history-check	pending	\N	\N	\N	\N	\N
114	80	\N	aadhar-check	pending	\N	\N	\N	\N	\N
115	81	\N	aadhar-check	pending	\N	\N	\N	\N	\N
116	81	\N	criminal-court-record-check	pending	\N	\N	\N	\N	\N
117	82	\N	video-liveness-check	pending	\N	\N	\N	\N	\N
118	83	\N	video-liveness-check	pending	\N	\N	\N	\N	\N
119	84	\N	video-liveness-check	pending	\N	\N	\N	\N	\N
120	85	\N	video-liveness-check	pending	\N	\N	\N	\N	\N
121	86	\N	video-liveness-check	pending	\N	\N	\N	\N	\N
122	87	\N	video-liveness-check	pending	\N	\N	\N	\N	\N
123	88	\N	video-liveness-check	review_required	karza-liveness	\N	{"remark": "The provider did not return a confirmed liveness result. Contact support with your verification reference."}	2026-12-14 17:13:58.688285+05:30	\N
124	89	\N	video-liveness-check	review_required	karza-liveness	\N	{"remark": "The provider did not return a confirmed liveness result. Contact support with your verification reference."}	2026-12-14 17:24:11.75021+05:30	\N
125	90	\N	aadhar-check	review_required	llmtech	\N	{"remark": "The previous provider outcome is unconfirmed. Contact support with your verification reference before retrying."}	2026-12-14 17:28:00.458643+05:30	\N
126	91	\N	aadhar-check	pending	\N	\N	\N	\N	\N
127	91	\N	pan-card-check	pending	\N	\N	\N	\N	\N
155	119	\N	video-liveness-check	verified	karza-liveness	590a42b9-b746-4ac6-9dbc-40c739a32a4f	{"remark": "Liveness and face match passed.", "outcome": "match", "liveness": {"isLive": true, "isOtpMatch": true, "isFaceMatch": true, "livenessScore": 99.2722606652657, "faceMatchScore": 98.0332347826087, "isFaceDetected": true, "isFaceConsistent": true, "areMultipleFacesDetected": false}}	2026-12-17 15:26:39.70065+05:30	2026-12-17 15:26:40.230072+05:30
128	92	\N	video-liveness-check	review_required	karza-liveness	\N	{"remark": "The provider did not return a confirmed liveness result. Contact support with your verification reference."}	2026-12-15 10:50:30.75879+05:30	\N
129	93	\N	video-liveness-check	pending	\N	\N	\N	\N	\N
164	128	\N	face-match-check	pending	\N	\N	\N	\N	\N
130	94	\N	video-liveness-check	review_required	karza-liveness	\N	{"remark": "The provider did not return a confirmed liveness result. Contact support with your verification reference."}	2026-12-15 10:58:29.057414+05:30	\N
131	95	\N	video-liveness-check	pending	\N	\N	\N	\N	\N
132	96	\N	video-liveness-check	pending	\N	\N	\N	\N	\N
133	97	\N	video-liveness-check	review_required	karza-liveness	\N	{"remark": "The provider did not return a confirmed liveness result. Contact support with your verification reference."}	2026-12-15 11:42:31.666272+05:30	\N
134	98	\N	video-liveness-check	review_required	karza-liveness	\N	{"remark": "The provider did not return a confirmed liveness result. Contact support with your verification reference."}	2026-12-15 11:59:07.974595+05:30	\N
135	99	\N	video-liveness-check	review_required	karza-liveness	\N	{"remark": "The provider did not return a confirmed liveness result. Contact support with your verification reference."}	2026-12-15 12:02:08.988429+05:30	\N
136	100	\N	video-liveness-check	review_required	karza-liveness	\N	{"remark": "The provider did not return a confirmed liveness result. Contact support with your verification reference."}	2026-12-15 12:14:33.881658+05:30	\N
137	101	\N	video-liveness-check	pending	\N	\N	\N	\N	\N
138	102	\N	driving-license-check	review_required	karza	\N	{"remark": "The previous provider outcome is unconfirmed. Contact support with your verification reference before retrying."}	2026-12-16 14:54:28.146017+05:30	\N
\.


--
-- TOC entry 5439 (class 0 OID 18938)
-- Dependencies: 235
-- Data for Name: verification_requests; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.verification_requests (id, user_id, order_id, service_id, reference_no, status, created_at, updated_at, digest) FROM stdin;
1	2	1	\N	WV-2026-000001	pending	2026-11-21 19:15:48.509704+05:30	2026-11-21 19:15:48.509704+05:30	\N
65	5	64	\N	WV-2026-000065	pending	2026-11-26 17:16:11.784613+05:30	2026-11-26 17:16:11.784613+05:30	\N
2	4	2	\N	WV-2026-000002	pending	2026-11-21 19:48:23.521195+05:30	2026-11-21 19:48:23.521195+05:30	\N
3	4	3	\N	WV-2026-000003	completed	2026-11-21 19:57:59.23897+05:30	2026-11-21 20:39:15.906549+05:30	\N
4	4	4	\N	WV-2026-000004	completed	2026-11-21 21:00:18.042097+05:30	2026-11-21 21:01:17.756663+05:30	\N
24	5	23	\N	WV-2026-000024	completed	2026-11-24 17:50:48.919357+05:30	2026-11-25 12:53:19.08657+05:30	59da70db867f25175c81d20467a477f542880a86501feecd6a65d284b15a750b
5	4	5	\N	WV-2026-000005	completed	2026-11-23 12:15:59.018054+05:30	2026-11-23 12:17:08.31547+05:30	\N
6	4	6	\N	WV-2026-000006	completed	2026-11-23 12:22:23.107488+05:30	2026-11-23 12:23:33.811587+05:30	71ecb2e20cbc685d6e25ed090d86a43b6f7acd766fbff600d4ddfaed8b5749f0
74	5	73	\N	WV-2026-000074	pending	2026-11-27 11:56:32.621876+05:30	2026-11-27 11:56:32.621876+05:30	\N
68	5	67	\N	WV-2026-000068	pending	2026-11-26 18:59:06.116115+05:30	2026-11-26 18:59:06.116115+05:30	\N
7	4	7	\N	WV-2026-000007	completed	2026-11-23 12:31:49.694877+05:30	2026-11-23 12:36:34.92346+05:30	60b039b6e393b13e22fa740e20544297ca2e89795013502143bfe199d2444eda
8	5	9	\N	WV-2026-000008	completed	2026-11-23 17:41:11.836112+05:30	2026-11-23 17:41:40.552627+05:30	893f1310df7b4d8d74934e20850dbb6c1c3cdb6d16d9fb56589ceb18debfe76b
69	5	68	\N	WV-2026-000069	in_progress	2026-11-27 10:03:07.308444+05:30	2026-11-27 10:04:12.823456+05:30	6c78367383edd9d9372ebf858de258ed47f40cc1ce102a8df63486e17cfc0603
59	5	58	\N	WV-2026-000059	completed	2026-11-26 13:03:27.430158+05:30	2026-11-26 13:04:43.466856+05:30	65ef6a1c733b9d7f4677d9cf273de2d9db3679c14e5a796aeeb9f5bebc913db7
75	5	74	\N	WV-2026-000075	pending	2026-11-27 11:57:06.230613+05:30	2026-11-27 11:57:06.230613+05:30	\N
76	5	75	\N	WV-2026-000076	pending	2026-11-27 11:58:55.792036+05:30	2026-11-27 11:58:55.792036+05:30	\N
77	5	76	\N	WV-2026-000077	pending	2026-11-27 12:22:32.447192+05:30	2026-11-27 12:22:32.447192+05:30	\N
70	5	69	\N	WV-2026-000070	completed	2026-11-27 10:06:01.641203+05:30	2026-11-27 10:29:14.296852+05:30	0fc5255a44b38ae01e78caf648de25e4cb8756590a3f4174fdc35aba74f79c5e
71	5	70	\N	WV-2026-000071	pending	2026-11-27 10:36:43.044523+05:30	2026-11-27 10:36:43.044523+05:30	\N
72	5	71	\N	WV-2026-000072	pending	2026-11-27 11:11:15.865508+05:30	2026-11-27 11:11:15.865508+05:30	\N
20	5	19	\N	WV-2026-000020	completed	2026-11-24 15:01:32.306359+05:30	2026-11-24 15:03:20.536608+05:30	4bfcaeeb40911d721cf15c1d1a45bcd882ca8b77c84e772dd0056c3f6dac42ca
73	5	72	\N	WV-2026-000073	pending	2026-11-27 11:11:36.609647+05:30	2026-11-27 11:11:36.609647+05:30	\N
21	5	20	\N	WV-2026-000021	pending	2026-11-24 15:09:36.335844+05:30	2026-11-24 15:09:36.335844+05:30	\N
58	5	57	\N	WV-2026-000058	completed	2026-11-25 17:42:13.284644+05:30	2026-11-25 17:43:17.666649+05:30	097126c9b9473de60fea74d726ad44b38177983f701209e5b93f6a9e3207303d
78	5	77	\N	WV-2026-000078	completed	2026-11-27 14:31:50.320288+05:30	2026-11-27 14:33:32.470577+05:30	b5df69065974744e8317cf5031f278e5e683365c16f31b82e121159c70ac54a5
18	5	17	\N	WV-2026-000018	pending	2026-11-24 14:53:15.466704+05:30	2026-11-24 14:53:15.466704+05:30	\N
60	5	59	\N	WV-2026-000060	completed	2026-11-26 13:19:44.71364+05:30	2026-11-26 13:22:10.699972+05:30	6f3d41fbea8b0bfbf63e97c4ce6492eaa3f2fdfd1ff4b663b6bb337a3d5cfe47
22	5	21	\N	WV-2026-000022	completed	2026-11-24 15:11:41.083563+05:30	2026-11-24 15:13:36.485228+05:30	96ff711a25f7f1e7b273dcf8776834637be6f36098f44e99198c12dbb588d5b9
79	5	78	\N	WV-2026-000079	pending	2026-11-30 12:21:08.767052+05:30	2026-11-30 12:21:08.767052+05:30	\N
23	5	22	\N	WV-2026-000023	completed	2026-11-24 15:59:32.983633+05:30	2026-11-24 16:08:07.966463+05:30	54c751cf1c39cb9b0733384eb725cf52f832c06731306bb95f6dc1d89314d501
80	4	79	\N	WV-2026-000080	pending	2026-11-30 17:00:10.151642+05:30	2026-11-30 17:00:10.151642+05:30	\N
61	5	60	\N	WV-2026-000061	completed	2026-11-26 13:38:17.749003+05:30	2026-11-26 13:49:08.748486+05:30	4a725745d3bd2f61c5db7976bae06a2c03487851acf9ba18c12f489266c7b7ee
81	5	80	\N	WV-2026-000081	pending	2026-12-01 17:12:45.19607+05:30	2026-12-01 17:12:45.19607+05:30	\N
82	5	81	\N	WV-2026-000082	pending	2026-12-14 13:02:17.221224+05:30	2026-12-14 13:02:17.221224+05:30	\N
83	5	82	\N	WV-2026-000083	pending	2026-12-14 14:48:13.572814+05:30	2026-12-14 14:48:13.572814+05:30	\N
63	5	62	\N	WV-2026-000063	completed	2026-11-26 16:13:17.76833+05:30	2026-11-26 16:15:05.439255+05:30	bee4dc2cf90fc6971fca3b09fb897488b731237a5355c8b124d41d93979552d9
84	5	83	\N	WV-2026-000084	pending	2026-12-14 14:50:26.99153+05:30	2026-12-14 14:50:26.99153+05:30	\N
85	5	84	\N	WV-2026-000085	pending	2026-12-14 14:51:22.075568+05:30	2026-12-14 14:51:22.075568+05:30	\N
86	5	85	\N	WV-2026-000086	pending	2026-12-14 14:52:15.74122+05:30	2026-12-14 14:52:15.74122+05:30	\N
87	5	86	\N	WV-2026-000087	pending	2026-12-14 17:03:16.219045+05:30	2026-12-14 17:03:16.219045+05:30	\N
88	5	87	\N	WV-2026-000088	review_required	2026-12-14 17:12:10.066939+05:30	2026-12-14 17:13:59.313246+05:30	eff28e6c4b6d7765ddc2666d5bf6e09d862cdc2abf154cf1fadfef01b7cf68d2
89	5	88	\N	WV-2026-000089	review_required	2026-12-14 17:22:53.548608+05:30	2026-12-14 17:24:11.880978+05:30	00eff88fcd5344a1d18e6040b3008f6b7da36cb3a7c4829ae7aa700662cc6a88
90	5	89	\N	WV-2026-000090	review_required	2026-12-14 17:26:19.494214+05:30	2026-12-14 17:28:00.969055+05:30	6166fed53dcc60b9aac7d6d336fb58ba565f851143977700d730cfd14b61c5e5
91	5	90	\N	WV-2026-000091	pending	2026-12-14 17:28:48.171616+05:30	2026-12-14 17:28:48.171616+05:30	\N
92	5	91	\N	WV-2026-000092	review_required	2026-12-15 10:48:35.725402+05:30	2026-12-15 10:50:31.161343+05:30	11542046f4ba7fd2a6b1741f996904cf74de8466d17185aa918b2f6bf589e8e3
93	5	92	\N	WV-2026-000093	pending	2026-12-15 10:56:41.793306+05:30	2026-12-15 10:56:41.793306+05:30	\N
94	5	93	\N	WV-2026-000094	review_required	2026-12-15 10:57:47.144844+05:30	2026-12-15 10:58:31.944865+05:30	5513b14cf381086733d34b715f2661bbd1f4652542d42b218121e21c54febf5d
95	5	94	\N	WV-2026-000095	pending	2026-12-15 11:18:05.884263+05:30	2026-12-15 11:18:05.884263+05:30	\N
96	5	95	\N	WV-2026-000096	pending	2026-12-15 11:18:33.483676+05:30	2026-12-15 11:18:33.483676+05:30	\N
97	5	96	\N	WV-2026-000097	review_required	2026-12-15 11:41:47.206636+05:30	2026-12-15 11:42:36.787356+05:30	a70a7313c8b1cc830d1a3b4e70cdc17c54b5d20af7730d62432377acb6d2178f
98	5	97	\N	WV-2026-000098	review_required	2026-12-15 11:58:24.591527+05:30	2026-12-15 11:59:08.173994+05:30	44660848dc4ea97cb14d710371a010280a38d2ada4bf06e57ba7ad14b3699deb
99	5	98	\N	WV-2026-000099	review_required	2026-12-15 12:01:32.536836+05:30	2026-12-15 12:02:11.839625+05:30	1099ef0980f95aca3184cd6a902aae1bd82d4019f84eb3c57b6cdd2538bf085d
100	5	99	\N	WV-2026-000100	review_required	2026-12-15 12:13:53.772207+05:30	2026-12-15 12:14:36.494831+05:30	6fd6fa4f988ebbbf8ea39970c9d1349efb9a6da201758de8be5a086de7a45781
101	5	100	\N	WV-2026-000101	pending	2026-12-15 14:44:40.898629+05:30	2026-12-15 14:44:40.898629+05:30	\N
102	5	101	\N	WV-2026-000102	review_required	2026-12-16 14:47:14.115783+05:30	2026-12-16 14:54:32.878776+05:30	a8c697b39e3f28123a9ac37ebc918cbc89d115925d72569d132afa09702b509c
103	5	102	\N	WV-2026-000103	review_required	2026-12-16 17:15:52.560952+05:30	2026-12-16 17:17:10.832791+05:30	97eb42d4bfd84aba9df629f6d5abeff02d03afe73b231a2564b81a95885a4436
104	5	103	\N	WV-2026-000104	completed	2026-12-16 20:43:48.812749+05:30	2026-12-16 20:45:07.722318+05:30	fca3f2720c56e9b1c428171776d2e9bcb5139ed49b09321dfd5c8f74a0157434
106	5	105	\N	WV-2026-000106	completed	2026-12-17 10:31:17.982021+05:30	2026-12-17 10:32:09.25972+05:30	f693d6e2a791e569e39d82f6264acc44e75e4633b39dc17a52e56aff900d161a
105	5	104	\N	WV-2026-000105	review_required	2026-12-16 20:59:33.473322+05:30	2026-12-16 21:01:20.126505+05:30	0be3fa04445887b2226f8d9e088ad38974829a4da0a4fb6a0396e4d95639a404
107	5	106	\N	WV-2026-000107	pending	2026-12-17 11:02:11.340134+05:30	2026-12-17 11:02:11.340134+05:30	\N
108	5	107	\N	WV-2026-000108	pending	2026-12-17 11:27:43.377135+05:30	2026-12-17 11:27:43.377135+05:30	\N
109	5	108	\N	WV-2026-000109	pending	2026-12-17 11:37:26.008278+05:30	2026-12-17 11:37:26.008278+05:30	\N
110	5	109	\N	WV-2026-000110	pending	2026-12-17 11:38:51.008426+05:30	2026-12-17 11:38:51.008426+05:30	\N
111	5	110	\N	WV-2026-000111	review_required	2026-12-17 11:46:41.786695+05:30	2026-12-17 11:47:37.717777+05:30	4b43af997906829cf582288b8277691d3f1b273a79fb78be94b06d5521e3169a
112	5	111	\N	WV-2026-000112	review_required	2026-12-17 11:52:19.650084+05:30	2026-12-17 11:53:22.525723+05:30	3de72d39b9431960635d133e4a34a4383b11dd9b277f75d58812467e45b24d34
113	5	112	\N	WV-2026-000113	completed	2026-12-17 12:03:06.94763+05:30	2026-12-17 12:08:05.66805+05:30	5972fc9f3a548c27e372e858ed938b9a62d5b618987679f501313ccb9d393d71
114	5	113	\N	WV-2026-000114	review_required	2026-12-17 12:20:27.842722+05:30	2026-12-17 12:58:37.411491+05:30	b32f3acd63e3f810dd06c9b8c6c2716a89c8be44c11d867f9c290410cf2486bf
115	5	114	\N	WV-2026-000115	review_required	2026-12-17 13:05:12.389988+05:30	2026-12-17 13:06:37.755064+05:30	c6d9b3742aba9bf79c7c705e5c3f1c94019cc57478c8f2905f5dc1c0c440d114
116	5	115	\N	WV-2026-000116	review_required	2026-12-17 14:41:46.584516+05:30	2026-12-17 14:42:37.009352+05:30	748a1ba93d289674e253d20ead00570359b45f9e258c424ba751933dd113179c
117	5	116	\N	WV-2026-000117	review_required	2026-12-17 14:53:16.225962+05:30	2026-12-17 14:54:12.832009+05:30	841847b8d4cac7b067695e4419eedddc1e3561796ef093a2ae8caa140851c26e
118	5	117	\N	WV-2026-000118	review_required	2026-12-17 15:08:37.590474+05:30	2026-12-17 15:10:53.46972+05:30	dde588799af59e23734a86352a21de563ce9c2d187e8646bdb00aedcff08ec05
121	5	120	\N	WV-2026-000121	completed	2026-12-17 15:38:17.270559+05:30	2026-12-17 15:40:45.85958+05:30	5aeab4cf13de3a39b6499ce236632a158ada790e7bbaab7ee6c089161e95ae9d
119	5	118	\N	WV-2026-000119	completed	2026-12-17 15:25:17.428306+05:30	2026-12-17 15:26:40.237351+05:30	39d068e91cce2b2f4f2e1467d5f22490ff49924007f4667c854fd039fc5a472c
120	5	119	\N	WV-2026-000120	review_required	2026-12-17 15:34:21.121726+05:30	2026-12-17 15:36:40.383563+05:30	3d6bbe4c9a2873bca06f5da793c82b6f42fddebed58678816cff318c20b7e40b
122	5	121	\N	WV-2026-000122	review_required	2026-12-18 10:47:28.895274+05:30	2026-12-18 10:49:21.033632+05:30	3fb7c76b386ba144ef5f9b4e3b0915fc5599f172e213013f2415a99ba8d53d2d
124	15	123	\N	WV-2026-000124	pending	2026-12-18 14:20:13.776539+05:30	2026-12-18 14:20:13.776539+05:30	\N
125	5	124	\N	WV-2026-000125	completed	2026-12-19 10:27:41.911713+05:30	2026-12-19 10:31:01.620156+05:30	f97b88d38ccc5bde19f5e6163509e915332144539d920a1a63cbc9735c9eaa48
126	5	125	\N	WV-2026-000126	pending	2026-12-21 11:59:23.174994+05:30	2026-12-21 11:59:23.174994+05:30	\N
127	5	126	\N	WV-2026-000127	pending	2026-12-21 12:03:59.981947+05:30	2026-12-21 12:03:59.981947+05:30	\N
128	5	127	\N	WV-2026-000128	pending	2026-12-21 12:10:47.138571+05:30	2026-12-21 12:10:47.138571+05:30	\N
129	5	128	\N	WV-2026-000129	review_required	2026-12-21 12:16:17.766677+05:30	2026-12-21 12:17:01.055688+05:30	fabc57e15e17025802b22bb7153e2db0daea70d601537607009de608af861ab9
130	5	129	\N	WV-2026-000130	completed	2026-12-21 12:22:37.24572+05:30	2026-12-21 12:23:25.931347+05:30	196cdd4f822c9266cf1ca43fbc067276f35b76c031c6fae43285aeacc1aa74e7
131	5	130	\N	WV-2026-000131	review_required	2026-12-21 12:25:59.307565+05:30	2026-12-21 12:29:31.511177+05:30	35737986c987a9347c6e75c8d023bf72f0a27734491d529a789ba992f55029ca
136	5	135	\N	WV-2026-000136	completed	2026-12-22 11:52:59.1325+05:30	2026-12-22 11:54:02.411364+05:30	fa84d831dca79f765034e619da9fa9fe1398c78f0e35278f436f9fb5fbdbb95f
137	5	136	\N	WV-2026-000137	pending	2026-12-22 12:18:34.243021+05:30	2026-12-22 12:18:34.243021+05:30	\N
132	5	131	\N	WV-2026-000132	review_required	2026-12-21 12:53:02.557606+05:30	2026-12-21 12:55:31.863674+05:30	2abe457a8a176d8323dedc20ab334a8474edf5b5d5eb9250bd55a44f1beae837
133	5	132	\N	WV-2026-000133	review_required	2026-12-21 13:13:15.44116+05:30	2026-12-21 14:57:02.505004+05:30	52c94f332ecc088b63c73ed8b600b6fafa2b2d52b8d53d29fb5b72edc474a9eb
134	5	133	\N	WV-2026-000134	pending	2026-12-21 15:22:56.172573+05:30	2026-12-21 15:22:56.172573+05:30	\N
135	5	134	\N	WV-2026-000135	completed	2026-12-21 16:56:16.235399+05:30	2026-12-21 16:58:29.281169+05:30	6ab5108fa126cca4c533c5fd11666ff7c5c36d58951d8f3d6b71c717f4495f34
138	5	137	\N	WV-2026-000138	pending	2026-12-22 12:20:37.633972+05:30	2026-12-22 12:20:37.633972+05:30	\N
139	5	138	\N	WV-2026-000139	completed	2026-12-22 12:25:01.940424+05:30	2026-12-22 12:25:41.945796+05:30	2a8d81ba7b14bf0d53ff7434b012fc4306f8e03422e9b1aac613de843e34a96e
\.


--
-- TOC entry 5511 (class 0 OID 0)
-- Dependencies: 253
-- Name: admin_activity_log_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.admin_activity_log_id_seq', 54, true);


--
-- TOC entry 5512 (class 0 OID 0)
-- Dependencies: 217
-- Name: audit_log_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.audit_log_id_seq', 1, false);


--
-- TOC entry 5513 (class 0 OID 0)
-- Dependencies: 248
-- Name: billing_accounts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.billing_accounts_id_seq', 3, true);


--
-- TOC entry 5514 (class 0 OID 0)
-- Dependencies: 227
-- Name: check_types_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.check_types_id_seq', 26, true);


--
-- TOC entry 5515 (class 0 OID 0)
-- Dependencies: 245
-- Name: companies_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.companies_id_seq', 3, true);


--
-- TOC entry 5516 (class 0 OID 0)
-- Dependencies: 238
-- Name: documents_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.documents_id_seq', 128, true);


--
-- TOC entry 5517 (class 0 OID 0)
-- Dependencies: 242
-- Name: inquiries_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.inquiries_id_seq', 7, true);


--
-- TOC entry 5518 (class 0 OID 0)
-- Dependencies: 278
-- Name: invoices_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.invoices_id_seq', 7, true);


--
-- TOC entry 5519 (class 0 OID 0)
-- Dependencies: 266
-- Name: onboarding_assignments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.onboarding_assignments_id_seq', 3, true);


--
-- TOC entry 5520 (class 0 OID 0)
-- Dependencies: 274
-- Name: onboarding_email_assignments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.onboarding_email_assignments_id_seq', 2, true);


--
-- TOC entry 5521 (class 0 OID 0)
-- Dependencies: 251
-- Name: onboarding_invitations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.onboarding_invitations_id_seq', 3, true);


--
-- TOC entry 5522 (class 0 OID 0)
-- Dependencies: 263
-- Name: onboarding_workflow_versions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.onboarding_workflow_versions_id_seq', 3, true);


--
-- TOC entry 5523 (class 0 OID 0)
-- Dependencies: 261
-- Name: onboarding_workflows_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.onboarding_workflows_id_seq', 3, true);


--
-- TOC entry 5524 (class 0 OID 0)
-- Dependencies: 232
-- Name: order_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.order_items_id_seq', 151, true);


--
-- TOC entry 5525 (class 0 OID 0)
-- Dependencies: 230
-- Name: orders_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.orders_id_seq', 138, true);


--
-- TOC entry 5526 (class 0 OID 0)
-- Dependencies: 221
-- Name: otp_codes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.otp_codes_id_seq', 56, true);


--
-- TOC entry 5527 (class 0 OID 0)
-- Dependencies: 270
-- Name: postpaid_billing_ledger_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.postpaid_billing_ledger_id_seq', 3, true);


--
-- TOC entry 5528 (class 0 OID 0)
-- Dependencies: 255
-- Name: price_books_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.price_books_id_seq', 7, true);


--
-- TOC entry 5529 (class 0 OID 0)
-- Dependencies: 223
-- Name: service_categories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.service_categories_id_seq', 1, false);


--
-- TOC entry 5530 (class 0 OID 0)
-- Dependencies: 225
-- Name: services_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.services_id_seq', 1, false);


--
-- TOC entry 5531 (class 0 OID 0)
-- Dependencies: 219
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_id_seq', 15, true);


--
-- TOC entry 5532 (class 0 OID 0)
-- Dependencies: 240
-- Name: vendor_api_calls_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.vendor_api_calls_id_seq', 77, true);


--
-- TOC entry 5533 (class 0 OID 0)
-- Dependencies: 236
-- Name: verification_checks_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.verification_checks_id_seq', 178, true);


--
-- TOC entry 5534 (class 0 OID 0)
-- Dependencies: 234
-- Name: verification_requests_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.verification_requests_id_seq', 139, true);


--
-- TOC entry 5144 (class 2606 OID 27535)
-- Name: admin_activity_log admin_activity_log_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admin_activity_log
    ADD CONSTRAINT admin_activity_log_pkey PRIMARY KEY (id);


--
-- TOC entry 5053 (class 2606 OID 18809)
-- Name: audit_log audit_log_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_log
    ADD CONSTRAINT audit_log_pkey PRIMARY KEY (id);


--
-- TOC entry 5130 (class 2606 OID 27469)
-- Name: billing_accounts billing_accounts_company_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.billing_accounts
    ADD CONSTRAINT billing_accounts_company_id_key UNIQUE (company_id);


--
-- TOC entry 5132 (class 2606 OID 27471)
-- Name: billing_accounts billing_accounts_owner_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.billing_accounts
    ADD CONSTRAINT billing_accounts_owner_user_id_key UNIQUE (owner_user_id);


--
-- TOC entry 5134 (class 2606 OID 27467)
-- Name: billing_accounts billing_accounts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.billing_accounts
    ADD CONSTRAINT billing_accounts_pkey PRIMARY KEY (id);


--
-- TOC entry 5076 (class 2606 OID 18883)
-- Name: check_types check_types_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.check_types
    ADD CONSTRAINT check_types_pkey PRIMARY KEY (id);


--
-- TOC entry 5078 (class 2606 OID 18885)
-- Name: check_types check_types_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.check_types
    ADD CONSTRAINT check_types_slug_key UNIQUE (slug);


--
-- TOC entry 5123 (class 2606 OID 27434)
-- Name: companies companies_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.companies
    ADD CONSTRAINT companies_code_key UNIQUE (code);


--
-- TOC entry 5125 (class 2606 OID 27432)
-- Name: companies companies_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.companies
    ADD CONSTRAINT companies_pkey PRIMARY KEY (id);


--
-- TOC entry 5127 (class 2606 OID 27444)
-- Name: company_memberships company_memberships_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_memberships
    ADD CONSTRAINT company_memberships_pkey PRIMARY KEY (company_id, user_id);


--
-- TOC entry 5101 (class 2606 OID 18996)
-- Name: documents documents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_pkey PRIMARY KEY (id);


--
-- TOC entry 5196 (class 2606 OID 31887)
-- Name: hr_catalog_grants hr_catalog_grants_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hr_catalog_grants
    ADD CONSTRAINT hr_catalog_grants_pkey PRIMARY KEY (company_id, operator_id);


--
-- TOC entry 5115 (class 2606 OID 19063)
-- Name: inquiries inquiries_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inquiries
    ADD CONSTRAINT inquiries_pkey PRIMARY KEY (id);


--
-- TOC entry 5117 (class 2606 OID 19065)
-- Name: inquiries inquiries_reference_no_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inquiries
    ADD CONSTRAINT inquiries_reference_no_key UNIQUE (reference_no);


--
-- TOC entry 5204 (class 2606 OID 31956)
-- Name: invoice_counters invoice_counters_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoice_counters
    ADD CONSTRAINT invoice_counters_pkey PRIMARY KEY (financial_year);


--
-- TOC entry 5209 (class 2606 OID 31975)
-- Name: invoices invoices_invoice_no_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_invoice_no_key UNIQUE (invoice_no);


--
-- TOC entry 5211 (class 2606 OID 31973)
-- Name: invoices invoices_order_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_order_id_key UNIQUE (order_id);


--
-- TOC entry 5213 (class 2606 OID 31971)
-- Name: invoices invoices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_pkey PRIMARY KEY (id);


--
-- TOC entry 5176 (class 2606 OID 28858)
-- Name: onboarding_assignments onboarding_assignments_id_workflow_version_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_assignments
    ADD CONSTRAINT onboarding_assignments_id_workflow_version_id_key UNIQUE (id, workflow_version_id);


--
-- TOC entry 5178 (class 2606 OID 28856)
-- Name: onboarding_assignments onboarding_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_assignments
    ADD CONSTRAINT onboarding_assignments_pkey PRIMARY KEY (id);


--
-- TOC entry 5198 (class 2606 OID 31903)
-- Name: onboarding_email_assignments onboarding_email_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_email_assignments
    ADD CONSTRAINT onboarding_email_assignments_pkey PRIMARY KEY (id);


--
-- TOC entry 5140 (class 2606 OID 27511)
-- Name: onboarding_invitations onboarding_invitations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_invitations
    ADD CONSTRAINT onboarding_invitations_pkey PRIMARY KEY (id);


--
-- TOC entry 5142 (class 2606 OID 27513)
-- Name: onboarding_invitations onboarding_invitations_token_hash_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_invitations
    ADD CONSTRAINT onboarding_invitations_token_hash_key UNIQUE (token_hash);


--
-- TOC entry 5182 (class 2606 OID 28890)
-- Name: onboarding_step_progress onboarding_step_progress_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_step_progress
    ADD CONSTRAINT onboarding_step_progress_pkey PRIMARY KEY (assignment_id, "position");


--
-- TOC entry 5184 (class 2606 OID 29806)
-- Name: onboarding_step_progress onboarding_step_progress_verification_request_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_step_progress
    ADD CONSTRAINT onboarding_step_progress_verification_request_id_key UNIQUE (verification_request_id);


--
-- TOC entry 5172 (class 2606 OID 28837)
-- Name: onboarding_workflow_steps onboarding_workflow_steps_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_workflow_steps
    ADD CONSTRAINT onboarding_workflow_steps_pkey PRIMARY KEY (workflow_version_id, "position");


--
-- TOC entry 5174 (class 2606 OID 28839)
-- Name: onboarding_workflow_steps onboarding_workflow_steps_workflow_version_id_item_type_ite_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_workflow_steps
    ADD CONSTRAINT onboarding_workflow_steps_workflow_version_id_item_type_ite_key UNIQUE (workflow_version_id, item_type, item_code);


--
-- TOC entry 5166 (class 2606 OID 28807)
-- Name: onboarding_workflow_versions onboarding_workflow_versions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_workflow_versions
    ADD CONSTRAINT onboarding_workflow_versions_pkey PRIMARY KEY (id);


--
-- TOC entry 5168 (class 2606 OID 28811)
-- Name: onboarding_workflow_versions onboarding_workflow_versions_workflow_id_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_workflow_versions
    ADD CONSTRAINT onboarding_workflow_versions_workflow_id_id_key UNIQUE (workflow_id, id);


--
-- TOC entry 5170 (class 2606 OID 28809)
-- Name: onboarding_workflow_versions onboarding_workflow_versions_workflow_id_version_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_workflow_versions
    ADD CONSTRAINT onboarding_workflow_versions_workflow_id_version_key UNIQUE (workflow_id, version);


--
-- TOC entry 5159 (class 2606 OID 28785)
-- Name: onboarding_workflows onboarding_workflows_company_id_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_workflows
    ADD CONSTRAINT onboarding_workflows_company_id_code_key UNIQUE (company_id, code);


--
-- TOC entry 5161 (class 2606 OID 28787)
-- Name: onboarding_workflows onboarding_workflows_company_id_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_workflows
    ADD CONSTRAINT onboarding_workflows_company_id_id_key UNIQUE (company_id, id);


--
-- TOC entry 5163 (class 2606 OID 28783)
-- Name: onboarding_workflows onboarding_workflows_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_workflows
    ADD CONSTRAINT onboarding_workflows_pkey PRIMARY KEY (id);


--
-- TOC entry 5087 (class 2606 OID 18926)
-- Name: order_items order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (id);


--
-- TOC entry 5084 (class 2606 OID 18912)
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- TOC entry 5065 (class 2606 OID 18840)
-- Name: otp_codes otp_codes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.otp_codes
    ADD CONSTRAINT otp_codes_pkey PRIMARY KEY (id);


--
-- TOC entry 5192 (class 2606 OID 29799)
-- Name: postpaid_billing_ledger postpaid_billing_ledger_order_id_event_type_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.postpaid_billing_ledger
    ADD CONSTRAINT postpaid_billing_ledger_order_id_event_type_key UNIQUE (order_id, event_type);


--
-- TOC entry 5194 (class 2606 OID 29797)
-- Name: postpaid_billing_ledger postpaid_billing_ledger_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.postpaid_billing_ledger
    ADD CONSTRAINT postpaid_billing_ledger_pkey PRIMARY KEY (id);


--
-- TOC entry 5186 (class 2606 OID 29760)
-- Name: postpaid_order_authorizations postpaid_order_authorizations_assignment_id_step_position_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.postpaid_order_authorizations
    ADD CONSTRAINT postpaid_order_authorizations_assignment_id_step_position_key UNIQUE (assignment_id, step_position);


--
-- TOC entry 5188 (class 2606 OID 29758)
-- Name: postpaid_order_authorizations postpaid_order_authorizations_billing_account_id_user_id_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.postpaid_order_authorizations
    ADD CONSTRAINT postpaid_order_authorizations_billing_account_id_user_id_id_key UNIQUE (billing_account_id, user_id, idempotency_key);


--
-- TOC entry 5190 (class 2606 OID 29756)
-- Name: postpaid_order_authorizations postpaid_order_authorizations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.postpaid_order_authorizations
    ADD CONSTRAINT postpaid_order_authorizations_pkey PRIMARY KEY (order_id);


--
-- TOC entry 5157 (class 2606 OID 28019)
-- Name: price_book_discounts price_book_discounts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_book_discounts
    ADD CONSTRAINT price_book_discounts_pkey PRIMARY KEY (price_book_id, min_checks);


--
-- TOC entry 5151 (class 2606 OID 27968)
-- Name: price_book_items price_book_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_book_items
    ADD CONSTRAINT price_book_items_pkey PRIMARY KEY (price_book_id, check_slug);


--
-- TOC entry 5155 (class 2606 OID 28002)
-- Name: price_book_package_items price_book_package_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_book_package_items
    ADD CONSTRAINT price_book_package_items_pkey PRIMARY KEY (price_book_id, package_code, check_slug);


--
-- TOC entry 5153 (class 2606 OID 27989)
-- Name: price_book_packages price_book_packages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_book_packages
    ADD CONSTRAINT price_book_packages_pkey PRIMARY KEY (price_book_id, code);


--
-- TOC entry 5146 (class 2606 OID 27949)
-- Name: price_books price_books_billing_account_id_version_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_books
    ADD CONSTRAINT price_books_billing_account_id_version_key UNIQUE (billing_account_id, version);


--
-- TOC entry 5149 (class 2606 OID 27947)
-- Name: price_books price_books_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_books
    ADD CONSTRAINT price_books_pkey PRIMARY KEY (id);


--
-- TOC entry 5121 (class 2606 OID 27270)
-- Name: report_email_deliveries report_email_deliveries_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.report_email_deliveries
    ADD CONSTRAINT report_email_deliveries_pkey PRIMARY KEY (verification_request_id);


--
-- TOC entry 5202 (class 2606 OID 31934)
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (filename);


--
-- TOC entry 5067 (class 2606 OID 18851)
-- Name: service_categories service_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.service_categories
    ADD CONSTRAINT service_categories_pkey PRIMARY KEY (id);


--
-- TOC entry 5069 (class 2606 OID 18853)
-- Name: service_categories service_categories_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.service_categories
    ADD CONSTRAINT service_categories_slug_key UNIQUE (slug);


--
-- TOC entry 5080 (class 2606 OID 18890)
-- Name: service_checks service_checks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.service_checks
    ADD CONSTRAINT service_checks_pkey PRIMARY KEY (service_id, check_type_id);


--
-- TOC entry 5072 (class 2606 OID 18865)
-- Name: services services_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.services
    ADD CONSTRAINT services_pkey PRIMARY KEY (id);


--
-- TOC entry 5074 (class 2606 OID 18867)
-- Name: services services_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.services
    ADD CONSTRAINT services_slug_key UNIQUE (slug);


--
-- TOC entry 5136 (class 2606 OID 27490)
-- Name: user_access_assignments user_access_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_access_assignments
    ADD CONSTRAINT user_access_assignments_pkey PRIMARY KEY (billing_account_id, user_id);


--
-- TOC entry 5057 (class 2606 OID 18826)
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- TOC entry 5059 (class 2606 OID 18828)
-- Name: users users_google_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_google_id_key UNIQUE (google_id);


--
-- TOC entry 5061 (class 2606 OID 18824)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- TOC entry 5110 (class 2606 OID 19041)
-- Name: vendor_api_calls vendor_api_calls_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vendor_api_calls
    ADD CONSTRAINT vendor_api_calls_pkey PRIMARY KEY (id);


--
-- TOC entry 5099 (class 2606 OID 18975)
-- Name: verification_checks verification_checks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.verification_checks
    ADD CONSTRAINT verification_checks_pkey PRIMARY KEY (id);


--
-- TOC entry 5093 (class 2606 OID 18948)
-- Name: verification_requests verification_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.verification_requests
    ADD CONSTRAINT verification_requests_pkey PRIMARY KEY (id);


--
-- TOC entry 5095 (class 2606 OID 18950)
-- Name: verification_requests verification_requests_reference_no_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.verification_requests
    ADD CONSTRAINT verification_requests_reference_no_key UNIQUE (reference_no);


--
-- TOC entry 5128 (class 1259 OID 27455)
-- Name: company_memberships_user_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX company_memberships_user_idx ON public.company_memberships USING btree (user_id);


--
-- TOC entry 5054 (class 1259 OID 19022)
-- Name: idx_audit_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_audit_created ON public.audit_log USING btree (created_at);


--
-- TOC entry 5055 (class 1259 OID 19021)
-- Name: idx_audit_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_audit_user ON public.audit_log USING btree (user_id);


--
-- TOC entry 5102 (class 1259 OID 19019)
-- Name: idx_docs_request; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_docs_request ON public.documents USING btree (request_id);


--
-- TOC entry 5103 (class 1259 OID 19018)
-- Name: idx_docs_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_docs_user ON public.documents USING btree (user_id);


--
-- TOC entry 5112 (class 1259 OID 31942)
-- Name: idx_inquiries_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_inquiries_created ON public.inquiries USING btree (created_at);


--
-- TOC entry 5113 (class 1259 OID 19066)
-- Name: idx_inquiries_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_inquiries_created_at ON public.inquiries USING btree (created_at DESC);


--
-- TOC entry 5205 (class 1259 OID 31988)
-- Name: idx_invoices_fy; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_invoices_fy ON public.invoices USING btree (financial_year);


--
-- TOC entry 5206 (class 1259 OID 31987)
-- Name: idx_invoices_issued; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_invoices_issued ON public.invoices USING btree (issued_at DESC);


--
-- TOC entry 5207 (class 1259 OID 31986)
-- Name: idx_invoices_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_invoices_user ON public.invoices USING btree (user_id);


--
-- TOC entry 5085 (class 1259 OID 19012)
-- Name: idx_order_items_order; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_order_items_order ON public.order_items USING btree (order_id);


--
-- TOC entry 5081 (class 1259 OID 19011)
-- Name: idx_orders_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_orders_status ON public.orders USING btree (status);


--
-- TOC entry 5082 (class 1259 OID 19010)
-- Name: idx_orders_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_orders_user ON public.orders USING btree (user_id);


--
-- TOC entry 5062 (class 1259 OID 18841)
-- Name: idx_otp_email_purpose; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_otp_email_purpose ON public.otp_codes USING btree (email, purpose);


--
-- TOC entry 5063 (class 1259 OID 19023)
-- Name: idx_otp_expires; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_otp_expires ON public.otp_codes USING btree (expires_at);


--
-- TOC entry 5118 (class 1259 OID 31943)
-- Name: idx_report_email_due; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_report_email_due ON public.report_email_deliveries USING btree (next_retry_at) WHERE (status = 'queued'::text);


--
-- TOC entry 5070 (class 1259 OID 19020)
-- Name: idx_services_category; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_services_category ON public.services USING btree (category_id);


--
-- TOC entry 5096 (class 1259 OID 19016)
-- Name: idx_vc_request; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_vc_request ON public.verification_checks USING btree (request_id);


--
-- TOC entry 5097 (class 1259 OID 19017)
-- Name: idx_vc_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_vc_status ON public.verification_checks USING btree (status);


--
-- TOC entry 5104 (class 1259 OID 19047)
-- Name: idx_vendor_api_calls_check_started; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_vendor_api_calls_check_started ON public.vendor_api_calls USING btree (verification_check_id, started_at DESC);


--
-- TOC entry 5105 (class 1259 OID 19048)
-- Name: idx_vendor_api_calls_usage; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_vendor_api_calls_usage ON public.vendor_api_calls USING btree (environment, vendor, started_at DESC);


--
-- TOC entry 5106 (class 1259 OID 31939)
-- Name: idx_vendor_calls_check; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_vendor_calls_check ON public.vendor_api_calls USING btree (verification_check_id);


--
-- TOC entry 5107 (class 1259 OID 31940)
-- Name: idx_vendor_calls_lookup; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_vendor_calls_lookup ON public.vendor_api_calls USING btree (verification_check_id, vendor, operation, environment, id DESC);


--
-- TOC entry 5108 (class 1259 OID 31941)
-- Name: idx_vendor_calls_started; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_vendor_calls_started ON public.vendor_api_calls USING btree (started_at);


--
-- TOC entry 5088 (class 1259 OID 19015)
-- Name: idx_vr_order; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_vr_order ON public.verification_requests USING btree (order_id);


--
-- TOC entry 5089 (class 1259 OID 19014)
-- Name: idx_vr_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_vr_status ON public.verification_requests USING btree (status);


--
-- TOC entry 5090 (class 1259 OID 19013)
-- Name: idx_vr_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_vr_user ON public.verification_requests USING btree (user_id);


--
-- TOC entry 5179 (class 1259 OID 28880)
-- Name: onboarding_assignments_user_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX onboarding_assignments_user_idx ON public.onboarding_assignments USING btree (user_id, id);


--
-- TOC entry 5199 (class 1259 OID 31925)
-- Name: onboarding_email_claim_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX onboarding_email_claim_idx ON public.onboarding_email_assignments USING btree (email) WHERE ((assignment_id IS NULL) AND (cancelled_at IS NULL));


--
-- TOC entry 5200 (class 1259 OID 31924)
-- Name: onboarding_email_pending_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX onboarding_email_pending_idx ON public.onboarding_email_assignments USING btree (company_id, workflow_version_id, email) WHERE ((assignment_id IS NULL) AND (cancelled_at IS NULL));


--
-- TOC entry 5138 (class 1259 OID 27524)
-- Name: onboarding_invitations_company_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX onboarding_invitations_company_idx ON public.onboarding_invitations USING btree (company_id);


--
-- TOC entry 5180 (class 1259 OID 28879)
-- Name: onboarding_one_active_assignment_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX onboarding_one_active_assignment_idx ON public.onboarding_assignments USING btree (workflow_id, user_id) WHERE (status = 'active'::text);


--
-- TOC entry 5164 (class 1259 OID 28827)
-- Name: onboarding_one_published_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX onboarding_one_published_idx ON public.onboarding_workflow_versions USING btree (workflow_id) WHERE (status = 'published'::text);


--
-- TOC entry 5147 (class 1259 OID 27960)
-- Name: price_books_one_published_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX price_books_one_published_idx ON public.price_books USING btree (billing_account_id) WHERE (status = 'published'::text);


--
-- TOC entry 5119 (class 1259 OID 27276)
-- Name: report_email_deliveries_due_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX report_email_deliveries_due_idx ON public.report_email_deliveries USING btree (next_retry_at, verification_request_id) WHERE (status = 'queued'::text);


--
-- TOC entry 5091 (class 1259 OID 19067)
-- Name: uq_verification_requests_order_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_verification_requests_order_id ON public.verification_requests USING btree (order_id) WHERE (order_id IS NOT NULL);


--
-- TOC entry 5137 (class 1259 OID 27501)
-- Name: user_access_assignments_user_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX user_access_assignments_user_idx ON public.user_access_assignments USING btree (user_id);


--
-- TOC entry 5111 (class 1259 OID 27220)
-- Name: vendor_api_calls_previous_attempt_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX vendor_api_calls_previous_attempt_idx ON public.vendor_api_calls USING btree (verification_check_id, vendor, operation, environment, id DESC);


--
-- TOC entry 5273 (class 2620 OID 31946)
-- Name: users trg_users_updated; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_users_updated BEFORE UPDATE ON public.users FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- TOC entry 5274 (class 2620 OID 31947)
-- Name: verification_requests trg_vr_updated; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_vr_updated BEFORE UPDATE ON public.verification_requests FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- TOC entry 5237 (class 2606 OID 27536)
-- Name: admin_activity_log admin_activity_log_actor_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admin_activity_log
    ADD CONSTRAINT admin_activity_log_actor_user_id_fkey FOREIGN KEY (actor_user_id) REFERENCES public.users(id);


--
-- TOC entry 5238 (class 2606 OID 27541)
-- Name: admin_activity_log admin_activity_log_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admin_activity_log
    ADD CONSTRAINT admin_activity_log_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id);


--
-- TOC entry 5239 (class 2606 OID 27546)
-- Name: admin_activity_log admin_activity_log_target_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admin_activity_log
    ADD CONSTRAINT admin_activity_log_target_user_id_fkey FOREIGN KEY (target_user_id) REFERENCES public.users(id);


--
-- TOC entry 5231 (class 2606 OID 27472)
-- Name: billing_accounts billing_accounts_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.billing_accounts
    ADD CONSTRAINT billing_accounts_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id);


--
-- TOC entry 5232 (class 2606 OID 27477)
-- Name: billing_accounts billing_accounts_owner_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.billing_accounts
    ADD CONSTRAINT billing_accounts_owner_user_id_fkey FOREIGN KEY (owner_user_id) REFERENCES public.users(id);


--
-- TOC entry 5229 (class 2606 OID 27445)
-- Name: company_memberships company_memberships_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_memberships
    ADD CONSTRAINT company_memberships_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id);


--
-- TOC entry 5230 (class 2606 OID 27450)
-- Name: company_memberships company_memberships_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_memberships
    ADD CONSTRAINT company_memberships_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 5225 (class 2606 OID 19002)
-- Name: documents documents_request_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_request_id_fkey FOREIGN KEY (request_id) REFERENCES public.verification_requests(id) ON DELETE CASCADE;


--
-- TOC entry 5226 (class 2606 OID 18997)
-- Name: documents documents_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 5266 (class 2606 OID 31888)
-- Name: hr_catalog_grants hr_catalog_grants_company_id_operator_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hr_catalog_grants
    ADD CONSTRAINT hr_catalog_grants_company_id_operator_id_fkey FOREIGN KEY (company_id, operator_id) REFERENCES public.company_memberships(company_id, user_id);


--
-- TOC entry 5271 (class 2606 OID 31976)
-- Name: invoices invoices_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE RESTRICT;


--
-- TOC entry 5272 (class 2606 OID 31981)
-- Name: invoices invoices_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 5253 (class 2606 OID 28859)
-- Name: onboarding_assignments onboarding_assignments_assigned_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_assignments
    ADD CONSTRAINT onboarding_assignments_assigned_by_fkey FOREIGN KEY (assigned_by) REFERENCES public.users(id);


--
-- TOC entry 5254 (class 2606 OID 28874)
-- Name: onboarding_assignments onboarding_assignments_company_id_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_assignments
    ADD CONSTRAINT onboarding_assignments_company_id_user_id_fkey FOREIGN KEY (company_id, user_id) REFERENCES public.company_memberships(company_id, user_id);


--
-- TOC entry 5255 (class 2606 OID 28864)
-- Name: onboarding_assignments onboarding_assignments_company_id_workflow_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_assignments
    ADD CONSTRAINT onboarding_assignments_company_id_workflow_id_fkey FOREIGN KEY (company_id, workflow_id) REFERENCES public.onboarding_workflows(company_id, id);


--
-- TOC entry 5256 (class 2606 OID 28869)
-- Name: onboarding_assignments onboarding_assignments_workflow_id_workflow_version_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_assignments
    ADD CONSTRAINT onboarding_assignments_workflow_id_workflow_version_id_fkey FOREIGN KEY (workflow_id, workflow_version_id) REFERENCES public.onboarding_workflow_versions(workflow_id, id);


--
-- TOC entry 5267 (class 2606 OID 31914)
-- Name: onboarding_email_assignments onboarding_email_assignments_assigned_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_email_assignments
    ADD CONSTRAINT onboarding_email_assignments_assigned_by_fkey FOREIGN KEY (assigned_by) REFERENCES public.users(id);


--
-- TOC entry 5268 (class 2606 OID 31919)
-- Name: onboarding_email_assignments onboarding_email_assignments_assignment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_email_assignments
    ADD CONSTRAINT onboarding_email_assignments_assignment_id_fkey FOREIGN KEY (assignment_id) REFERENCES public.onboarding_assignments(id);


--
-- TOC entry 5269 (class 2606 OID 31904)
-- Name: onboarding_email_assignments onboarding_email_assignments_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_email_assignments
    ADD CONSTRAINT onboarding_email_assignments_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id);


--
-- TOC entry 5270 (class 2606 OID 31909)
-- Name: onboarding_email_assignments onboarding_email_assignments_workflow_version_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_email_assignments
    ADD CONSTRAINT onboarding_email_assignments_workflow_version_id_fkey FOREIGN KEY (workflow_version_id) REFERENCES public.onboarding_workflow_versions(id);


--
-- TOC entry 5235 (class 2606 OID 27519)
-- Name: onboarding_invitations onboarding_invitations_accepted_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_invitations
    ADD CONSTRAINT onboarding_invitations_accepted_by_fkey FOREIGN KEY (accepted_by) REFERENCES public.users(id);


--
-- TOC entry 5236 (class 2606 OID 27514)
-- Name: onboarding_invitations onboarding_invitations_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_invitations
    ADD CONSTRAINT onboarding_invitations_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id);


--
-- TOC entry 5257 (class 2606 OID 28891)
-- Name: onboarding_step_progress onboarding_step_progress_assignment_id_workflow_version_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_step_progress
    ADD CONSTRAINT onboarding_step_progress_assignment_id_workflow_version_id_fkey FOREIGN KEY (assignment_id, workflow_version_id) REFERENCES public.onboarding_assignments(id, workflow_version_id);


--
-- TOC entry 5258 (class 2606 OID 29807)
-- Name: onboarding_step_progress onboarding_step_progress_verification_request_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_step_progress
    ADD CONSTRAINT onboarding_step_progress_verification_request_id_fkey FOREIGN KEY (verification_request_id) REFERENCES public.verification_requests(id);


--
-- TOC entry 5259 (class 2606 OID 28896)
-- Name: onboarding_step_progress onboarding_step_progress_workflow_version_id_position_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_step_progress
    ADD CONSTRAINT onboarding_step_progress_workflow_version_id_position_fkey FOREIGN KEY (workflow_version_id, "position") REFERENCES public.onboarding_workflow_steps(workflow_version_id, "position");


--
-- TOC entry 5252 (class 2606 OID 28840)
-- Name: onboarding_workflow_steps onboarding_workflow_steps_workflow_version_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_workflow_steps
    ADD CONSTRAINT onboarding_workflow_steps_workflow_version_id_fkey FOREIGN KEY (workflow_version_id) REFERENCES public.onboarding_workflow_versions(id);


--
-- TOC entry 5249 (class 2606 OID 28822)
-- Name: onboarding_workflow_versions onboarding_workflow_versions_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_workflow_versions
    ADD CONSTRAINT onboarding_workflow_versions_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- TOC entry 5250 (class 2606 OID 28817)
-- Name: onboarding_workflow_versions onboarding_workflow_versions_price_book_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_workflow_versions
    ADD CONSTRAINT onboarding_workflow_versions_price_book_id_fkey FOREIGN KEY (price_book_id) REFERENCES public.price_books(id);


--
-- TOC entry 5251 (class 2606 OID 28812)
-- Name: onboarding_workflow_versions onboarding_workflow_versions_workflow_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_workflow_versions
    ADD CONSTRAINT onboarding_workflow_versions_workflow_id_fkey FOREIGN KEY (workflow_id) REFERENCES public.onboarding_workflows(id);


--
-- TOC entry 5248 (class 2606 OID 28788)
-- Name: onboarding_workflows onboarding_workflows_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_workflows
    ADD CONSTRAINT onboarding_workflows_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id);


--
-- TOC entry 5218 (class 2606 OID 18927)
-- Name: order_items order_items_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;


--
-- TOC entry 5219 (class 2606 OID 18932)
-- Name: order_items order_items_service_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_service_id_fkey FOREIGN KEY (service_id) REFERENCES public.services(id);


--
-- TOC entry 5217 (class 2606 OID 18913)
-- Name: orders orders_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 5265 (class 2606 OID 29800)
-- Name: postpaid_billing_ledger postpaid_billing_ledger_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.postpaid_billing_ledger
    ADD CONSTRAINT postpaid_billing_ledger_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.postpaid_order_authorizations(order_id);


--
-- TOC entry 5260 (class 2606 OID 29781)
-- Name: postpaid_order_authorizations postpaid_order_authorizations_assignment_id_step_position_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.postpaid_order_authorizations
    ADD CONSTRAINT postpaid_order_authorizations_assignment_id_step_position_fkey FOREIGN KEY (assignment_id, step_position) REFERENCES public.onboarding_step_progress(assignment_id, "position");


--
-- TOC entry 5261 (class 2606 OID 29771)
-- Name: postpaid_order_authorizations postpaid_order_authorizations_billing_account_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.postpaid_order_authorizations
    ADD CONSTRAINT postpaid_order_authorizations_billing_account_id_fkey FOREIGN KEY (billing_account_id) REFERENCES public.billing_accounts(id);


--
-- TOC entry 5262 (class 2606 OID 29761)
-- Name: postpaid_order_authorizations postpaid_order_authorizations_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.postpaid_order_authorizations
    ADD CONSTRAINT postpaid_order_authorizations_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id);


--
-- TOC entry 5263 (class 2606 OID 29776)
-- Name: postpaid_order_authorizations postpaid_order_authorizations_price_book_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.postpaid_order_authorizations
    ADD CONSTRAINT postpaid_order_authorizations_price_book_id_fkey FOREIGN KEY (price_book_id) REFERENCES public.price_books(id);


--
-- TOC entry 5264 (class 2606 OID 29766)
-- Name: postpaid_order_authorizations postpaid_order_authorizations_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.postpaid_order_authorizations
    ADD CONSTRAINT postpaid_order_authorizations_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 5247 (class 2606 OID 28020)
-- Name: price_book_discounts price_book_discounts_price_book_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_book_discounts
    ADD CONSTRAINT price_book_discounts_price_book_id_fkey FOREIGN KEY (price_book_id) REFERENCES public.price_books(id);


--
-- TOC entry 5242 (class 2606 OID 27974)
-- Name: price_book_items price_book_items_check_slug_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_book_items
    ADD CONSTRAINT price_book_items_check_slug_fkey FOREIGN KEY (check_slug) REFERENCES public.check_types(slug);


--
-- TOC entry 5243 (class 2606 OID 27969)
-- Name: price_book_items price_book_items_price_book_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_book_items
    ADD CONSTRAINT price_book_items_price_book_id_fkey FOREIGN KEY (price_book_id) REFERENCES public.price_books(id);


--
-- TOC entry 5245 (class 2606 OID 28008)
-- Name: price_book_package_items price_book_package_items_price_book_id_check_slug_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_book_package_items
    ADD CONSTRAINT price_book_package_items_price_book_id_check_slug_fkey FOREIGN KEY (price_book_id, check_slug) REFERENCES public.price_book_items(price_book_id, check_slug);


--
-- TOC entry 5246 (class 2606 OID 28003)
-- Name: price_book_package_items price_book_package_items_price_book_id_package_code_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_book_package_items
    ADD CONSTRAINT price_book_package_items_price_book_id_package_code_fkey FOREIGN KEY (price_book_id, package_code) REFERENCES public.price_book_packages(price_book_id, code);


--
-- TOC entry 5244 (class 2606 OID 27990)
-- Name: price_book_packages price_book_packages_price_book_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_book_packages
    ADD CONSTRAINT price_book_packages_price_book_id_fkey FOREIGN KEY (price_book_id) REFERENCES public.price_books(id);


--
-- TOC entry 5240 (class 2606 OID 27950)
-- Name: price_books price_books_billing_account_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_books
    ADD CONSTRAINT price_books_billing_account_id_fkey FOREIGN KEY (billing_account_id) REFERENCES public.billing_accounts(id);


--
-- TOC entry 5241 (class 2606 OID 27955)
-- Name: price_books price_books_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_books
    ADD CONSTRAINT price_books_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- TOC entry 5228 (class 2606 OID 27271)
-- Name: report_email_deliveries report_email_deliveries_verification_request_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.report_email_deliveries
    ADD CONSTRAINT report_email_deliveries_verification_request_id_fkey FOREIGN KEY (verification_request_id) REFERENCES public.verification_requests(id) ON DELETE CASCADE;


--
-- TOC entry 5215 (class 2606 OID 18896)
-- Name: service_checks service_checks_check_type_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.service_checks
    ADD CONSTRAINT service_checks_check_type_id_fkey FOREIGN KEY (check_type_id) REFERENCES public.check_types(id) ON DELETE CASCADE;


--
-- TOC entry 5216 (class 2606 OID 18891)
-- Name: service_checks service_checks_service_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.service_checks
    ADD CONSTRAINT service_checks_service_id_fkey FOREIGN KEY (service_id) REFERENCES public.services(id) ON DELETE CASCADE;


--
-- TOC entry 5214 (class 2606 OID 18868)
-- Name: services services_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.services
    ADD CONSTRAINT services_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.service_categories(id);


--
-- TOC entry 5233 (class 2606 OID 27491)
-- Name: user_access_assignments user_access_assignments_billing_account_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_access_assignments
    ADD CONSTRAINT user_access_assignments_billing_account_id_fkey FOREIGN KEY (billing_account_id) REFERENCES public.billing_accounts(id);


--
-- TOC entry 5234 (class 2606 OID 27496)
-- Name: user_access_assignments user_access_assignments_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_access_assignments
    ADD CONSTRAINT user_access_assignments_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 5227 (class 2606 OID 19042)
-- Name: vendor_api_calls vendor_api_calls_verification_check_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vendor_api_calls
    ADD CONSTRAINT vendor_api_calls_verification_check_id_fkey FOREIGN KEY (verification_check_id) REFERENCES public.verification_checks(id) ON DELETE SET NULL;


--
-- TOC entry 5223 (class 2606 OID 18981)
-- Name: verification_checks verification_checks_check_type_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.verification_checks
    ADD CONSTRAINT verification_checks_check_type_id_fkey FOREIGN KEY (check_type_id) REFERENCES public.check_types(id);


--
-- TOC entry 5224 (class 2606 OID 18976)
-- Name: verification_checks verification_checks_request_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.verification_checks
    ADD CONSTRAINT verification_checks_request_id_fkey FOREIGN KEY (request_id) REFERENCES public.verification_requests(id) ON DELETE CASCADE;


--
-- TOC entry 5220 (class 2606 OID 18956)
-- Name: verification_requests verification_requests_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.verification_requests
    ADD CONSTRAINT verification_requests_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id);


--
-- TOC entry 5221 (class 2606 OID 18961)
-- Name: verification_requests verification_requests_service_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.verification_requests
    ADD CONSTRAINT verification_requests_service_id_fkey FOREIGN KEY (service_id) REFERENCES public.services(id);


--
-- TOC entry 5222 (class 2606 OID 18951)
-- Name: verification_requests verification_requests_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.verification_requests
    ADD CONSTRAINT verification_requests_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


-- Completed on 2026-12-22 13:32:35

--
-- PostgreSQL database dump complete
--

\unrestrict h6t2f1HZIDLJMZgZhxNE4s1K2f8NgvKwllKom5QSCVKLk3tTBv2uIlDiJVNJHZ2

