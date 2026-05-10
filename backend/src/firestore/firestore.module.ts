import { Module, Global } from '@nestjs/common';
import { Firestore } from '@google-cloud/firestore';

@Global()
@Module({
  providers: [
    {
      provide: Firestore,
      useFactory: () => {
        return new Firestore({
          // La configuración vendrá de variables de entorno o service account
          projectId: process.env.FIREBASE_PROJECT_ID,
        });
      },
    },
  ],
  exports: [Firestore],
})
export class FirestoreModule {}
