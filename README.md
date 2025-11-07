# 🌍 Travel AI - Planificador de Viajes Inteligente

Una aplicación Flutter que utiliza **Google Gemini AI** para crear itinerarios de viaje personalizados en Perú.
¡Simplemente ingresa tu destino, presupuesto y fechas, y la IA generará planes detallados adaptados a tus necesidades!

---

![Flutter](https://img.shields.io/badge/Framework-Flutter-blue)
![Firebase](https://img.shields.io/badge/Backend-Firebase-orange)
![Gemini AI](https://img.shields.io/badge/AI-Google%20Gemini-purple)
![Dart](https://img.shields.io/badge/Language-Dart-0175C2)
![Riverpod](https://img.shields.io/badge/State-Riverpod-00A67E)

---

## 🚀 Características

- 🤖 **Generación de planes con IA** - Google Gemini crea 3 itinerarios personalizados (Económico, Balanceado, Premium)
- 🔐 **Autenticación completa** - Login/registro con Firebase (email/password)
- 🗺️ **24 destinos peruanos** - Organizados por región (Costa, Sierra, Selva)
- 🎰 **Ruleta "Sorpréndeme"** - Selección aleatoria de destinos para los aventureros
- 📅 **Planes día a día** - Actividades detalladas con horarios, precios y alternativas
- 🍽️ **Recomendaciones gastronómicas** - Desayuno, almuerzo y cena con platos locales
- 🏨 **Opciones de alojamiento** - Hoteles y Airbnb según tu presupuesto
- 💰 **Desglose de costos** - Presupuesto claro por actividades, comidas, hospedaje y transporte
- 📊 **Gestión de viajes** - Sigue tus viajes: Planificados, En Progreso, Completados, Cancelados
- 💸 **Seguimiento de gastos** - Controla tu presupuesto durante el viaje
- 🌗 **Tema claro/oscuro** - Adaptativo y persistente
- 🎨 **UI moderna** - Diseño Material 3 con animaciones fluidas

---

## 🎯 ¿Cómo Funciona?

1. **Selecciona tu destino** - Elige entre 24 ciudades peruanas o usa la ruleta "Sorpréndeme"
2. **Configura tu viaje** - Número de personas, días, fecha de inicio y presupuesto
3. **Recibe 3 planes con IA** - Gemini genera automáticamente opciones económicas, balanceadas y premium
4. **Explora los detalles** - Revisa actividades diarias, restaurantes, hospedajes y costos
5. **Confirma tu plan** - Guarda tu viaje favorito y comienza la aventura

---

## 📋 Requisitos Previos

- **Flutter SDK** 3.0 o superior
- **Dart** 3.0 o superior
- **Android Studio** o **VS Code** con plugins de Flutter
- **Cuenta de Firebase** con Authentication y Firestore habilitados
- **API Key de Google Gemini** ([Obtener aquí](https://makersuite.google.com/app/apikey))
- **Dispositivo o emulador** con Android 5.0+ / iOS 12.0+

---

## 🛠 Instalación

### 1. Clona el repositorio

```bash
git clone https://github.com/pierre-juarez/travel-ai
```

### 2. Entra al proyecto

```bash
cd travel_ai
```

### 3. Instala las dependencias

```bash
flutter pub get
```

### 4. Configura Firebase

#### Android:

1. Ve a la [Consola de Firebase](https://console.firebase.google.com/)
2. Crea un nuevo proyecto o selecciona uno existente
3. Añade una aplicación Android con el package name: `dev.pierrejuarez.travel_ai`
4. Descarga el archivo `google-services.json`
5. Coloca el archivo en `android/app/`

#### iOS (Opcional):

1. En Firebase, añade una aplicación iOS
2. Descarga `GoogleService-Info.plist`
3. Coloca el archivo en `ios/Runner/`

#### Habilita servicios en Firebase:

- **Authentication** → Email/Password
- **Cloud Firestore** → Crear base de datos

### 5. Configura la API de Gemini

Crea un archivo `.env` en la raíz del proyecto:

```env
GEMINI_API_KEY=tu_api_key_aqui
```

> ⚠️ **IMPORTANTE**: Nunca subas el archivo `.env` a control de versiones

### 6. Ejecuta la aplicación

```bash
flutter run
```

---

## 📱 Capturas de Pantalla

### Flujo de Autenticación

| Welcome                | Sign In          | Sign Up             |
| ---------------------- | ---------------- | ------------------- |
| Pantalla de bienvenida | Inicio de sesión | Registro de usuario |

### Flujo de Planificación

| Home                | Selección de Destino | Detalles del Viaje          |
| ------------------- | -------------------- | --------------------------- |
| Dashboard principal | Ruleta + 24 destinos | Configuración de parámetros |

### Generación y Gestión

| Planes AI            | Detalle del Plan    | Mis Viajes       |
| -------------------- | ------------------- | ---------------- |
| 3 opciones generadas | Itinerario completo | Estado de viajes |

---

## 🏗 Arquitectura del Proyecto

### Clean Architecture + Feature-First

```
lib/
├── features/
│   ├── auth/                              # Autenticación
│   │   ├── domain/                        # Entidades y contratos
│   │   ├── infrastructure/                # Firebase implementación
│   │   └── presentation/                  # Screens y providers
│   │       ├── screens/
│   │       │   ├── welcome_screen.dart
│   │       │   ├── sign_in_screen.dart
│   │       │   └── sign_up_screen.dart
│   │       └── providers/
│   │           └── auth_provider.dart
│   │
│   ├── travel_planning/                   # Planificación de viajes
│   │   ├── domain/                        # Modelos de datos
│   │   └── presentation/
│   │       ├── screens/
│   │       │   ├── select_destination_screen.dart
│   │       │   └── travel_detail_screen.dart
│   │       └── providers/
│   │           └── travel_details_provider.dart
│   │
│   ├── ai_suggestions/                    # Generación con Gemini
│   │   ├── domain/
│   │   │   └── entities/
│   │   │       ├── ai_plan.dart
│   │   │       ├── daily_plan.dart
│   │   │       ├── activity.dart
│   │   │       ├── accommodation.dart
│   │   │       └── meal.dart
│   │   ├── infrastructure/
│   │   │   ├── datasources/
│   │   │   │   └── gemini_datasource.dart
│   │   │   └── repositories/
│   │   └── presentation/
│   │       ├── screens/
│   │       │   ├── ai_plans_screen.dart
│   │       │   └── plan_detail_screen.dart
│   │       └── providers/
│   │           └── ai_plans_provider.dart
│   │
│   ├── trips/                             # Gestión de viajes
│   │   ├── domain/
│   │   │   └── entities/
│   │   │       ├── trip.dart
│   │   │       └── expense.dart
│   │   ├── infrastructure/
│   │   │   └── datasources/
│   │   │       └── trips_firestore_datasource.dart
│   │   └── presentation/
│   │       ├── screens/
│   │       │   ├── my_trips_screen.dart
│   │       │   └── trip_detail_screen.dart
│   │       └── providers/
│   │           └── trips_provider.dart
│   │
│   └── travel_management/                 # Dashboard y gestión
│       └── presentation/
│           └── screens/
│               ├── home_screen.dart
│               ├── expense_tracking_screen.dart
│               └── travel_history_screen.dart
│
├── config/
│   ├── env/
│   │   ├── env_config.dart               # Configuración de variables
│   │   └── app_theme.dart                # Tema de la app
│   ├── router/
│   │   └── app_router.dart               # Navegación con GoRouter
│   └── theme/
│       └── theme_provider.dart           # Provider del tema
│
└── utils/
    ├── logger.dart                        # Sistema de logs
    ├── currency_formatter.dart            # Formato S/
    └── date_formatter.dart                # Formato de fechas
```

---

## 🔑 Permisos Requeridos

### Android (`android/app/src/main/AndroidManifest.xml`)

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

### iOS (`ios/Runner/Info.plist`)

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

---

## 🧪 Tecnologías Utilizadas

| Tecnología                | Versión | Descripción                   |
| ------------------------- | ------- | ----------------------------- |
| **Flutter**               | ≥3.0.0  | Framework multiplataforma     |
| **Dart**                  | ≥3.0.0  | Lenguaje de programación      |
| **Riverpod**              | 3.0.1   | Gestión de estado reactiva    |
| **Firebase Auth**         | 6.1.0   | Autenticación de usuarios     |
| **Cloud Firestore**       | 6.0.2   | Base de datos NoSQL           |
| **Google Gemini AI**      | 0.4.7   | Modelo `gemini-2.0-flash-exp` |
| **GoRouter**              | 16.2.4  | Navegación declarativa        |
| **Animate Do**            | 4.2.0   | Animaciones predefinidas      |
| **Flutter Fortune Wheel** | 1.3.1   | Ruleta interactiva            |
| **Intl**                  | 0.20.2  | Internacionalización          |
| **SharedPreferences**     | 2.5.3   | Almacenamiento local          |
| **Flutter DotEnv**        | 6.0.0   | Variables de entorno          |

---

## 🗺️ Destinos Disponibles

### 🏖️ Costa (Playas)

Máncora • Paracas • Nazca • Punta Sal • Huanchaco • Zorritos • Pucusana • Punta Hermosa

### ⛰️ Sierra (Montañas)

Cusco • Arequipa • Huaraz • Puno • Cajamarca • Ayacucho • Huancayo • Chachapoyas

### 🌴 Selva (Jungla)

Iquitos • Tarapoto • Puerto Maldonado • Oxapampa • Tingo María • Moyobamba • Pucallpa • Yurimaguas

---

## 📊 Estructura de Datos en Firestore

### Colección: `users`

```json
{
  "userId": "firebase_auth_uid",
  "email": "usuario@example.com",
  "name": "Juan Pérez",
  "createdAt": "2025-01-15T10:30:00Z"
}
```

### Colección: `trips`

```json
{
  "id": "uuid-generado",
  "userId": "firebase_auth_uid",
  "destination": "Cusco",
  "numberOfPeople": 2,
  "numberOfDays": 5,
  "estimatedDate": "2025-03-01T00:00:00Z",
  "originalBudget": 2000.0,
  "totalEstimatedCost": 1950.5,
  "status": "planned",
  "plan": {
    "planName": "Plan Ajustado",
    "budgetCategory": "ajustado",
    "dailyPlans": [
      {
        "day": 1,
        "date": "2025-03-01T00:00:00Z",
        "activities": [
          {
            "name": "City Tour por el Centro Histórico",
            "duration": "3 horas",
            "timeOfDay": "mañana",
            "pricePerPerson": 25.0
          }
        ],
        "meals": {
          "breakfast": [
            {
              "restaurantName": "La Valeriana",
              "dishSuggestion": "Desayuno continental",
              "pricePerPerson": 15.0
            }
          ]
        }
      }
    ],
    "accommodation": {
      "type": "Hotel 3 estrellas",
      "pricePerNightPerPerson": 80.0
    },
    "costBreakdown": {
      "activities": 350.0,
      "accommodation": 400.0,
      "meals": 450.0,
      "transport": 200.0,
      "contingency": 150.5,
      "total": 1550.5
    }
  },
  "confirmedAt": "2025-01-15T12:00:00Z"
}
```

---

## 🤖 Integración con Gemini AI

### Modelo Utilizado

- **Modelo**: `gemini-2.0-flash-exp`
- **Función**: Generación de itinerarios personalizados

### Proceso de Generación

1. **Input del usuario**:

   - Destino
   - Número de personas
   - Duración (días)
   - Presupuesto (S/)

2. **Prompt optimizado**:

   ```
   Genera 3 planes de viaje detallados para {destino} con:
   - {numPersonas} personas
   - {numDias} días
   - Presupuesto: S/{presupuesto}

   Plan 1: Económico (80% del presupuesto)
   Plan 2: Balanceado (98% del presupuesto)
   Plan 3: Premium (120% del presupuesto)

   Cada plan debe incluir:
   - Actividades diarias (3-4 por día) con precios reales
   - Recomendaciones de restaurantes (desayuno, almuerzo, cena)
   - Opciones de hospedaje (Airbnb y hoteles)
   - Desglose de costos (actividades, comidas, hospedaje, transporte, contingencia)
   ```

3. **Output estructurado**:
   - JSON parseado a modelos Dart
   - Validación de datos
   - Almacenamiento en Firestore

---

## 🔐 Funcionalidades de Autenticación

- ✅ Registro con email y contraseña
- ✅ Inicio de sesión
- ✅ Validación de sesión automática
- ✅ Redirección inteligente (Home/Login)
- ✅ Recuperación de contraseña por email
- ✅ Actualización de email
- ✅ Cambio de contraseña
- ✅ Eliminación de cuenta
- ✅ Cierre de sesión
- ✅ Persistencia de sesión con SharedPreferences
- ✅ Manejo de errores en español

---

## 📈 Estados de Viaje

| Estado          | Descripción                       | Icono |
| --------------- | --------------------------------- | ----- |
| **Planned**     | Viaje confirmado pero no iniciado | 📅    |
| **In Progress** | Viaje en curso                    | ✈️    |
| **Completed**   | Viaje finalizado                  | ✅    |
| **Cancelled**   | Viaje cancelado                   | ❌    |

---

## 🤝 Contribuciones

¡Las contribuciones son bienvenidas! Si deseas mejorar este proyecto:

1. Haz un fork del repositorio
2. Crea una rama para tu feature:

```bash
git checkout -b feature/nueva-caracteristica
```

3. Realiza tus cambios y haz commit:

```bash
git commit -m 'feat: Agrega nueva característica'
```

4. Sube tus cambios:

```bash
git push origin feature/nueva-caracteristica
```

5. Abre un Pull Request 🚀

---

## 🐛 Solución de Problemas

### Error: "No se puede conectar a Firebase"

**Solución**: Verifica que `google-services.json` esté en `android/app/` y que hayas habilitado los servicios en Firebase Console.

### Error: "API Key inválida de Gemini"

**Solución**: Asegúrate de que tu archivo `.env` tenga la variable `GEMINI_API_KEY` correcta.

### Error: "Flutter SDK not found"

**Solución**: Ejecuta `flutter doctor` y sigue las instrucciones para completar la configuración.

---

## ⚠️ Importante

- Esta aplicación está diseñada con **fines educativos y de planificación personal**.
- Los precios y recomendaciones son generados por IA y pueden variar.
- Siempre verifica información actualizada de destinos y establecimientos.
- **No compartas tu archivo `.env`** ni las claves API públicamente.
- Los datos se almacenan en tu propia base de datos de Firebase.

---

## 📄 Licencia

Este proyecto está bajo la Licencia MIT. Consulta el archivo [LICENSE](LICENSE) para más detalles.

---

## 👨‍💻 Autor

Desarrollado con ♥️ por [Pierre Juarez](https://www.linkedin.com/in/pierre-juarez/) 😊

---

## 📞 Contacto

¿Tienes preguntas o sugerencias? ¡Contáctame!

- **LinkedIn**: [Pierre Juarez](https://www.linkedin.com/in/pierre-juarez/)
- **GitHub**: [@pierre-juarez](https://github.com/pierre-juarez)

---

## ⭐ ¿Te gustó el proyecto?

Si este proyecto te fue útil, no olvides darle una ⭐ en GitHub. ¡Tu apoyo motiva a seguir creando!

---

## 🙏 Agradecimientos

- **Google Gemini Team** - Por la increíble API de IA generativa
- **Flutter Team** - Por el framework multiplataforma
- **Firebase Team** - Por los servicios de backend
- **Riverpod Community** - Por la gestión de estado reactiva
- **Comunidad Flutter** - Por los paquetes open source

---

<div align="center">
  <p>Hecho con 💙 Flutter</p>
  <p>Powered by 🤖 Google Gemini AI</p>
</div>
