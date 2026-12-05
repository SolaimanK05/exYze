-- The 25 catalogue items from docs/catalogue.md.
-- Safe to run again: existing codes are updated in place, so ids stay the same.

INSERT INTO catalog_item (code, name, category, width_m, depth_m, height_m, model_path) VALUES
  ('bed_single',      'Single bed',      'bedroom',  1.00, 1.97, 0.66, 'models/bed_single.glb'),
  ('bed_double',      'Double bed',      'bedroom',  1.67, 1.97, 0.66, 'models/bed_double.glb'),
  ('wardrobe',        'Wardrobe',        'bedroom',  0.70, 0.44, 1.49, 'models/wardrobe.glb'),
  ('bedside_table',   'Bedside table',   'bedroom',  0.47, 0.38, 0.46, 'models/bedside_table.glb'),
  ('sofa_3',          'Sofa (3-seat)',   'living',   1.71, 1.43, 0.80, 'models/sofa_3.glb'),
  ('armchair',        'Armchair',        'living',   0.86, 0.72, 0.80, 'models/armchair.glb'),
  ('tv',              'TV on stand',     'living',   1.20, 0.22, 0.80, 'models/tv.glb'),
  ('tv_unit',         'TV unit',         'living',   1.40, 0.44, 0.54, 'models/tv_unit.glb'),
  ('coffee_table',    'Coffee table',    'living',   1.16, 0.70, 0.40, 'models/coffee_table.glb'),
  ('kitchen_counter', 'Kitchen counter', 'kitchen',  0.75, 0.79, 0.79, 'models/kitchen_counter.glb'),
  ('stove',           'Stove',           'kitchen',  0.75, 0.79, 0.79, 'models/stove.glb'),
  ('fridge',          'Fridge',          'kitchen',  0.75, 0.51, 1.61, 'models/fridge.glb'),
  ('kitchen_sink',    'Kitchen sink',    'kitchen',  0.75, 0.79, 0.86, 'models/kitchen_sink.glb'),
  ('toilet',          'Toilet',          'bathroom', 0.55, 0.84, 0.79, 'models/toilet.glb'),
  ('basin',           'Basin',           'bathroom', 0.59, 0.51, 0.98, 'models/basin.glb'),
  ('shower',          'Shower',          'bathroom', 0.98, 1.02, 1.91, 'models/shower.glb'),
  ('bathtub',         'Bathtub',         'bathroom', 2.08, 0.98, 0.74, 'models/bathtub.glb'),
  ('dining_table',    'Dining table',    'dining',   1.47, 0.78, 0.57, 'models/dining_table.glb'),
  ('dining_chair',    'Dining chair',    'dining',   0.35, 0.35, 0.82, 'models/dining_chair.glb'),
  ('desk',            'Desk',            'other',    1.29, 0.69, 0.67, 'models/desk.glb'),
  ('office_chair',    'Office chair',    'other',    0.59, 0.55, 1.06, 'models/office_chair.glb'),
  ('bookshelf',       'Bookshelf',       'other',    0.70, 0.44, 1.54, 'models/bookshelf.glb'),
  ('plant',           'Plant',           'other',    0.37, 0.42, 1.14, 'models/plant.glb'),
  ('rug',             'Rug',             'other',    2.75, 1.61, 0.02, 'models/rug.glb'),
  ('shoe_rack',       'Shoe rack',       'other',    0.70, 0.44, 0.70, 'models/shoe_rack.glb')
ON CONFLICT (code) DO UPDATE SET
  name       = EXCLUDED.name,
  category   = EXCLUDED.category,
  width_m    = EXCLUDED.width_m,
  depth_m    = EXCLUDED.depth_m,
  height_m   = EXCLUDED.height_m,
  model_path = EXCLUDED.model_path;
