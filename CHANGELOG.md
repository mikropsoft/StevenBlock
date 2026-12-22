# 🛡️ StevenBlock v4.0

v4.0 shows you what gets blocked and for which app, checks that every browser is really protected, and lets you try, schedule and undo changes without risk. Your lists, rules and settings are carried over automatically.

## 🚀 Highlights

- 🎬 **Block Recorder** — record for a few minutes and see every blocked domain an app tries to reach, grouped by app, with **✅ Allow**, **⏳ 15 min** and **🚩 Report** on each row.
- 🛡️ **Protection Test** — checks that Android's resolver answers with `0.0.0.0`, that your browsers can see StevenBlock's hosts file and that none of them skips it with its own secure DNS.
- ⚠️ **KernelSU reminder: “Make sure to disable Umount for Chrome.”** — a notice right below the overview explains where to turn off **Umount modules** for your browsers, and the Protection Test checks it.
- ⏳ **Timed rules and list trials** — allow or block a domain for 15 minutes, an hour or a day, or try a stricter list that switches back by itself.
- 👨‍👩‍👧 **Family Mode** — SafeSearch on Google, Bing and DuckDuckGo and YouTube Restricted Mode for every app, together with the Adult content, Gambling and Encrypted DNS bypass add-ons.
- ⏰ **Profiles and schedules** — save setups such as *Work* or *Kids* and let StevenBlock switch between them by day and time.
- 🕘 **History and undo** — StevenBlock saves your setup before every change. **↩️ Undo** brings the last one back in a tap.
- 🩹 **Fix packs** — one switch lets through what strict lists often break: banking and payment checks, Microsoft 365 and Teams, and smart home apps.

## 🎬 Block Recorder

- 🎥 **🧰 Tools → 🎬 Block Recorder** records for 2, 5 or 10 minutes (1 to 30 from the command line). Open the app that misbehaves, come back, and every blocked domain it tried to reach is listed under the app, with how often it was tried and which list or rule blocks it.
- 🔌 While it records, a small helper listens on `127.0.0.1` ports 443 and 80 and reads only the name of the server an app wanted (the TLS server name or the HTTP `Host` header). It answers nothing and closes each connection right away. The hosts file isn't changed.
- 🛑 It stops by itself when the time is up, and nothing of it runs afterwards. The recording lives in StevenBlock's run folder and is cleared at every boot.
- 🌐 Chrome and other Chromium browsers drop blocked requests before they leave the browser, so websites in them don't show up. Apps, Firefox and its forks do.

## 🛡️ Protection Test

- 🧭 Looks up a blocked domain through Android's resolver, the same way apps do, and checks that the answer is `0.0.0.0`.
- 👀 Checks every running browser — Chrome, Brave, Edge, Firefox, Samsung Internet and many more — for whether it sees StevenBlock's hosts file or the original one. On Magisk it also reads the DenyList.
- 🔐 Finds browsers that use their own secure DNS provider (Chromium's **Use secure DNS** with a custom provider, Firefox's DNS over HTTPS in Increased or Max protection) and tells you how to turn it off.
- 🧰 Each problem comes with the fix for your root manager: KernelSU and its forks, APatch or Magisk.

## ⚠️ KernelSU, KernelSU Next and SukiSU

- 📣 A notice below the overview says **“Make sure to disable Umount for Chrome.”** and explains the way: open your root manager → **Superuser** → **Chrome** → turn off **Umount modules**, and do the same for every browser you use. **🛡️ Check my browsers** runs the Protection Test, and **👍 Got it** hides the notice.
- 📦 The installer shows the same reminder, and **🩺 Health Check** lists it too.

## ⏳ Timed rules and list trials

- ⏱️ Below **✅ Allow Domain** and **⛔ Block Domain**, pick **♾️ Always**, **⏳ 15 min**, **⏳ 1 hour** or **⏳ 1 day**. A timed rule shows when it ends and removes itself on time. Adding the same timed rule again extends it.
- 🔍 **Check this domain** offers **⏳ Allow for 15 min** next to **✅ Allow it**.
- 🧪 **🧪 Try** on every list card uses that list for 30 minutes, 1 hour or 4 hours. A notice shows the trial with **📌 Keep it** and **↩️ Switch back now**, and when the time is up StevenBlock switches back by itself and tells you.

## 👨‍👩‍👧 Family Mode

- 🔍 Sends Google (all of its country domains), Bing and DuckDuckGo to their SafeSearch servers and YouTube to its Restricted Mode server — **🔒 Strict** or **🙂 Moderate** — the way the providers document it.
- 🧩 Turns on the Adult content, Gambling and Encrypted DNS bypass add-ons and keeps them on. Turning Family Mode off removes only the add-ons it turned on.
- 🛡️ The redirect lines are written by StevenBlock itself, never by a list, and are verified like everything else.

## ⏰ Profiles and schedules

- 💾 **🧰 Tools → ⏰ Profiles** saves your current main list and add-ons under a name, up to 8 profiles.
- 🗓️ Schedules pick the days and a time range, overnight ranges included. StevenBlock switches to the profile when a schedule starts and back to your usual setup when it ends. Changes you make in between stay until the next switch, and a notice shows which profile is active.

