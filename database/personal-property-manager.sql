-- ===================================================================
-- Script Name : personal-property-manager.sql
-- Service     : Personal Property Manager
-- Environment : Development
-- Database    : PostgreSQL 18.6
-- Author      : Alejandro Saa
-- Created On  : [2026-11-25]
-- Last Update : [2026-11-25]
-- Description :
--   Script para la base de datos del sistema Personal Property Manager.
--
--   Este script incluye:
--     1. Creación de la base de datos.
--     2. Definir zona horaria.
--     3. Creación de tablas.
--     4. Creación de indices.
--     5. Creación de triggers.
--     6. Creación de insert.
-- ===================================================================

-- ==========================================
-- 1. DATABASE
-- ==========================================

CREATE DATABASE personal_property_manager 
WITH
    ENCODING = 'UTF8'
    TEMPLATE = template0;

-- ==========================================
-- 2. TIME ZONE
-- ==========================================

ALTER DATABASE personal_property_manager SET TIMEZONE = 'America/Santiago';

-- ==========================================
-- 3. TABLES
-- ==========================================

-- estado del activo
CREATE TABLE states (
    id uuid PRIMARY KEY DEFAULT uuidv7(),
    name varchar(50) NOT NULL UNIQUE,
    description varchar(255),
    is_active boolean NOT NULL DEFAULT TRUE,
    created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- roles
CREATE TABLE roles (
    id uuid PRIMARY KEY DEFAULT uuidv7(),
    name varchar(50) NOT NULL UNIQUE,
    description varchar(255),
    state_id uuid NOT NULL REFERENCES states(id),
    created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- datos de los usuarios
CREATE TABLE users (
    id uuid PRIMARY KEY DEFAULT uuidv7(),
    first_names varchar(100) NOT NULL,
    last_names varchar(100) NOT NULL,
    email varchar(150) NOT NULL UNIQUE,
    avatar varchar(250), -- nombre de la imagen de perfil del usuario
    created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- relación entre usuarios y roles
CREATE TABLE user_roles (
    id uuid PRIMARY KEY DEFAULT uuidv7(),
    user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role_id uuid NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
    created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_user_roles UNIQUE (user_id, role_id)
);

-- acceso al sistema
CREATE TABLE auth (
    id uuid PRIMARY KEY DEFAULT uuidv7(),
    user_id uuid NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    state_id uuid NOT NULL REFERENCES states(id),
    username varchar(100) NOT NULL UNIQUE, -- alias
    password_hash varchar(255) NOT NULL, -- bcrypt
    last_login_at timestamptz,
    password_changed_at timestamptz,
    failed_attempts smallint NOT NULL DEFAULT 0,
    locked_until timestamptz,
    created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_auth_failed_attempts CHECK (failed_attempts BETWEEN 0 AND 3)
);

-- token jwt para el acceso al sistema
CREATE TABLE tokens (
    id uuid PRIMARY KEY DEFAULT uuidv7(),
    user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token_type varchar(20) NOT NULL CHECK (token_type IN ('ACCESS', 'REFRESH')),
    token_hash varchar(255) NOT NULL UNIQUE,
    expires_at timestamp NOT NULL,
    revoked_at timestamp,
    created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- activos
CREATE TABLE assets (
    id uuid PRIMARY KEY DEFAULT uuidv7(),
    user_id uuid NOT NULL REFERENCES users(id),
    state_id uuid NOT NULL REFERENCES states(id),
    name varchar(50) NOT NULL,
    description varchar(255) NOT NULL,
    created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ficha del activo
CREATE TABLE record (
    id uuid PRIMARY KEY DEFAULT uuidv7(),
    asset_id uuid NOT NULL REFERENCES assets(id) ON DELETE CASCADE,
    name varchar(50) NOT NULL, -- nombre del campo
    value varchar(255) NOT NULL, -- contenido del campo,
    CONSTRAINT uq_record_asset_name UNIQUE (asset_id, name),
    created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- tipos de eventos
CREATE TABLE event_types (
    id uuid PRIMARY KEY DEFAULT uuidv7(),
    code varchar(50) NOT NULL UNIQUE, -- código del tipo de evento, como: compra en tienda, compra en internet, etc.
    description varchar(255), -- descripción del código
    created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- eventos para cada activo
CREATE TABLE events (
    id uuid PRIMARY KEY DEFAULT uuidv7(),
    asset_id uuid NOT NULL REFERENCES assets(id) ON DELETE CASCADE,
    state_id uuid NOT NULL REFERENCES states(id),
    event_type_id uuid NOT NULL REFERENCES event_types(id),
    name varchar(50) NOT NULL, -- nombre del campo
    value varchar(255) NOT NULL, -- contenido del campo
    created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- documentos relacionados con el activo
CREATE TABLE documents (
    id uuid PRIMARY KEY DEFAULT uuidv7(),
    event_id uuid REFERENCES events(id) ON DELETE CASCADE,
    description varchar(255),
    document_type varchar(50) NOT NULL, -- tipo de documento y nombre del directorio
    file_name varchar(255) NOT NULL, -- nombre del documento con su extension que se almacenara en la nube
    display_name varchar(255) NOT NULL, -- nombre del documento que el usuario interactuara
    created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ==========================================
-- 4. INDEX
-- ==========================================

-- roles
CREATE INDEX idx_roles_state_id ON roles(state_id);

-- users
CREATE INDEX idx_users_first_names ON users(first_names);
CREATE INDEX idx_users_last_names ON users(last_names);

-- user_roles
CREATE INDEX idx_user_roles_role_id ON user_roles(role_id);

-- auth
CREATE INDEX idx_auth_state_id ON auth(state_id);

-- tokens
CREATE INDEX idx_tokens_user_id_token_type ON tokens(user_id, token_type);
CREATE INDEX idx_tokens_user_id_revoked_at ON tokens(user_id, revoked_at);
CREATE INDEX idx_tokens_active_hash ON tokens(token_hash) WHERE revoked_at IS NULL;
CREATE INDEX idx_tokens_user_id_active ON tokens(user_id, expires_at) WHERE revoked_at IS NULL;

-- assets
CREATE INDEX idx_assets_name ON assets(name);
CREATE INDEX idx_assets_user_id_state_id ON assets(user_id, state_id);
CREATE INDEX idx_assets_state_id ON assets(state_id);

-- events
CREATE INDEX idx_events_asset_id ON events(asset_id);
CREATE INDEX idx_events_state_id ON events(state_id);
CREATE INDEX idx_events_event_type_id ON events(event_type_id);

-- documents
CREATE INDEX idx_documents_event_id ON documents (event_id);
CREATE INDEX idx_documents_file_type ON documents(document_type);

-- ==========================================
-- 5. TRIGGERS
-- ==========================================

-- ==========================================
-- actualizar automaticamente updated_at
-- ==========================================

CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;

-- states
CREATE TRIGGER trg_states_updated_at
BEFORE UPDATE ON states
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- roles
CREATE TRIGGER trg_roles_updated_at
BEFORE UPDATE ON roles
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- users
CREATE TRIGGER trg_users_updated_at
BEFORE UPDATE ON users
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- user_roles
CREATE TRIGGER trg_user_roles_updated_at
BEFORE UPDATE ON user_roles
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- auth
CREATE TRIGGER trg_auth_updated_at
BEFORE UPDATE ON auth
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- tokens
CREATE TRIGGER trg_tokens_updated_at
BEFORE UPDATE ON tokens
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- assets
CREATE TRIGGER trg_assets_updated_at
BEFORE UPDATE ON assets
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- record
CREATE TRIGGER trg_record_updated_at
BEFORE UPDATE ON record
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- event_types
CREATE TRIGGER trg_event_types_updated_at
BEFORE UPDATE ON event_types
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- events
CREATE TRIGGER trg_events_updated_at
BEFORE UPDATE ON events
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- documents
CREATE TRIGGER trg_documents_updated_at
BEFORE UPDATE ON documents
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- ==========================================
-- generar el nombre del avatar del usuario
-- ==========================================

-- función para generar el identificador del avatar
CREATE OR REPLACE FUNCTION set_user_avatar()
RETURNS TRIGGER AS $$
BEGIN
    NEW.avatar := LOWER(
        CONCAT(
            NEW.email, '_',
            NEW.first_names, '_',
            NEW.last_names
        )
    );

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- trigger para generar el identificador del avatar
CREATE TRIGGER trg_users_avatar
BEFORE INSERT OR UPDATE OF email, first_names, last_names
ON users
FOR EACH ROW
EXECUTE FUNCTION set_user_avatar();

-- ==========================================
-- genera el nombre del archivo
-- ==========================================

CREATE OR REPLACE FUNCTION generate_document_file_name()
RETURNS TRIGGER AS $$
DECLARE
    file_extension varchar(20);
BEGIN
    file_extension := substring(NEW.file_name FROM '\.([^.]+)$');

    IF file_extension IS NULL THEN
        RAISE EXCEPTION 'The document file must have an extension';
    END IF;

    NEW.file_name := uuidv7()::varchar || '.' || file_extension;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_generate_document_file_name
BEFORE INSERT ON documents
FOR EACH ROW
EXECUTE FUNCTION generate_document_file_name();

-- ==========================================
-- 6. INSERTS
-- ==========================================

-- ==========================================
-- states and roles
-- ==========================================
WITH
new_states AS (
    INSERT INTO states (name, description)
    VALUES
        ('ACTIVE', 'Active record or operational state'),
        ('INACTIVE', 'Inactive or disabled record state'),
        ('BANNED', 'Banned user state'),
        ('BLOCKED', 'Blocked account or access state'),
        ('PURCHASED', 'Purchased asset state'),
        ('IN_USE', 'Asset currently in use'),
        ('UNDER_MAINTENANCE', 'Asset currently under maintenance'),
        ('DAMAGED', 'Damaged asset state'),
        ('LOST', 'Lost asset state'),
        ('STOLEN', 'Stolen asset state'),
        ('DISPOSED', 'Disposed or permanently retired asset state')
    ON CONFLICT (name) DO NOTHING
    RETURNING id, name
),
active_state AS (
    SELECT id
    FROM states
    WHERE name = 'ACTIVE'
),
new_roles AS (
    INSERT INTO roles (name, description, state_id)
    SELECT
        role.name,
        role.description,
        active_state.id
    FROM (
        VALUES
            ('ADMIN', 'Administrator with full system access'),
            ('USER', 'Standard user with access to personal resources')
    ) AS role(name, description)
    CROSS JOIN active_state
    ON CONFLICT (name) DO NOTHING
    RETURNING id, name
)
SELECT
    (SELECT COUNT(*) FROM new_states) AS states_inserted,
    (SELECT COUNT(*) FROM new_roles) AS roles_inserted;

-- ==========================================
-- admin
-- ==========================================
WITH
new_user AS (
    INSERT INTO users (first_names, last_names, email, avatar)
    VALUES ('admin', 'admin', 'admin@ppm.com', NULL)
    ON CONFLICT (email) DO NOTHING
    RETURNING id
),
user_id AS (
    SELECT id FROM new_user

    UNION ALL

    SELECT id FROM users
    WHERE email = 'admin@ppm.com'
    AND NOT EXISTS (SELECT 1 FROM new_user)
),
new_user_role AS (
    INSERT INTO user_roles (user_id, role_id)
    SELECT
        user_id.id,
        roles.id
    FROM user_id
    CROSS JOIN roles
    WHERE roles.name = 'ADMIN'
    ON CONFLICT (user_id, role_id) DO NOTHING
    RETURNING id
),
new_auth AS (
    INSERT INTO auth (user_id, state_id, username, password_hash)
    SELECT
        user_id.id,
        states.id,
        'admin',
        '$2y$10$yqcg4dQWaE7qoUqUGFtEvu1COKbErwDXtXbmROFQyLpNQfzxNH6Nm'
    FROM user_id
    CROSS JOIN states
    WHERE states.name = 'ACTIVE'
    ON CONFLICT (user_id) DO NOTHING
    RETURNING id
)
SELECT id FROM user_id;

-- ==========================================
-- event_types
-- ==========================================
INSERT INTO event_types (code, description)
VALUES
    ('PHYSICAL_STORE_PURCHASE', 'Purchase made at a physical store'),
    ('ONLINE_PURCHASE', 'Purchase made through an online store'),
    ('PRIVATE_PURCHASE', 'Purchase made from a private seller'),
    ('GIFT_RECEIVED', 'Asset received as a gift'),
    ('INHERITANCE_RECEIVED', 'Asset received through inheritance'),
    ('DONATION_RECEIVED', 'Asset received as a donation'),
    ('SALE', 'Asset sold to another person'),
    ('GIFT_GIVEN', 'Asset given as a gift'),
    ('DONATION_GIVEN', 'Asset donated to another person or organization'),
    ('TRANSFER', 'Asset ownership transferred to another person'),
    ('REPAIR', 'Asset repaired or serviced'),
    ('MAINTENANCE', 'Asset maintenance performed'),
    ('WARRANTY_CLAIM', 'Warranty claim or service request'),
    ('INSURANCE_CLAIM', 'Insurance claim related to the asset'),
    ('LOSS_REPORTED', 'Asset reported as lost'),
    ('THEFT_REPORTED', 'Asset reported as stolen'),
    ('RECOVERY', 'Previously lost or stolen asset recovered'),
    ('DISPOSAL', 'Asset permanently disposed of'),
    ('VALUATION', 'Asset value assessed or updated'),
    ('CONDITION_CHANGE', 'Asset condition changed'),
    ('LOCATION_CHANGE', 'Asset location changed')
ON CONFLICT (code) DO NOTHING;

-- ==========================================
-- user
-- ==========================================
WITH
new_user AS (
    INSERT INTO users (first_names, last_names, email, avatar)
    VALUES ('user', 'user', 'user@ppm.com', NULL)
    ON CONFLICT (email) DO NOTHING
    RETURNING id
),
user_id AS (
    SELECT id FROM new_user
    UNION ALL
    SELECT id
    FROM users
    WHERE email = 'user@ppm.com'
      AND NOT EXISTS (SELECT 1 FROM new_user)
),
new_user_role AS (
    INSERT INTO user_roles (user_id, role_id)
    SELECT
        user_id.id,
        roles.id
    FROM user_id
    CROSS JOIN roles
    WHERE roles.name = 'USER'
    ON CONFLICT (user_id, role_id) DO NOTHING
    RETURNING user_id
),
new_auth AS (
    INSERT INTO auth (user_id, state_id, username, password_hash)
    SELECT
        user_id.id,
        states.id,
        'user',
        '$2y$10$yqcg4dQWaE7qoUqUGFtEvu1COKbErwDXtXbmROFQyLpNQfzxNH6Nm'
    FROM user_id
    CROSS JOIN states
    WHERE states.name = 'ACTIVE'
    ON CONFLICT (user_id) DO NOTHING
    RETURNING user_id
),
new_asset AS (
    INSERT INTO assets (user_id, state_id, name, description)
    SELECT
        user_id.id,
        states.id,
        'Electric Guitar',
        'Electric guitar purchased at a physical store'
    FROM user_id
    CROSS JOIN states
    WHERE states.name = 'PURCHASED'
      AND EXISTS (SELECT 1 FROM new_auth)
    RETURNING id
),
new_records AS (
    INSERT INTO record (asset_id, name, value)
    SELECT
        new_asset.id,
        details.name,
        details.value
    FROM new_asset
    CROSS JOIN (
        VALUES
            ('BRAND', 'Fender'),
            ('MODEL', 'Player Stratocaster'),
            ('SERIAL_NUMBER', 'MX23045678'),
            ('COLOR', 'Black'),
            ('FINISH', 'Gloss'),
            ('BODY_SHAPE', 'Stratocaster'),
            ('BODY_MATERIAL', 'Alder'),
            ('NECK_MATERIAL', 'Maple'),
            ('FINGERBOARD_MATERIAL', 'Maple'),
            ('NUMBER_OF_STRINGS', '6'),
            ('NUMBER_OF_FRETS', '22'),
            ('PICKUP_CONFIGURATION', 'SSS'),
            ('BRIDGE_TYPE', '2-Point Synchronized Tremolo'),
            ('HARDWARE_FINISH', 'Chrome'),
            ('WEIGHT', '3.5 kg'),
            ('CONDITION', 'New')
    ) AS details(name, value)
    RETURNING asset_id
),
new_event AS (
    INSERT INTO events (
        asset_id,
        state_id,
        event_type_id,
        name,
        value
    )
    SELECT
        new_asset.id,
        states.id,
        event_types.id,
        details.name,
        details.value
    FROM new_asset
    CROSS JOIN states
    CROSS JOIN event_types
    CROSS JOIN (
        VALUES
            ('STORE_NAME', 'Music Store'),
            ('PURCHASE_DATE', '2026-12-09'),
            ('PURCHASE_PRICE', '450000 CLP'),
            ('PAYMENT_METHOD', 'DEBIT_CARD'),
            ('WARRANTY', '12 months')
    ) AS details(name, value)
    WHERE states.name = 'ACTIVE'
      AND event_types.code = 'PHYSICAL_STORE_PURCHASE'
      AND EXISTS (SELECT 1 FROM new_records)
    RETURNING id, asset_id
)
SELECT
    (SELECT id FROM user_id) AS user_id,
    (SELECT id FROM new_asset) AS asset_id,
    (SELECT COUNT(*) FROM new_records) AS records_inserted,
    (SELECT COUNT(*) FROM new_event) AS event_details_inserted;