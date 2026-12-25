-- ============================================================================
-- Helmand Life & Agriculture Hub / د هلمند د ژوند او کرنې مرکز
-- Phase-2 database schema for Supabase (PostgreSQL)
--
-- Owner: Mohammad Ziarmal. Free tier only.
-- How to use: Mohammad creates the Supabase project himself (in his own name),
-- then pastes this whole file into Supabase Dashboard -> SQL Editor -> Run.
-- NEVER share the service-role key or the database password in chat.
-- The app/web use only the project URL + anon (publishable) key; Row Level
-- Security (RLS) below is what protects the data.
--
-- Conventions:
--   * UUID primary keys (gen_random_uuid) so phones can create rows offline
--     without ID collisions when they later sync.
--   * created_at / updated_at timestamptz on every table; updated_at is kept
--     fresh by the set_updated_at() trigger.
--   * deleted_at tombstone on user-owned syncable rows (soft delete so a
--     delete made offline propagates instead of the row resurrecting).
--   * is_published on content tables: public may read published rows only.
--   * Pashto text columns are *_ps, English *_en. Helmandi dialect for _ps.
-- ============================================================================

create extension if not exists pgcrypto;  -- gen_random_uuid()

-- ----------------------------------------------------------------------------
-- Helper: keep updated_at fresh
-- ----------------------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- ============================================================================
-- 1. USERS / PROFILES / ROLES / EXPERTS
-- ============================================================================

