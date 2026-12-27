// nos permite reutilizar la conexion a Neon
import { prisma } from "@/server/db";
import { puedeAcceder } from "./rules";
// Selecciona el modelo
// findUnique busca un registro mediante una clave unica
// where Establece la condición de búsqueda
export async function getMember(tenantId: string, kindeUserId: string) {
  const miembro = await prisma.member.findUnique({
    where: {
      tenantId_kindeUserId: {
        tenantId: tenantId,
        kindeUserId: kindeUserId,
      },
    },
  });
  if (miembro === null) {
    return null;
  }
	/* 
	- Ejecutamos nuestra regla de negocio con los datos obtenidos de PostgreSQL.
  - Si devuelve false, rechazamos el acceso.
  - Si devuelve true, devolvemos la membresía.
	*/
  if (!puedeAcceder(tenantId, miembro.tenantId, miembro.disabledAt)) {
    return null;
  }
  return miembro;
}
// Membresía de un usuario en la clínica de una organización de Kinde.
// Recibe el orgCode de Kinde (no el id de la clínica) y devuelve la membresía o null.
export async function getMemberByOrg(orgCode: string, kindeUserId: string){
  const clinica = await prisma.tenant.findUnique({
    where: {
      kindeOrgId: orgCode,
    }
  })
  if(clinica === null || clinica.archivedAt !== null){
    return null
  }
  return getMember(clinica.id, kindeUserId)
}