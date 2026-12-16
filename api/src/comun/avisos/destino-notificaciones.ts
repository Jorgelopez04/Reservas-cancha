import {
  Injectable,
  Logger,
  type OnApplicationBootstrap,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { WebhookEndpoints } from '@nestjs/webhooks';
import type { Entorno } from '../../config/entorno.js';
import { TIPOS_DE_EVENTO } from './contrato.js';
import { DESTINO_NOTIFICACIONES } from './notificador.js';

/**
 * En @nestjs/webhooks los destinos son filas de la base (pensadas para
 * clientes que registran su URL). Aquí hay uno solo y fijo: el servicio de
 * notificaciones. Al arrancar se deja como dice el entorno
 * (NOTIFICACIONES_URL y NOTIFICACIONES_SECRETO), y se reactiva si quedó
 * desactivado por fallar varios días seguidos.
 */
@Injectable()
export class DestinoDeNotificaciones implements OnApplicationBootstrap {
  private readonly logger = new Logger(DestinoDeNotificaciones.name);

  constructor(
    private readonly endpoints: WebhookEndpoints,
    private readonly config: ConfigService<Entorno, true>,
  ) {}

  async onApplicationBootstrap(): Promise<void> {
    await this.sincronizar();
  }

  async sincronizar(): Promise<void> {
    const url = this.config.get('NOTIFICACIONES_URL', { infer: true });
    const secreto = this.config.get('NOTIFICACIONES_SECRETO', { infer: true });
    const alcance = { tenant: DESTINO_NOTIFICACIONES };

    const [actual, ...sobrantes] = await this.endpoints.list(alcance);
    // Dos instancias que arrancan a la vez pueden crear uno cada una: se
    // queda el más reciente. Los eventos no se duplican en el servicio,
    // que descarta los ids que ya procesó.
    for (const sobrante of sobrantes) {
      await this.endpoints.delete(sobrante.id, alcance);
    }

    if (!actual) {
      await this.endpoints.create({
        ...alcance,
        url,
        secret: secreto,
        eventTypes: TIPOS_DE_EVENTO,
        description: 'Servicio de notificaciones',
      });
      this.logger.log(`Destino de notificaciones creado: ${url}`);
      return;
    }

    const mismosTipos =
      actual.eventTypes.length === TIPOS_DE_EVENTO.length &&
      TIPOS_DE_EVENTO.every((tipo) => actual.eventTypes.includes(tipo));
    if (actual.url !== url || !mismosTipos || !actual.enabled) {
      await this.endpoints.update(
        actual.id,
        { url, eventTypes: TIPOS_DE_EVENTO, enabled: true },
        alcance,
      );
      this.logger.log(`Destino de notificaciones actualizado: ${url}`);
    }
    if ((await this.endpoints.getSecret(actual.id, alcance)) !== secreto) {
      // El entorno manda: el secreto anterior deja de firmar enseguida.
      await this.endpoints.rotateSecret(actual.id, {
        ...alcance,
        secret: secreto,
        overlap: 0,
      });
      this.logger.log('Secreto del destino de notificaciones actualizado');
    }
  }
}
