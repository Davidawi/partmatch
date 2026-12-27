# PartMatch — B2B Auto Spare-Parts Compatibility Platform

## Project Overview

PartMatch is a proposed B2B platform for mechanics, vehicle owners, and auto spare-parts importers in Ethiopia.

Finding the correct spare part for an imported vehicle can take time. Buyers may need to contact several shops, compare prices manually, or risk purchasing a part that does not fit their vehicle. Importers may also have difficulty presenting accurate, up-to-date stock information to potential business customers.

PartMatch aims to make spare-parts discovery more reliable by allowing buyers to search using a vehicle's VIN/chassis number, vehicle details, or a part code. The platform stores supplier inventory, prices, part identifiers, and vehicle compatibility information so buyers can identify suitable parts and compare available offers.

**Intended users**
- Mechanics and repair workshops
- Vehicle owners
- Spare-parts importers and wholesalers

**Main goal:** Help buyers find compatible spare parts and help suppliers make their available inventory easier to discover.

## Planned Features

- Register buyer and supplier accounts.
- Register vehicle details, including a unique VIN/chassis number and the vehicle's make, model, and year.
- Maintain a catalog of spare parts with part codes and OEM/aftermarket classifications.
- Record which vehicle models are compatible with each part.
- Allow suppliers to list stock quantities and prices for catalog parts.

## Database Design

The database contains six related tables.

### Tables

1. **users** — Stores platform accounts. The `account_type` field distinguishes buyers from suppliers. Supplier inventory records must reference a user whose account type is `SUPPLIER`; this additional business rule can be checked by the future backend.
2. **vehicle_models** — Stores vehicle make, model, model year, and optional engine details. A unique constraint prevents duplicate model specifications.
3. **vehicles** — Stores individual vehicles registered by buyers, including a unique VIN/chassis number and a reference to the corresponding vehicle model.
4. **parts** — Stores spare-part catalog information, including a unique part code, name, and part classification such as OEM or aftermarket.
5. **supplier_inventory** — Connects supplier accounts to catalog parts and records each supplier's available quantity and asking price. A supplier can list many parts, and a part can be listed by many suppliers.
6. **part_compatibility** — Junction table connecting vehicle models and parts. A vehicle model can be compatible with many parts, and a part can fit many vehicle models. The pair of foreign keys is unique to prevent duplicate compatibility entries.

### Relationships

- One `vehicle_models` record can have many `vehicles`.
- One supplier (`users` record with `account_type = 'SUPPLIER'`) can have many `supplier_inventory` records.
- One `parts` record can appear in many `supplier_inventory` records.
- `vehicle_models` and `parts` have a many-to-many relationship implemented through `part_compatibility`.

### Constraints and data integrity

- Every table has a primary key.
- Required values use `NOT NULL`.
- User email, VIN/chassis number, vehicle model specification, and part code use `UNIQUE` constraints where appropriate.
- Account type and part classification use `CHECK` constraints to restrict allowed values.
- Inventory quantity cannot be negative, and unit price must be greater than zero.
- Foreign keys prevent inventory, vehicle, or compatibility records from referencing nonexistent parent records.
- Defaults are used for account creation timestamps and inventory quantity.

## How to Set Up the Database

1. Create a new, empty PostgreSQL database, for example `partmatch_db`.
2. Open the database in pgAdmin Query Tool or connect to it using `psql`.
3. Run the complete `db.sql` script.
4. Refresh the database's Schemas → public → Tables list and confirm that all six tables exist.

Example using `psql`:

```bash
psql -U postgres -d partmatch_db -f db.sql
```

## Verification

Run the following checks manually after creating the tables. Use invented test data only.

1. **Valid insert:** Insert a buyer, a supplier, a vehicle model, a vehicle, a part, a supplier inventory listing, and a compatible vehicle-part pair. These inserts should succeed when the referenced records exist.
2. **Required field check:** Attempt to insert a user without an email address. PostgreSQL should reject the row because `email` is `NOT NULL`.
3. **Unique value check:** Attempt to register a second user with the same email address. PostgreSQL should reject the duplicate.
4. **Foreign key check:** Attempt to create a vehicle with a `vehicle_model_id` that does not exist. PostgreSQL should reject the row.
5. **Value constraint check:** Attempt to insert a supplier inventory row with a negative quantity or a zero/negative price. PostgreSQL should reject the invalid value.

Record the actual results you observe when you run these checks in your local PostgreSQL database before submitting the assignment.

## Future Development

The next development phase could use Express and PostgreSQL to build:
- Search by VIN/chassis number, part code, make, model, and year.
- Supplier inventory and price comparison.
- A buyer inquiry and order workflow.
- Image-based part identification as a later feature.
- Courier dispatch integration and order status tracking.

VIN decoding, image recognition, payment processing, and courier integration are future application features; they are not implemented by this database-design assignment.

## Author

Dawit Tadesse
