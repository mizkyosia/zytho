-- Hand-edited to be idempotent: existing databases were created with `drizzle-kit push`,
-- so they already hold some or all of these objects without any migration history.
CREATE TABLE IF NOT EXISTS "Barrel" (
	"id" serial PRIMARY KEY,
	"name" text NOT NULL,
	"opened" date,
	"deliveryId" integer
);
--> statement-breakpoint
CREATE TABLE IF NOT EXISTS "Beer" (
	"id" serial PRIMARY KEY,
	"name" text,
	"buyingPrice" numeric NOT NULL,
	"sellingPrice" numeric NOT NULL,
	"alcohol" numeric NOT NULL
);
--> statement-breakpoint
CREATE TABLE IF NOT EXISTS "Delivery" (
	"id" serial PRIMARY KEY,
	"price" numeric NOT NULL,
	"date" date NOT NULL
);
--> statement-breakpoint
CREATE TABLE IF NOT EXISTS "DeliveryLine" (
	"id" serial PRIMARY KEY,
	"deliveryId" integer,
	"beerId" integer,
	"count" integer NOT NULL
);
--> statement-breakpoint
CREATE TABLE IF NOT EXISTS "Zytho" (
	"id" serial PRIMARY KEY,
	"name" text,
	"date" date NOT NULL
);
--> statement-breakpoint
CREATE TABLE IF NOT EXISTS "ZythoLine" (
	"id" serial PRIMARY KEY,
	"beerId" integer,
	"zythoId" integer,
	"countBefore" integer NOT NULL,
	"countAfter" integer NOT NULL
);
--> statement-breakpoint
-- Missing from databases pushed before this column was added
ALTER TABLE "Barrel" ADD COLUMN IF NOT EXISTS "deliveryId" integer;--> statement-breakpoint
DO $$ BEGIN
	ALTER TABLE "Barrel" ADD CONSTRAINT "Barrel_deliveryId_Delivery_id_fkey" FOREIGN KEY ("deliveryId") REFERENCES "Delivery"("id") ON DELETE SET NULL ON UPDATE CASCADE;
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;--> statement-breakpoint
DO $$ BEGIN
	ALTER TABLE "DeliveryLine" ADD CONSTRAINT "DeliveryLine_deliveryId_Delivery_id_fkey" FOREIGN KEY ("deliveryId") REFERENCES "Delivery"("id") ON DELETE SET NULL ON UPDATE CASCADE;
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;--> statement-breakpoint
DO $$ BEGIN
	ALTER TABLE "DeliveryLine" ADD CONSTRAINT "DeliveryLine_beerId_Beer_id_fkey" FOREIGN KEY ("beerId") REFERENCES "Beer"("id") ON DELETE SET NULL ON UPDATE CASCADE;
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;--> statement-breakpoint
DO $$ BEGIN
	ALTER TABLE "ZythoLine" ADD CONSTRAINT "ZythoLine_beerId_Beer_id_fkey" FOREIGN KEY ("beerId") REFERENCES "Beer"("id") ON DELETE SET NULL ON UPDATE CASCADE;
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;--> statement-breakpoint
DO $$ BEGIN
	ALTER TABLE "ZythoLine" ADD CONSTRAINT "ZythoLine_zythoId_Zytho_id_fkey" FOREIGN KEY ("zythoId") REFERENCES "Zytho"("id") ON DELETE SET NULL ON UPDATE CASCADE;
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;
