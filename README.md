# Mikiyas Efi — Personal Portfolio (Expo React Native + Supabase)

A responsive, production-ready personal portfolio built with **Expo React Native**, **Expo Web**, **Expo Router**, **TypeScript**, **React Native Reanimated**, **Lucide Icons**, and **Supabase** (PostgreSQL, Row Level Security, Storage, and Authentication).

All screens, navigation, animations, and admin tools are implemented cleanly inside a single `app/index.tsx` file as required.

---

## 1. Configure Supabase

1. Create a new project at [supabase.com](https://supabase.com).
2. Open **SQL Editor** in your Supabase Dashboard.
3. Paste and run the entire **`Buildsupabase.sql`** file included in this project root.
   - Creates all 11 tables: `profiles`, `projects`, `project_images`, `skill_categories`, `skills`, `services`, `experience`, `education`, `contact_messages`, `social_links`, and `site_settings` (plus `admin_users` & `is_admin()`).
   - Enables Row Level Security (RLS), `updated_at` triggers, indexes, contact validation RPC (`submit_contact_message`), and Storage buckets (`profile-photos`, `project-images`, `cv-files`).
   - Seeds your initial profile, services, skill categories, and sample projects (including **Meskerem Hotel QR Code Menu & Room Food Ordering System**).
4. Create your Admin user:
   - Go to **Authentication -> Users -> Add User** and create an account with your email (e.g. `mikiyasefi@gmail.com`) and a strong password.
   - Copy your user UUID (or run this in **SQL Editor**):
     ```sql
     insert into public.admin_users (user_id, email)
     select id, email from auth.users where email = 'mikiyasefi@gmail.com'
     on conflict (user_id) do nothing;
     ```
5. Update your Telegram link (optional):
   - Keep `assets/telegram-qr.png` or open **Admin -> Profile & Settings** in the app and enter your actual Telegram profile URL (`https://t.me/yourusername`).

---

## 2. Configure Visual Studio Code & Environment

1. Open this folder in **Visual Studio Code**.
2. Copy `.env.example` to `.env`:
   ```bash
   cp .env.example .env
   ```
3. Fill in your Supabase Project URL and **anon public** key from **Supabase -> Project Settings -> API**:
   ```env
   EXPO_PUBLIC_SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co
   EXPO_PUBLIC_SUPABASE_ANON_KEY=YOUR_ANON_PUBLIC_KEY
   ```
   > Never put your `service_role` key in `.env` or client code.

---

## 3. Install Dependencies & Run

```bash
npm install
npx expo install --check
```

### Run Web Application (Desktop & Mobile Browser)
```bash
npx expo start --web
```

### Run on Android / iOS via Expo Go
```bash
npx expo start
```

### Build Static Web Bundle (for Netlify / Vercel)
```bash
npx expo export --platform web
```
Publish the generated `dist/` folder to Vercel, Netlify, or any static host.
