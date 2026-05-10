# 🗺️ Mapa Mental de Signalstrading

Este documento sirve como brújula para entender la jerarquía y el flujo de la aplicación.

---

## 🛡️ CAPA 1: EL MOTOR (Bootstrap & Main)
**Pregunta:** *¿Cómo arranca la app y qué servicios necesita para existir?*

- **main.dart**: El interruptor. Enciende los motores.
- **app_bootstrap.dart**: La lista de chequeo. ¿Firebase está listo? ¿Analytics encendido?
- **error_handler.dart**: El paracaídas. Si algo falla globalmente, aquí se captura.

---

## 🏗️ CAPA 2: EL ESQUELETO (Core & Theme)
**Pregunta:** *¿Qué reglas rigen a toda la aplicación sin importar la funcionalidad?*

- **core/routing/**: El GPS. Responde: *¿Cómo llego de A a B y quién tiene permiso de pasar?*
- **theme/**: La piel. Responde: *¿Qué colores y formas usamos?* (SemanticColors, AppBrand).
- **core/errors/**: El traductor de problemas. Convierte errores técnicos en mensajes que el usuario entiende.

---

## 🧠 CAPA 3: EL CEREBRO (Domain Layer - Dentro de cada Feature)
**Pregunta:** *¿Cuál es la lógica de negocio pura? (Sin Firebase, sin Flutter)*

- **entities/**: El "Qué". Define los objetos (User, Signal).
- **repositories/** (Interfaces): El contrato. Dice: *"Prometo que podré traer señales"*, pero no dice cómo.
- **usecases/**: El "Cómo se hace". Ejemplo: `LoginWithEmail` valida el texto y luego llama al repositorio.

---

## 🔌 CAPA 4: LOS CABLES (Data Layer - Dentro de cada Feature)
**Pregunta:** *¿De dónde vienen los datos realmente?*

- **datasources/**: El origen. Habla con Firebase, con una API o con la memoria local.
- **models/**: El traductor de datos. Convierte el JSON sucio de internet en una Entity limpia de nuestra app.
- **repositories_impl/**: El obrero. Implementa el contrato de la Capa 3 usando los datasources.

---

## 🎨 CAPA 5: LA CARA (Presentation Layer - Dentro de cada Feature)
**Pregunta:** *¿Qué ve el usuario y cómo interactúa?*

- **controllers/** (Riverpod): El director de orquesta. Reacciona a los clicks, pide datos a los usecases y actualiza la pantalla.
- **states/**: La foto del momento. ¿Cargando? ¿Error? ¿Datos listos?
- **pages/widgets/**: El dibujo. Pinta píxeles basados en el estado.

---

## 🚀 FLUJO DE UNA PETICIÓN (El camino de la señal)

1. **Usuario** hace click en "Actualizar" en la `SignalPage`.
2. La **Page** llama al `SignalController`.
3. El **Controller** llama al `GetSignalsUseCase`.
4. El **UseCase** pide los datos al `SignalRepository`.
5. El **RepositoryImpl** decide si sacarlos del `RemoteDataSource` (Firebase) o del `LocalDataSource` (Cache).
6. Los datos regresan convertidos en **Entities**.
7. El **Controller** actualiza el **State**.
8. La **Page** se repinta automáticamente.

---
*Nota: Si te pierdes, recuerda la Regla de Oro: Un archivo, una pregunta.*