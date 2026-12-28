import { Suspense } from "react";
import { Spinner } from "@/components/ui/spinner";
import { puede } from "@/modules/clinic/rules";
import { getMiembroActual } from "@/modules/clinic/session";
import { listOwners } from "@/modules/patients/service";
import { FormTutor } from "./form-tutor";

export default function TutoresPage() {
  return (
    <Suspense fallback={<Spinner />}>
      <TutoresContent />
    </Suspense>
  );
}

async function TutoresContent() {
  // 1. ¿Quién sos y de qué clínica?
  const miembro = await getMiembroActual();

  // 2. ¿Tu rol puede ver pacientes?
  if (miembro === null || !puede(miembro.role, "patients:read")) {
    return <p>No tenés acceso a esta clínica.</p>;
  }

  // 3. Solo los tutores de tu clínica. El tenantId sale de la sesión.
  const tutores = await listOwners(miembro.tenantId);

  return (
    <main>
      <h1>Tutores</h1>
      <FormTutor />
      <ul>
        {tutores.map((tutor) => (
          <li key={tutor.id}>{tutor.fullName}</li>
        ))}
      </ul>
    </main>
  );
}
