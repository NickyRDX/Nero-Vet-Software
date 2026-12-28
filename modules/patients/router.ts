import { conPermiso } from "@/server/rpc/base";
import { nuevoTutor } from "./schema";
import { createOwner } from "./service";

export const patientsRouter = {
  // Orden: controles → validar datos → guardar.
  crearTutor: conPermiso("patients:create")
    .input(nuevoTutor)
    .handler(async ({ input, context }) => {
      // La clínica sale de la sesión (context), los datos del formulario (input).
      await createOwner(context.miembro.tenantId, input.fullName);
    }),
};
