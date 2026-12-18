# NeroVet — Hoja de ruta con checks

> El detalle está en [PLAN-NeroVet.md](PLAN-NeroVet.md). Este archivo es tu **tablero**: qué creás en cada fase, qué problema resolvés y qué déficit tenés que parchar.
>
> Marcá `[x]` solo cuando puedas **explicar el código línea por línea** y haya una prueba de que funciona.

## Tablero

| Check | Fase | Qué queda funcionando | Semanas (≈ 8 h/sem) | Importancia |
|---|---|---|---|---|
| [ ] | F0 Fundamentos | Vos, con las bases | 8 | Alta |
| [ ] | F1 Base del proyecto | Entorno reproducible y CI | 4 | Alta |
| [ ] | F2 Login y multi-tenant | Clínicas aisladas entre sí | 6 | **Crítica** |
| [ ] | F3 Pacientes e historia | Ficha clínica | 5 | Alta |
| [ ] | F4 Agenda | Turnos sin superposición → **primera demo** | 6 | Alta |
| [ ] | F5 Stock | Inventario confiable e importación | 6 | Alta |
| [ ] | F6 Ventas y caja | Dinero y stock consistentes | 5 | **Crítica** |
| [ ] | F7 ARCA | Facturas reales | 8 | **Crítica** |
| [ ] | F8 Analítica | Margen real | 3 | Media |
| [ ] | F9 Bot WhatsApp | Atención automática segura | 10 | **Crítica** |
| [ ] | F10 Cobros y legal | Podés cobrar | 5 | Alta |
| [ ] | F11 Producción | **MVP vendible** | 6 | **Crítica** |

## Cómo se trabaja cada ticket

1. **Problema:** escribilo en una frase, sin palabras técnicas. ¿A quién le duele?
2. **Datos:** qué entra, con qué tipo, qué puede venir mal, qué sale y dónde se guarda.
3. **Pasos en castellano:** la solución como lista numerada, antes de escribir código.
4. **Casos borde:** vacío, repetido, negativo, enorme, dos a la vez, sin permiso, servicio caído.
5. **Código:** de a un paso de tu lista.
6. **Prueba:** un test que falle si la lógica está mal.
7. **Parche:** por cada déficit que encontraste, un test y su arreglo.
8. **Pull request** y revisión.

### Flujo de Git

- [ ] Una rama por ticket: `git switch -c feat/t1-3-env`
- [ ] Commits chicos que digan *por qué*
- [ ] `git push -u origin <rama>` y abrís el PR
- [ ] En el PR: qué problema resuelve, cómo lo probaste, qué riesgos quedan
- [ ] Revisás tu propio diff, después me pedís revisión
- [ ] Merge solo con los tests en verde; borrás la rama

### "Terminado" significa

- [ ] **Limpio:** cada función hace una cosa y el nombre la explica
- [ ] **Robusto:** los datos malos dan un error claro, no rompen
- [ ] **Seguro:** se valida en el servidor y se filtra por clínica
- [ ] **Rápido:** las consultas usan índices y no hay una consulta por cada fila
- [ ] **Probado:** caso feliz y al menos dos casos borde

## Datos precisos (leer antes de F0)

Todo lo que viene de afuera es **desconocido** hasta que lo validás. El recorrido siempre es:

```
entrada cruda → validar → normalizar → tipo preciso → guardar con reglas → mostrar con formato
```

| Trampa (probada en Node) | Resultado | Cómo se evita |
|---|---|---|
| `Number("")` | `0`: un campo vacío parece "no hay stock" | Vacío es "falta el dato", se rechaza |
| `Number("12,5")` | `NaN` | Normalizar la coma antes de convertir |
| `parseFloat("12,5")` | `12`: pierde el decimal **sin avisar** | No usarlo para datos de usuarios |
| `NaN < 5` | `false`: un stock roto parece estar bien | Validar antes de comparar |
| `"10" < "9"` | `true`: compara letras, no números | Convertir a número en la frontera |
| `"5" + 1` | `"51"` | Ídem |
| `0.1 + 0.2` | `0.30000000000000004` | Dinero en centavos enteros |

Antes de definir un dato, respondé:

1. ¿Qué **significa** y en qué **unidad**? (`pesoGramos` es mejor que `peso`)
2. ¿Puede faltar? `0`, `""` y `null` son tres cosas distintas.
3. ¿Qué valores son imposibles? (stock negativo, peso cero)
4. ¿Quién lo puede escribir? (`tenantId` nunca viene del navegador)
5. ¿Se puede calcular? Si se calcula, pensá si conviene guardarlo.
6. ¿Es histórico? El precio de una venta vieja no cambia cuando cambia el producto.

