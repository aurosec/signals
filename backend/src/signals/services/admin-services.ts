// src/signals/services/admin-stats.service.ts

import { Injectable, Logger } from '@nestjs/common';
import { getFirestore, Timestamp } from 'firebase-admin/firestore';

export interface DashboardStats {
  signals: {
    total: number;
    active: number;
    pending: number;
    closedToday: number;
    winRate: number;        // % de señales ganadoras históricas
    avgRR: number;          // Risk/Reward promedio
  };
  users: {
    total: number;
    vip: number;
    newThisWeek: number;
  };
  notifications: {
    sentToday: number;
    queuePending: number;
  };
  recentSignals: SignalSummary[];
}

export interface SignalSummary {
  id: string;
  pair: string;
  direction: 'buy' | 'sell';
  market: string;
  status: string;
  isVip: boolean;
  entryPrice: number;
  createdAt: Date;
  result?: number;
}

@Injectable()
export class AdminStatsService {
  private readonly logger = new Logger(AdminStatsService.name);
  private readonly db = getFirestore();

  async getDashboardStats(): Promise<DashboardStats> {
    const [signals, users, recentSignals] = await Promise.all([
      this.getSignalStats(),
      this.getUserStats(),
      this.getRecentSignals(10),
    ]);

    return {
      signals,
      users,
      notifications: { sentToday: 0, queuePending: 0 }, // Lo rellena BullMQ stats
      recentSignals,
    };
  }

  private async getSignalStats() {
    const col = this.db.collection('signals');

    const [allSnap, activeSnap, pendingSnap] = await Promise.all([
      col.count().get(),
      col.where('status', 'in', ['active', 'tp1Hit', 'tp2Hit', 'tp3Hit']).count().get(),
      col.where('status', '==', 'pending').count().get(),
    ]);

    // Cerradas hoy
    const todayStart = Timestamp.fromDate(
      new Date(new Date().setHours(0, 0, 0, 0)),
    );
    const closedTodaySnap = await col
      .where('closedAt', '>=', todayStart)
      .count()
      .get();

    // Win rate de los últimos 30 cerrados
    const closedSnap = await col
      .where('status', 'in', ['closedProfit', 'fullTarget'])
      .orderBy('closedAt', 'desc')
      .limit(100)
      .get();

    const slSnap = await col
      .where('status', 'in', ['closedLoss', 'stopLoss'])
      .orderBy('closedAt', 'desc')
      .limit(100)
      .get();

    const wins = closedSnap.size;
    const total = wins + slSnap.size;
    const winRate = total > 0 ? Math.round((wins / total) * 100) : 0;

    // RR promedio
    const rrSnap = await col.select('riskRewardRatio').limit(50).get();
    const rrValues = rrSnap.docs
      .map((d) => d.data().riskRewardRatio as number)
      .filter((v) => v > 0);
    const avgRR =
      rrValues.length > 0
        ? Math.round(
            (rrValues.reduce((a, b) => a + b, 0) / rrValues.length) * 100,
          ) / 100
        : 0;

    return {
      total: allSnap.data().count,
      active: activeSnap.data().count,
      pending: pendingSnap.data().count,
      closedToday: closedTodaySnap.data().count,
      winRate,
      avgRR,
    };
  }

  private async getUserStats() {
    const col = this.db.collection('users');

    const weekAgo = Timestamp.fromDate(
      new Date(Date.now() - 7 * 24 * 60 * 60 * 1000),
    );

    const [allSnap, vipSnap, newSnap] = await Promise.all([
      col.count().get(),
      col.where('subscriptionTier', '==', 'vip').count().get(),
      col.where('createdAt', '>=', weekAgo).count().get(),
    ]);

    return {
      total: allSnap.data().count,
      vip: vipSnap.data().count,
      newThisWeek: newSnap.data().count,
    };
  }

  private async getRecentSignals(limit: number): Promise<SignalSummary[]> {
    const snap = await this.db
      .collection('signals')
      .orderBy('createdAt', 'desc')
      .limit(limit)
      .get();

    return snap.docs.map((doc) => {
      const d = doc.data();
      return {
        id: doc.id,
        pair: d.pair,
        direction: d.direction,
        market: d.market,
        status: d.status,
        isVip: d.isVip,
        entryPrice: d.entryPrice,
        createdAt: (d.createdAt as Timestamp).toDate(),
        result: d.result,
      };
    });
  }

  async listSignals(params: {
    status?: string;
    market?: string;
    limit: number;
    page: number;
  }): Promise<{ signals: SignalSummary[]; total: number }> {
    let query: FirebaseFirestore.Query = this.db
      .collection('signals')
      .orderBy('createdAt', 'desc');

    if (params.status) query = query.where('status', '==', params.status);
    if (params.market) query = query.where('market', '==', params.market);

    const offset = (params.page - 1) * params.limit;
    const snap = await query.limit(params.limit).offset(offset).get();
    const total = (await query.count().get()).data().count;

    return {
      total,
      signals: snap.docs.map((doc) => {
        const d = doc.data();
        return {
          id: doc.id,
          pair: d.pair,
          direction: d.direction,
          market: d.market,
          status: d.status,
          isVip: d.isVip,
          entryPrice: d.entryPrice,
          createdAt: (d.createdAt as Timestamp).toDate(),
          result: d.result,
        };
      }),
    };
  }

  async getSignalBasicData(id: string) {
    const doc = await this.db.collection('signals').doc(id).get();
    if (!doc.exists) return null;
    return doc.data();
  }

  async getSignalEventHistory(id: string) {
    const snap = await this.db
      .collection('signals')
      .doc(id)
      .collection('events')
      .orderBy('createdAt', 'asc')
      .get();

    return snap.docs.map((doc) => ({
      id: doc.id,
      ...doc.data(),
      createdAt: (doc.data().createdAt as Timestamp)?.toDate(),
    }));
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// src/signals/services/admin-users.service.ts
// ═════════════════════════════════════════════════════════════════════════════

@Injectable()
export class AdminUsersService {
  private readonly db = getFirestore();

  async listUsers(params: { tier?: 'free' | 'vip'; limit: number; search?: string }) {
    let query: FirebaseFirestore.Query = this.db
      .collection('users')
      .orderBy('createdAt', 'desc');

    if (params.tier) {
      query = query.where('subscriptionTier', '==', params.tier);
    }

    if (params.search) {
      // Simple prefix search for email
      query = query
        .where('email', '>=', params.search)
        .where('email', '<=', params.search + '\uf8ff');
    }

    const snap = await query.limit(params.limit).get();
    return snap.docs.map((doc) => {
      const d = doc.data();
      return {
        uid: doc.id,
        email: d.email,
        displayName: d.displayName,
        subscriptionTier: d.subscriptionTier,
        role: d.role,
        createdAt: (d.createdAt as Timestamp)?.toDate(),
        subscriptionExpiresAt: (d.subscriptionExpiresAt as Timestamp)?.toDate(),
      };
    });
  }

  async updateUserTier(
    uid: string,
    tier: 'free' | 'vip',
    expiresAt?: string,
  ) {
    const update: Record<string, any> = { subscriptionTier: tier };

    if (tier === 'vip' && expiresAt) {
      update.subscriptionExpiresAt = Timestamp.fromDate(new Date(expiresAt));
    } else if (tier === 'free') {
      update.subscriptionExpiresAt = null;
    }

    await this.db.collection('users').doc(uid).update(update);
    return { uid, tier, updated: true };
  }
}
