# H2KO - Lista de Tareas

## Completado

- [x] Fase 0: Proyecto Flutter nuevo (com.h2ko.game), Supabase schema, auth, tema visual
- [x] Fase 1: Core del juego - intake, XP, niveles, monedas, racha, GameBloc, pantalla principal
- [x] Fase 2: Misiones diarias (SQL + MissionBloc), 24 logros, pantalla de misiones
- [x] Fase 3: Social - amigos por username, leaderboard semanal, perfiles
- [x] Fase 4: Mascota personalizable, tienda con monedas (23 items), inventario, rarezas
- [x] Fase 5: Splash screen, login/registro, integracion completa, 36 tests

## Pendiente (Post-alpha)

### Prioridad Alta
- [ ] Crear proyecto Supabase y ejecutar migracion SQL
- [ ] Configurar SUPABASE_URL y SUPABASE_ANON_KEY en env vars
- [ ] Probar flujo completo: registro -> intake -> XP -> level up -> mision
- [ ] App icon personalizado H2KO
- [ ] Splash screen nativo (launch_screen)

### Prioridad Media
- [ ] Auth con Google/Apple (configurar en Supabase dashboard)
- [ ] Notificaciones push (Supabase + FCM)
- [ ] Animaciones de level up con confetti
- [ ] Animacion de compra en tienda (monedas volando)
- [ ] Sonidos de feedback (intake, level up, logro)
- [ ] Pantalla de onboarding (3-4 slides)
- [ ] Pantalla de estadisticas con graficas semanales
- [ ] Preview visual real de items en tienda (no solo icono)

### Prioridad Baja
- [ ] Tema claro como opcion
- [ ] Offline-first con Hive cache + sync
- [ ] Anti-cheat en Edge Function
- [ ] Home Widget para Android
- [ ] Rate limiting en intakes (max 1 cada 30s)
- [ ] Perfil publico con mascota equipada
- [ ] Feed de actividad de amigos (Supabase Realtime)
- [ ] Build de release firmado
- [ ] Publicar en Play Store

## Notas Tecnicas

- Los items de tienda usan iconos genericos; reemplazar con assets SVG reales
- Los hat_painter son CustomPainter simples; mejorar con assets de alta calidad
- El leaderboard usa una view SQL; considerar materializar para performance
- Las misiones se asignan via RPC; considerar Edge Function con cron para automatizar
