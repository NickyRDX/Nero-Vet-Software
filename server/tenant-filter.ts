// Operaciones que eligen filas con "where": leer, cambiar o borrar.
const CON_WHERE = [
  "findMany", "findFirst", "findFirstOrThrow", "findUnique", "findUniqueOrThrow",
  "count", "aggregate", "groupBy",
  "update", "updateMany", "updateManyAndReturn", "delete", "deleteMany",
];

type Args = {
  where?: object;
  data?: object | object[];
  create?: object;
  update?: object;
};

// Devuelve los mismos pedidos a la base, pero limitados a UNA clínica.
// operacion: qué se quiere hacer ("findMany", "create"...).
// args: lo que se le pasó a Prisma (where, data...). tenantId: la clínica de la sesión.
export function filtrarPorClinica(operacion: string, args: Args, tenantId: string): Args {
  if (CON_WHERE.includes(operacion)) {
    /*Qué hacen los tres puntos ... Significan "copiá todo lo que hay adentro". Pensalo como fotocopiar una ficha y agregarle un renglón: */
    return { ...args, where: { ...args.where, tenantId}}
  }

  // Altas: la clínica se escribe en los datos.
  if (operacion === "create") {
    return { ...args, data: { ...args.data, tenantId } };
  }
  if (operacion === "createMany" || operacion === "createManyAndReturn") {
    const filas = [args.data ?? []].flat();
    return { ...args, data: filas.map((fila) => ({ ...fila, tenantId })) };
  }
  if (operacion === "upsert") {
    return {
      ...args,
      where: { ...args.where, tenantId },
      create: { ...args.create, tenantId },
    };
  }

  // Lo que no está previsto, se bloquea.
  throw new Error(`Operación sin filtro de clínica: ${operacion}`);
}
