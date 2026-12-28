# 🛡️ StevenBlock v5.0

v5.0 brings a WebUI written from scratch, a website with a live demo, and a long list of fixes that make every existing feature more reliable. Your lists, rules and settings are carried over automatically.

## 🚀 Highlights

- 🖥️ **A completely new WebUI** — five tabs, a first screen that says in plain words whether you're protected, and every feature two taps away.
- 🕘 **History & Undo works for everyone** — setups were only saved while a timed rule existed. Now every change is saved, as it was always meant to be.
- 🧪 **Trials switch back on time** — a list trial now reliably ends by itself, even when no other timer is running.
- 🌍 **A website** — with the real WebUI as a live demo.

## 🖥️ New WebUI

- 🧭 **🏠 Home, 📋 Lists, 🧩 Rules, 🧰 Tools and ⚙️ Settings** replace the single long page. Phones get a bar at the bottom, tablets and wide windows a sidebar.
- 🛡️ **An honest headline.** *You're protected*, *Taking a break*, *Almost there* or *Not protected* — with the reason and the button that fixes it.
- 📊 The main card shows where the blocked domains come from: main list, add-ons and your own rules.
- ◀️ Android's back gesture closes a dialog first and then goes back a page, instead of leaving the WebUI.
- 🧰 The Block Recorder, Protection Test, Speed Test, Health check, Family Mode, Profiles, History, Backup and Logs each have their own page.
- 🎨 Dark, light or the system's theme. All text meets the WCAG AA contrast level, touch targets are large, and the layout fits screens from 320 px up.
- 📥 One call loads the first screen instead of several, logs are only read while you look at them, and progress checks slow down on slow phones.
- 🪶 Animations stay short, follow the system's reduced motion setting and are cut down further on phones with little memory.
- 🔒 In a browser, a strict content security policy blocks everything that isn't part of the module.

## 🌍 Website

- 🚀 A page that explains StevenBlock, compares the lists and helps you install it — no cookies, no requests to other servers.
- 📱 The live demo is the real WebUI with simulated data, so you can try it before you install anything.

## 🐛 Fixed

- 🕘 History and undo saved nothing unless a timed rule existed.
- 🧪 A list trial could stay active after its time was up.
- 💾 Profiles without add-ons were lost when a backup was restored.
- ↩️ When an undo or a restore failed halfway, some settings stayed changed. Now everything goes back to how it was.
- 🧯 A Connectivity Guard rollback brings back the previous lists, setup and trial too, not only the hosts file.
- 🩹 Removing a block rule while a fix pack was on could leave a domain blocked that the pack lets through.
- 🔐 Two commands at the same moment could both get past the lock.
- 🧾 Unusual characters in a name or an address could break the answer to the WebUI.
- ✖️ Cancelling a task right after it started was ignored.
- 🧩 Modules that don't mount anything are no longer reported as a conflict.
- 📊 A failed refresh no longer wipes the last known entry count and date of a list.
- 💻 On x86 and x86_64 devices and emulators, the installation often ended with “Unknown list”, because Magisk’s BusyBox crashes on some text patterns there. StevenBlock avoids those patterns now.
- 🧪 The built-in self-test reported false errors on some devices.

## ⚡ Faster and lighter

- ⏱️ The timer only runs while something is scheduled, and stops right after the last event.
- 🎬 The Block Recorder no longer reserves 4 MB of memory for every recorded connection.
- 🌐 A download that crawls ends after about 15 minutes instead of blocking everything else, and an offline phone stops a refresh early.
- 🔄 Automatic updates wait quietly while the phone is offline.

## 🛟 More reliable

- 📥 If the first download fails, StevenBlock retries every 30 minutes while the phone is on, not only a few times after a boot.
- ☕ If the Android helper fails once, StevenBlock tries it again after 10 minutes instead of using the slower fallback until the next reboot.
- 👨‍👩‍👧 Family Mode looks up the SafeSearch addresses again after an hour when a lookup failed.
- 🔑 The local server only accepts `POST` requests.

## 🧹 Removed

- 🗑️ The old WebUI and every file it needed.
- 📦 The installed module no longer keeps the readme, changelog and sources on your phone.

## 💻 Command line

- ➕ `bundle <command,command,…>` returns several read-only answers in one call, for example `bundle status,rules`.
- ✅ Every other command and JSON field works as before.

## ⬆️ Upgrading

- ♻️ Everything is kept: main list, add-ons, custom lists, domain rules, profiles and settings. Nothing is downloaded again.
- 🔁 Reboot once after installing the update.
