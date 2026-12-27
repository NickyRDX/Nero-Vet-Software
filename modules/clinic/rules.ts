import type { MemberRole } from "@/lib/generated/prisma/enums";

export function puedeAcceder(clinicaSolicitada : string, clinicaMiembro : string, disabledAt : Date | null): boolean{
    return clinicaSolicitada === clinicaMiembro && disabledAt === null;
}

export type Permiso =
    | "patients:read"
    | "patients:create"
    | "patients:update"
    | "medical_records:read"
    | "medical_records:create"
    | "medical_records:update"
    | "appointments:read"
    | "appointments:manage"
    | "users:manage"
    | "clinic:manage";

// Qué puede hacer cada rol. Lo que no está en la lista, está prohibido.
const PERMISOS: Record<MemberRole, Permiso[]> = {
    // El dueño: todo.
    ADMIN: [
        "patients:read", "patients:create", "patients:update",
        "medical_records:read", "medical_records:create", "medical_records:update",
        "appointments:read", "appointments:manage",
        "users:manage", "clinic:manage",
    ],
    // Atiende animales: pacientes, historias y turnos.
    VETERINARIAN: [
        "patients:read", "patients:create", "patients:update",
        "medical_records:read", "medical_records:create", "medical_records:update",
        "appointments:read", "appointments:manage",
    ],
    // Mostrador y teléfono: pacientes y turnos, sin historias clínicas.
    RECEPTIONIST: [
        "patients:read", "patients:create", "patients:update",
        "appointments:read", "appointments:manage",
    ],
};

export function puede(rol: MemberRole, permiso: Permiso): boolean {
    return PERMISOS[rol].includes(permiso);
}