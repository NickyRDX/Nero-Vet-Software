import { Suspense } from "react";
import { getKindeServerSession } from "@kinde-oss/kinde-auth-nextjs/server";
import { redirect } from "next/navigation";
import { Spinner } from "@/components/ui/spinner"
import { getMemberByOrg } from "@/modules/clinic/service";

export default function DashboardPage() {
  return (
    <Suspense fallback={<Spinner/>}>
      <DashboardContent />
    </Suspense>
  );
}

async function DashboardContent() {
  const {
    isAuthenticated,
    getUser,
    getOrganization,
    getRoles,
    getPermissions,
  } = getKindeServerSession();

  if (!(await isAuthenticated())) {
    redirect("/api/auth/login");
  }

  const user = await getUser();
  const organization = await getOrganization();
  const roles = await getRoles();
  const permissions = await getPermissions();

  // 1. Sin usuario u organización no se puede saber a qué clínica pertenece.
  if (!user || !organization) {
    return <p>No tenés acceso a esta clínica.</p>;
  }

  // 2. Busca la membresía. La organización sale de la sesión, nunca del navegador.
  const miembro = await getMemberByOrg(organization.orgCode, user.id);

  // 3. null: la clínica no existe o está archivada, o no sos un miembro activo.
  if (miembro === null) {
    return <p>No tenés acceso a esta clínica.</p>;
  }

  return (
    <main>
      <h1>Dashboard de Nero Vet</h1>

      <h2>Usuario</h2>
      <pre>{JSON.stringify(user, null, 2)}</pre>

      <h2>Organización</h2>
      <pre>{JSON.stringify(organization, null, 2)}</pre>

      <h2>Roles</h2>
      <pre>{JSON.stringify(roles, null, 2)}</pre>

      <h2>Permisos</h2>
      <pre>{JSON.stringify(permissions, null, 2)}</pre>
    </main>
  );
}