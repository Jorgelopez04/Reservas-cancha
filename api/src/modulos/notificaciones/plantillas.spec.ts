import {
  MultaAplicadaCorreo,
  ReembolsoCorreo,
  ReservaCanceladaCorreo,
  ReservaConfirmadaCorreo,
} from './plantillas.js';

const reserva = {
  cancha: 'Cancha 1',
  deporte: 'Fútbol 5',
  inicio: new Date('2027-03-13T13:00:00Z'),
  fin: new Date('2027-03-13T14:00:00Z'),
  total: 130_000,
  zona: 'America/Bogota',
};
const html = (contenido: { html?: unknown }) => String(contenido.html);

describe('plantillas de correo', () => {
  it('muestra el turno en la hora de la sede y el valor en pesos', () => {
    const correo = new ReservaConfirmadaCorreo().render({
      para: { nombre: 'Ana' },
      reserva,
    });
    expect(correo.subject).toBe('Tu reserva está confirmada');
    expect(html(correo)).toContain('sábado, 13 de marzo de 2027');
    expect(html(correo)).toMatch(/8:00/);
    expect(html(correo)).toMatch(/130\.000/);
  });

  it('escapa lo que viene del usuario', () => {
    const correo = new ReservaCanceladaCorreo().render({
      para: { nombre: '<b>Ana</b>' },
      reserva,
      devolucion: { tipo: 'ninguna', monto: 0 },
      motivo: '<script>alert(1)</script>',
    });
    expect(html(correo)).not.toContain('<script>');
    expect(html(correo)).toContain('&lt;script&gt;');
    expect(html(correo)).toContain('&lt;b&gt;Ana&lt;/b&gt;');
  });

  it('en desarrollo dice a quién iba el correo', () => {
    const correo = new ReembolsoCorreo().render({
      para: { nombre: 'Ana', redirigidoDe: 'ana@correo.co' },
      monto: 50_000,
      aprobado: true,
      concepto: 'un pago',
    });
    expect(html(correo)).toContain('Destinatario real: ana@correo.co');
    expect(
      html(
        new ReembolsoCorreo().render({
          para: { nombre: 'Ana' },
          monto: 50_000,
          aprobado: false,
          concepto: 'un pago',
        }),
      ),
    ).not.toContain('Destinatario real');
  });

  it('la multa muestra el nuevo total', () => {
    const correo = new MultaAplicadaCorreo().render({
      para: { nombre: 'Ana' },
      deuda: {
        descripcion: 'Red rota',
        cancha: 'Cancha 1',
        monto: 100_000,
        multa: 20_000,
        venceEn: new Date('2027-03-14T15:00:00Z'),
        zona: 'America/Bogota',
      },
    });
    expect(html(correo)).toMatch(/20\.000/);
    expect(html(correo)).toMatch(/120\.000/);
  });
});
