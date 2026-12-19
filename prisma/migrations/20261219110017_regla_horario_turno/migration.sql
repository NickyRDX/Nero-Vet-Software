-- This is an empty migration.
ALTER TABLE "Appointment"
    ADD CONSTRAINT "Appointment_horario_valido"
    CHECK(
        "endsAt" > "startsAt"
    );   