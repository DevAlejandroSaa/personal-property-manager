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
--     2. Creación de tablas.
--     3. Creación de indices.
--     4. Creación de triggers.
--     5. Creación de insert.
-- ===================================================================

-- ==========================================
-- 1. DATABASE
-- ==========================================

CREATE DATABASE personal_property_manager;

-- ==========================================
-- 2. TABLES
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
    avatar_url varchar(500),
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
    username varchar(100) NOT NULL UNIQUE,
    password_hash varchar(255) NOT NULL,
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

-- adquisicón del activo
CREATE TABLE acquisitions (
    id uuid PRIMARY KEY DEFAULT uuidv7(),
    asset_id uuid NOT NULL REFERENCES assets(id) ON DELETE CASCADE,
    name varchar(50) NOT NULL, -- nombre del campo
    value varchar(255), -- contenido del campo
    created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- seguimiento del activo
CREATE TABLE tracking (
    id uuid PRIMARY KEY DEFAULT uuidv7(),
    asset_id uuid NOT NULL REFERENCES assets(id) ON DELETE CASCADE,
    state_id uuid NOT NULL REFERENCES states(id),
    name varchar(50) NOT NULL, -- nombre del campo
    value varchar(255), -- contenido del campo
    created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- documentos relacionados con el activo
CREATE TABLE documents (
    id uuid PRIMARY KEY DEFAULT uuidv7(),
    asset_id uuid NOT NULL REFERENCES assets(id) ON DELETE CASCADE,
    description varchar(255),
    document_type varchar(50) NOT NULL, -- tipo de documento y nombre del directorio
    file_name varchar(255) NOT NULL, -- nombre del documento con su extension
    created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE tracking_documents(
    id uuid PRIMARY KEY DEFAULT uuidv7(),
    tracking_id uuid NOT NULL REFERENCES tracking(id) ON DELETE CASCADE,
    document_id uuid NOT NULL REFERENCES documents(id) ON DELETE CASCADE,
    created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_tracking_documents UNIQUE (tracking_id, document_id)
);

-- ==========================================
-- 2. INDEX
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

-- acquisitions
CREATE INDEX idx_acquisitions_asset_id ON acquisitions(asset_id);

-- tracking
CREATE INDEX idx_tracking_asset_id_state_id ON tracking(asset_id, state_id);
CREATE INDEX idx_tracking_state_id ON tracking(state_id);

-- documents
CREATE INDEX idx_documents_file_type ON documents(document_type);
CREATE INDEX idx_documents_asset_id_document_type ON documents(asset_id, document_type);

-- tracking_documents
CREATE INDEX idx_tracking_documents_document_id ON tracking_documents(document_id);

-- ==========================================
-- 4. TRIGGERS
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

CREATE TRIGGER trg_states_updated_at
BEFORE UPDATE ON states
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_roles_updated_at
BEFORE UPDATE ON roles
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_users_updated_at
BEFORE UPDATE ON users
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_user_roles_updated_at
BEFORE UPDATE ON user_roles
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_auth_updated_at
BEFORE UPDATE ON auth
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_tokens_updated_at
BEFORE UPDATE ON tokens
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_assets_updated_at
BEFORE UPDATE ON assets
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_record_updated_at
BEFORE UPDATE ON record
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_acquisitions_updated_at
BEFORE UPDATE ON acquisitions
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_tracking_updated_at
BEFORE UPDATE ON tracking
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_documents_updated_at
BEFORE UPDATE ON documents
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_tracking_documents_updated_at
BEFORE UPDATE ON tracking_documents
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- ==========================================
-- 5. INSERTS
-- ==========================================


-- estados
INSERT INTO states (name, description)
VALUES
    ('ACTIVE', 'Active record or operational state'),
    ('INACTIVE', 'Inactive or disabled record state'),
    ('BANNED', 'Banned record or user state'),
    ('BLOCKED', 'Blocked record or access state'),
    ('PURCHASED', 'Purchased asset state'),
    ('IN_USE', 'Asset currently in use')
ON CONFLICT (name) DO NOTHING;

-- roles
WITH active_state AS (
    SELECT id
    FROM states
    WHERE name = 'ACTIVE'
)
INSERT INTO roles (name, description, state_id)
SELECT v.name,
       v.description,
       s.id
FROM active_state s
CROSS JOIN (
    VALUES
        ('ADMIN', 'System administrator role'),
        ('USER', 'Standard user role')
) AS v(name, description)
ON CONFLICT (name) DO NOTHING;

-- usuarios
INSERT INTO users (first_names, last_names, email)
VALUES
    ('Dev', 'Admin', 'admin@email.com'),
    ('Alejandro', 'Saa', 'AlejandroSaa@email.com')
ON CONFLICT (email) DO NOTHING;

-- usuarios <-> roles
WITH target_users AS (
    SELECT id, email
    FROM users
    WHERE email IN ('admin@email.com', 'AlejandroSaa@email.com')
),
target_roles AS (
    SELECT id, name
    FROM roles
    WHERE name IN ('ADMIN', 'USER')
)
INSERT INTO user_roles (user_id, role_id)
SELECT u.id,
       r.id
FROM target_users u
JOIN target_roles r
    ON (u.email = 'admin@email.com' AND r.name = 'ADMIN')
    OR (u.email = 'AlejandroSaa@email.com' AND r.name = 'USER')
ON CONFLICT ON CONSTRAINT uq_user_roles DO NOTHING;

-- acceso al sistema
WITH active_state AS (
    SELECT id
    FROM states
    WHERE name = 'ACTIVE'
),
target_users AS (
    SELECT id, email
    FROM users
    WHERE email IN ('admin@email.com', 'AlejandroSaa@email.com')
)
INSERT INTO auth (user_id, state_id, username, password_hash)
SELECT u.id,
       s.id,
       v.username,
       v.password_hash
FROM target_users u
CROSS JOIN active_state s
JOIN (
    VALUES
        ('admin@email.com', 'admin', '$2a$10$8K1p/a0dL1LXMw0g3u3e.u6p0v3l5Q6x8a0B2c4D6e8'),
        ('AlejandroSaa@email.com', 'Alejandro', '$2a$10$8K1p/a0dL1LXMw0g3u3e.u6p0v3l5Q6x8a0B2c4D6e8')
) AS v(email, username, password_hash)
    ON u.email = v.email
ON CONFLICT (user_id) DO NOTHING;

-- activos
WITH owner_user AS (
    SELECT id
    FROM users
    WHERE email = 'AlejandroSaa@email.com'
),
active_state AS (
    SELECT id
    FROM states
    WHERE name = 'ACTIVE'
),
inserted_asset AS (
    INSERT INTO assets (user_id, state_id, name, description)
    SELECT u.id,
           s.id,
           'Guitarra eléctrica',
           'Guitarra eléctrica de uso personal'
    FROM owner_user u
    CROSS JOIN active_state s
    WHERE NOT EXISTS (
        SELECT 1
        FROM assets a
        WHERE a.user_id = u.id
          AND a.name = 'Guitarra eléctrica'
    )
    RETURNING id
),
target_asset AS (
    SELECT id
    FROM inserted_asset

    UNION ALL

    SELECT a.id
    FROM assets a
    JOIN owner_user u ON a.user_id = u.id
    WHERE a.name = 'Guitarra eléctrica'
      AND NOT EXISTS (
          SELECT 1
          FROM inserted_asset
      )
),
inserted_record AS (
    INSERT INTO record (asset_id, name, value)
    SELECT id,
           'tipo',
           'Instrumento musical'
    FROM target_asset
    ON CONFLICT ON CONSTRAINT uq_record_asset_name DO NOTHING
)
INSERT INTO acquisitions (asset_id, name, value)
SELECT t.id,
       'metodo_compra',
       'Compra en línea'
FROM target_asset t
WHERE NOT EXISTS (
    SELECT 1
    FROM acquisitions a
    WHERE a.asset_id = t.id
      AND a.name = 'metodo_compra'
);