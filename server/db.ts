import 'server-only' // esto nunca va al navegador
import {PrismaClient} from '@/lib/generated/prisma/client'
import {PrismaPg} from '@prisma/adapter-pg'
import {env} from './env'
const adaptador = new PrismaPg({connectionString: env.DATABASE_URL})
export const prisma = new PrismaClient({adapter: adaptador})