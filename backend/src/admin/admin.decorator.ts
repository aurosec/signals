import { SetMetadata } from '@nestjs/common';
import { AdminRole } from './admin.service';

export const ROLES_KEY = 'roles';
export const PERMISSIONS_KEY = 'permissions';

/**
 * Requerir un rol mínimo de admin para acceder al endpoint
 * @param role Rol mínimo requerido (jerárquico)
 * @example @Roles(AdminRole.ADMIN)
 */
export const Roles = (role: AdminRole) => SetMetadata(ROLES_KEY, role);

/**
 * Requerir permisos granulares específicos
 * @param permissions Lista de permisos requeridos (todos deben estar presentes)
 * @example @Permissions(['signals:delete', 'users:ban'])
 */
export const Permissions = (permissions: string[]) =>
  SetMetadata(PERMISSIONS_KEY, permissions);

/**
 * Shortcut para endpoints que requieren cualquier admin (rol mínimo: ADMIN)
 */
export const Admin = () => Roles(AdminRole.ADMIN);

/**
 * Shortcut para endpoints que requieren superadmin
 */
export const SuperAdmin = () => Roles(AdminRole.SUPERADMIN);
