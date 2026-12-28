import { getKindeServerSession } from "@kinde-oss/kinde-auth-nextjs/server";
import { ORPCError, os } from "@orpc/server";
import type { Permiso } from "@/modules/clinic/rules";
import { puede } from "@/modules/clinic/rules";
import { getMiembroActual } from "@/modules/clinic/session";

// Control 1 y 2: ¿hay sesión? ¿sos miembro activo de una clínica?
// Si pasa, deja "miembro" disponible para los pasos siguientes.
const conMiembro = os.middleware(async ({ next }) => {
  const { isAuthenticated } = getKindeServerSession();
  // Se pregunta acá para responder "no autorizado" en vez de redirigir a una pantalla.
  if (!(await isAuthenticated())) {
    throw new ORPCError("UNAUTHORIZED");
  }

  const miembro = await getMiembroActual();
  if (miembro === null) {
    throw new ORPCError("FORBIDDEN");
  }

  return next({ context: { miembro } });
});

// Control 3: ¿tu rol tiene este permiso?
// permiso: el nombre de lo que se quiere hacer, por ejemplo "patients:create".
export function conPermiso(permiso: Permiso) {
  return os.use(conMiembro).use(async ({ context, next }) => {
    if(!puede(context.miembro.role, permiso)){
      throw new ORPCError("FORBIDDEN")
    }
    return next();
  });
}