Las tres capas que protegen un dato: **TypeScript** (mientras programás; desaparece al ejecutar), **Zod** (cuando el dato entra) y **la base** (siempre, aunque tu código falle).

---

## F0 — Fundamentos y validación

- **Creás:** ejercicios chicos y tu primer contenedor.
- **Resolvés:** pasar de una idea a pasos, y confirmar que las clínicas quieren esto.
- **Por qué importa:** sin esto copiás código que no entendés, o construís algo que nadie compra.
- **Flujo de datos:** parámetro → función → valor de retorno.

- [ ] T0.1 JavaScript: `filter`, `map`, `reduce`
- [ ] T0.2 TypeScript: tipos, uniones, genéricos
- [ ] T0.3 Git y GitHub (empezá por el trabajo sin commitear de este repo)
- [ ] T0.4 HTTP y JSON
- [ ] T0.5 WSL2 y Docker Desktop
- [ ] T0.6 Primer contenedor, con y sin volumen
- [ ] T0.7 SQL: `SELECT`, `JOIN`, `GROUP BY`, índices
- [ ] T0.8 React y Next: componentes, props, estado, Server y Client Components
- [ ] T0.9 Entrevistar 5–10 veterinarias (cuando decidas; no frena el código de F1)
- [ ] T0.10 Conseguir una clínica piloto

## F1 — Base del proyecto

- **Creás:** Postgres y Redis en Docker, variables validadas, estructura por módulos, CI.
- **Resolvés:** "en mi máquina anda".
- **Por qué importa:** todo lo demás se apoya acá.
- **Patrón:** *fail fast*. **Flujo:** `.env` → Zod → objeto `env` tipado → app.

- [ ] T1.1 `compose.dev.yml`
- [ ] T1.2 Secretos: `.env.example`
- [ ] T1.3 `env.ts` validado
- [ ] T1.4 Prisma 7: primer modelo y migración
- [ ] T1.5 Estructura de carpetas
- [ ] T1.6 TS estricto, ESLint, Prettier
- [ ] T1.7 Vitest
- [ ] T1.8 GitHub Actions
- [ ] T1.9 Logs con pino

**Déficits a parchar**
- [ ] `.gitignore` tiene `.env*`, así que también ignora `.env.example`
- [ ] El plan pide versiones fijadas y `package.json` usa `^` en Prisma
- [ ] El plan usa `src/` y hoy el proyecto no la tiene: decidir una de las dos

**Terminada cuando:** clonás en otra carpeta, levantás todo con pocos comandos y el CI está en verde.

## F2 — Login y multi-tenant

- **Creás:** login, roles, base de oRPC y aislamiento por clínica.
- **Resolvés:** que la clínica A jamás vea datos de la B.
- **Por qué importa:** una fuga mata el negocio.
- **Patrón:** cadena de middlewares. **Flujo:** sesión → `tenantId` → servicio → consulta filtrada.

- [ ] T2.1 Login con Kinde
- [ ] T2.2 `Tenant`, `Member`, roles
- [ ] T2.3 Middlewares `auth → tenant → rol → rate limit`
- [ ] T2.4 Extensión de Prisma con `tenantId`
- [ ] T2.5 RLS
- [ ] T2.6 Test de aislamiento
- [ ] T2.7 `proxy.ts`

**Déficits a parchar**
- [ ] Agregar `where` no cubre las altas (el `tenantId` va en `data`) ni las consultas SQL crudas
- [ ] RLS no se aplica a superusuarios ni, por defecto, al dueño de la tabla: la app necesita su propio rol
- [ ] Con *connection pool*, el `tenantId` de RLS se fija **dentro de cada transacción**
- [ ] La caché de Next tiene que incluir `tenantId`, o una clínica recibe la respuesta de otra

**Terminada cuando:** el test pasa, y sin la extensión de Prisma la RLS sigue bloqueando.

## F3 — Tutores, pacientes e historia clínica

- **Creás:** el primer circuito completo: formulario → oRPC → servicio → base → pantalla.
- **Resolvés:** encontrar un paciente y su historia en segundos.
- **Por qué importa:** agenda, ventas y bot dependen de estos datos.
- **Aprendés:** relaciones 1-a-N, props y estado, Server y Client Components.

- [ ] T3.1 Modelos `Owner`, `Pet`, `MedicalRecord`
- [ ] T3.2 Alta de paciente y tutor (una transacción)
- [ ] T3.3 Búsqueda por nombre o teléfono, paginada
- [ ] T3.4 Edición e historia cronológica

