-- The service pre-check cannot serialize two requests that arrive together.
-- Keep the invariant in PostgreSQL so only one open application can be claimed.
DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM "Organization"
        WHERE "requestedById" IS NOT NULL
          AND "status" IN ('PENDING', 'ACTIVE')
        GROUP BY "requestedById"
        HAVING COUNT(*) > 1
    ) THEN
        RAISE EXCEPTION 'Cannot enforce one live organization application per representative: duplicate rows exist';
    END IF;
END $$;

CREATE UNIQUE INDEX "Organization_one_live_application_per_requester_key"
    ON "Organization"("requestedById")
    WHERE "requestedById" IS NOT NULL
      AND "status" IN ('PENDING', 'ACTIVE');
