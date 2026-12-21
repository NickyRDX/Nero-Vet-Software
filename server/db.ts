import 'server-only' // esto nunca va al navegador
import {PrismaClient} from '@/lib/generated/prisma/client' // el cliente para leer y guardar (conoce mis tablas)
import {PrismaPg} from '@prisma/adapter-pg' // el "enchufe" que sabe hablar con Postgres
import {env} from './env' // mis variables, ya revisadas

// Preparo el enchufe con la dirección de la base
const adaptador = new PrismaPg({connectionString: env.DATABASE_URL})

// "Caja" que no se borra cuando Next recarga los archivos.
// Lo que sigue a "as" le avisa a TypeScript que ahí puede haber un prisma
const global = globalThis as unknown as {prisma?: PrismaClient}

// Si en la caja ya hay un cliente, uso ese; si no, creo uno (??)
export const prisma = global.prisma ?? new PrismaClient({adapter: adaptador})

// Fuera de producción lo guardo en la caja, para no abrir conexiones repetidas
if(process.env.NODE_ENV !== "production") global.prisma = prisma