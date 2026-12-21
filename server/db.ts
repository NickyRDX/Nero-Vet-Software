import 'server-only' // esto nunca va al navegador
import {PrismaClient} from '@/lib/generated/prisma/client'
import {PrismaPg} from '@prisma/adapter-pg'
import {env} from './env'
const adaptador = new PrismaPg({connectionString: env.DATABASE_URL})
const global = globalThis as unknown as {prisma?: PrismaClient}
export const prisma = global.prisma ?? new PrismaClient({adapter: adaptador})
if(process.env.NODE_ENV !== "production") global.prisma = prisma