-- H2KO Game Database Schema
-- Run this in your Supabase SQL Editor

-- Profiles (extends auth.users)
create table public.profiles (
  id uuid references auth.users on delete cascade primary key,
  username text unique not null check (char_length(username) between 3 and 20),
  display_name text not null check (char_length(display_name) between 1 and 40),
  avatar_url text,
  daily_goal_ml int not null default 2000 check (daily_goal_ml between 500 and 6000),
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
create policy "Users can read own profile" on public.profiles for select using (auth.uid() = id);
create policy "Users can update own profile" on public.profiles for update using (auth.uid() = id);
create policy "Users can insert own profile" on public.profiles for insert with check (auth.uid() = id);
create policy "Users can read friend profiles" on public.profiles for select using (
  id in (
    select friend_id from public.friendships where user_id = auth.uid() and status = 'accepted'
    union
    select user_id from public.friendships where friend_id = auth.uid() and status = 'accepted'
  )
);

-- Water intakes
create table public.water_intakes (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references public.profiles on delete cascade not null,
  amount_ml int not null check (amount_ml between 1 and 5000),
  created_at timestamptz not null default now()
);

create index idx_intakes_user_date on public.water_intakes (user_id, created_at desc);

alter table public.water_intakes enable row level security;
create policy "Users manage own intakes" on public.water_intakes for all using (auth.uid() = user_id);

-- Game state
create table public.game_state (
  user_id uuid references public.profiles on delete cascade primary key,
  xp int not null default 0,
  level int not null default 1,
  coins int not null default 0,
  current_streak int not null default 0,
  best_streak int not null default 0,
  freezes_available int not null default 0 check (freezes_available between 0 and 2),
  last_completed_date date,
  today_completed boolean not null default false,
  freeze_used_dates date[] not null default '{}',
  last_freeze_awarded_at int not null default 0,
  updated_at timestamptz not null default now()
);

alter table public.game_state enable row level security;
create policy "Users manage own game state" on public.game_state for all using (auth.uid() = user_id);
create policy "Friends can read game state" on public.game_state for select using (
  user_id in (
    select friend_id from public.friendships where user_id = auth.uid() and status = 'accepted'
    union
    select user_id from public.friendships where friend_id = auth.uid() and status = 'accepted'
  )
);

-- Mascot customization
create table public.mascot (
  user_id uuid references public.profiles on delete cascade primary key,
  skin_id text not null default 'default_blue',
  hat_id text,
  bg_id text,
  effect_id text,
  updated_at timestamptz not null default now()
);

alter table public.mascot enable row level security;
create policy "Users manage own mascot" on public.mascot for all using (auth.uid() = user_id);
create policy "Friends can read mascot" on public.mascot for select using (
  user_id in (
    select friend_id from public.friendships where user_id = auth.uid() and status = 'accepted'
    union
    select user_id from public.friendships where friend_id = auth.uid() and status = 'accepted'
  )
);

-- Friendships
create table public.friendships (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references public.profiles on delete cascade not null,
  friend_id uuid references public.profiles on delete cascade not null,
  status text not null default 'pending' check (status in ('pending', 'accepted')),
  created_at timestamptz not null default now(),
  unique (user_id, friend_id)
);

alter table public.friendships enable row level security;
create policy "Users manage own friendships" on public.friendships for all using (
  auth.uid() = user_id or auth.uid() = friend_id
);

-- Missions pool
create table public.missions (
  id uuid default gen_random_uuid() primary key,
  title text not null,
  description text not null,
  type text not null default 'daily' check (type in ('daily', 'weekly')),
  target_type text not null,
  target_value int not null,
  xp_reward int not null default 25,
  coin_reward int not null default 10
);

-- Seed mission pool
insert into public.missions (title, description, type, target_type, target_value, xp_reward, coin_reward) values
  ('Madrugador', 'Registra agua antes de las 8am', 'daily', 'early_intake', 1, 25, 10),
  ('Cinco al dia', 'Registra agua 5 veces hoy', 'daily', 'intake_count', 5, 30, 15),
  ('Medio camino', 'Alcanza el 50% de tu meta', 'daily', 'goal_percent', 50, 20, 8),
  ('Meta superada', 'Completa el 120% de tu meta', 'daily', 'goal_percent', 120, 40, 20),
  ('Constancia', 'Registra agua en 3 momentos diferentes', 'daily', 'unique_hours', 3, 25, 10),
  ('Hidratacion nocturna', 'Registra agua despues de las 9pm', 'daily', 'late_intake', 1, 20, 8),
  ('Litro express', 'Registra 1 litro en una sola toma', 'daily', 'single_intake_ml', 1000, 35, 15),
  ('Racha viva', 'Mantiene tu racha activa hoy', 'daily', 'keep_streak', 1, 20, 5),
  ('Semana fuerte', 'Cumple tu meta 5 de 7 dias', 'weekly', 'weekly_goals', 5, 60, 30),
  ('Explorador', 'Registra agua a 4 horas distintas en un dia', 'daily', 'unique_hours', 4, 30, 12),
  ('Doble meta', 'Duplica tu meta diaria', 'daily', 'goal_percent', 200, 50, 25),
  ('Primer sorbo', 'Registra tu primera agua del dia', 'daily', 'intake_count', 1, 10, 5);

alter table public.missions enable row level security;
create policy "Anyone can read missions" on public.missions for select using (true);

-- User missions (assigned daily)
create table public.user_missions (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references public.profiles on delete cascade not null,
  mission_id uuid references public.missions on delete cascade not null,
  progress int not null default 0,
  completed boolean not null default false,
  xp_claimed boolean not null default false,
  assigned_date date not null default current_date
);

create index idx_user_missions_date on public.user_missions (user_id, assigned_date);

alter table public.user_missions enable row level security;
create policy "Users manage own missions" on public.user_missions for all using (auth.uid() = user_id);

-- Achievements
create table public.achievements (
  id text primary key,
  name text not null,
  description text not null,
  icon text not null,
  xp_reward int not null default 100,
  coin_reward int not null default 20
);

-- Seed achievements
insert into public.achievements (id, name, description, icon, xp_reward, coin_reward) values
  ('first_drop', 'Primera gota', 'Primer registro de agua', 'water_drop', 100, 20),
  ('mission_complete', 'Mision cumplida', 'Primer dia completando la meta', 'check_circle', 100, 20),
  ('consistent', 'Constante', '7 dias seguidos cumpliendo la meta', 'calendar_today', 150, 30),
  ('unstoppable', 'Imparable', '30 dias de racha', 'local_fire_department', 300, 50),
  ('hydrated', 'Hidratado', 'Cumplir la meta 10 veces', 'emoji_events', 150, 30),
  ('early_bird', 'Madrugador', 'Tomar agua antes de las 7am', 'wb_sunny', 100, 20),
  ('night_owl', 'Noctambulo', 'Tomar agua despues de las 11pm', 'nights_stay', 100, 20),
  ('golden_liter', 'Litro de oro', 'Registrar 1L de una vez', 'workspace_premium', 100, 20),
  ('challenger', 'Retador', 'Agregar 5 amigos', 'group_add', 150, 30),
  ('perfect_week', 'Semana perfecta', '7 dias en una misma semana calendario', 'date_range', 150, 30),
  ('streak_saved', 'Racha salvada', 'Usar freeze y continuar al dia siguiente', 'ac_unit', 100, 20),
  ('personal_record', 'Record personal', 'Superar tu mejor racha anterior', 'military_tech', 150, 30),
  ('comeback', 'De vuelta', 'Recuperar racha de 7+ dias tras perderla', 'replay', 200, 40),
  ('streak_60', 'Dos meses', '60 dias de racha', 'star', 400, 60),
  ('streak_100', 'Triple digito', '100 dias de racha', 'star_half', 500, 80),
  ('streak_365', 'Un anio hidratado', '365 dias de racha', 'auto_awesome', 1000, 200),
  ('level_5', 'Nivel 5', 'Alcanzar nivel 5', 'trending_up', 100, 20),
  ('level_10', 'Nivel 10', 'Alcanzar nivel 10', 'trending_up', 200, 40),
  ('level_25', 'Nivel 25', 'Alcanzar nivel 25', 'trending_up', 400, 60),
  ('level_50', 'Nivel 50', 'Alcanzar nivel 50', 'trending_up', 800, 100),
  ('first_purchase', 'Primera compra', 'Comprar tu primer item', 'shopping_cart', 100, 20),
  ('full_outfit', 'Look completo', 'Equipar sombrero, fondo y efecto', 'checkroom', 200, 40),
  ('mission_master', 'Maestro de misiones', 'Completar 50 misiones', 'task_alt', 300, 50),
  ('social_butterfly', 'Mariposa social', 'Tener 10 amigos', 'diversity_3', 200, 40);

alter table public.achievements enable row level security;
create policy "Anyone can read achievements" on public.achievements for select using (true);

-- User achievements
create table public.user_achievements (
  user_id uuid references public.profiles on delete cascade not null,
  achievement_id text references public.achievements on delete cascade not null,
  unlocked_at timestamptz not null default now(),
  primary key (user_id, achievement_id)
);

alter table public.user_achievements enable row level security;
create policy "Users manage own achievements" on public.user_achievements for all using (auth.uid() = user_id);
create policy "Friends can read achievements" on public.user_achievements for select using (
  user_id in (
    select friend_id from public.friendships where user_id = auth.uid() and status = 'accepted'
    union
    select user_id from public.friendships where friend_id = auth.uid() and status = 'accepted'
  )
);

-- Shop items
create table public.shop_items (
  id text primary key,
  name text not null,
  category text not null check (category in ('skin', 'hat', 'bg', 'effect')),
  price_coins int not null check (price_coins >= 0),
  preview_asset text not null,
  rarity text not null default 'common' check (rarity in ('common', 'rare', 'epic', 'legendary'))
);

-- Seed shop items
insert into public.shop_items (id, name, category, price_coins, preview_asset, rarity) values
  ('skin_default_blue', 'Gota clasica', 'skin', 0, 'default_blue', 'common'),
  ('skin_emerald', 'Gota esmeralda', 'skin', 50, 'emerald', 'common'),
  ('skin_coral', 'Gota coral', 'skin', 50, 'coral', 'common'),
  ('skin_lavender', 'Gota lavanda', 'skin', 80, 'lavender', 'rare'),
  ('skin_sunset', 'Gota atardecer', 'skin', 80, 'sunset', 'rare'),
  ('skin_galaxy', 'Gota galaxia', 'skin', 150, 'galaxy', 'epic'),
  ('skin_golden', 'Gota dorada', 'skin', 300, 'golden', 'legendary'),
  ('hat_none', 'Sin sombrero', 'hat', 0, 'none', 'common'),
  ('hat_cap', 'Gorra', 'hat', 30, 'cap', 'common'),
  ('hat_crown', 'Corona', 'hat', 100, 'crown', 'rare'),
  ('hat_wizard', 'Mago', 'hat', 120, 'wizard', 'rare'),
  ('hat_samurai', 'Samurai', 'hat', 200, 'samurai', 'epic'),
  ('hat_halo', 'Aureola', 'hat', 350, 'halo', 'legendary'),
  ('bg_none', 'Sin fondo', 'bg', 0, 'none', 'common'),
  ('bg_bubbles', 'Burbujas', 'bg', 40, 'bubbles', 'common'),
  ('bg_ocean', 'Oceano', 'bg', 80, 'ocean', 'rare'),
  ('bg_aurora', 'Aurora boreal', 'bg', 150, 'aurora', 'epic'),
  ('bg_cosmos', 'Cosmos', 'bg', 300, 'cosmos', 'legendary'),
  ('effect_none', 'Sin efecto', 'effect', 0, 'none', 'common'),
  ('effect_sparkle', 'Destellos', 'effect', 60, 'sparkle', 'common'),
  ('effect_rain', 'Lluvia', 'effect', 100, 'rain', 'rare'),
  ('effect_fire', 'Fuego', 'effect', 180, 'fire', 'epic'),
  ('effect_lightning', 'Relampago', 'effect', 400, 'lightning', 'legendary');

alter table public.shop_items enable row level security;
create policy "Anyone can read shop items" on public.shop_items for select using (true);

-- User inventory
create table public.user_inventory (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references public.profiles on delete cascade not null,
  item_id text references public.shop_items on delete cascade not null,
  equipped boolean not null default false,
  purchased_at timestamptz not null default now(),
  unique (user_id, item_id)
);

alter table public.user_inventory enable row level security;
create policy "Users manage own inventory" on public.user_inventory for all using (auth.uid() = user_id);

-- Function: create profile + game state + mascot + free items on signup
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, username, display_name)
  values (new.id, 'user_' || left(new.id::text, 8), coalesce(new.raw_user_meta_data->>'display_name', 'Jugador'));

  insert into public.game_state (user_id) values (new.id);
  insert into public.mascot (user_id) values (new.id);

  insert into public.user_inventory (user_id, item_id, equipped) values
    (new.id, 'skin_default_blue', true),
    (new.id, 'hat_none', true),
    (new.id, 'bg_none', true),
    (new.id, 'effect_none', true);

  return new;
end;
$$ language plpgsql security definer;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Function: assign daily missions
create or replace function public.assign_daily_missions(p_user_id uuid)
returns void as $$
declare
  v_today date := current_date;
  v_existing int;
begin
  select count(*) into v_existing
  from public.user_missions
  where user_id = p_user_id and assigned_date = v_today;

  if v_existing > 0 then return; end if;

  insert into public.user_missions (user_id, mission_id, assigned_date)
  select p_user_id, id, v_today
  from public.missions
  where type = 'daily'
  order by random()
  limit 3;
end;
$$ language plpgsql security definer;

-- Leaderboard view
create or replace view public.leaderboard_weekly as
select
  gs.user_id,
  p.username,
  p.display_name,
  gs.xp,
  gs.level,
  gs.current_streak,
  (select coalesce(sum(wi.amount_ml), 0)
   from public.water_intakes wi
   where wi.user_id = gs.user_id
     and wi.created_at >= date_trunc('week', current_date)) as weekly_ml
from public.game_state gs
join public.profiles p on p.id = gs.user_id;