**Déficits a parchar**
- [ ] Tutores duplicados: normalizar el teléfono
- [ ] "Firulais" y "firulais", tildes
- [ ] Doble clic que crea dos registros
- [ ] Peso con coma; guardarlo en gramos
- [ ] Un parte médico no se borra: se corrige dejando rastro

**Terminada cuando:** un alta lleva menos de 1 minuto.

## F4 — Agenda → primera demo

- **Creás:** calendario por día y semana.
- **Resolvés:** turnos superpuestos.
- **Por qué importa:** es lo primero que una clínica ve y usa todo el día.
- **Aprendés:** concurrencia, zonas horarias, comunicación entre componentes.

- [ ] T4.1 Modelo `Appointment` y *exclusion constraint*
- [ ] T4.2 Servicio crear, reprogramar, cancelar
- [ ] T4.3 Calendario
- [ ] T4.4 Demo a la clínica

**Déficits a parchar**
- [ ] Turno de 9:00 a 9:30 seguido de 9:30 a 10:00 debe permitirse
- [ ] Un turno cancelado no bloquea el horario
- [ ] Fin anterior al inicio
- [ ] UTC en la base, hora argentina en pantalla

**Terminada cuando:** dos reservas simultáneas dan un turno y un error claro.

## F5 — Stock

- **Creás:** inventario como libro de movimientos, alertas e importador.
- **Resolvés:** no saber qué hay ni cuándo reponer.
- **Por qué importa:** cada error es plata o un insumo que falta.
- **Patrón:** *ledger* y un parser por formato (*strategy*). **Flujo:** archivo → filas crudas → validadas y rechazadas → vista previa → confirmación → movimientos.

- [ ] T5.1 `Product` y `StockMovement`
- [ ] T5.2 Cálculo de stock y estados
- [ ] T5.3 Alertas
- [ ] T5.4 Importación xlsx, csv, md

**Déficits a parchar**
- [ ] Celdas vacías, SKU repetido, coma decimal, codificación
- [ ] Archivo gigante o malicioso, fórmulas
- [ ] Confirmar dos veces la misma importación
- [ ] Unidades y fracciones (media pastilla, ml)
- [ ] Sumar todos los movimientos se vuelve lento al crecer

**Terminada cuando:** 3 filas rotas muestran 3 errores y no se guarda nada sin confirmar.

## F6 — Ventas y caja

- **Creás:** venta de productos y servicios, anulaciones.
- **Resolvés:** que dinero y stock siempre cuadren.
- **Por qué importa:** un error acá se ve en la caja y en la factura.
- **Patrón:** transacción (todo o nada). **Flujo:** carrito → precios del servidor → total → venta + movimientos.

- [ ] T6.1 `Sale`, `SaleItem` y catálogo de servicios
- [ ] T6.2 Venta con descuento de stock
- [ ] T6.3 Anulación compensatoria

**Déficits a parchar**
- [ ] Una transacción sola no evita stock negativo: hay que bloquear la fila o actualizar con condición
- [ ] El precio lo decide el servidor, nunca el navegador
- [ ] `Int` en centavos llega hasta unos $21,4 millones: evaluar `BigInt`
- [ ] Guardar precio, costo e IVA del momento en cada ítem
- [ ] Datos fiscales del cliente (CUIT/DNI, condición de IVA), que F7 va a necesitar

**Terminada cuando:** dos ventas del último producto dejan una hecha y otra rechazada.

## F7 — Facturación ARCA

- **Creás:** worker, cola, emisión, notas de crédito y PDF.
- **Resolvés:** facturar en 3–4 clics.
- **Por qué importa:** una factura mal emitida no se borra.
- **Patrón:** máquina de estados (`PENDIENTE → EMITIDA / RECHAZADA`), idempotencia, productor y consumidor.

- [ ] T7.0 Worker y cola con BullMQ (el plan lo pone en F9, pero F7 ya lo necesita)
- [ ] T7.1 Estudiar WSAA y WSFEv1
- [ ] T7.2 Certificados cifrados
- [ ] T7.3 Ticket de acceso cacheado
- [ ] T7.4 Emisión con numeración serializada
- [ ] T7.5 Idempotencia
- [ ] T7.6 Notas de crédito
- [ ] T7.7 PDF con CAE y QR
- [ ] T7.8 50 pruebas en homologación

**Déficits a parchar**
- [ ] *Timeout* con la factura ya emitida
- [ ] Certificado vencido, ARCA caído
- [ ] Facturar en producción por error

