import {puede, puedeAcceder} from './rules'
import {expect, test} from 'vitest'

test ("Misma clínica, activo",()=>{
    expect(puedeAcceder("A", "A", null)).toBe(true)
})
test ("Misma clínica, deshabilitado",()=>{
    expect(puedeAcceder("A", "A", new Date())).toBe(false)
})
test ("Distinta clínica, activo",()=>{
    expect(puedeAcceder("B", "A", null)).toBe(false)
})
test ("Distinta clínica, deshabilitado",()=>{
    expect(puedeAcceder("B", "A", new Date())).toBe(false)
})
test ("El dueño puede administrar usuarios",()=>{
    expect(puede("ADMIN", "users:manage")).toBe(true)
})
test ("El veterinario escribe historias pero no administra usuarios",()=>{
    expect(puede("VETERINARIAN", "medical_records:create")).toBe(true)
    expect(puede("VETERINARIAN", "users:manage")).toBe(false)
})
test ("Recepción maneja turnos pero no ve historias",()=>{
    expect(puede("RECEPTIONIST", "appointments:manage")).toBe(true)
    expect(puede("RECEPTIONIST", "medical_records:read")).toBe(false)
})