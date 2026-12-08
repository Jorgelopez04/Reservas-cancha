import { Module } from '@nestjs/common';
import { PermisosGuard } from './permisos.guard.js';

/** Roles, permisos (RBAC) y el guard que los aplica. */
@Module({
  providers: [PermisosGuard],
  exports: [PermisosGuard],
})
export class PermisosModule {}