**Terminada cuando:** las 50 pruebas salen bien y ninguna se duplica.

## F8 — Analítica

- **Creás:** panel de clientes, ingresos y margen por día y mes.
- **Resolvés:** saber si la clínica gana plata.
- **Por qué importa:** es el argumento de venta.
- **Aprendés:** agregaciones SQL, índices, Server Components.

- [ ] T8.1 Definir cada métrica por escrito
- [ ] T8.2 Consultas
- [ ] T8.3 Panel

**Déficits a parchar**
- [ ] Ventas anuladas
- [ ] El "día" es el argentino, no el UTC
- [ ] SQL crudo sin filtro de clínica

**Terminada cuando:** coincide con una planilla hecha a mano.

## F9 — Bot de WhatsApp

- **Creás:** webhook, AI Gateway, RAG y clasificación de urgencias.
- **Resolvés:** responder consultas sin inventar.
- **Por qué importa:** es el núcleo comercial y el mayor riesgo de costo y de daño.
- **Patrón:** adaptador (proveedor de IA), cola. **Flujo:** mensaje → firma → cola → clínica → documentos → IA → respuesta.

- [ ] T9.1 Webhook
- [ ] T9.2 Worker de mensajes
- [ ] T9.3 Número ↔ clínica
- [ ] T9.4 AI Gateway
- [ ] T9.5 Documentos y embeddings
- [ ] T9.6 RAG
- [ ] T9.7 Urgencias
- [ ] T9.8 Solo texto
- [ ] T9.9 Solicitudes de turno
- [ ] T9.10 Inyección de prompts

**Déficits a parchar**
- [ ] Urgencia no detectada
- [ ] Mensajes falsos, repetidos o desordenados
- [ ] Costos sin límite
- [ ] Datos personales enviados al modelo

**Terminada cuando:** pasa 50 preguntas adversariales.

## F10 — Cobros y legal

- **Creás:** suscripciones, planes, alta de clínicas.
- **Resolvés:** monetizar.
- **Por qué importa:** sin cobro no hay producto.

- [ ] T10.1 Mercado Pago y webhooks
- [ ] T10.2 Planes y límites
- [ ] T10.3 Onboarding
- [ ] T10.4 Ley 25.326, términos y privacidad

**Déficits a parchar**
- [ ] Webhook falso o repetido
- [ ] Clínica que no paga y sigue entrando

**Terminada cuando:** una clínica se registra y paga sin tu ayuda.

## F11 — Producción → MVP

- **Creás:** imagen Docker, deploy, monitoreo y backups.
- **Resolvés:** que funcione sin vos mirando.
- **Por qué importa:** es donde se vuelve un producto.

- [ ] T11.1 Dockerfile
- [ ] T11.2 `compose.prod.yml`
- [ ] T11.3 Pipeline de deploy
- [ ] T11.4 VPS y firewall
- [ ] T11.5 Sentry y alertas
- [ ] T11.6 Backups **y restauración probada**
- [ ] T11.7 Playwright
- [ ] T11.8 Beta con la clínica piloto

**Déficits a parchar**
- [ ] Secretos en la imagen, contenedor como root
- [ ] Migración que rompe producción
- [ ] Un solo servidor: saber cómo volver

**Terminada cuando:** restauraste un backup y volvés a la versión anterior en menos de 5 minutos.

---

## Después del MVP

- [ ] v0.2 Agenda autónoma y recordatorios
- [ ] v0.3 Tiempo real (SSE)
- [ ] v0.4 Rendimiento y pruebas de carga
- [ ] v0.5 Resiliencia
- [ ] v0.6 Seguridad
- [ ] v0.7 Sucursales, API pública
- [ ] v1.0 Pulido, animaciones, accesibilidad

## Quién hace qué

| Vos (alumno) | Claude y Codex (profesores) |
|---|---|
| Lógica de negocio, backend, datos, seguridad, comunicación entre componentes, Git y PRs | Explicar, preguntar, dar pistas, revisar |
| | Más adelante: la capa visual (Tailwind, shadcn/ui, tu sistema de animaciones) |
| | Más adelante: marketing, estrategia, planificación y finanzas |

**Objetivo:** que entiendas el proceso y construyas una aplicación robusta, profesional y segura.

### Reglas para los dos profesores

- No escribir el código de la app: guiar al alumno.
- Antes de empezar, leer este archivo: los checks son el estado compartido.
- Marcar un check solo cuando el alumno explicó su código y hay una prueba.
- No editar el mismo archivo los dos a la vez.
- Si no coinciden, explicar las dos opciones y decide el alumno.

**Ahora:** T0.1.
