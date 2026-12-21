import 'server-only' // esto nunca va al navegador
import {z} from 'zod' // la herramienta que revisa datos
const envSchema = z.object({ // la lista de lo que tiene que haber
    DATABASE_URL: z.url(), // una dirección web válida
    DATABASE_URL_UNPOOLED: z.url() // un dirección web válida que no esté vacía
})
export const env = envSchema.parse(process.env) //revisa; si falta algo, frena