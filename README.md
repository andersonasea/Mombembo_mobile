# Mobembo Mobile (Flutter)

Client mobile Flutter branché sur l'API Mobembo (`/api/v1`).

## Démarrage

```powershell
cd C:\Users\UJISHA\Documents\MOBEMBO\mobembo_mobile
C:\src\flutter\bin\flutter.bat pub get
```

## Lancer avec l'URL API

### Android emulator

```powershell
C:\src\flutter\bin\flutter.bat run --dart-define=API_BASE_URL=http://10.0.2.2:4000/api/v1
```

### iOS simulator

```powershell
C:\src\flutter\bin\flutter.bat run --dart-define=API_BASE_URL=http://127.0.0.1:4000/api/v1
```

### Appareil réel

```powershell
C:\src\flutter\bin\flutter.bat run --dart-define=API_BASE_URL=http://<IP_PC_LAN>:4000/api/v1
```

## Notes

- Le backend Mobembo doit être démarré sur le port `4000`.
- L'app inclut un écran de base: login + chargement des sociétés (`GET /companies`).
