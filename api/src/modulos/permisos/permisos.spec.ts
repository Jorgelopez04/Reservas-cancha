import { ROLES } from '../../database/esquema.js';
import { PERMISOS, PERMISOS_POR_ROL, tienePermiso } from './permisos.js';

describe('Catálogo de permisos', () => {
  it('el cliente reserva, cancela y paga lo suyo, pero no gestiona', () => {
    expect(tienePermiso('cliente', 'reservas:crear')).toBe(true);
    expect(tienePermiso('cliente', 'reservas:cancelar_propias')).toBe(true);
    expect(tienePermiso('cliente', 'pagos:pagar_propios')).toBe(true);
    expect(tienePermiso('cliente', 'recursos:gestionar')).toBe(false);
    expect(tienePermiso('cliente', 'agenda:ver')).toBe(false);
  });

  it('el coordinador ve la agenda, marca asistencia y reporta daños', () => {
    expect(tienePermiso('coordinador', 'agenda:ver')).toBe(true);
    expect(tienePermiso('coordinador', 'asistencia:marcar')).toBe(true);
    expect(tienePermiso('coordinador', 'danos:reportar')).toBe(true);
    expect(tienePermiso('coordinador', 'danos:valorar')).toBe(false);
    expect(tienePermiso('coordinador', 'reservas:crear')).toBe(false);
  });

  it('el admin gestiona la plataforma pero no reserva', () => {
    expect(tienePermiso('admin', 'recursos:gestionar')).toBe(true);
    expect(tienePermiso('admin', 'danos:valorar')).toBe(true);
    expect(tienePermiso('admin', 'usuarios:gestionar_roles')).toBe(true);
    expect(tienePermiso('admin', 'reservas:crear')).toBe(false);
  });

  it('solo el cliente usa el asistente de IA', () => {
    expect(tienePermiso('cliente', 'asistente:usar')).toBe(true);
    expect(tienePermiso('coordinador', 'asistente:usar')).toBe(false);
    expect(tienePermiso('admin', 'asistente:usar')).toBe(false);
  });

  it('todo rol tiene permisos y todo permiso pertenece a algún rol', () => {
    const asignados = new Set(ROLES.flatMap((rol) => PERMISOS_POR_ROL[rol]));

    for (const rol of ROLES) {
      expect(PERMISOS_POR_ROL[rol].length).toBeGreaterThan(0);
    }
    expect([...asignados].sort()).toEqual([...PERMISOS].sort());
  });
});
