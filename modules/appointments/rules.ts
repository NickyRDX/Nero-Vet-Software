type Turno = {
    inicio: number;
    fin: number;
}

export function chocan(nuevoTurno: Turno, turnoExistente: Turno){
    return nuevoTurno.inicio < turnoExistente.fin && nuevoTurno.fin > turnoExistente.inicio;
}