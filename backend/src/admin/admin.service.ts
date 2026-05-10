import { Injectable, Logger, NotFoundException, ForbiddenException, Inject } from '@nestjs/common';
import { Firestore, FieldValue, Timestamp } from '@google-cloud/firestore';
import { FirebaseAuthService, DecodedIdToken } from './firebase-auth.service';

export enum AdminRole {
  SUPERADMIN = 'superadmin', // Acceso total, puede gestionar otros admins
  ADMIN = 'admin',           // Gestión de señales, usuarios, configuración básica
  MODERATOR = 'moderator',   // Solo puede editar contenido, no configuración
  SUPPORT = 'support',       // Solo lectura + notas, sin acciones destructivas
}

export interface AdminRecord {
  uid: string;
  role: AdminRole;
  permissions: string[]; // Granular: ['signals:create', 'users:ban', ...]
  assignedBy: string;    // uid del admin que asignó este rol
  assignedAt: FieldValue | Timestamp;
  expiresAt?: Timestamp; // Para roles temporales
  isActive: boolean;
  metadata?: {
    lastLogin?: FieldValue | Timestamp;
    notes?: string;
    deactivatedAt?: FieldValue | Timestamp;
    deactivatedBy?: string;
  };
}

@Injectable()
export class AdminService {
  private readonly logger = new Logger(AdminService.name);
  private readonly ADMINS_COLLECTION = 'admins';

  constructor(
    private readonly firestore: Firestore,
    private readonly firebaseAuth: FirebaseAuthService,
  ) {}

  /**
   * Verificar si un usuario tiene rol de admin válido
   * @param uid UID del usuario a verificar
   * @param requiredRole Rol mínimo requerido (jerárquico)
   */
  async verifyAdmin(uid: string, requiredRole: AdminRole = AdminRole.ADMIN): Promise<AdminRecord> {
    const doc = await this.firestore
      .collection(this.ADMINS_COLLECTION)
      .doc(uid)
      .get();

    if (!doc.exists) {
      throw new NotFoundException(`User ${uid} is not registered as admin`);
    }

    const admin = doc.data() as AdminRecord;

    // Validaciones de seguridad
    if (!admin.isActive) {
      throw new ForbiddenException(`Admin account ${uid} is deactivated`);
    }

    if (admin.expiresAt && (admin.expiresAt as Timestamp).toDate() < new Date()) {
      throw new ForbiddenException(`Admin role for ${uid} has expired`);
    }

    // Verificar jerarquía de roles
    if (!this.hasSufficientRole(admin.role, requiredRole)) {
      throw new ForbiddenException(
        `Insufficient role: ${admin.role} < ${requiredRole}`,
      );
    }

    // Actualizar lastLogin (async, no bloquear)
    this.updateLastLogin(uid).catch((err) => {
      this.logger.warn(`Failed to update lastLogin for ${uid}`, err);
    });

    return admin;
  }

  /**
   * Verificar permisos granulares además del rol
   * @param uid UID del usuario
   * @param requiredPermission Permiso específico requerido
   */
  async verifyPermission(uid: string, requiredPermission: string): Promise<boolean> {
    const admin = await this.firestore
      .collection(this.ADMINS_COLLECTION)
      .doc(uid)
      .get()
      .then((doc) => (doc.exists ? (doc.data() as AdminRecord) : null));

    if (!admin?.isActive) return false;

    // Superadmin tiene todos los permisos implícitamente
    if (admin.role === AdminRole.SUPERADMIN) return true;

    return admin.permissions.includes(requiredPermission);
  }

  /**
   * Jerarquía de roles: SUPERADMIN > ADMIN > MODERATOR > SUPPORT
   */
  private hasSufficientRole(current: AdminRole, required: AdminRole): boolean {
    const hierarchy: Record<AdminRole, number> = {
      [AdminRole.SUPERADMIN]: 4,
      [AdminRole.ADMIN]: 3,
      [AdminRole.MODERATOR]: 2,
      [AdminRole.SUPPORT]: 1,
    };
    return hierarchy[current] >= hierarchy[required];
  }

  private async updateLastLogin(uid: string): Promise<void> {
    await this.firestore.collection(this.ADMINS_COLLECTION).doc(uid).update({
      'metadata.lastLogin': FieldValue.serverTimestamp(),
    });
  }

  // ========== CRUD para gestión de admins (solo SUPERADMIN) ==========

  async createAdmin(
    uid: string,
    role: AdminRole,
    permissions: string[],
    assignedBy: string,
    options?: { expiresAt?: Date; notes?: string },
  ): Promise<AdminRecord> {
    const adminRecord: AdminRecord = {
      uid,
      role,
      permissions,
      assignedBy,
      assignedAt: FieldValue.serverTimestamp(),
      expiresAt: options?.expiresAt
        ? Timestamp.fromDate(options.expiresAt)
        : undefined,
      isActive: true,
      metadata: {
        notes: options?.notes,
      },
    };

    await this.firestore
      .collection(this.ADMINS_COLLECTION)
      .doc(uid)
      .set(adminRecord);

    this.logger.log(`Admin created: ${uid} with role ${role} by ${assignedBy}`);
    return adminRecord;
  }

  async updateRole(
    uid: string,
    newRole: AdminRole,
    updatedBy: string,
  ): Promise<AdminRecord> {
    const docRef = this.firestore.collection(this.ADMINS_COLLECTION).doc(uid);
    
    return await this.firestore.runTransaction(async (tx) => {
      const doc = await tx.get(docRef);
      if (!doc.exists) throw new NotFoundException(`Admin ${uid} not found`);

      const current = doc.data() as AdminRecord;
      const updated: AdminRecord = {
        ...current,
        role: newRole,
        assignedBy: updatedBy,
        assignedAt: FieldValue.serverTimestamp(),
      };

      tx.update(docRef, updated);
      return updated;
    });
  }

  async deactivateAdmin(uid: string, deactivatedBy: string): Promise<void> {
    await this.firestore.collection(this.ADMINS_COLLECTION).doc(uid).update({
      isActive: false,
      'metadata.deactivatedAt': FieldValue.serverTimestamp(),
      'metadata.deactivatedBy': deactivatedBy,
    });
    this.logger.log(`Admin deactivated: ${uid} by ${deactivatedBy}`);
  }
}
