PRAGMA foreign_keys = ON;
CREATE TABLE IF NOT EXISTS catalog_meta (key TEXT PRIMARY KEY, value TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS manufacturers (
  id TEXT PRIMARY KEY, name TEXT NOT NULL, country_code TEXT, website_url TEXT,
  status TEXT NOT NULL DEFAULT 'candidate' CHECK(status IN ('candidate','verified','inactive')),
  verification_status TEXT NOT NULL DEFAULT 'needs_primary_source_review',
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS machine_families (
  id TEXT PRIMARY KEY, manufacturer_id TEXT NOT NULL REFERENCES manufacturers(id),
  family_name TEXT NOT NULL, primary_technology TEXT NOT NULL CHECK(primary_technology IN ('turning','milling','mill_turn','swiss_turning','vertical_turning','other')),
  machine_class TEXT NOT NULL, official_family_url TEXT,
  verification_status TEXT NOT NULL DEFAULT 'needs_primary_source_review',
  notes TEXT NOT NULL DEFAULT '', UNIQUE(manufacturer_id,family_name,primary_technology)
);
CREATE TABLE IF NOT EXISTS machine_models (
  id TEXT PRIMARY KEY, family_id TEXT NOT NULL REFERENCES machine_families(id), model_name TEXT NOT NULL,
  generation_label TEXT, model_year_from INTEGER, model_year_to INTEGER,
  official_model_url TEXT, verification_status TEXT NOT NULL DEFAULT 'needs_primary_source_review',
  UNIQUE(family_id,model_name,generation_label)
);
CREATE TABLE IF NOT EXISTS machine_variants (
  id TEXT PRIMARY KEY, model_id TEXT NOT NULL REFERENCES machine_models(id), variant_name TEXT NOT NULL,
  serial_range TEXT, market_region TEXT, configuration_status TEXT NOT NULL DEFAULT 'unknown'
    CHECK(configuration_status IN ('unknown','partially_documented','documented','machine_verified')),
  controller_id TEXT, axis_configuration TEXT, spindle_configuration TEXT, turret_configuration TEXT,
  live_tooling INTEGER, sub_spindle INTEGER, tooling_system TEXT, options_json TEXT NOT NULL DEFAULT '{}',
  limits_json TEXT NOT NULL DEFAULT '{}', kinematics_json TEXT NOT NULL DEFAULT '{}',
  source_id TEXT, notes TEXT NOT NULL DEFAULT '', UNIQUE(model_id,variant_name)
);
CREATE TABLE IF NOT EXISTS controllers (
  id TEXT PRIMARY KEY, manufacturer_id TEXT REFERENCES manufacturers(id), controller_family TEXT NOT NULL,
  controller_model TEXT, generation TEXT, technology_scope TEXT NOT NULL DEFAULT 'multi', official_url TEXT,
  verification_status TEXT NOT NULL DEFAULT 'needs_primary_source_review', UNIQUE(controller_family,controller_model,generation)
);
CREATE TABLE IF NOT EXISTS machine_axes (
  variant_id TEXT NOT NULL REFERENCES machine_variants(id) ON DELETE CASCADE,
  axis_name TEXT NOT NULL, axis_role TEXT NOT NULL DEFAULT 'linear', travel_min REAL, travel_max REAL,
  unit TEXT NOT NULL DEFAULT 'mm', direction TEXT, PRIMARY KEY(variant_id,axis_name)
);
CREATE TABLE IF NOT EXISTS postprocessors (
  id TEXT PRIMARY KEY, manufacturer_id TEXT REFERENCES manufacturers(id), controller_id TEXT REFERENCES controllers(id),
  technology TEXT NOT NULL, post_name TEXT NOT NULL, version TEXT, source_url TEXT,
  implementation_status TEXT NOT NULL DEFAULT 'adapter_required'
    CHECK(implementation_status IN ('implemented_limited','implemented_unverified','adapter_required','externally_available')),
  verified_machine_ids TEXT NOT NULL DEFAULT '[]', license_status TEXT NOT NULL DEFAULT 'review_required', notes TEXT NOT NULL DEFAULT ''
);
CREATE TABLE IF NOT EXISTS machine_post_compatibility (
  variant_id TEXT NOT NULL REFERENCES machine_variants(id), postprocessor_id TEXT NOT NULL REFERENCES postprocessors(id),
  compatibility_status TEXT NOT NULL DEFAULT 'unverified'
    CHECK(compatibility_status IN ('unverified','documented','simulated','machine_verified')),
  evidence_source_id TEXT, PRIMARY KEY(variant_id,postprocessor_id)
);
CREATE TABLE IF NOT EXISTS sources (
  id TEXT PRIMARY KEY, publisher TEXT NOT NULL, title TEXT NOT NULL, url TEXT NOT NULL,
  source_type TEXT NOT NULL CHECK(source_type IN ('manufacturer','controller_oem','technical_document','distributor','user_supplied','community')),
  retrieved_at TEXT, revision_label TEXT, license_status TEXT NOT NULL DEFAULT 'review_required',
  reliability TEXT NOT NULL DEFAULT 'unassessed', notes TEXT NOT NULL DEFAULT ''
);
CREATE TABLE IF NOT EXISTS source_evidence (
  id INTEGER PRIMARY KEY AUTOINCREMENT, source_id TEXT NOT NULL REFERENCES sources(id), entity_type TEXT NOT NULL,
  entity_id TEXT NOT NULL, claim TEXT NOT NULL, evidence_locator TEXT, reviewed_by TEXT,
  review_status TEXT NOT NULL DEFAULT 'pending' CHECK(review_status IN ('pending','accepted','rejected')),
  reviewed_at TEXT
);
CREATE TABLE IF NOT EXISTS import_batches (
  id TEXT PRIMARY KEY, imported_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, importer TEXT NOT NULL,
  input_name TEXT, record_count INTEGER NOT NULL DEFAULT 0, accepted_count INTEGER NOT NULL DEFAULT 0,
  rejected_count INTEGER NOT NULL DEFAULT 0, license_review TEXT NOT NULL DEFAULT 'pending', notes TEXT NOT NULL DEFAULT ''
);
CREATE TABLE IF NOT EXISTS audit_log (
  id INTEGER PRIMARY KEY AUTOINCREMENT, entity_type TEXT NOT NULL, entity_id TEXT NOT NULL,
  action TEXT NOT NULL, changed_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, change_payload TEXT NOT NULL DEFAULT '{}'
);
CREATE INDEX IF NOT EXISTS idx_families_technology ON machine_families(primary_technology);
CREATE INDEX IF NOT EXISTS idx_models_name ON machine_models(model_name);
CREATE INDEX IF NOT EXISTS idx_variants_controller ON machine_variants(controller_id);
CREATE INDEX IF NOT EXISTS idx_sources_publisher ON sources(publisher);
INSERT OR REPLACE INTO catalog_meta(key,value) VALUES
 ('schema_version','3'),('catalog_name','DartAi Global CNC Database'),
 ('catalog_policy','Discovery records are not machine definitions. No NC output is permitted without exact machine variant, controller, options, kinematics, limits, validated postprocessor and operator approval.'),
 ('target_capacity','30000+ configurations'),('seed_status','starter_candidates_not_exhaustive');
