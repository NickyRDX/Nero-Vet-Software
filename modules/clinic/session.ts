import { getKindeServerSession } from "@kinde-oss/kinde-auth-nextjs/server";
import { redirect } from "next/navigation";
import { getMemberByOrg } from "./service";

// Devuelve la membresía de quien está usando la app, o null si no tiene acceso.
export async function getMiembroActual() {
  const {isAuthenticated, getUser, getOrganization} = getKindeServerSession()
  // 1. Sin Sesión: a iniciar sesión
  if(!(await isAuthenticated())){
    redirect("/api/auth/login")
  }
  // 2. Quién es y de qué organización.
  const user = await getUser()
  const organizacion = await getOrganization()
  // 3. Si falta alguno. NO hay acceso.
  if(!user || !organizacion){
    return null
  }
  // 4.Tu función: devuelve la membresía o null
  return await getMemberByOrg(organizacion.orgCode, user.id)
}
