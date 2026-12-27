import { expect, test, vi } from "vitest";
import { getMember } from "./service";
import { prisma } from "@/server/db";
vi.mock("@/server/db", () => ({
  prisma: {
    member: {
      findUnique: vi.fn().mockResolvedValue(null),
    },
  },
}));
/*
- vi.mock	Sustituye un módulo real por uno simulado durante la prueba.
- '@/server/db'	Módulo que queremos sustituir.
- prisma	Simula nuestro cliente de base de datos.
- member	Representa el modelo de membresías.
- vi.fn()	Crea una función simulada.
- mockResolvedValue(null)	Hace que la consulta asíncrona devuelva null.
*/
test("Devuelve null si no existe una membresía", async () => {
  const resultado = await getMember("A", "U1");
  expect(resultado).toBe(null);
});
/*
Explicación línea por línea
- async () =>: declara una función de prueba asíncrona.
- await getMember(...): ejecuta el servicio y espera su respuesta.
- "A": identificador ficticio de la clínica.
- "U1": identificador ficticio del usuario.
- expect(resultado).toBe(null): verifica que el servicio no devuelva una membresía inexistente.
Utilizamos identificadores ficticios porque la consulta está simulada.
*/

test("Devuelve una membresía activa", async () => {
  vi.mocked(prisma.member.findUnique).mockResolvedValueOnce({
    id: "M1",
    tenantId: "A",
    kindeUserId: "U1",
    displayName: "Juan",
    role: "VETERINARIAN",
    licenseNumber: null,
    createdAt: new Date(),
    updatedAt: new Date(),
    disabledAt: null,
  });

  const resultado = await getMember("A", "U1");

  expect(resultado?.id).toBe("M1");
});

/*
Conceptos nuevos
- vi.mocked(): permite trabajar con una función previamente simulada.
- mockResolvedValueOnce(): devuelve los datos ficticios solamente en la próxima llamada.
- resultado?.id: accede a id si existe el resultado, evitando un error cuando es null.
*/

// Caso de seguridad: tener una membresía no significa que siga habilitada.
test("Rechaza una membresía deshabilitada", async () => {
  // vi.mocked avisa a TypeScript que findUnique está simulada.
  // mockResolvedValueOnce hace que la próxima consulta devuelva este registro.
  vi.mocked(prisma.member.findUnique).mockResolvedValueOnce({
    id: "M1", // Identificador de la membresía.
    tenantId: "A", // Clínica a la que pertenece el miembro.
    kindeUserId: "U1", // Identificador del usuario en Kinde.
    displayName: "Juan", // Nombre visible del miembro.
    role: "VETERINARIAN", // Rol dentro de esta clínica.
    licenseNumber: null, // Matrícula no registrada en este ejemplo.
    createdAt: new Date("2026-01-01T00:00:00Z"), // Fecha de creación ficticia.
    updatedAt: new Date("2026-02-01T00:00:00Z"), // Última modificación ficticia.
    disabledAt: new Date("2026-02-01T00:00:00Z"), // Una fecha indica que está deshabilitado.
  });

  // await espera al servicio: la consulta es simulada, no se conecta a Neon.
  const resultado = await getMember("A", "U1");

  // Aunque existe el miembro, la regla de acceso debe rechazarlo.
  // toBe(null) comprueba que el servicio no devuelve una membresía deshabilitada.
  expect(resultado).toBe(null);
});
