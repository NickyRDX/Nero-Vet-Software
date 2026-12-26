import {puedeAcceder} from './rules'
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