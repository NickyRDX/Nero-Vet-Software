import {expect, test} from 'vitest'
import {chocan} from './rules'

const ocupado = {inicio: 9, fin: 11}
test('choca con turnos superpuestos', () => {
    expect(chocan({inicio: 10, fin: 12}, ocupado)).toBe(true)
})
test('no choca con turnos no superpuestos', () => {
    expect(chocan({inicio: 11, fin: 12}, ocupado)).toBe(false)
})