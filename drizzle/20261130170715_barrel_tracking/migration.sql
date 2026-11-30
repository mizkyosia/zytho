-- Hand-edited to be idempotent: some existing databases already got these changes
-- through `drizzle-kit push`.
DO $$ BEGIN
	CREATE TYPE "BarrelStatus" AS ENUM('closed', 'opened', 'emptied');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;--> statement-breakpoint
ALTER TABLE "Barrel" ADD COLUMN IF NOT EXISTS "alcohol" numeric DEFAULT '0' NOT NULL;--> statement-breakpoint
ALTER TABLE "Barrel" ADD COLUMN IF NOT EXISTS "buyingPrice" numeric DEFAULT '0' NOT NULL;--> statement-breakpoint
ALTER TABLE "Barrel" ADD COLUMN IF NOT EXISTS "status" "BarrelStatus" DEFAULT 'closed'::"BarrelStatus" NOT NULL;--> statement-breakpoint
ALTER TABLE "Barrel" ADD COLUMN IF NOT EXISTS "returnDeliveryId" integer;--> statement-breakpoint
ALTER TABLE "Beer" DROP COLUMN IF EXISTS "sellingPrice";--> statement-breakpoint
DO $$ BEGIN
	ALTER TABLE "Barrel" ADD CONSTRAINT "Barrel_returnDeliveryId_Delivery_id_fkey" FOREIGN KEY ("returnDeliveryId") REFERENCES "Delivery"("id") ON DELETE SET NULL ON UPDATE CASCADE;
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;
