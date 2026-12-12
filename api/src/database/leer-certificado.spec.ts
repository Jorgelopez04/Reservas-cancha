import { mkdtempSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { leerCertificado } from './database.module.js';

const PEM = '-----BEGIN CERTIFICATE-----\nMIIB\n-----END CERTIFICATE-----\n';

describe('leerCertificado', () => {
  it('usa el PEM tal cual cuando llega como texto', () => {
    expect(leerCertificado(PEM)).toBe(PEM);
    expect(leerCertificado(`\n  ${PEM}`)).toBe(`\n  ${PEM}`);
  });

  it('lee el archivo cuando el valor es una ruta', () => {
    const ruta = join(mkdtempSync(join(tmpdir(), 'ca-')), 'supabase-ca.crt');
    writeFileSync(ruta, PEM);
    expect(leerCertificado(ruta)).toBe(PEM);
  });
});
