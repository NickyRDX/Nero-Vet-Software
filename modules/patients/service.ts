import { prisma } from "@/server/db";

// Devuelve los tutores de UNA clínica, ordenados por nombre.
export async function listOwners(tenantId: string) {
  return await prisma.owner.findMany({
    where: {
      tenantId: tenantId
    },
    orderBy: {
      fullName: "asc"
    }
  })
}
