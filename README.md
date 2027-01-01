# HER ERA — PWA project foundation

HER ERA is an installable Progressive Web App and an official product of Life With Opulence.

## Included
- Responsive React + TypeScript application.
- PWA manifest and service-worker configuration.
- Supabase email/password authentication.
- Initial cloud database schema for profiles, goals, habits, check-ins, journal entries, learning progress and transactions.
- Row Level Security policies to keep each user's records private.
- A first cloud-backed feature: create and list personal goals.

## Not yet complete
This is the foundation, not the finished product. It is not deployed. Full onboarding, routines, calendar, wellness, learning content, journaling UI, finance tools, notifications, subscriptions and full QA remain on the build roadmap.

## Setup
1. Install Node.js 20+.
2. Create a Supabase project.
3. Run `supabase/schema.sql` in the Supabase SQL Editor.
4. Copy `.env.example` to `.env` and add the Supabase Project URL and public anon/publishable key.
5. Run `npm install`, then `npm run dev`.
6. Open the local URL Vite prints.

Never place the Supabase `service_role` secret in browser code. Use only the public anon/publishable key; Row Level Security protects user records.

## Deployment
Push this folder to a private GitHub repository, import it into Vercel or Netlify, add the two `VITE_SUPABASE_*` environment variables and deploy. Production PWA installation requires HTTPS.

On iPhone, open the site in Safari, tap Share, then Add to Home Screen. On Android, use the browser's Install app or Add to Home Screen option where available.

## Next milestone
Build and persist the full onboarding profile, then complete My Life (goals, habits, routines and planning) before the Learn, My Growth, Wellness, Money and Premium modules.
