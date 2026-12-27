import { Suspense } from "react";
import { Spinner } from "@/components/ui/spinner";
import { getMiembroActual } from "@/modules/clinic/session";

const NOMBRE_DEL_ROL = {
  ADMIN: "Administrador",
  VETERINARIAN: "Veterinario",
  RECEPTIONIST: "Recepción",
};

export default function DashboardPage() {
  return (
    <Suspense fallback={<Spinner />}>
      <DashboardContent />
    </Suspense>
  );
}

async function DashboardContent() {
  // Todos los controles de acceso están en getMiembroActual.
  const miembro = await getMiembroActual();

  if (miembro === null) {
    return <p>No tenés acceso a esta clínica.</p>;
  }

  return (
    <main>
      <h1>Dashboard de Nero Vet</h1>
      <p>Hola, {miembro.displayName}.</p>
      <p>Tu rol: {NOMBRE_DEL_ROL[miembro.role]}</p>
    </main>
  );
}
