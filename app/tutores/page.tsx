import { Suspense } from "react";
import { Spinner } from "@/components/ui/spinner";
// En el servidor, identifica al miembro, revisa permisos y obtiene sus tutores.
import { puede } from "@/modules/clinic/rules";
import { getMiembroActual } from "@/modules/clinic/session";
import { listOwners } from "@/modules/patients/service";
// Estos componentes manejan el alta y la edición en el navegador.
import { FormEditarTutor } from "./form-editar-tutor";
import { FormTutor } from "./form-tutor";

export default function TutoresPage() {
  // Muestra el indicador mientras el servidor prepara el contenido.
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
  // El permiso también se comprueba al guardar en el servidor.
  const puedeEditar = puede(miembro.role, "patients:update");

  return (
    <main>
      <h1>Tutores</h1>
      {/* El alta empieza con un campo vacío y no recibe datos de un tutor existente. */}
      <FormTutor />
      <ul>
        {/* map convierte cada tutor de la lista en una fila. */}
        {tutores.map((tutor) => (
          <li key={tutor.id}>
            {/* La fila entrega al formulario solo el ID y el nombre del tutor. */}
            {puedeEditar ? (
              <FormEditarTutor id={tutor.id} nombreActual={tutor.fullName} />
            ) : (
              tutor.fullName
            )}
          </li>
        ))}
      </ul>
    </main>
  );
}
