-- ============================================================================
-- MIKIYAS EFI — PERSONAL PORTFOLIO
-- Complete Executable Supabase PostgreSQL Schema, RLS, Functions & Storage
-- Run this entire script in the Supabase SQL Editor.
-- ============================================================================

create extension if not exists pgcrypto;

-- ----------------------------------------------------------------------------
-- 1. ADMIN ACCESS REGISTRY & SECURITY HELPER
-- ----------------------------------------------------------------------------
create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  email text unique not null,
  created_at timestamptz not null default now()
);

alter table public.admin_users enable row level security;

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.admin_users au
    where au.user_id = auth.uid()
  );
$$;

drop policy if exists "admins read own admin record" on public.admin_users;
create policy "admins read own admin record"
  on public.admin_users
  for select
  to authenticated
  using (user_id = auth.uid());

-- ----------------------------------------------------------------------------
-- 2. UPDATED_AT TRIGGER FUNCTION
-- ----------------------------------------------------------------------------
create or replace function public.handle_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- ----------------------------------------------------------------------------
-- 3. CORE TABLES (11 REQUIRED PORTFOLIO TABLES)
-- ----------------------------------------------------------------------------

-- 3.1 Profiles
create table if not exists public.profiles (
  id uuid primary key default gen_random_uuid(),
  full_name text not null default 'Mikiyas Efi',
  brand_name text not null default 'Mikiyas',
  role_title text not null default 'Software & Mobile Developer',
  hero_tagline text not null default 'Crafting interactive web, mobile, and full-stack software systems.',
  about_summary text not null default 'I build responsive web applications, cross-platform mobile apps with Expo React Native, and reliable database-backed software architectures.',
  about_vision text not null default 'Focused on clean interfaces, solid engineering, and practical software built for real-world users.',
  interests text[] not null default array['Full-Stack Web Systems', 'Expo React Native Apps', 'Interactive 3D Interfaces', 'PostgreSQL Architecture'],
  availability_text text not null default 'Available for opportunities',
  is_available boolean not null default true,
  photo_url text,
  cv_url text,
  location text default 'Ethiopia',
  email text not null default 'mikiyasefi@gmail.com',
  phone text not null default '0956497023',
  whatsapp_url text not null default 'https://wa.me/251942406512?s=t',
  telegram_url text default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 3.2 Projects
create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  slug text unique,
  short_description text,
  description text,
  category text not null default 'Full-Stack',
  status text not null default 'In Development',
  tech text[] not null default '{}',
  features text[] not null default '{}',
  image_url text,
  link text,
  github_url text,
  is_featured boolean not null default false,
  is_published boolean not null default true,
  sort_order int not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 3.3 Project Images (Gallery)
create table if not exists public.project_images (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  image_url text not null,
  caption text,
  sort_order int not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 3.4 Skill Categories
create table if not exists public.skill_categories (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  slug text unique,
  description text,
  icon_name text default 'Code2',
  sort_order int not null default 0,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 3.5 Skills
create table if not exists public.skills (
  id uuid primary key default gen_random_uuid(),
  category_id uuid not null references public.skill_categories(id) on delete cascade,
  name text not null,
  proficiency int not null default 80 check (proficiency >= 0 and proficiency <= 100),
  focus_note text,
  sort_order int not null default 0,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 3.6 Services
create table if not exists public.services (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null,
  deliverables text[] not null default '{}',
  icon_name text default 'Layers',
  sort_order int not null default 0,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 3.7 Experience (Owner-managed; no fabricated employers seeded)
create table if not exists public.experience (
  id uuid primary key default gen_random_uuid(),
  role_title text not null,
  organization text not null,
  period_label text not null,
  location text,
  summary text,
  highlights text[] not null default '{}',
  sort_order int not null default 0,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 3.8 Education (Owner-managed; no fabricated degrees seeded)
create table if not exists public.education (
  id uuid primary key default gen_random_uuid(),
  program_title text not null,
  institution text not null,
  period_label text not null,
  details text,
  sort_order int not null default 0,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 3.9 Contact Messages (Public insert with validation, admin-only read/update/delete)
create table if not exists public.contact_messages (
  id uuid primary key default gen_random_uuid(),
  sender_name text not null check (char_length(trim(sender_name)) >= 2 and char_length(sender_name) <= 120),
  sender_email text not null check (sender_email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
  subject text not null check (char_length(trim(subject)) >= 2 and char_length(subject) <= 180),
  message text not null check (char_length(trim(message)) >= 10 and char_length(message) <= 5000),
  is_read boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 3.10 Social Links
create table if not exists public.social_links (
  id uuid primary key default gen_random_uuid(),
  platform text not null,
  label text not null,
  url text not null,
  icon_name text default 'Globe',
  sort_order int not null default 0,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 3.11 Site Settings
create table if not exists public.site_settings (
  id uuid primary key default gen_random_uuid(),
  setting_key text not null unique,
  setting_value jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 4. INDEXES
-- ----------------------------------------------------------------------------
create index if not exists idx_projects_published_sort on public.projects (is_published, sort_order, created_at desc);
create index if not exists idx_projects_category on public.projects (category);
create index if not exists idx_projects_featured on public.projects (is_featured);
create index if not exists idx_project_images_project on public.project_images (project_id, sort_order);
create index if not exists idx_skill_categories_sort on public.skill_categories (sort_order);
create index if not exists idx_skills_category_sort on public.skills (category_id, sort_order);
create index if not exists idx_services_sort on public.services (sort_order);
create index if not exists idx_experience_sort on public.experience (sort_order);
create index if not exists idx_education_sort on public.education (sort_order);
create index if not exists idx_contact_messages_read_created on public.contact_messages (is_read, created_at desc);
create index if not exists idx_social_links_sort on public.social_links (sort_order);

-- ----------------------------------------------------------------------------
-- 5. UPDATED_AT TRIGGERS
-- ----------------------------------------------------------------------------
do $$
declare
  tbl text;
  tables text[] := array[
    'profiles', 'projects', 'project_images', 'skill_categories', 'skills',
    'services', 'experience', 'education', 'contact_messages', 'social_links', 'site_settings'
  ];
begin
  foreach tbl in array tables loop
    execute format('drop trigger if exists trg_%I_updated_at on public.%I;', tbl, tbl);
    execute format(
      'create trigger trg_%I_updated_at before update on public.%I for each row execute function public.handle_updated_at();',
      tbl, tbl
    );
  end loop;
end $$;

-- ----------------------------------------------------------------------------
-- 6. CONTACT SUBMISSION VALIDATION RPC
-- ----------------------------------------------------------------------------
create or replace function public.submit_contact_message(
  p_name text,
  p_email text,
  p_subject text,
  p_message text
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_id uuid;
begin
  if p_name is null or char_length(trim(p_name)) < 2 then
    raise exception 'Please enter your name (at least 2 characters).';
  end if;
  if p_email is null or p_email !~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$' then
    raise exception 'Please enter a valid email address.';
  end if;
  if p_subject is null or char_length(trim(p_subject)) < 2 then
    raise exception 'Please enter a subject (at least 2 characters).';
  end if;
  if p_message is null or char_length(trim(p_message)) < 10 then
    raise exception 'Please enter a message of at least 10 characters.';
  end if;

  insert into public.contact_messages (sender_name, sender_email, subject, message)
  values (trim(p_name), lower(trim(p_email)), trim(p_subject), trim(p_message))
  returning id into v_id;

  return v_id;
end;
$$;

grant execute on function public.submit_contact_message(text, text, text, text) to anon, authenticated;

-- ----------------------------------------------------------------------------
-- 7. ROW LEVEL SECURITY (RLS) POLICIES
-- ----------------------------------------------------------------------------
alter table public.profiles enable row level security;
alter table public.projects enable row level security;
alter table public.project_images enable row level security;
alter table public.skill_categories enable row level security;
alter table public.skills enable row level security;
alter table public.services enable row level security;
alter table public.experience enable row level security;
alter table public.education enable row level security;
alter table public.contact_messages enable row level security;
alter table public.social_links enable row level security;
alter table public.site_settings enable row level security;

-- Profiles: public read, admin write
drop policy if exists "public read profiles" on public.profiles;
create policy "public read profiles" on public.profiles for select to anon, authenticated using (true);
drop policy if exists "admin manage profiles" on public.profiles;
create policy "admin manage profiles" on public.profiles for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- Projects: public read published, admin full access
drop policy if exists "public read published projects" on public.projects;
create policy "public read published projects" on public.projects for select to anon, authenticated using (is_published = true or public.is_admin());
drop policy if exists "admin manage projects" on public.projects;
create policy "admin manage projects" on public.projects for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- Project Images: public read images of published projects, admin full access
drop policy if exists "public read project images" on public.project_images;
create policy "public read project images" on public.project_images for select to anon, authenticated
  using (exists (select 1 from public.projects p where p.id = project_id and (p.is_published = true or public.is_admin())));
drop policy if exists "admin manage project images" on public.project_images;
create policy "admin manage project images" on public.project_images for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- Skill Categories
drop policy if exists "public read skill categories" on public.skill_categories;
create policy "public read skill categories" on public.skill_categories for select to anon, authenticated using (is_published = true or public.is_admin());
drop policy if exists "admin manage skill categories" on public.skill_categories;
create policy "admin manage skill categories" on public.skill_categories for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- Skills
drop policy if exists "public read skills" on public.skills;
create policy "public read skills" on public.skills for select to anon, authenticated using (is_published = true or public.is_admin());
drop policy if exists "admin manage skills" on public.skills;
create policy "admin manage skills" on public.skills for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- Services
drop policy if exists "public read services" on public.services;
create policy "public read services" on public.services for select to anon, authenticated using (is_published = true or public.is_admin());
drop policy if exists "admin manage services" on public.services;
create policy "admin manage services" on public.services for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- Experience
drop policy if exists "public read experience" on public.experience;
create policy "public read experience" on public.experience for select to anon, authenticated using (is_published = true or public.is_admin());
drop policy if exists "admin manage experience" on public.experience;
create policy "admin manage experience" on public.experience for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- Education
drop policy if exists "public read education" on public.education;
create policy "public read education" on public.education for select to anon, authenticated using (is_published = true or public.is_admin());
drop policy if exists "admin manage education" on public.education;
create policy "admin manage education" on public.education for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- Contact Messages: public insert only, admin read/update/delete
drop policy if exists "public submit contact message" on public.contact_messages;
create policy "public submit contact message" on public.contact_messages for insert to anon, authenticated with check (true);
drop policy if exists "admin manage contact messages" on public.contact_messages;
create policy "admin manage contact messages" on public.contact_messages for select to authenticated using (public.is_admin());
drop policy if exists "admin update contact messages" on public.contact_messages;
create policy "admin update contact messages" on public.contact_messages for update to authenticated using (public.is_admin()) with check (public.is_admin());
drop policy if exists "admin delete contact messages" on public.contact_messages;
create policy "admin delete contact messages" on public.contact_messages for delete to authenticated using (public.is_admin());

-- Social Links
drop policy if exists "public read social links" on public.social_links;
create policy "public read social links" on public.social_links for select to anon, authenticated using (is_published = true or public.is_admin());
drop policy if exists "admin manage social links" on public.social_links;
create policy "admin manage social links" on public.social_links for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- Site Settings
drop policy if exists "public read site settings" on public.site_settings;
create policy "public read site settings" on public.site_settings for select to anon, authenticated using (true);
drop policy if exists "admin manage site settings" on public.site_settings;
create policy "admin manage site settings" on public.site_settings for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- ----------------------------------------------------------------------------
-- 8. SUPABASE STORAGE BUCKETS & POLICIES
-- ----------------------------------------------------------------------------
insert into storage.buckets (id, name, public)
values
  ('profile-photos', 'profile-photos', true),
  ('project-images', 'project-images', true),
  ('cv-files', 'cv-files', true)
on conflict (id) do nothing;

drop policy if exists "public read portfolio storage" on storage.objects;
create policy "public read portfolio storage"
  on storage.objects for select to anon, authenticated
  using (bucket_id in ('profile-photos', 'project-images', 'cv-files'));

drop policy if exists "admin upload portfolio storage" on storage.objects;
create policy "admin upload portfolio storage"
  on storage.objects for insert to authenticated
  with check (bucket_id in ('profile-photos', 'project-images', 'cv-files') and public.is_admin());

drop policy if exists "admin update portfolio storage" on storage.objects;
create policy "admin update portfolio storage"
  on storage.objects for update to authenticated
  using (bucket_id in ('profile-photos', 'project-images', 'cv-files') and public.is_admin())
  with check (bucket_id in ('profile-photos', 'project-images', 'cv-files') and public.is_admin());

drop policy if exists "admin delete portfolio storage" on storage.objects;
create policy "admin delete portfolio storage"
  on storage.objects for delete to authenticated
  using (bucket_id in ('profile-photos', 'project-images', 'cv-files') and public.is_admin());

-- ----------------------------------------------------------------------------
-- 9. SEED DATA (SAFE, EDITABLE, ACCURATE)
-- ----------------------------------------------------------------------------
insert into public.profiles (
  full_name, brand_name, role_title, hero_tagline, about_summary, about_vision,
  availability_text, is_available, email, phone, whatsapp_url, telegram_url
)
select
  'Mikiyas Efi',
  'Mikiyas',
  'Full-Stack & Mobile Developer',
  'A creator driven by crafting striking and unforgettable digital products.',
  'I am Mikiyas Efi, a software developer focused on interactive web interfaces, Expo React Native mobile applications, and PostgreSQL-powered full-stack systems.',
  'My focus is building clean, responsive, and resilient digital tools that solve practical everyday workflows for businesses and teams.',
  'Available for opportunities',
  true,
  'mikiyasefi@gmail.com',
  '0956497023',
  'https://wa.me/251942406512?s=t',
  ''
where not exists (select 1 from public.profiles);

insert into public.projects (
  title, slug, short_description, description, category, status, tech, features, is_featured, is_published, sort_order
)
values
(
  'Meskerem Hotel QR Code Menu & Room Food Ordering System',
  'meskerem-hotel-qr-ordering',
  'A hotel ordering and digital menu platform with customer ordering, kitchen management, and hotel management functionality.',
  'Meskerem Hotel QR Code Menu & Room Food Ordering System is a hospitality ordering and digital menu platform built to streamline guest food ordering from rooms or dining tables, route orders cleanly to kitchen staff, and give hotel managers clear oversight of menu items, room orders, and operational queues.',
  'Full-Stack',
  'In Development',
  array['React Native', 'TypeScript', 'Supabase', 'PostgreSQL', 'QR Code'],
  array[
    'Scannable room and table QR code digital menu browsing',
    'Customer room food ordering flow with order notes and item quantities',
    'Kitchen management board for order preparation status updates',
    'Hotel management controls for menu categories, dishes, and room tracking'
  ],
  true,
  true,
  1
),
(
  '3D Motion Creator Showcase (Sample)',
  '3d-motion-creator-showcase',
  'Interactive dark-mode 3D landing experience with magnetic portrait framing and scroll-linked showcase marquees.',
  'A customizable portfolio showcase template combining high-contrast display typography, mouse-reactive magnetic framing, dual-row infinite marquee streams, and dynamic database content.',
  'Web / 3D UI',
  'Sample Template',
  array['React', 'TypeScript', 'Motion', 'Tailwind CSS'],
  array[
    'Magnetic cursor-tracking portrait frame',
    'Scroll-linked dual-row horizontal showcase marquee',
    'Responsive mobile and desktop navigation'
  ],
  true,
  true,
  2
),
(
  'Mobile Order & Dispatch Tracker (Sample)',
  'mobile-order-dispatch-tracker',
  'Cross-platform Expo mobile interface sample for tracking active fulfillment queues and status updates.',
  'An editable sample project demonstrating real-time status filtering, offline-tolerant list views, and clean touch-first navigation built with Expo and Supabase.',
  'Mobile App',
  'Sample Template',
  array['Expo', 'React Native', 'TypeScript', 'Supabase'],
  array[
    'Real-time order state transitions',
    'Touch-friendly mobile navigation and detail sheets',
    'PostgreSQL row-level security integration'
  ],
  false,
  true,
  3
)
on conflict (slug) do nothing;

insert into public.skill_categories (name, slug, description, icon_name, sort_order)
values
  ('Frontend Development', 'frontend-development', 'Responsive web interfaces, component architecture, and motion.', 'Layout', 1),
  ('Backend Development', 'backend-development', 'APIs, authentication flows, and server business logic.', 'Server', 2),
  ('Mobile Application Development', 'mobile-application-development', 'Cross-platform iOS, Android, and Web apps using Expo.', 'Smartphone', 3),
  ('Database Management', 'database-management', 'Relational modeling, RLS policies, and storage architecture.', 'Database', 4),
  ('Programming Languages', 'programming-languages', 'Core languages used across frontend, mobile, and SQL.', 'Code2', 5),
  ('Development Tools', 'development-tools', 'Version control, bundlers, and developer workflows.', 'Wrench', 6),
  ('UI/UX Design', 'ui-ux-design', 'Visual hierarchy, responsive grids, and interactive prototypes.', 'Palette', 7)
on conflict (slug) do nothing;

-- Seed editable skills linked to categories
with cats as (select id, slug from public.skill_categories)
insert into public.skills (category_id, name, proficiency, focus_note, sort_order)
select c.id, s.name, s.proficiency, s.note, s.ord
from cats c
join (values
  ('frontend-development', 'React & TypeScript', 90, 'Component systems & SPA architecture', 1),
  ('frontend-development', 'Tailwind CSS & Motion', 88, 'Responsive styling & fluid transitions', 2),
  ('backend-development', 'Supabase Edge & Postgres RPC', 85, 'Auth, RLS policies & database functions', 1),
  ('backend-development', 'Node.js & Express', 82, 'REST endpoints & server integration', 2),
  ('mobile-application-development', 'Expo & React Native', 90, 'Universal iOS, Android & Expo Web apps', 1),
  ('mobile-application-development', 'Expo Router & Reanimated', 84, 'Navigation & 60fps native animations', 2),
  ('database-management', 'PostgreSQL & Supabase', 86, 'Schemas, triggers, indexes & buckets', 1),
  ('programming-languages', 'TypeScript / JavaScript', 90, 'Strict typed full-stack development', 1),
  ('programming-languages', 'SQL (PostgreSQL)', 84, 'Schema design & security policies', 2),
  ('development-tools', 'Git, VS Code & Expo CLI', 88, 'Modern build & deployment pipelines', 1),
  ('ui-ux-design', 'Responsive UI Systems', 86, 'Desktop & mobile-first layout design', 1)
) as s(slug, name, proficiency, note, ord) on c.slug = s.slug
where not exists (select 1 from public.skills);

insert into public.services (title, description, deliverables, icon_name, sort_order)
select v.title, v.description, v.deliverables, v.icon_name, v.sort_order
from (values
  ('Website Development', 'Custom high-contrast web applications engineered with React, TypeScript, and modern deployment pipelines.', array['Landing & portfolio websites', 'Interactive motion & 3D framing', 'SEO & fast loading optimization'], 'Globe', 1),
  ('Responsive Website Design', 'Pixel-accurate layouts adapting seamlessly across 1440px monitors, tablets, and 390px smartphones.', array['Mobile-first grid systems', 'Touch-friendly navigation', 'Accessible contrast & typography'], 'MonitorSmartphone', 2),
  ('Mobile Application Development', 'Cross-platform mobile apps built from a single Expo React Native codebase for iOS, Android, and Web.', array['Expo Router navigation', 'Reanimated micro-interactions', 'Native device capabilities'], 'Smartphone', 3),
  ('Database Integration', 'Structured Supabase PostgreSQL schemas, triggers, storage buckets, and strict Row Level Security.', array['Normalized UUID schemas', 'RLS authorization policies', 'File & media storage buckets'], 'Database', 4),
  ('Backend Development', 'Reliable API endpoints, form validation, admin authentication, and automated data workflows.', array['Supabase Auth & admin guards', 'Validated contact & order APIs', 'Role-based data protection'], 'Server', 5),
  ('UI/UX Implementation', 'Turning design specifications and brand assets into polished, responsive, interactive interfaces.', array['Design-to-code fidelity', 'Interactive modals & filters', 'Consistent component tokens'], 'Sparkles', 6)
) as v(title, description, deliverables, icon_name, sort_order)
where not exists (select 1 from public.services);

insert into public.social_links (platform, label, url, icon_name, sort_order)
select v.platform, v.label, v.url, v.icon_name, v.sort_order
from (values
  ('Email', 'mikiyasefi@gmail.com', 'mailto:mikiyasefi@gmail.com', 'Mail', 1),
  ('Phone', '0956497023', 'tel:0956497023', 'Phone', 2),
  ('WhatsApp', 'WhatsApp Chat', 'https://wa.me/251942406512?s=t', 'MessageCircle', 3)
) as v(platform, label, url, icon_name, sort_order)
where not exists (select 1 from public.social_links);

insert into public.site_settings (setting_key, setting_value)
values
  ('telegram', '{"url": "", "instructions": "Set your actual Telegram profile URL (e.g. https://t.me/yourusername) in Admin Dashboard -> Site Settings."}'::jsonb),
  ('theme', '{"accent": "#FF9A2E", "background": "#0C0C0C"}'::jsonb)
on conflict (setting_key) do nothing;

-- ============================================================================
-- IMPORTANT FINAL ADMIN SETUP STEP (Run after creating your Auth user):
-- 1. In Supabase Dashboard -> Authentication -> Users, create your admin user
--    (e.g. mikiyasefi@gmail.com).
-- 2. Run the following query with your Auth user's UUID and email:
--
--    insert into public.admin_users (user_id, email)
--    select id, email from auth.users where email = 'mikiyasefi@gmail.com'
--    on conflict (user_id) do nothing;
-- ============================================================================
