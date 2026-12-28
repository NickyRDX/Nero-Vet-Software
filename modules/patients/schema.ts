import { z } from "zod";

export const nuevoTutor = z.object({
  fullName: z.string().trim().min(2).max(100),
});
