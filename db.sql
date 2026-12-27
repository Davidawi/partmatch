-- PartMatch: B2B Auto Spare-Parts Compatibility Platform
-- PostgreSQL schema for the database-design assignment.
-- Run this script against a newly created, empty database.

CREATE TABLE users (
    user_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(120) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    phone VARCHAR(30),
    account_type VARCHAR(20) NOT NULL
        CHECK (account_type IN ('BUYER', 'SUPPLIER')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE vehicle_models (
    vehicle_model_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    make VARCHAR(80) NOT NULL,
    model VARCHAR(80) NOT NULL,
    model_year SMALLINT NOT NULL
        CHECK (model_year BETWEEN 1950 AND 2100),
    engine_description VARCHAR(120),
    UNIQUE (make, model, model_year, engine_description)
);

CREATE TABLE vehicles (
    vehicle_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    owner_user_id BIGINT NOT NULL
        REFERENCES users(user_id) ON DELETE RESTRICT,
    vehicle_model_id BIGINT NOT NULL
        REFERENCES vehicle_models(vehicle_model_id) ON DELETE RESTRICT,
    vin_or_chassis_number VARCHAR(60) NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE parts (
    part_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    part_code VARCHAR(100) NOT NULL UNIQUE,
    part_name VARCHAR(150) NOT NULL,
    classification VARCHAR(20) NOT NULL
        CHECK (classification IN ('OEM', 'AFTERMARKET')),
    description TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE supplier_inventory (
    inventory_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    supplier_user_id BIGINT NOT NULL
        REFERENCES users(user_id) ON DELETE RESTRICT,
    part_id BIGINT NOT NULL
        REFERENCES parts(part_id) ON DELETE RESTRICT,
    quantity_available INTEGER NOT NULL DEFAULT 0
        CHECK (quantity_available >= 0),
    unit_price NUMERIC(12, 2) NOT NULL
        CHECK (unit_price > 0),
    currency_code CHAR(3) NOT NULL DEFAULT 'ETB',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (supplier_user_id, part_id)
);

-- Junction table: a vehicle model may fit many parts, and a part
-- may be compatible with many vehicle models.
CREATE TABLE part_compatibility (
    vehicle_model_id BIGINT NOT NULL
        REFERENCES vehicle_models(vehicle_model_id) ON DELETE CASCADE,
    part_id BIGINT NOT NULL
        REFERENCES parts(part_id) ON DELETE CASCADE,
    fitment_notes TEXT,
    PRIMARY KEY (vehicle_model_id, part_id)
);
