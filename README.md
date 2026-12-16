# krysstal-work-tracker-app

Krysstal Work Tracker: a task manager for KRYSSTAL work. It has a dashboard, a task table, a monthly calendar, a Kanban board, a daily planner, reports, categories and backup tools. All dates and times are in IST (Asia/Kolkata).

The app is one file, `index.html`, with no build step. `supabase/schema.sql` sets up the team database.

## Where tasks are saved

| Where the app runs | Where tasks are saved | Who sees them |
|---|---|---|
| Vercel, with the Supabase key set (see below) | The Supabase team database | Everyone on the team, on any device, live |
| Vercel, without the Supabase key | This browser only | Only that browser on that device |
| As a Claude artifact | Your Claude account | Only you, on any device where you're signed in |

## Team set-up (one time)

1. **Create the tables.** In Supabase, open the project, then **SQL Editor → New query**. Paste the whole of `supabase/schema.sql` and click **Run**.
2. **Allow sign-in from the website.** In Supabase, open **Authentication → URL Configuration**:
   - set **Site URL** to `https://krysstal-work-tracker.vercel.app`
   - under **Redirect URLs**, add `https://krysstal-work-tracker.vercel.app/**`
3. **Add the public key to the app.** In Supabase, open **Project Settings → API Keys** and copy the **publishable** key (older projects call it the **anon public** key). Never use the **secret** or **service_role** key here. In `index.html`, find this line and paste the key between the quotes:
   ```js
   const SB={url:'https://huploksydporglzsybon.supabase.co',key:''};
   ```
   The publishable key is meant to be public. The database rules in `schema.sql` decide who can read and write.
4. **Deploy** (see below), open the site and sign in with your email. **The first person to sign in becomes the admin.** Do this yourself before sharing the link.
5. **Add your team.** Go to **Backup & data → Team members** and add each colleague's email. They can then sign in with that email.

Good to know:
- Supabase's built-in email service only sends a few sign-in emails per hour. For a bigger team, set up custom SMTP under **Authentication → Emails** in Supabase.
- Free Supabase projects pause after about a week with no activity. Open the Supabase dashboard to resume one.
- Tasks saved earlier in a browser (before team sync) show an **Upload to team list** banner after sign-in.

## Deploy on Vercel

The project is `krysstal-work-tracker` on Vercel. To deploy automatically on every push:

1. Install the Vercel GitHub App (https://github.com/apps/vercel) on the `teamdigitalmarketersperth` organisation, with access to this repository.
2. In Vercel, open the project, then **Settings → Git → Connect Git Repository**, and pick this repository. The production branch is `main`.

Every push to `main` then updates https://krysstal-work-tracker.vercel.app.

## Run it locally

```bash
npx serve .
```
