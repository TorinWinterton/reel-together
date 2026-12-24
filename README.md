# Reel Together

A mobile friendly family movie night picker. The home page is `index.html`.

## GitHub Pages

This folder can be used as the repository root. In GitHub, open **Settings → Pages**, choose **Deploy from a branch**, then select `main` and `/ (root)`. The site will be available at `https://<account>.github.io/<repository>/` after the first publish.

## Shared rooms (Supabase)

The app is connected to the Reel Together Supabase project using its browser-safe publishable key. Shared room tables and RPC functions are in [`supabase/setup.sql`](supabase/setup.sql); they have been applied to the project. Never put a Supabase secret or `service_role` key in this public repository.

Room codes are six-character invites. People with a room code can read that room's nicknames and preferences and submit votes. The host token stays in the host browser and is required to change streaming services. Updates appear on other phones within about three seconds. Use nicknames rather than private information.

The service availability labels are sample data and are not checked against current catalogs or region.
