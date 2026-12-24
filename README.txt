FLOATNOTE WEB HOST UPDATE — v1.6

Target GitHub repository: williamnazarref/FloatNote-Web-Notepad (main branch)
Entry URL: https://williamnazarref.github.io/FloatNote-Web-Notepad/
Private cloud application: https://floatnote-sync-suzuap.willi-fern-2508.chatgpt.site/

GitHub Pages is a static web host. The original site saved notes separately on
each device. The replacement entry page opens one authenticated cloud
workspace on all devices, retaining the original access-code screen inside
that workspace. The browser address changes when the cloud app opens.
FloatNote 1.6 adds Arial, direct JSON backup export/import commands, and
a safe import review with duplicate skipping and optional settings restoration.
Bold text and drag-to-reorder tabs remain available,
with cloud-synced tab ordering and mouse/touch support. Existing notes and
settings are preserved. Window positions and the set of open tabs remain
local to each device.

IMPORTANT: Before updating GitHub, export a note backup from the old app or
use the new Recover notes from the old app option on the same browser/profile.
The recovery page exports both notes and portable preferences without uploading
anything or deleting data. Import the backup into the new app; identical
notes are skipped by default. If you used a separately configured Supabase
account, export its notes from a connected legacy session before retiring
the old page. Different versions are imported as copies, without replacing
existing notes.

To publish manually:
1. Sign in to the existing repository and verify Settings > Pages shows the
   publishing source (the current app is in main at the repository root).
2. Back up the current index.html and floatnote-sw.js via Git history.
3. Replace ONLY the root index.html and floatnote-sw.js with these two files.
   Keep the existing icons and other files. Do not upload any note backup.
4. Commit the update to the configured GitHub Pages publishing branch/folder.
   Wait for the Pages deployment to succeed, then open the entry URL.
5. Select Open FloatNote and sign in to the same ChatGPT account on each device.
   Enter the original access code. Use the synced app's Backup & restore menu
   to import a recovery JSON file if necessary.
6. Install the cloud app on each device for supported offline/PWA use.

No access-code secret, database or personal notes are present in these files.
The public GitHub link grants no access to the private cloud workspace.
Existing local database records are retained; the replacement service worker
only retires old app-shell caches and does not remove browser data.
