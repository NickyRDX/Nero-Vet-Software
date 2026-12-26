
export function puedeAcceder(clinicaSolicitada : string, clinicaMiembro : string, disabledAt : Date | null): boolean{
    return clinicaSolicitada === clinicaMiembro && disabledAt === null;
}