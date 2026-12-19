BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "activity_log" (
    "id" bigserial PRIMARY KEY,
    "shopId" bigint NOT NULL,
    "actorId" text NOT NULL,
    "actionType" text NOT NULL,
    "entityType" text NOT NULL,
    "entityId" bigint NOT NULL,
    "summary" text NOT NULL,
    "beforeJson" text NOT NULL,
    "afterJson" text NOT NULL,
    "sourceSnippet" text,
    "isReverted" boolean NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "activity_shop_created_idx" ON "activity_log" USING btree ("shopId", "createdAt");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "customer" (
    "id" bigserial PRIMARY KEY,
    "shopId" bigint NOT NULL,
    "name" text NOT NULL,
    "phone" text,
    "balanceDue" double precision NOT NULL,
    "creditLimit" double precision NOT NULL,
    "lastActivityAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "customer_shop_idx" ON "customer" USING btree ("shopId");
CREATE INDEX "customer_shop_name_idx" ON "customer" USING btree ("shopId", "name");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "draft_action" (
    "id" bigserial PRIMARY KEY,
    "shopId" bigint NOT NULL,
    "sourceType" text NOT NULL,
    "rawText" text NOT NULL,
    "audioStoragePath" text,
    "intentType" text NOT NULL,
    "parsedJson" text NOT NULL,
    "warningsJson" text NOT NULL,
    "confidence" double precision NOT NULL,
    "parserUsed" text NOT NULL,
    "status" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "draft_shop_status_idx" ON "draft_action" USING btree ("shopId", "status");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "ledger_entry" (
    "id" bigserial PRIMARY KEY,
    "shopId" bigint NOT NULL,
    "customerId" bigint NOT NULL,
    "orderId" bigint,
    "entryType" text NOT NULL,
    "amount" double precision NOT NULL,
    "note" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "ledger_shop_customer_idx" ON "ledger_entry" USING btree ("shopId", "customerId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "order_item" (
    "id" bigserial PRIMARY KEY,
    "shopId" bigint NOT NULL,
    "orderId" bigint NOT NULL,
    "productId" bigint NOT NULL,
    "productName" text NOT NULL,
    "quantity" double precision NOT NULL,
    "unit" text NOT NULL,
    "unitPrice" double precision NOT NULL,
    "lineTotal" double precision NOT NULL
);

-- Indexes
CREATE INDEX "order_item_order_idx" ON "order_item" USING btree ("orderId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "product" (
    "id" bigserial PRIMARY KEY,
    "shopId" bigint NOT NULL,
    "name" text NOT NULL,
    "unit" text NOT NULL,
    "price" double precision NOT NULL,
    "stockQty" double precision NOT NULL,
    "lowStockThreshold" double precision NOT NULL,
    "aliasesCsv" text NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "product_shop_idx" ON "product" USING btree ("shopId");
CREATE UNIQUE INDEX "product_shop_name_idx" ON "product" USING btree ("shopId", "name");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "shop" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "ownerUserId" text NOT NULL,
    "defaultLanguage" text NOT NULL,
    "defaultCreditLimit" double precision NOT NULL,
    "phone" text,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "shop_owner_idx" ON "shop" USING btree ("ownerUserId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "shop_order" (
    "id" bigserial PRIMARY KEY,
    "shopId" bigint NOT NULL,
    "customerId" bigint,
    "customerName" text NOT NULL,
    "draftActionId" bigint,
    "status" text NOT NULL,
    "paymentMode" text NOT NULL,
    "totalAmount" double precision NOT NULL,
    "note" text,
    "dueDate" timestamp without time zone,
    "createdAt" timestamp without time zone NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "order_shop_status_idx" ON "shop_order" USING btree ("shopId", "status");


--
-- MIGRATION VERSION FOR shopsaathi
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('shopsaathi', '20261219180559337', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219180559337', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
