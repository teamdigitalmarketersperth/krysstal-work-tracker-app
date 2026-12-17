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
2. **Add the public key to the app.** In Supabase, open **Project Settings → API Keys** and copy the **publishable** key (older projects call it the **anon public** key). Never use the **secret** or **service_role** key here. In `index.html`, find this line and paste the key between the quotes:
   ```js
   const SB={url:'https://huploksydporglzsybon.supabase.co',key:''};
   ```
   The publishable key is meant to be public. The database rules in `schema.sql` decide who can read and write.
3. **Deploy** (see below) and share the link. There is no sign-in: the dashboard opens straight away.

**Anyone with the link can see, change and delete every task.** The public key in the page can also be used to edit the data directly, and changes are not tied to a person. Export backups regularly from **Backup & data**.

Good to know:
- Free Supabase projects pause after about a week with no activity. Open the Supabase dashboard to resume one.
- Tasks saved earlier in a browser (before team sync) show an **Upload to team list** banner when the site opens.

## Deploy on Vercel

The project is `krysstal-work-tracker` on Vercel. To deploy automatically on every push:

1. Install the Vercel GitHub App (https://github.com/apps/vercel) on the `teamdigitalmarketersperth` organisation, with access to this repository.
2. In Vercel, open the project, then **Settings → Git → Connect Git Repository**, and pick this repository. The production branch is `main`.

Every push to `main` then updates https://krysstal-work-tracker.vercel.app.

## Run it locally

```bash
npx serve .
```
