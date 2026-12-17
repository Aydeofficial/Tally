# Tally: a to-do list web app with user accounts

Tally lets people sign up, keep multiple lists, and tick items off. Everything is stored on the server, so lists follow the user to any browser or device.

**Live URL:** _add after deploying_
**Test account:** `judge@example.com` / _add the password you chose_ (two lists, a mix of done and open items, one overdue item)

## What was built

**Required features**
- Authentication: sign up, log in, log out, session that survives refresh, signed-out visitors only ever see the login page, clear errors for wrong credentials, duplicate accounts and empty fields.
- Lists: create, rename, delete (with a confirmation dialog). Each user sees only their own lists.
- Items: add, edit, mark done and undone (struck through and moved to the bottom), delete. Each list shows its open count.
- Data: stored in Postgres. Another user can never read or change your data, even by editing URLs or API requests, because row-level security is enforced in the database.

**Stretch goals**
- Due dates, with overdue items highlighted
- Drag-and-drop reordering
- Filter by All / Open / Done, plus "Clear completed"
- Dark mode (follows the system setting, with a manual toggle)
- Accessibility: real buttons, visible focus, labelled controls, checkbox roles, live announcements, reduced-motion support

## Stack and hosting

| Part | Choice |
| --- | --- |
| Frontend | Plain HTML, CSS and JavaScript (no build step) |
| Auth and database | Supabase (Auth + Postgres with row-level security) |
| Hosting | Vercel or Netlify (static site, HTTPS by default) |

Passwords are hashed by Supabase Auth and never stored in plain text. The only key in the repository is the public anon key; the `service_role` key is never used.

## Run it locally

1. Create a free project at [supabase.com](https://supabase.com).
2. In the SQL Editor, run `supabase/schema.sql`.
3. In **Authentication > Providers > Email**, turn off **Confirm email** so sign-up works instantly.
4. In **Project Settings > API**, copy the Project URL and the anon public key into `config.js`.
5. Serve the folder: `npx serve .` (or `python3 -m http.server 8000`) and open the printed address.

## Deploy

1. Push this folder to GitHub.
2. Import the repo in Vercel or Netlify. No build command, publish directory is the root.
3. In Supabase, **Authentication > URL Configuration**, set the Site URL to your live address.

## Create the judges' test account

1. Open the live app and sign up with `judge@example.com` and a password.
2. Edit the email at the top of `supabase/seed.sql` if you used a different one, then run it in the SQL Editor.
3. Log in as that user and confirm you see two lists with done and open items.

## Known issues

- Password reset by email and list sharing are not included.
- Drag-and-drop works with a mouse or touch-capable browser; keyboard users can still add, edit, tick and delete items.
- With "Confirm email" turned on, new users must confirm by email before logging in.

## Demo video script (about 2:30)

1. **0:00** Open the live URL. Show the login page, then submit it empty to show the error.
2. **0:20** Sign up with a new account and show the duplicate-account error by signing up again.
3. **0:45** Create a list, add three items (one with a due date in the past), tick one, edit one, delete one.
4. **1:15** Rename the list, create a second list, and show the open counts changing.
5. **1:40** Use the filters, drag an item to reorder it, and click "Clear completed".
6. **2:00** Toggle dark mode, then show the app on a phone-sized window.
7. **2:15** Refresh to show the session persists, log out, then try opening the app signed out.
8. **2:30** Log in as `judge@example.com` in a second browser to show the same data.
