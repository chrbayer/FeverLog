CREATE TABLE "app_settings" ("setting_key" TEXT NOT NULL, "setting_value" TEXT NOT NULL, PRIMARY KEY ("setting_key"));
CREATE TABLE "measurements" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "profile_id" INTEGER NOT NULL REFERENCES profiles (id) ON DELETE CASCADE, "measured_at_ms" INTEGER NOT NULL, "centi_celsius" INTEGER NOT NULL, "site" TEXT NOT NULL, "method" TEXT NOT NULL, "note" TEXT NOT NULL DEFAULT '');
CREATE TABLE "profiles" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL, "color_index" INTEGER NOT NULL, "birth_date" TEXT NULL, "created_at_ms" INTEGER NOT NULL);
CREATE INDEX measurements_profile_time ON measurements (profile_id, measured_at_ms);
