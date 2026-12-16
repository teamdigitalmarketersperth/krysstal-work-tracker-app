# krysstal-work-tracker-app

Krysstal Work Tracker: a single-page task manager for KRYSSTAL work. It has a dashboard, a task table, a monthly calendar, a Kanban board, a daily planner, reports, categories and backup tools. All dates and times are in IST (Asia/Kolkata).

The whole app is one file, `index.html`. It loads React and htm from public CDNs, so there's no build step and nothing to install.

## Deploy on Vercel

1. In Vercel, click **Add New → Project**.
2. Import `teamdigitalmarketersperth/krysstal-work-tracker-app`. If it isn't listed, choose **Adjust GitHub App Permissions** and give Vercel access to this repository.
3. Leave **Framework Preset** as **Other**. Leave the build command and output directory empty.
4. Click **Deploy**.

Every push to `main` deploys again automatically.

## Where tasks are saved

- **On Vercel or any normal website:** tasks are saved in the browser on that device (localStorage). They don't sync between devices, and clearing browser data erases them. Use **Backup & data → Export JSON** regularly, and **Import JSON** to restore a backup or move tasks to another device.
- **As a Claude artifact:** tasks are saved privately to your Claude account and sync wherever you're signed in.

## Run it locally

Open `index.html` in a browser, or serve the folder:

```bash
npx serve .
```
