import { dbDeClinica } from "@/server/db-clinica";

// Devuelve los tutores de UNA clínica, ordenados por nombre.
// tenantId: el id de la clínica (texto). Viene de la sesión.
export async function listOwners(tenantId: string) {
  // findMany: trae una lista. orderBy: en qué orden ("asc" = de la A a la Z).
  // No hace falta "where": dbDeClinica agrega el de la clínica.
  return await dbDeClinica(tenantId).owner.findMany({
    orderBy: {
      fullName: "asc",
    },
  });
}

// Guarda un tutor nuevo en UNA clínica.
// tenantId: el id de la clínica (texto). fullName: el nombre que se escribió (texto).
export async function createOwner(tenantId: string, fullName: string) {
  // searchName sirve para buscar: "José Pérez" se guarda como "jose perez".
  const searchName = fullName
    .normalize("NFD") // separa cada letra de su tilde: "é" pasa a ser "e" + "´"
    .replace(/\p{Diacritic}/gu, "") // cambia las tildes sueltas por nada, o sea las borra
    .toLowerCase(); // pasa todo a minúsculas

  // create: inserta una fila nueva. data: los valores de cada columna.
  return await dbDeClinica(tenantId).owner.create({
    data: {
      tenantId: tenantId,
      fullName: fullName,
      searchName: searchName,
    },
  });
}

export async function updateOwner(
  tenantId: string,
  id: string,
  fullName: string,
) {
  const searchName = fullName
    .normalize("NFD")
    .replace(/\p{Diacritic}/gu, "")
    .toLowerCase();

  return await dbDeClinica(tenantId).owner.update({
    where: {
      tenantId_id: {
        tenantId: tenantId,
        id: id,
      },
    },
    data: {
      fullName: fullName,
      searchName: searchName,
    },
  });
}