## 🕘 History and undo

- 🧾 Before every change of lists, add-ons, fix packs, Family Mode or rules, StevenBlock saves your setup. **🧰 Tools → 🕘 History** lists the last 30 changes and brings back any of them.
- ↩️ A toast with **↩️ Undo** appears after every rule change, fix pack change and rule cleanup.

## 🩹 Fix packs and the list catalog

- 🏦 **Banking & payments**, 🪟 **Microsoft 365 & Teams** and 🏠 **Smart home** let through the services that strict lists often break. They're shown below the add-ons with one switch each. Your own Block rules still win.
- 📚 The main lists, add-ons and fix packs now come from a catalog file. StevenBlock looks for a newer catalog once a day during updates and only uses it when its digital signature checks out with the key built into the module.

## 💡 Suggestions

- 💬 Cards below the overview point out things worth doing, each with a one-tap fix and **✕ Hide**: the tracker add-on for your phone, add-ons that add almost nothing on top of your main list, allow rules that don't match anything, block rules your lists already cover, old lists, live apply being off, browsers that skip the hosts file and a slow hosts file.

## ⚡ Speed Test

- ⏱️ **🧰 Tools → ⚡ Speed Test** measures how long Android takes to look up domains near the start and near the end of your hosts file, and tells you whether a smaller list would make apps load faster on your ROM. **🩺 Health Check** shows the last result.

## 🔄 Updates

- 📶 **Only on Wi-Fi** and 🔌 **Only while charging** for automatic updates.
- 📊 After an update, the result shows how many domains were added and removed, with examples. A held-back update shows examples from the held version, so you can decide with **⬇️ Install anyway**.
- 📈 **⚙️ Settings** shows how much data StevenBlock used for downloads this month.
- 💽 Lists you switch away from stay in a compressed cache (up to 50 MB), so switching back, trials, profiles and restores need no download. Lists older than a week are checked once when they come back.

## 🧯 Connectivity Guard

- 🛡️ The connectivity check addresses your phone actually uses, read from Android's settings, and those of Xiaomi, Huawei, Honor, OPPO, OnePlus, realme and vivo are never blocked.
- 🔁 On Android 9 and older, where a blocked check address can cut the connection, StevenBlock asks Android to check the connection after every list change and rolls back automatically if the check fails because of the new hosts file.

## ✨ Quick improvements

- ▶️ **Action button** — on KernelSU, KernelSU Next, SukiSU and APatch it can pause blocking for 15 minutes (or end the pause) or update your lists instead of opening the WebUI. Choose in **⚙️ Settings**.
- 🔔 **Tappable notifications** with the StevenBlock shield open your root manager.
- ⏱️ **Custom pause** — any number of minutes, or until a time of day. `pause 07:30` works from the command line too.
- 🚩 **Report a false positive** opens the list maintainer's issue page with the domain already filled in.
- 📋 **Long-press to copy** domains, rules, lookup results and log lines.
- 💾 **Share** a backup with another app or **Save to Downloads** (`Download/StevenBlock`).

## 🧰 Under the hood

- ⏱️ One small timer process handles automatic updates, pauses, timed rules, trials and schedules, and only runs while one of them is in use. It checks the clock every minute while an event is near, so it stays on time after the phone wakes up.
- 🧩 Adding or removing a rule usually changes only the matching lines of the hosts file instead of rebuilding it, which is much faster with large lists.
- 🧪 `sb.sh selftest` runs more than 40 checks of the list catalog, list processing, rules, schedules, history and cache in a sandbox.

## 🐛 Fixed

- 🧮 The merged add-on file was moved into the list cache and then deleted after every list change, so the next rule change had to merge all add-ons again.

## 🔁 Changed

- 🔄 The auto-update scheduler and the pause timer are now one timer process.
- 📜 Notifications cover ended trials and schedule switches too.

## 💻 Command line

- ➕ New commands: `try`, `packs`, `family`, `rules-prune`, `record`, `feed`, `ptest`, `bench`, `advice`, `advice-dismiss`, `history`, `history-restore`, `undo`, `profiles`, `profile-save`, `profile-put`, `profile-apply`, `profile-del`, `schedule-add`, `schedule-del` and `selftest`.
- ⏳ `rule-add <allow|block> <domain> [minutes]` adds a timed rule. `pause` accepts `HH:MM`. `backup share` and `backup save` share or save the backup. `restore` takes the Family Mode state of a backup. `set wifionly`, `set charging` and `set action` are new settings.
- 🧾 New JSON fields: `family`, `familyYt`, `packs`, `temp`, `trial`, `recording`, `profile`, `ksu`, `timer` and `catalog` in `status`; `packs` and `cached` in `lists`; `temp` in `rules`; `until` and `report` in `lookup`; `added`, `removed` and `diff` in task progress. All existing fields are unchanged.

## ⬆️ Upgrading

- ♻️ Everything is kept: main list, add-ons, custom lists, domain rules and settings. Nothing is downloaded again.
- 🔁 Reboot once after installing the update.
