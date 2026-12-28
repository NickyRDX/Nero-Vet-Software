import "server-only";
import { prisma } from "./db";
import { filtrarPorClinica } from "./tenant-filter";

// Un cliente de base que solo ve UNA clínica.
// tenantId: el id de la clínica, sacado de la sesión.
// No cubre consultas SQL escritas a mano: de eso se ocupará RLS.
export function dbDeClinica(tenantId: string) {
  return prisma.$extends({
    query: {
      $allModels: {
        $allOperations({ model, operation, args, query }) {
          // La tabla de clínicas no tiene tenantId: no se toca desde acá.
          if (model === "Tenant") {
            throw new Error("Las clínicas no se leen con este cliente.");
          }
          return query(filtrarPorClinica(operation, (args ?? {}) as object, tenantId) as typeof args);
        },
      },
    },
  });
}
