import { Global, Module } from '@nestjs/common';

/** La hora actual. Las pruebas la fijan para que el resultado no dependa del día. */
export interface Reloj {
  ahora(): Date;
}

export const RELOJ = Symbol('RELOJ');

export class RelojDelSistema implements Reloj {
  ahora(): Date {
    return new Date();
  }
}

/**
 * Global: cualquier módulo inyecta `RELOJ` sin depender de otro módulo
 * (antes lo daba el de disponibilidad, y por eso casi todos lo importaban).
 */
@Global()
@Module({
  providers: [{ provide: RELOJ, useClass: RelojDelSistema }],
  exports: [RELOJ],
})
export class RelojModule {}
