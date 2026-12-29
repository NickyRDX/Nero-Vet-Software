import { z } from "zod";

export const nuevoTutor = z.object({
  fullName: z.string().trim().min(2).max(100),
});

// Reutiliza las reglas de fullName de nuevoTutor y agrega el id obligatorio.
export const editarTutor = nuevoTutor.extend({
  // Valida el formato del id. El servicio comprueba que el tutor pertenezca a la clínica de la sesión.
  id: z.uuid(),
});
