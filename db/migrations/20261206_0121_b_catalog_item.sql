-- Fixed furniture catalogue. Decoration only: no prices, no user uploads.
-- The 25 rows live in db/seed/catalog_item.sql; docs/catalogue.md explains the sizes.

CREATE TABLE catalog_item (
  item_id    bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  code       text NOT NULL UNIQUE CHECK (code ~ '^[a-z][a-z0-9_]*$'),
  name       text NOT NULL CHECK (btrim(name) <> ''),
  category   text NOT NULL CHECK (category IN ('bedroom','living','kitchen','bathroom','dining','other')),
  width_m    numeric(4,2) NOT NULL CHECK (width_m > 0),
  depth_m    numeric(4,2) NOT NULL CHECK (depth_m > 0),
  height_m   numeric(4,2) NOT NULL CHECK (height_m > 0),
  model_path text NOT NULL CHECK (model_path ~ '^models/[a-z0-9_]+\.glb$')
);

COMMENT ON TABLE catalog_item IS 'Built-in furniture catalogue; sizes are the model bounding box in metres';
COMMENT ON COLUMN catalog_item.model_path IS 'Path under frontend/public, e.g. models/sofa_3.glb';
