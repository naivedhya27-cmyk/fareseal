BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "meter_device" (
    "id" bigserial PRIMARY KEY,
    "vehicleId" bigint NOT NULL,
    "code" text NOT NULL,
    "publicKey" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "meter_device_code_idx" ON "meter_device" USING btree ("code");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "overcharge_report" (
    "id" bigserial PRIMARY KEY,
    "tripId" bigint NOT NULL,
    "asked" double precision NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "overcharge_report_trip_idx" ON "overcharge_report" USING btree ("tripId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "road_leg" (
    "id" bigserial PRIMARY KEY,
    "points" text NOT NULL,
    "km" double precision NOT NULL,
    "minutes" double precision NOT NULL,
    "fetchedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "road_leg_points_idx" ON "road_leg" USING btree ("points");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "sign_in" (
    "id" bigserial PRIMARY KEY,
    "vehicleId" bigint NOT NULL,
    "tokenHash" text NOT NULL,
    "expiresAt" timestamp without time zone NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "sign_in_token_idx" ON "sign_in" USING btree ("tokenHash");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "trip" (
    "id" bigserial PRIMARY KEY,
    "token" text NOT NULL,
    "receiptNo" text NOT NULL,
    "vehicleId" bigint NOT NULL,
    "deviceId" bigint NOT NULL,
    "cardId" text NOT NULL,
    "state" text NOT NULL,
    "replay" boolean NOT NULL,
    "fromName" text NOT NULL,
    "toName" text NOT NULL,
    "concession" text NOT NULL,
    "plannedGoKm" double precision,
    "plannedBackKm" double precision,
    "chainHead" text NOT NULL,
    "lastSeq" bigint NOT NULL,
    "lastT" bigint NOT NULL,
    "startedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "lastSeenAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "sealedAt" timestamp without time zone,
    "receiptText" text,
    "signature" text,
    "total" double precision,
    "kmDriven" double precision,
    "kmBilled" double precision,
    "capSaved" double precision,
    "notes" json NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "trip_token_idx" ON "trip" USING btree ("token");
CREATE INDEX "trip_vehicle_idx" ON "trip" USING btree ("vehicleId", "startedAt");
CREATE INDEX "trip_sealed_idx" ON "trip" USING btree ("state", "sealedAt");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "trip_log" (
    "id" bigserial PRIMARY KEY,
    "tripId" bigint NOT NULL,
    "firstSeq" bigint NOT NULL,
    "lastSeq" bigint NOT NULL,
    "lines" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "trip_log_order_idx" ON "trip_log" USING btree ("tripId", "firstSeq");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "vehicle" (
    "id" bigserial PRIMARY KEY,
    "regNo" text NOT NULL,
    "role" text NOT NULL,
    "cardId" text NOT NULL,
    "operatorName" text NOT NULL,
    "upiId" text NOT NULL,
    "pinHash" text NOT NULL,
    "wrongPins" bigint NOT NULL DEFAULT 0,
    "lockedUntil" timestamp without time zone,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "vehicle_reg_no_idx" ON "vehicle" USING btree ("regNo");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "meter_device"
    ADD CONSTRAINT "meter_device_fk_0"
    FOREIGN KEY("vehicleId")
    REFERENCES "vehicle"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "overcharge_report"
    ADD CONSTRAINT "overcharge_report_fk_0"
    FOREIGN KEY("tripId")
    REFERENCES "trip"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "sign_in"
    ADD CONSTRAINT "sign_in_fk_0"
    FOREIGN KEY("vehicleId")
    REFERENCES "vehicle"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "trip"
    ADD CONSTRAINT "trip_fk_0"
    FOREIGN KEY("vehicleId")
    REFERENCES "vehicle"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "trip"
    ADD CONSTRAINT "trip_fk_1"
    FOREIGN KEY("deviceId")
    REFERENCES "meter_device"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "trip_log"
    ADD CONSTRAINT "trip_log_fk_0"
    FOREIGN KEY("tripId")
    REFERENCES "trip"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR fareseal
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('fareseal', '20261222142358559', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261222142358559', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
