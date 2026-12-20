BEGIN;

-- Permite combinar la igualdad de UUID con la intersección de intervalos en GiST.
CREATE EXTENSION IF NOT EXISTS btree_gist;

-- El fin queda fuera del intervalo: 09:00–10:00 y 10:00–11:00 son compatibles.
-- Un profesional comparte su agenda entre todas las sucursales de la clínica.
ALTER TABLE "Appointment"
    ADD CONSTRAINT "Appointment_sin_superposicion_profesional"
    EXCLUDE USING gist (
        "tenantId" WITH =,
        "practitionerId" WITH =,
        tstzrange("startsAt", "endsAt", '[)') WITH &&
    )
    WHERE ("status" <> 'CANCELLED');

COMMIT;
