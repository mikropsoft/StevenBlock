# 🛡️ StevenBlock v3.0

v3.0 makes downloads work on every network, lets you take a break from blocking without forgetting to come back, and protects the parts of Android that must never be blocked. Your lists, rules and settings are carried over automatically.

## 🚀 Highlights

- 🌐 **Downloads through Android's own network stack** — the network's DNS servers, TLS 1.3 and the system certificate store, with compressed transfers on every device.
- ⏸️ **Pause** — for 5 minutes, 15 minutes or an hour. Blocking turns back on by itself, even across a reboot.
- 🔔 **Notifications** — optional, for automatic updates, held updates, ended pauses and conflicts found after a reboot.
- 💾 **Backup and restore** — your main list, add-ons, own lists, rules and settings as plain text.
- 🛡️ **Essential domains guard** — connectivity checks, push notifications, Play services, time sync and your list servers are never blocked.
- 🧯 **Unusual updates are held back** — a list that suddenly shrinks or grows keeps its previous version until you confirm the new one.
- 🧩 **One-tap conflict fix** — turn off a module that also replaces the hosts file.

## 🌐 Downloads

- 📦 A tiny bundled helper (`bin/fetch.dex`, started with `app_process`) downloads every list through Android's own network stack: the network's DNS servers like any app, TLS 1.3 on Android 10 and newer, the system certificate store and gzip compression.
- 🔁 `curl` and BusyBox `wget` stay as fallbacks, in that order. **🩺 Health Check** and the installer show which downloader is in use.
- 🧭 Download errors are told apart: a failed DNS lookup, a failed secure connection and a missing connection each have their own message. A failed secure connection isn't retried, because retrying can't fix it.
- 🔒 On devices where only BusyBox `wget` works, hBlock — whose server only accepts TLS 1.3 — is marked **🔒 Needs TLS 1.3** and can't be selected, instead of failing on every attempt.
- 🧰 The helper's source is in `src/` and `src/build.sh` rebuilds `bin/fetch.dex` byte for byte. The source isn't copied to the device.
- 🧠 With the built-in downloader, list details are refreshed with fewer parallel requests to keep memory use low.

## ⏸️ Pause

- ⏱️ The Disable dialog offers **5 min**, **15 min** and **1 hour**. While paused, the badge, the banner and the module description show when blocking turns back on, and **▶️ Resume now** ends the pause early.
- 🔁 A pause survives a reboot: if it ran out while the device was off, blocking is back on at the next boot.
- ⚡ Pausing needs live apply, so a pause never waits for a reboot to start.
- 🧽 Choosing **Disable** while paused turns the pause into a normal stop.

## 🔔 Notifications

- 🔕 Off by default. Turning them on sends a test notification.
- 📬 You're notified when an automatic update installed something, was held back or failed (once, not every hour), when a pause ends, when the first download keeps failing, and when another module overrides StevenBlock after a reboot.
- 📮 Notifications are posted with Android's own `cmd notification` command. Apart from one check about a minute after each boot, nothing runs in the background for them.

## 💾 Backup and restore

- 📤 **Export backup** in **⚙️ Settings** shows your main list, add-ons, own lists, domain rules and settings as plain text.
- 📥 **Restore backup** previews what the text contains, then applies the settings, adds missing own lists, replaces or extends your rules and switches to the main list and add-ons of the backup — downloading only what's missing.
- 🔗 Own lists are matched by address, so a backup also restores correctly on a device where they got a different ID.

## 🛡️ Safety

- 🛡️ Android's connectivity checks, push notifications (FCM), Play services, time sync and the servers your lists are downloaded from are left out of the hosts file, whatever a list contains. Your own Block rule still wins. **🔍 Check this domain** explains when a domain is kept reachable this way, and **🩺 Health Check** verifies it.
- 🧯 During an update, a list that shrinks below half or grows to more than three times its size, by at least 10,000 entries, is held back and keeps its previous version. **⬇️ Install anyway** installs it after you've checked. Small lists are never held for normal growth.

## 🧩 Conflicting modules

- ⚠️ When another module overrides the hosts file, the banner offers **🧩 Fix it**. After a confirmation StevenBlock turns that module off and takes over — right away when live apply works, otherwise after a reboot.

## 🐛 Fixed

- 🌐 On networks that block public DNS servers, such as many company Wi-Fi networks, every download failed with “bad address”, because BusyBox `wget` didn't use the network's DNS servers. Downloads now use Android's resolver. Reported on GitHub.
- 🔒 hBlock couldn't be downloaded without `curl`: its server only accepts TLS 1.3, and BusyBox's TLS client stops at TLS 1.2. Reported on GitHub.
- 🧨 Stopping the WebUI server, and removing the module, could send a stop signal to an unrelated process that had reused a recorded process ID. Process IDs are now checked before anything is stopped.
- 🔤 Custom list names lost non-English letters: in the browser WebUI a name like “Türkçe liste” was replaced by the list's domain, and in the root manager WebUI those letters were dropped. Names now keep every letter, up to 40 characters.
- 🔏 The bug report said it contained nothing personal, yet included your Private DNS address, which can carry a personal profile ID. The address is now shortened, and the report points out that its log part can include domains from your rules.
- ✏️ The keyword lookup said “1 blocked domain contain” instead of “contains”.

## 🔁 Changed

- 🧹 The copy of the original hosts file that was never used (`backup/hosts.original`) is no longer made, and an old one is removed.
- 📄 The README no longer prints estimated entry counts, which went out of date quickly. The WebUI shows the current counts.
- 🔴 A disabled blocker now shows **Off** in the overview. **Paused** means a real pause.

## 💻 Command line

- ➕ New commands: `pause <minutes>`, `resume`, `set notify <0|1>`, `conflict-disable <module>`, `backup` and `restore <list> <id,id,…>`.
- 🧯 `update force` also installs updates that were held back. `source-add <url> [name] register` saves a custom list without downloading it.
- 🧾 New JSON fields: `notify`, `paused` and `conflictModules` in `status`, `notify` in `settings`, `tls13` and `usable` for each main list in `lists`, and `held` in task progress. All existing fields are unchanged.

## ⬆️ Upgrading

- ♻️ Everything is kept: main list, add-ons, custom lists, domain rules and settings. Nothing is downloaded again.
- 🔔 Notifications start off.
- 🔁 Reboot once after installing the update.
