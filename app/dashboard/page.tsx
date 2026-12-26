import { Suspense } from "react";
import { getKindeServerSession } from "@kinde-oss/kinde-auth-nextjs/server";
import { redirect } from "next/navigation";
import { Spinner } from "@/components/ui/spinner"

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