-- One profile row per Supabase Auth user (auth.users is managed by Supabase).
create table public.profiles (
  id          uuid primary key references auth.users (id) on delete cascade,
  full_name   text not null default '',
  phone       text,                                   -- optional, user-provided
  district    text,                                   -- optional free text, e.g. village/district; no GPS by default
  language    text not null default 'ps' check (language in ('ps', 'en')),
  avatar_url  text,
  is_active   boolean not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
comment on table public.profiles is 'Public-ish profile for each auth user. Private fields stay owner/admin only via RLS.';

-- Roles: user / farmer / livestock / student / expert / admin.
-- A user may hold several roles. expert/admin are granted by admin only.
create table public.user_roles (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references public.profiles (id) on delete cascade,
  role        text not null check (role in ('user', 'farmer', 'livestock', 'student', 'expert', 'admin')),
  granted_by  uuid references public.profiles (id) on delete set null,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  unique (user_id, role)
);
comment on table public.user_roles is 'Role assignments. Never self-granted for expert/admin; see RLS policies.';

-- Approved experts. Real people only, approved by admin; never invented.
-- field scopes which community_reports an expert may see and answer.
create table public.experts (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null unique references public.profiles (id) on delete cascade,
  field         text not null check (field in ('plant_protection', 'livestock', 'soil_water', 'orchards', 'health_education', 'general')),
  title_ps      text,                                 -- e.g. job title in Pashto, as approved
  title_en      text,
  bio_ps        text,
  bio_en        text,
  organisation  text,                                 -- only if real and approved
  is_approved   boolean not null default false,       -- admin must approve before answering
  approved_by   uuid references public.profiles (id) on delete set null,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
comment on table public.experts is 'Approved experts and their field. Empty until real experts are approved by Mohammad/admin.';

-- ============================================================================
-- 2. PLANTS AND PLANT DISEASES / PESTS
-- ============================================================================

create table public.plants (
  id            uuid primary key default gen_random_uuid(),
  slug          text not null unique,
  name_ps       text not null,
  name_en       text not null,
  scientific_name text,
  category      text,                                 -- e.g. cereal, vegetable, fruit, fodder
  description_ps text,
  description_en text,
  season_ps     text,                                 -- sowing/harvest season notes
  season_en     text,
  water_notes_ps text,
  water_notes_en text,
  soil_notes_ps text,
  soil_notes_en text,
  image_url     text,
  is_published  boolean not null default false,
  created_by    uuid references public.profiles (id) on delete set null,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
comment on table public.plants is 'Crops/plants grown in Helmand. Public reads published rows only.';

create table public.plant_diseases (
  id            uuid primary key default gen_random_uuid(),
  plant_id      uuid not null references public.plants (id) on delete cascade,
  slug          text not null,
  name_ps       text not null,
  name_en       text not null,
  kind          text not null default 'disease' check (kind in ('pest', 'disease', 'deficiency', 'other')),
  symptoms_ps   text,                                 -- human-readable symptom description
  symptoms_en   text,
  symptom_tags  text[] not null default '{}',         -- fixed tags for rule-based matching, e.g. {yellow_leaves, spots}
  causes_ps     text,
  causes_en     text,
  prevention_ps text,
  prevention_en text,
  control_ps    text,                                 -- teacher-verified only; include safety warnings; no invented dosage
  control_en    text,
  image_url     text,
  is_published  boolean not null default false,
  is_teacher_verified boolean not null default false,
  created_by    uuid references public.profiles (id) on delete set null,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  unique (plant_id, slug)
);
comment on table public.plant_diseases is 'Pests/diseases per plant. symptom_tags drive honest rule-based guidance (not AI).';

-- ============================================================================
-- 3. ANIMALS, ANIMAL DISEASES, VACCINES, VACCINATION RECORDS
-- ============================================================================

create table public.animals (
  id            uuid primary key default gen_random_uuid(),
  slug          text not null unique,
  name_ps       text not null,
  name_en       text not null,
  description_ps text,
  description_en text,
  care_notes_ps text,
  care_notes_en text,
  feeding_notes_ps text,
  feeding_notes_en text,
  image_url     text,
  is_published  boolean not null default false,
  created_by    uuid references public.profiles (id) on delete set null,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
comment on table public.animals is 'Livestock/poultry kept in Helmand.';

create table public.animal_diseases (
  id            uuid primary key default gen_random_uuid(),
  animal_id     uuid not null references public.animals (id) on delete cascade,
  slug          text not null,
  name_ps       text not null,
  name_en       text not null,
  symptoms_ps   text,
  symptoms_en   text,
  symptom_tags  text[] not null default '{}',
  causes_ps     text,
  causes_en     text,
  prevention_ps text,
  prevention_en text,
  control_ps    text,                                 -- teacher/vet-verified only; safety warnings required
  control_en    text,
  is_contagious boolean not null default false,
  image_url     text,
  is_published  boolean not null default false,
  is_teacher_verified boolean not null default false,
  created_by    uuid references public.profiles (id) on delete set null,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  unique (animal_id, slug)
);
comment on table public.animal_diseases is 'Animal diseases per animal. Guidance only; confirm with a veterinarian.';

create table public.vaccines (
  id            uuid primary key default gen_random_uuid(),
  slug          text not null unique,
  name_ps       text not null,
  name_en       text not null,
  animal_id     uuid references public.animals (id) on delete set null,
  disease_name_ps text,                               -- disease it protects against
  disease_name_en text,
  schedule_ps   text,                                 -- age/interval schedule, verified source only
  schedule_en   text,
  notes_ps      text,
  notes_en      text,
  is_published  boolean not null default false,
  is_teacher_verified boolean not null default false,
  created_by    uuid references public.profiles (id) on delete set null,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
comment on table public.vaccines is 'Vaccine information and schedules (verified content only).';

-- A user's own vaccination records (private).
create table public.vaccination_records (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references public.profiles (id) on delete cascade,
  animal_id     uuid references public.animals (id) on delete set null,
  animal_name   text,                                 -- user's own name for the animal/group
  vaccine_id    uuid references public.vaccines (id) on delete set null,
  vaccine_name  text,                                 -- free text fallback if vaccine not in list
  vaccinated_on date not null,
  next_due_on   date,
  notes         text,
  deleted_at    timestamptz,                          -- tombstone for offline sync
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
comment on table public.vaccination_records is 'Private per-user vaccination records. Owner-only via RLS.';

-- ============================================================================
-- 4. ARTICLES AND INFORMATION SECTIONS
-- ============================================================================

create table public.articles (
  id            uuid primary key default gen_random_uuid(),
  slug          text not null unique,
  title_ps      text not null,
  title_en      text not null,
  body_ps       text,
  body_en       text,
  category      text,                                 -- e.g. farming, livestock, health, general
  image_url     text,
  author_id     uuid references public.profiles (id) on delete set null,
  is_published  boolean not null default false,
  published_at  timestamptz,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
comment on table public.articles is 'General articles. Expert drafts need admin approval (is_published) before public read.';

create table public.soil_information (
  id            uuid primary key default gen_random_uuid(),
  slug          text not null unique,
  title_ps      text not null,
  title_en      text not null,
  body_ps       text,
  body_en       text,
  image_url     text,
  author_id     uuid references public.profiles (id) on delete set null,
  is_published  boolean not null default false,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
comment on table public.soil_information is 'Soil information pages.';

create table public.water_information (
  id            uuid primary key default gen_random_uuid(),
  slug          text not null unique,
  title_ps      text not null,
  title_en      text not null,
  body_ps       text,
  body_en       text,
  image_url     text,
  author_id     uuid references public.profiles (id) on delete set null,
  is_published  boolean not null default false,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
comment on table public.water_information is 'Water / irrigation information pages.';

create table public.orchard_information (
  id            uuid primary key default gen_random_uuid(),
  slug          text not null unique,
  title_ps      text not null,
  title_en      text not null,
  body_ps       text,
  body_en       text,
  image_url     text,
  author_id     uuid references public.profiles (id) on delete set null,
  is_published  boolean not null default false,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
comment on table public.orchard_information is 'Orchard / fruit-tree information pages.';

create table public.health_education (
  id            uuid primary key default gen_random_uuid(),
  slug          text not null unique,
  title_ps      text not null,
  title_en      text not null,
  body_ps       text,                                  -- education only; must carry "see a doctor/health worker" warning in app
  body_en       text,
  image_url     text,
  author_id     uuid references public.profiles (id) on delete set null,
  is_published  boolean not null default false,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
comment on table public.health_education is 'Health education only. Never diagnosis of people.';

create table public.publications (
  id            uuid primary key default gen_random_uuid(),
  slug          text not null unique,
  title_ps      text not null,
  title_en      text not null,
  author_name   text,                                 -- real author only; never invented
  published_year integer check (published_year is null or (published_year between 1800 and 2200)),
  description_ps text,
  description_en text,
  file_url      text,                                 -- only legally permitted publications
  cover_url     text,
  is_published  boolean not null default false,
  created_by    uuid references public.profiles (id) on delete set null,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
comment on table public.publications is 'Publications/books with author and year. Only legally permitted items.';

-- ============================================================================
-- 5. COMMUNITY REPORTS, ATTACHMENTS, EXPERT RESPONSES
-- ============================================================================

create table public.community_reports (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references public.profiles (id) on delete cascade,
  field         text not null check (field in ('plant_protection', 'livestock', 'soil_water', 'orchards', 'health_education', 'general')),
  plant_id      uuid references public.plants (id) on delete set null,
  animal_id     uuid references public.animals (id) on delete set null,
  title         text not null,
  description   text not null,
  symptom_tags  text[] not null default '{}',
  location_text text,                                 -- optional village/district text chosen by user; no GPS by default
  status        text not null default 'new' check (status in ('new', 'in_review', 'answered', 'closed')),
  deleted_at    timestamptz,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
comment on table public.community_reports is 'User problem reports routed to experts by field. Private: owner + same-field approved experts + admin.';

create table public.report_attachments (
  id            uuid primary key default gen_random_uuid(),
  report_id     uuid not null references public.community_reports (id) on delete cascade,
  uploaded_by   uuid not null references public.profiles (id) on delete cascade,
  storage_path  text not null,                        -- path in private Storage bucket report-attachments
  mime_type     text,
  size_bytes    bigint check (size_bytes is null or size_bytes >= 0),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
comment on table public.report_attachments is 'Photos/files attached to a report. Private bucket; signed URLs only.';

create table public.expert_responses (
  id            uuid primary key default gen_random_uuid(),
  report_id     uuid not null references public.community_reports (id) on delete cascade,
  expert_id     uuid not null references public.experts (id) on delete cascade,
  body_ps       text,
  body_en       text,
  is_final      boolean not null default false,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  check (body_ps is not null or body_en is not null)
);
comment on table public.expert_responses is 'Expert answers. Sync never overwrites an expert answer; user follow-ups are new messages.';

-- ============================================================================
-- 6. NOTIFICATIONS, BOOKMARKS
-- ============================================================================

create table public.notifications (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references public.profiles (id) on delete cascade,
  kind          text not null check (kind in ('expert_response', 'vaccination_due', 'announcement', 'article_published', 'system')),
  title_ps      text,
  title_en      text,
  body_ps       text,
  body_en       text,
  related_report_id uuid references public.community_reports (id) on delete set null,
  is_read       boolean not null default false,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
comment on table public.notifications is 'In-app notification list (source of truth even if push fails).';

-- Bookmark any content item: content_type + content_id (polymorphic, no FK).
create table public.bookmarks (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references public.profiles (id) on delete cascade,
  content_type  text not null check (content_type in ('plant', 'plant_disease', 'animal', 'animal_disease', 'vaccine', 'article', 'soil', 'water', 'orchard', 'health', 'publication')),
  content_id    uuid not null,
  deleted_at    timestamptz,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  unique (user_id, content_type, content_id)
);
comment on table public.bookmarks is 'Private per-user bookmarks.';

-- ============================================================================
-- 7. OFFLINE SYNC QUEUE, AI PREDICTIONS, ADMIN AUDIT LOGS
-- ============================================================================

-- Mirror/audit of the phone outbox queue. The phone keeps the working queue
-- locally; rows land here when they sync, including conflicts for review.
create table public.offline_sync_queue (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references public.profiles (id) on delete cascade,
  device_id     text,                                 -- app-generated device identifier
  table_name    text not null,
  row_id        uuid not null,                        -- client-generated UUID of the synced row
  operation     text not null check (operation in ('insert', 'update', 'delete')),
  payload       jsonb not null default '{}'::jsonb,
  client_updated_at timestamptz not null,             -- device timestamp for last-write-wins
  status        text not null default 'pending' check (status in ('pending', 'sent', 'failed', 'conflict')),
  retry_count   integer not null default 0 check (retry_count >= 0),
  error_message text,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
comment on table public.offline_sync_queue is 'Offline outbox mirror. Conflicts keep the losing version here for review; data is never silently dropped.';

-- Real AI predictions only (TFLite on-device, after 50-100 teacher-verified
-- Helmand photos per pest). Logged only with user consent, when online.
create table public.ai_predictions (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid references public.profiles (id) on delete set null,
  plant_id      uuid references public.plants (id) on delete set null,
  predicted_plant_disease_id uuid references public.plant_diseases (id) on delete set null,
  model_version text not null,
  confidence    numeric(5, 4) check (confidence is null or (confidence >= 0 and confidence <= 1)),
  top_results   jsonb not null default '[]'::jsonb,  -- [{disease_id, confidence}, ...]
  image_storage_path text,                            -- only if user consented to upload the photo
  user_confirmed_disease_id uuid references public.plant_diseases (id) on delete set null,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
comment on table public.ai_predictions is 'TFLite prediction log (Phase 2, gated on verified photos). Guidance only, not certain diagnosis.';

create table public.admin_audit_logs (
  id            uuid primary key default gen_random_uuid(),
  admin_id      uuid references public.profiles (id) on delete set null,
  action        text not null,                        -- e.g. grant_role, approve_expert, publish, delete_report
  table_name    text,
  row_id        uuid,
  details       jsonb not null default '{}'::jsonb,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
comment on table public.admin_audit_logs is 'Who changed what: role grants, expert approvals, publishes, deletions. Admin-read only.';

-- ============================================================================
-- 8. INDEXES
-- ============================================================================

create index idx_user_roles_user        on public.user_roles (user_id);
create index idx_user_roles_role        on public.user_roles (role);
create index idx_experts_field          on public.experts (field) where is_approved;
create index idx_plants_published       on public.plants (is_published);
create index idx_plant_diseases_plant   on public.plant_diseases (plant_id);
create index idx_plant_diseases_tags    on public.plant_diseases using gin (symptom_tags);
create index idx_animal_diseases_animal on public.animal_diseases (animal_id);
create index idx_animal_diseases_tags   on public.animal_diseases using gin (symptom_tags);
create index idx_vaccines_animal        on public.vaccines (animal_id);
create index idx_vacc_records_user_due  on public.vaccination_records (user_id, next_due_on);
create index idx_articles_published     on public.articles (is_published, published_at desc);
create index idx_reports_field_status   on public.community_reports (field, status, created_at desc);
create index idx_reports_user           on public.community_reports (user_id, created_at desc);
create index idx_attachments_report     on public.report_attachments (report_id);
create index idx_responses_report       on public.expert_responses (report_id, created_at);
create index idx_notifications_user     on public.notifications (user_id, is_read, created_at desc);
create index idx_bookmarks_user         on public.bookmarks (user_id, content_type);
create index idx_sync_queue_user_status on public.offline_sync_queue (user_id, status, created_at);
create index idx_ai_predictions_user    on public.ai_predictions (user_id, created_at desc);
create index idx_audit_admin_created    on public.admin_audit_logs (admin_id, created_at desc);

-- updated_at triggers for every table that has updated_at
do $$
declare
  t text;
begin
  foreach t in array array[
    'profiles', 'user_roles', 'experts', 'plants', 'plant_diseases',
    'animals', 'animal_diseases', 'vaccines', 'vaccination_records',
    'articles', 'soil_information', 'water_information', 'orchard_information',
    'health_education', 'publications', 'community_reports',
    'report_attachments', 'expert_responses', 'notifications', 'bookmarks',
    'offline_sync_queue', 'ai_predictions', 'admin_audit_logs'
  ]
  loop
    execute format(
      'create trigger trg_%I_updated_at before update on public.%I '
      'for each row execute function public.set_updated_at()', t, t);
  end loop;
end;
$$;

-- ============================================================================
-- 9. ROLE HELPER FUNCTIONS (used by RLS policies)
-- SECURITY DEFINER + fixed search_path so policies cannot be bypassed and
-- do not recurse into RLS on user_roles/experts.
-- ============================================================================

create or replace function public.has_role(p_user uuid, p_role text)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.user_roles
    where user_id = p_user and role = p_role
  );
$$;

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select public.has_role(auth.uid(), 'admin');
$$;

-- True when the signed-in user is an APPROVED expert in the given field.
create or replace function public.is_expert_in_field(p_field text)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.experts
    where user_id = auth.uid() and field = p_field and is_approved
  );
$$;

-- ============================================================================
-- 10. ROW LEVEL SECURITY
-- Pattern: public read published content; users own rows; experts only their
-- assigned field; admin all. RLS is enabled on EVERY table.
-- ============================================================================

alter table public.profiles            enable row level security;
alter table public.user_roles          enable row level security;
alter table public.experts             enable row level security;
alter table public.plants              enable row level security;
alter table public.plant_diseases      enable row level security;
alter table public.animals             enable row level security;
alter table public.animal_diseases     enable row level security;
alter table public.vaccines            enable row level security;
alter table public.vaccination_records enable row level security;
alter table public.articles            enable row level security;
alter table public.soil_information    enable row level security;
alter table public.water_information   enable row level security;
alter table public.orchard_information enable row level security;
alter table public.health_education    enable row level security;
alter table public.publications        enable row level security;
alter table public.community_reports   enable row level security;
alter table public.report_attachments  enable row level security;
alter table public.expert_responses    enable row level security;
alter table public.notifications       enable row level security;
alter table public.bookmarks           enable row level security;
alter table public.offline_sync_queue  enable row level security;
alter table public.ai_predictions      enable row level security;
alter table public.admin_audit_logs    enable row level security;

-- ---- profiles: own row + admin; approved experts' names are shown via experts
create policy "profiles_select_own_or_admin" on public.profiles
  for select using (auth.uid() = id or public.is_admin());
create policy "profiles_insert_own" on public.profiles
  for insert with check (auth.uid() = id);
create policy "profiles_update_own_or_admin" on public.profiles
  for update using (auth.uid() = id or public.is_admin())
  with check (auth.uid() = id or public.is_admin());
create policy "profiles_delete_admin" on public.profiles
  for delete using (public.is_admin());

-- ---- user_roles: read own; only admin grants/removes roles
create policy "user_roles_select_own_or_admin" on public.user_roles
  for select using (auth.uid() = user_id or public.is_admin());
create policy "user_roles_insert_admin" on public.user_roles
  for insert with check (public.is_admin());
create policy "user_roles_update_admin" on public.user_roles
  for update using (public.is_admin()) with check (public.is_admin());
create policy "user_roles_delete_admin" on public.user_roles
  for delete using (public.is_admin());

-- ---- experts: public sees approved experts; admin manages; expert edits own bio
create policy "experts_select_approved_or_own_or_admin" on public.experts
  for select using (is_approved or auth.uid() = user_id or public.is_admin());
create policy "experts_insert_admin" on public.experts
  for insert with check (public.is_admin());
create policy "experts_update_own_or_admin" on public.experts
  for update using (auth.uid() = user_id or public.is_admin())
  with check (auth.uid() = user_id or public.is_admin());
create policy "experts_delete_admin" on public.experts
  for delete using (public.is_admin());
-- NOTE: an expert updating their own row must not self-approve or change field.
-- Enforce in the admin dashboard / a BEFORE UPDATE trigger before launch if
-- experts get direct update access; until then prefer admin-only edits by
-- dropping experts_update_own_or_admin and keeping an admin-only policy.

-- ---- published content tables (same pattern repeated) -----------------------
-- plants
create policy "plants_select_published_or_admin" on public.plants
  for select using (is_published or public.is_admin());
create policy "plants_write_admin" on public.plants
  for all using (public.is_admin()) with check (public.is_admin());
-- plant_diseases
create policy "plant_diseases_select_published_or_admin" on public.plant_diseases
  for select using (is_published or public.is_admin());
create policy "plant_diseases_write_admin" on public.plant_diseases
  for all using (public.is_admin()) with check (public.is_admin());
-- animals
create policy "animals_select_published_or_admin" on public.animals
  for select using (is_published or public.is_admin());
create policy "animals_write_admin" on public.animals
  for all using (public.is_admin()) with check (public.is_admin());
-- animal_diseases
create policy "animal_diseases_select_published_or_admin" on public.animal_diseases
  for select using (is_published or public.is_admin());
create policy "animal_diseases_write_admin" on public.animal_diseases
  for all using (public.is_admin()) with check (public.is_admin());
-- vaccines
create policy "vaccines_select_published_or_admin" on public.vaccines
  for select using (is_published or public.is_admin());
create policy "vaccines_write_admin" on public.vaccines
  for all using (public.is_admin()) with check (public.is_admin());
-- soil / water / orchard / health / publications
create policy "soil_select_published_or_admin" on public.soil_information
  for select using (is_published or public.is_admin());
create policy "soil_write_admin" on public.soil_information
  for all using (public.is_admin()) with check (public.is_admin());
create policy "water_select_published_or_admin" on public.water_information
  for select using (is_published or public.is_admin());
create policy "water_write_admin" on public.water_information
  for all using (public.is_admin()) with check (public.is_admin());
create policy "orchard_select_published_or_admin" on public.orchard_information
  for select using (is_published or public.is_admin());
create policy "orchard_write_admin" on public.orchard_information
  for all using (public.is_admin()) with check (public.is_admin());
create policy "health_select_published_or_admin" on public.health_education
  for select using (is_published or public.is_admin());
create policy "health_write_admin" on public.health_education
  for all using (public.is_admin()) with check (public.is_admin());
create policy "publications_select_published_or_admin" on public.publications
  for select using (is_published or public.is_admin());
create policy "publications_write_admin" on public.publications
  for all using (public.is_admin()) with check (public.is_admin());

-- ---- articles: public published; author sees/edits own drafts; admin all.
--      Publishing (is_published = true) is an admin approval step.
create policy "articles_select_published_own_or_admin" on public.articles
  for select using (is_published or auth.uid() = author_id or public.is_admin());
create policy "articles_insert_author_or_admin" on public.articles
  for insert with check (
    (auth.uid() = author_id and is_published = false) or public.is_admin()
  );
create policy "articles_update_own_draft_or_admin" on public.articles
  for update using ((auth.uid() = author_id and is_published = false) or public.is_admin())
  with check ((auth.uid() = author_id and is_published = false) or public.is_admin());
create policy "articles_delete_own_draft_or_admin" on public.articles
  for delete using ((auth.uid() = author_id and is_published = false) or public.is_admin());

-- ---- vaccination_records: owner only (+ admin)
create policy "vacc_records_select_own_or_admin" on public.vaccination_records
  for select using (auth.uid() = user_id or public.is_admin());
create policy "vacc_records_insert_own" on public.vaccination_records
  for insert with check (auth.uid() = user_id);
create policy "vacc_records_update_own_or_admin" on public.vaccination_records
  for update using (auth.uid() = user_id or public.is_admin())
  with check (auth.uid() = user_id or public.is_admin());
create policy "vacc_records_delete_own_or_admin" on public.vaccination_records
  for delete using (auth.uid() = user_id or public.is_admin());

-- ---- community_reports: owner, same-field approved experts, admin
create policy "reports_select_owner_field_expert_or_admin" on public.community_reports
  for select using (
    auth.uid() = user_id
    or public.is_expert_in_field(field)
    or public.is_admin()
  );
create policy "reports_insert_own" on public.community_reports
  for insert with check (auth.uid() = user_id);
create policy "reports_update_owner_expert_or_admin" on public.community_reports
  for update using (
    auth.uid() = user_id
    or public.is_expert_in_field(field)
    or public.is_admin()
  )
  with check (
    auth.uid() = user_id
    or public.is_expert_in_field(field)
    or public.is_admin()
  );
create policy "reports_delete_owner_or_admin" on public.community_reports
  for delete using (auth.uid() = user_id or public.is_admin());

-- ---- report_attachments: visible to whoever may see the parent report
create policy "attachments_select_via_report" on public.report_attachments
  for select using (
    exists (
      select 1 from public.community_reports r
      where r.id = report_id
        and (r.user_id = auth.uid()
             or public.is_expert_in_field(r.field)
             or public.is_admin())
    )
  );
create policy "attachments_insert_report_owner_or_admin" on public.report_attachments
  for insert with check (
    auth.uid() = uploaded_by
    and exists (
      select 1 from public.community_reports r
      where r.id = report_id and (r.user_id = auth.uid() or public.is_admin())
    )
  );
create policy "attachments_delete_owner_or_admin" on public.report_attachments
  for delete using (auth.uid() = uploaded_by or public.is_admin());

-- ---- expert_responses: report owner, same-field experts, admin read;
--      only an approved expert of that field (as themselves) may answer.
create policy "responses_select_via_report" on public.expert_responses
  for select using (
    exists (
      select 1 from public.community_reports r
      where r.id = report_id
        and (r.user_id = auth.uid()
             or public.is_expert_in_field(r.field)
             or public.is_admin())
    )
  );
create policy "responses_insert_field_expert" on public.expert_responses
  for insert with check (
    exists (
      select 1
      from public.experts e
      join public.community_reports r on r.id = report_id
      where e.id = expert_id
        and e.user_id = auth.uid()
        and e.is_approved
        and e.field = r.field
    )
    or public.is_admin()
  );
create policy "responses_update_own_expert_or_admin" on public.expert_responses
  for update using (
    exists (select 1 from public.experts e
            where e.id = expert_id and e.user_id = auth.uid())
    or public.is_admin()
  )
  with check (
    exists (select 1 from public.experts e
            where e.id = expert_id and e.user_id = auth.uid())
    or public.is_admin()
  );
create policy "responses_delete_admin" on public.expert_responses
  for delete using (public.is_admin());

-- ---- notifications: own rows; created by system/admin/expert-answer flow.
--      (Server-side inserts use the service role and bypass RLS; client
--       inserts are admin-only so users cannot fake notifications.)
create policy "notifications_select_own_or_admin" on public.notifications
  for select using (auth.uid() = user_id or public.is_admin());
create policy "notifications_insert_admin" on public.notifications
  for insert with check (public.is_admin());
create policy "notifications_update_own_or_admin" on public.notifications
  for update using (auth.uid() = user_id or public.is_admin())
  with check (auth.uid() = user_id or public.is_admin());
create policy "notifications_delete_own_or_admin" on public.notifications
  for delete using (auth.uid() = user_id or public.is_admin());

-- ---- bookmarks: owner only (+ admin read for support)
create policy "bookmarks_select_own_or_admin" on public.bookmarks
  for select using (auth.uid() = user_id or public.is_admin());
create policy "bookmarks_insert_own" on public.bookmarks
  for insert with check (auth.uid() = user_id);
create policy "bookmarks_update_own_or_admin" on public.bookmarks
  for update using (auth.uid() = user_id or public.is_admin())
  with check (auth.uid() = user_id or public.is_admin());
create policy "bookmarks_delete_own_or_admin" on public.bookmarks
  for delete using (auth.uid() = user_id or public.is_admin());

-- ---- offline_sync_queue: owner only (+ admin)
create policy "sync_queue_select_own_or_admin" on public.offline_sync_queue
  for select using (auth.uid() = user_id or public.is_admin());
create policy "sync_queue_insert_own" on public.offline_sync_queue
  for insert with check (auth.uid() = user_id);
create policy "sync_queue_update_own_or_admin" on public.offline_sync_queue
  for update using (auth.uid() = user_id or public.is_admin())
  with check (auth.uid() = user_id or public.is_admin());
create policy "sync_queue_delete_own_or_admin" on public.offline_sync_queue
  for delete using (auth.uid() = user_id or public.is_admin());

-- ---- ai_predictions: own rows (+ admin); insert own (or anonymous-less)
create policy "ai_predictions_select_own_or_admin" on public.ai_predictions
  for select using (auth.uid() = user_id or public.is_admin());
create policy "ai_predictions_insert_own" on public.ai_predictions
  for insert with check (auth.uid() = user_id);
create policy "ai_predictions_update_own_or_admin" on public.ai_predictions
  for update using (auth.uid() = user_id or public.is_admin())
  with check (auth.uid() = user_id or public.is_admin());
create policy "ai_predictions_delete_admin" on public.ai_predictions
  for delete using (public.is_admin());

-- ---- admin_audit_logs: admin only, append-only from clients
create policy "audit_select_admin" on public.admin_audit_logs
  for select using (public.is_admin());
create policy "audit_insert_admin" on public.admin_audit_logs
  for insert with check (public.is_admin() and auth.uid() = admin_id);
-- No update/delete policies: audit rows cannot be edited via the API.

-- ============================================================================
-- 11. STORAGE BUCKETS (run once; or create in Dashboard -> Storage)
--   report-attachments : PRIVATE. Owner + same-field experts + admin,
--                        via signed URLs generated after RLS-checked reads.
--   content-images     : PUBLIC read (published content images only).
-- Bucket creation SQL (Supabase storage schema):
-- ----------------------------------------------------------------------------
-- insert into storage.buckets (id, name, public)
-- values ('report-attachments', 'report-attachments', false),
--        ('content-images', 'content-images', true)
-- on conflict (id) do nothing;
-- Then add storage.objects policies mirroring report_attachments rules:
-- users may upload/read objects under a folder named with their user id,
-- e.g. report-attachments/<user_id>/<report_id>/<file>. Keep the bucket
-- private; never make report photos public.
-- ============================================================================

-- ============================================================================
-- 12. ONE-TIME ADMIN BOOTSTRAP (Mohammad does this himself, once)
-- 1. Sign up in the app with his own email (creates auth.users + profile).
-- 2. In SQL Editor, replace the email below with his email and run:
--
-- insert into public.user_roles (user_id, role)
-- select id, 'admin' from public.profiles
-- where id = (select id from auth.users where email = 'REPLACE-WITH-HIS-EMAIL');
--
-- insert into public.user_roles (user_id, role)
-- select id, 'user' from public.profiles
-- where id = (select id from auth.users where email = 'REPLACE-WITH-HIS-EMAIL')
-- on conflict (user_id, role) do nothing;
--
-- After that, all further role grants happen in the admin dashboard.
-- ============================================================================
