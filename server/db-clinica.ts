// Impide que este módulo se importe desde código que se ejecuta en el navegador.
import "server-only";
// Importa el cliente Prisma que usa la aplicación para conectarse a la base.
import { prisma } from "./db";
// Importa la función que adapta los argumentos de cada operación a la clínica.
import { filtrarPorClinica } from "./tenant-filter";

// tenantId identifica la clínica de la sesión y se conserva para cada operación de este cliente.
export function dbDeClinica(tenantId: string) {
  // Devuelve un cliente extendido a partir de prisma, sin modificar el cliente original.
  return prisma.$extends({
    // Intercepta las consultas antes de que Prisma las ejecute.
    query: {
      // Aplica a todos los modelos de Prisma. El SQL crudo queda fuera de este filtro.
      $allModels: {
        // model es el modelo, operation es el método (por ejemplo, update) y args son sus argumentos.
        // query es la función que continúa la operación de Prisma con los argumentos que le pasemos.
        $allOperations({ model, operation, args, query }) {
          // Tenant representa a la clínica y no tiene tenantId. Se excluye de este cliente.
          if (model === "Tenant") {
            throw new Error("Las clínicas no se leen con este cliente.");
          }
          // Si faltan argumentos, usa {}. Las expresiones `as` solo ajustan el tipo en TypeScript.
          // filtrarPorClinica prepara los argumentos y query ejecuta la operación con ellos.
          return query(filtrarPorClinica(operation, (args ?? {}) as object, tenantId) as typeof args);
        },
      },
    },
  });
}
