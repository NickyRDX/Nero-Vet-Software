import { conPermiso } from "@/server/rpc/base";
import { nuevoTutor, editarTutor } from "./schema";
import { createOwner, updateOwner } from "./service";
import { ORPCError } from "@orpc/server";
import { Prisma } from "@/lib/generated/prisma/client";
export const patientsRouter = {
  // Orden: controles → validar datos → guardar.
  crearTutor: conPermiso("patients:create")
    .input(nuevoTutor)
    .handler(async ({ input, context }) => {
      // La clínica sale de la sesión (context), los datos del formulario (input).
      await createOwner(context.miembro.tenantId, input.fullName);
    }),
  editarTutor: conPermiso("patients:update")
    .input(editarTutor)
    .handler(async ({ input, context }) => {
      try {
        await updateOwner(context.miembro.tenantId, input.id, input.fullName);
      } catch (e: unknown) {
        if (
          e instanceof Prisma.PrismaClientKnownRequestError &&
          e.code === "P2025"
        ) {
          throw new ORPCError("NOT_FOUND", {
            message: "No se encontró el registro que intentaba actualizar",
          });
        }
        throw e;
      }
    }),
};
