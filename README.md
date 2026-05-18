# Genkit Chat Backend

Backend de chat con IA usando **Firebase Cloud Functions**, **Genkit** y **Gemini**, más una app de ejemplo en **SwiftUI** que consume el endpoint.

## Qué hace el proyecto

| Parte | Tecnología | Rol |
|--------|------------|-----|
| **API** | Cloud Functions (Node 22) | Expone `POST /chat` que recibe `{ "messages": [...] }`. |
| **IA** | Genkit + `@genkit-ai/googleai` | Valida el payload y llama a **Gemini 2.5 Flash**. |
| **Cliente** | SwiftUI (iOS) | Envía el historial de chat y muestra la respuesta. |

El modelo y la **API key de Google** viven solo en el servidor; la app iOS no incluye la clave.

### Estructura del repo

```
.
├── firebase.json          # Configuración de Firebase (funciones en ./functions)
├── .firebaserc            # Proyecto por defecto: genkit-chat-ai-test
├── functions/
│   ├── index.js           # HTTP function exportada como `chat`
│   ├── flow.js            # Flow de Genkit (`chatFlow`)
│   └── package.json
└── SwiftUIChatAI/         # Proyecto Xcode
    └── SwiftUIChatAI.xcodeproj
```

## Requisitos previos

- [Node.js 22](https://nodejs.org/) (coincide con `engines` en `functions/package.json`)
- [Firebase CLI](https://firebase.google.com/docs/cli): `npm install -g firebase-tools`
- Cuenta Firebase y proyecto (este repo usa por defecto `genkit-chat-ai-test`)
- [API key de Google AI (Gemini)](https://aistudio.google.com/apikey) o clave equivalente para el plugin de Google AI en Genkit
- Para la app iOS: Xcode reciente (SwiftUI)

## Backend: instalación

Desde la raíz del repositorio:

```bash
cd functions
npm install
cd ..
```

Inicia sesión en Firebase (solo la primera vez):

```bash
firebase login
firebase use genkit-chat-ai-test
```

(Si usas otro proyecto, cambia el ID en `.firebaserc` o ejecuta `firebase use <tu-proyecto>`.)

## Configurar la API key (secreto)

La función declara el secreto `GOOGLE_API_KEY`. Créalo o actualízalo en tu proyecto Firebase:

```bash
echo "TU_API_KEY_AQUI" | firebase functions:secrets:set GOOGLE_API_KEY
```

Tras cambiar un secreto, vuelve a **desplegar** las functions para que tomen la nueva versión.

## Ejecutar el backend

### Opción A — Emulador local

Desde la **raíz** del repo (donde está `firebase.json`):

```bash
export GOOGLE_API_KEY="TU_API_KEY_AQUI"
firebase emulators:start --only functions
```

Genkit usa `process.env.GOOGLE_API_KEY` en `functions/flow.js`; en local el emulador no inyecta automáticamente el mismo mecanismo que los secretos en la nube, por eso conviene exportar la variable antes de arrancar.

La URL del emulador suele ser `http://127.0.0.1:5001/<PROJECT_ID>/us-central1/chat`. El simulador iOS puede usar `localhost`; un dispositivo físico necesitaría la IP de tu Mac (no `127.0.0.1`).

### Opción B — Producción (Cloud Functions)

```bash
firebase deploy --only functions
```

La URL pública tendrá la forma:

`https://us-central1-<PROJECT_ID>.cloudfunctions.net/chat`

## App iOS (SwiftUI)

1. Abre `SwiftUIChatAI/SwiftUIChatAI.xcodeproj` en Xcode.
2. El cliente llama a la URL definida en `SwiftUIChatAI/ChatService.swift` (`baseURL`). Si despliegas en otro proyecto o usas el emulador, actualiza esa constante.
3. Ejecuta el target en simulador o dispositivo.

**Contrato HTTP esperado por el backend**

- Método: `POST`
- Header: `Content-Type: application/json`
- Cuerpo: `{ "messages": [ { "role": "user"|"assistant", "content": "..." } ] }`
- Respuesta OK: `{ "success": true, "data": "<texto del modelo>" }`

## Scripts útiles (`functions/package.json`)

| Comando | Descripción |
|---------|-------------|
| `npm run serve` | Emulador solo functions (requiere ejecutarse desde un directorio donde Firebase resuelva `firebase.json`; en duda, usa `firebase emulators:start --only functions` desde la raíz). |
| `npm run deploy` | `firebase deploy --only functions` |

## Solución de problemas breve

- **403 / API key**: revisa que `GOOGLE_API_KEY` sea válida y que la API de Gemini esté habilitada para tu clave.
- **500 en Cloud Function**: revisa logs con `firebase functions:log` o la consola de Firebase.
- **iOS no conecta al emulador**: confirma URL, puerto y que no estés usando `localhost` desde un iPhone real sin tunel o IP local.

---

Proyecto de ejemplo: **DevLokos Chat AI** (UI en `ContentView.swift`).
