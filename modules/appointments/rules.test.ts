import {expect, test} from 'vitest'
import {chocan} from './rules'

const ocupado = {inicio: 9, fin: 11}
test('8 a 10 choca: se pisa por el comienzo', () => {
    expect(chocan({inicio: 8, fin: 10}, ocupado)).toBe(true)
})
test('10 a 12 choca: se pisa por el final', () => {
    expect(chocan({inicio: 10, fin: 12}, ocupado)).toBe(true)
})
test('7 a 9 no choca: termina cuando el otro empieza', () => {
    expect(chocan({inicio: 7, fin: 9}, ocupado)).toBe(false)
})
test('11 a 12 no choca: empieza cuando el otro termina', () => {
    expect(chocan({inicio: 11, fin: 12}, ocupado)).toBe(false)
})