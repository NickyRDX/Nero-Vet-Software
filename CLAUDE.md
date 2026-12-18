# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

@AGENTS.md

## Qué es

NeroVet: SaaS multi-clínica para veterinarias de Argentina. El repo está al comienzo: plantilla de Next, shadcn configurado y Prisma sin modelos. `plan/PLAN-NeroVet.md` describe el **destino**, no lo que ya existe; el avance está en `plan/HOJA-DE-RUTA-NeroVet.md`.

## Comandos

Usar `pnpm` (el README de la plantilla menciona otros gestores).

```bash
pnpm dev                      # desarrollo
pnpm build                    # build de producción
pnpm lint                     # ESLint
pnpm exec eslint ruta.tsx     # lint de un archivo
pnpm exec next typegen        # genera tipos de rutas (LayoutProps, PageProps)
pnpm exec tsc --noEmit        # chequeo de tipos
pnpm exec prisma generate     # cliente en lib/generated/prisma (ignorado por Git)
pnpm exec prisma migrate dev  # crear y aplicar una migración
```

Todavía no hay tests ni corredor de tests (Vitest entra en T1.7).

## Arquitectura prevista

Respetar esto al revisar el código del alumno (detalle: secciones 5 y 6 del plan):

- Flujo: UI → procedimiento oRPC (`auth → tenant → rol → rate limit → Zod`) → servicio de dominio → Prisma → Postgres con RLS. La UI no usa Prisma directo.
- `tenantId` sale solo de la sesión, nunca del navegador.
- Dinero en centavos enteros; fechas en UTC, mostradas en hora argentina.
- Módulos por área de negocio (`schema.ts`, `service.ts`, `router.ts`, tests).
- La emisión en ARCA es código determinista, sin IA. Tiempo real con SSE, no WebSockets.

## Particularidades

- No hay `src/`: `@/*` apunta a la raíz. El plan propone `src/`; se decide en T1.5.
- Prisma 7: la URL de la base se configura en `prisma7.config.ts` (lee `DATABASE_URL`), no en `schema.prisma`.
- `next.config.ts` activa `cacheComponents` y `partialPrefetching`; Tailwind 4 se carga con un loader de Turbopack y el tema vive en `app/globals.css`.
- shadcn usa el estilo `base-nova` sobre Base UI (`@base-ui/react`), no Radix. `cn` viene del paquete `cn`.
