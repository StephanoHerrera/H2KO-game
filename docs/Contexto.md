# Documento de Contexto - H2KO

## Descripcion del Proyecto

H2KO es un juego de hidratacion independiente con mascota estilo Tamagotchi, sistema de XP/niveles, misiones diarias, leaderboard social, tienda con monedas y personalizacion de mascota. Backend en Supabase (auth + PostgreSQL + Realtime). Estetica de juego casual con tema oscuro neon/agua.

## Estado Actual del Proyecto

**Fase:** Implementacion completa (Fases 0-5)
**Fecha de inicio:** 2026-02-20
**Ultima actualizacion:** 2026-02-20

### Componentes Implementados
- [x] Proyecto Flutter nuevo (com.h2ko.game)
- [x] Esquema Supabase completo (12 tablas + RLS + triggers + funciones)
- [x] Tema visual de juego oscuro (neon/agua, Poppins)
- [x] Autenticacion Supabase (email/password)
- [x] Modelos de datos (10 modelos con Equatable)
- [x] 9 repositorios Supabase
- [x] 7 BLoCs (auth, game, mascot, mission, friend, leaderboard, shop)
- [x] Sistema de XP con multiplicador de racha (cap x3)
- [x] Niveles con curva cuadratica (N^2 x 100)
- [x] Economia de monedas (5 fuentes de ingreso)
- [x] Racha estilo Duolingo con auto-freeze
- [x] Misiones diarias (12 en pool, 3 asignadas/dia)
- [x] 24 logros (16 originales + 8 de juego)
- [x] Leaderboard semanal entre amigos
- [x] Tienda con 23 items (4 categorias, 4 rarezas)
- [x] Mascota con 7 skins, 6 sombreros, 5 fondos, 5 efectos
- [x] CustomPainter para mascota con caras expresivas y power-ups
- [x] Pantallas: splash, login, registro, home, misiones, ranking, tienda, logros, perfil
- [x] 36 tests unitarios (XpService, StreakService, MascotService)

## Arquitectura

- **Framework:** Flutter 3.x con Material 3
- **Backend:** Supabase (Auth + PostgreSQL + Realtime + Storage)
- **State Management:** flutter_bloc 9.x
- **Patron:** Repository sobre Supabase, BLoC para UI

## Estructura del Proyecto

```
h2ko_game/
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── core/
│   │   ├── config/supabase_config.dart
│   │   ├── constants/game_constants.dart
│   │   ├── services/
│   │   │   ├── xp_service.dart
│   │   │   ├── streak_service.dart
│   │   │   └── mascot_service.dart
│   │   └── theme/app_theme.dart
│   ├── data/
│   │   ├── models/ (10 archivos)
│   │   └── repositories/ (9 archivos)
│   ├── presentation/
│   │   ├── blocs/ (7 blocs)
│   │   └── screens/ (9 pantallas)
│   └── widgets/
│       ├── mascot/ (drop_painter, power_up_painter, hat_painter, mascot_widget)
│       └── common/ (xp_bar, coin_counter, game_header)
├── supabase/migrations/001_initial_schema.sql
├── test/core/services/ (3 archivos, 36 tests)
└── docs/Contexto.md
```

## Esquema Supabase

- `profiles` - Perfiles de usuario (username unico, display_name, daily_goal_ml)
- `water_intakes` - Registros de agua (user_id, amount_ml, created_at)
- `game_state` - Estado del juego (xp, level, coins, streak, freezes)
- `mascot` - Personalizacion de mascota (skin_id, hat_id, bg_id, effect_id)
- `friendships` - Amistades (pending/accepted)
- `missions` - Pool de misiones (12 misiones seed)
- `user_missions` - Misiones asignadas al usuario
- `achievements` - Definiciones de logros (24 seed)
- `user_achievements` - Logros desbloqueados
- `shop_items` - Catalogo de tienda (23 items seed)
- `user_inventory` - Inventario del usuario

RLS en todas las tablas. Trigger `on_auth_user_created` para inicializar perfil + game_state + mascot + items gratis. Funcion `assign_daily_missions` para misiones diarias.

## Sistema de XP y Monedas

| Accion | XP | Monedas |
|--------|-----|---------|
| Registro de agua | 10 (x racha) | - |
| Meta diaria | 50 (x racha) | 5 |
| Mision completada | 25 | 10 |
| Logro desbloqueado | 100 | 20 |
| Subir de nivel | - | 50 |

Multiplicador racha: XP x (1 + streak/10), cap x3
Niveles: N^2 x 100 XP acumulativo

## Areas Sensibles

- `lib/core/config/supabase_config.dart` - URL y anon key (via env vars)
- `lib/core/services/xp_service.dart` - Balance de economia
- `lib/core/services/streak_service.dart` - Logica de racha con freeze
- `supabase/migrations/001_initial_schema.sql` - Esquema completo de BD
- `lib/app.dart` - Wiring de repositorios y BLoCs

## Instrucciones de Despliegue

```bash
# 1. Crear proyecto en Supabase (supabase.com)
# 2. Ejecutar SQL de supabase/migrations/001_initial_schema.sql en SQL Editor
# 3. Copiar URL y Anon Key del proyecto

# Desarrollo
cd h2ko_game
flutter pub get
flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co --dart-define=SUPABASE_ANON_KEY=eyJ...

# Build Android
flutter build apk --debug --dart-define=SUPABASE_URL=https://xxx.supabase.co --dart-define=SUPABASE_ANON_KEY=eyJ...
```

## Dependencias Principales

- supabase_flutter: Auth + DB + Realtime
- flutter_bloc: State management
- equatable: Value equality
- google_fonts: Tipografia Poppins
- fl_chart: Graficas (futuro)
- flutter_local_notifications: Notificaciones (futuro)

## Cambios Recientes

| Fecha | Cambio | Agente |
|-------|--------|--------|
| 2026-02-20 | Creacion completa del proyecto H2KO como juego independiente | Claude Opus 4.6 |

## Proximos Pasos Sugeridos

1. Crear proyecto Supabase y ejecutar migracion SQL
2. Configurar auth providers (Google, Apple) en Supabase dashboard
3. Generar app icon y splash screen con identidad H2KO
4. Implementar notificaciones push (Supabase + FCM)
5. Agregar animaciones de level up, logro, compra (confetti, sonido)
6. Pantalla de onboarding (3-4 slides explicando mecanica)
7. Pantalla de estadisticas con graficas (fl_chart)
8. Tema claro como opcion
9. Anti-cheat basico en Edge Function
10. Home Widget para Android
11. Build de release firmado para Play Store

---
*Firmado: Claude Opus 4.6 - 2026-02-20*
