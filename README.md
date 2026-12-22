# 🛡️ StevenBlock: The Zero-Bloat Digital Guardian 🛡️

![Downloads](https://img.shields.io/github/downloads/Magisk-Modules-Alt-Repo/StevenBlock/total?color=green&style=for-the-badge)
![Release](https://img.shields.io/github/v/release/Magisk-Modules-Alt-Repo/StevenBlock?style=for-the-badge)
![Stars](https://img.shields.io/github/stars/Magisk-Modules-Alt-Repo/StevenBlock?style=for-the-badge)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![Magisk](https://img.shields.io/badge/Magisk-8A2BE2?style=for-the-badge&logo=magisk&logoColor=white)
![KernelSU](https://img.shields.io/badge/KernelSU-199116?style=for-the-badge&logo=kernelsu&logoColor=white)
![APatch](https://img.shields.io/badge/APatch-3086F8?style=for-the-badge&logo=apatch&logoColor=white)

Welcome to **StevenBlock** — the zero-bloat ad blocker for rooted Android. 🚀

StevenBlock blocks ads, trackers and malware **across your entire device** with one carefully built `/system/etc/hosts` file. Your root manager mounts it **systemlessly**, so `/system` is never touched. There is no VPN to keep alive, no extra app to install and **no background process unless you ask for one** — just a clean hosts file and a polished WebUI to control it.

Pick one of **7 curated main lists**, stack **14 optional add-ons**, **fix packs** or **your own lists** on top, write **Allow / Block rules** with wildcard support — for good or just for an hour — and watch every step in real time. The **🎬 Block Recorder** shows what gets blocked for which app, the **🛡️ Protection Test** checks that every browser is really protected, and **🧪 trials**, **⏰ schedules** and **↩️ undo** make every change safe to try. With **⚡ live apply**, most changes are active the moment you tap — no reboot. Every change is downloaded, verified, optimized and installed with **automatic backups, checksums and rollback**, so a bad download can never leave you with a broken hosts file. 🛟

> [!WARNING]
> **⚠️ KernelSU, KernelSU Next and SukiSU: Make sure to disable Umount for Chrome.** These root managers unmount module files for apps by default, so Chrome can't see StevenBlock's hosts file and keeps showing ads. Open your root manager → **Superuser** → **Chrome** → turn off **Umount modules**, then close and reopen Chrome. Do the same for every browser you use. The WebUI reminds you, and **🛡️ Protection Test** checks it for you.

## 📑 Table of Contents

- [🚀 Why StevenBlock](#why-stevenblock)
- [⚖️ How It Compares](#how-it-compares)
- [🎯 Blocklists](#blocklists)
- [➕ Add-ons](#add-ons)
- [📱 Compatibility](#compatibility)
- [🛠️ Installation](#installation)
- [🖥️ WebUI Tour](#webui-tour)
- [🧰 Tools](#tools)
- [⚡ Live Apply](#live-apply)
- [🔄 Auto-update](#auto-update)
- [🧩 Domain Rules Guide](#domain-rules-guide)
- [🛟 Safety Net](#safety-net)
- [🔒 Privacy & Security](#privacy-security)
- [💻 Command Line](#command-line)
- [⬆️ Updating](#updating)
- [🗑️ Uninstall](#uninstall)
- [🧠 FAQ](#faq)
- [🩺 Troubleshooting](#troubleshooting)
- [🛠️ For Developers](#for-developers)
- [🙌 Credits](#credits)
- [📄 License](#license)
- [💖 Support](#support)
- [💬 Community](#community)
- [🏆 Watch Us Grow](#watch-us-grow)
- [⭐ Star History](#star-history)

<a id="why-stevenblock"></a>

## 🚀 Why StevenBlock

- **🖥️ A real WebUI.** Switch lists, toggle add-ons, manage domain rules, look up domains, check your setup's health and read logs from a fast, modern interface with dark and light themes. It opens right inside KernelSU, KernelSU Next, SukiSU and APatch, and from the Action button on Magisk.
- **⚡ Live apply.** StevenBlock writes changes straight into the hosts file that is already mounted, then checks that Android really sees them. In most setups a new list or rule is active immediately. When that isn't possible, StevenBlock says so and asks for a reboot — it never pretends.
- **🔋 Zero-bloat by default.** Blocking is a static hosts file. The local WebUI server only runs while you use it and shuts itself down after 10 minutes without activity. Small helpers only run for features you turn on: one sleeping timer for auto-update, pauses, timed rules, list trials and schedules, the Block Recorder while it records, and one check after boot when notifications are on.
- **🎬 See what gets blocked.** The Block Recorder lists every blocked domain an app tries to reach while you use it, grouped by app, with one-tap **✅ Allow**, **⏳ 15 min** and **🚩 Report a false positive**.
- **🛡️ Know you're protected.** The Protection Test checks Android's resolver, finds browsers that can't see the hosts file or skip it with their own secure DNS, and gives you the fix for your root manager.
- **⏳ Try without risk.** Timed rules end by themselves, a list trial switches back on its own, and **🕘 History** brings back any of your last 30 setups — **↩️ Undo** is one tap away after every rule change.
- **👨‍👩‍👧 Family Mode.** SafeSearch on Google, Bing and DuckDuckGo and YouTube Restricted Mode for every app on the device, with the Adult content, Gambling and Encrypted DNS bypass add-ons.
- **⏰ Profiles and schedules.** Save setups such as *Work* or *Kids*, and let StevenBlock switch between them by day and time.
- **🩹 Fix packs.** One switch lets through what strict lists often break: banking and payment checks, Microsoft 365 and Teams, and smart home apps.
- **💡 Suggestions.** Cards with a one-tap fix point out add-ons that add almost nothing, rules that no longer do anything, browsers that skip the hosts file and more.
- **🎯 7 curated main lists.** From the gentle, battle-tested StevenBlack list to HaGeZi Ultimate, each with a clear strength level, live entry count and last-update date.
- **➕ 14 add-ons and your own lists.** Stack content categories, security feeds and device tracker lists on top of your main list, or add any HTTPS hosts list by its address. Duplicates across lists are merged automatically.
- **🧩 Smart domain rules.** Always allow a domain a list blocks by mistake, allow a whole domain with `*.example.com`, or block one the lists miss. Paste a full URL and StevenBlock extracts the domain for you.
- **🔍 Domain lookup.** Ask whether a domain is blocked and by which list or rule, search your blocklist by keyword, and fix things with one tap.
- **🔄 Optional auto-update.** Check your lists daily, every 3 days or weekly — on any network or only on Wi-Fi, on battery or only while charging. Only lists that actually changed are downloaded, with compressed transfers that use about 75% less data, and you see what changed.
- **🌐 Downloads that just work.** Lists are downloaded through Android's own network stack: the network's DNS servers, TLS 1.3 and the system certificate store — also on networks that block public DNS.
- **🛟 Backed-up, verified updates.** Every download is validated before it can touch your hosts file. Changes are staged, written, verified and checksummed. If anything fails, the previous state is restored automatically, and a list that suddenly shrinks or grows is held back until you confirm it.
- **⏸️ Pause, 🔔 notifications and 💾 backups.** Pause blocking for a few minutes without forgetting to turn it back on, get notified when something needs you, and move your whole setup to another device as plain text.
- **🩺 Health check and repair.** One tap checks the hosts file, the mount, your lists, the downloader and the network — and one more tap rebuilds everything from the cache.
- **🛡️ Essential domains guard.** The connectivity checks of Android and of your phone's maker, push notifications, Play services, time sync, the servers your lists come from and your Private DNS provider are never blocked, even when a list contains them.
- **🔗 Works with or without a metamodule.** At every boot StevenBlock checks that Android really uses its hosts file. If your root manager didn't mount it, StevenBlock mounts it itself.
- **🔒 Private by design.** Local only, token-protected, zero telemetry, and the WebUI loads nothing from the internet — not even fonts.
- **🛡️ Safe by construction.** Every entry from every list is rewritten to `0.0.0.0`, so a list can only ever block a domain — it can never redirect you somewhere else.

<a id="how-it-compares"></a>

## ⚖️ How It Compares

Every approach has trade-offs. Here is an honest look at how a systemless hosts file stacks up against the other common ways to block ads on Android:

| | 🛡️ StevenBlock (hosts) | 🔐 VPN-based blockers | 🌐 Private DNS | 🧭 Browser extensions |
|---|---|---|---|---|
| **System-wide** | ✅ Yes, for apps that use Android's resolver | ✅ Yes, for traffic routed through the VPN | ✅ Yes, for apps that use Android's resolver | ❌ Only inside that browser |
| **VPN slot** | ✅ Stays free | ❌ Occupied, so no other VPN at the same time | ✅ Stays free | ✅ Stays free |
| **Battery** | ✅ No background service for blocking | ⚠️ A service handles traffic all the time | ✅ Negligible | ✅ Minimal |
| **Customization** | ✅ 7 main lists, add-ons, fix packs, custom lists, timed allow and block rules, profiles | ✅ Usually extensive | ⚠️ Depends on the provider | ✅ Extensive, including cosmetic filtering |
| **Root required** | ⚠️ Yes | ✅ No | ✅ No | ✅ No |

> [!TIP]
> A hosts file blocks whole domains. It can't hide page elements (cosmetic filtering) or block ads served from the same domain as the content. A browser with a built-in or extension-based blocker is a great companion for that — it works alongside StevenBlock.

<a id="blocklists"></a>

## 🎯 Blocklists

Your **main list** is the foundation. All lists are downloaded straight from their official sources. Pick one in **📋 Lists** — the WebUI shows each list's live entry count and last-update date, read from the list's own header without downloading the whole file.

| # | List | Type | Level | Best for |
|---|---|---|---|---|
| 1 | **StevenBlack Main** | Unified list (default) | 🟢 Balanced | Everyone. The safe, battle-tested default. |
| 2 | **hBlock** | Mixed list built from many sources | 🔵 Mixed | Broad coverage from many public lists in one file. |
| 3 | **HaGeZi Light** | Basic protection | 🟢 Basic | Zero-hassle blocking that shouldn't break anything. |
| 4 | **HaGeZi Normal** | All-round protection | 🔵 All-round | Stronger everyday protection, rarely breaks anything. |
| 5 | **HaGeZi Pro** | Extended protection | 🟡 Extended | Power users who don't mind an occasional allow rule. |
| 6 | **HaGeZi Pro++** | Aggressive | 🟠 Aggressive | Experienced users. Some legitimate sites may break. |
| 7 | **HaGeZi Ultimate** | Most aggressive | 🔴 Maximum | Maximum blocking. Can restrict app and site features. |

Lists change every day, so this table has no entry counts. The WebUI shows the current count of every list.

> [!NOTE]
> 🔒 hBlock's server only accepts TLS 1.3 connections. StevenBlock's built-in downloader speaks TLS 1.3 on Android 10 and newer. On a device where only BusyBox `wget` works, hBlock is marked **🔒 Needs TLS 1.3** and can't be selected.

> [!WARNING]
> 🟠 Pro++ and 🔴 Ultimate are strict on purpose. If something stops working, use **🔍 Check this domain** or the **🎬 Block Recorder** to find the culprit, add it as an **✅ Allow** rule, or step down to a lighter list.

- 🧪 **Try a list first.** **🧪 Try** on a list card uses that list for 30 minutes, 1 hour or 4 hours. A notice shows the trial with **📌 Keep it** and **↩️ Switch back now**, and when the time is up StevenBlock switches back to your previous list by itself — with a notification if you turned them on.
- ⚡ **Cached lists switch instantly.** Lists you used before stay in a compressed cache and are marked **⚡ Cached**, so switching back, trials, profiles and restores need no download. A cached list that is more than a week old is checked for a newer version once when it comes back.
- 📚 **A signed catalog.** The lists, add-ons and fix packs come from a small catalog file in the module. StevenBlock looks for a newer catalog once a day during updates and only uses it when its digital signature matches the key built into the module.

<a id="add-ons"></a>

## ➕ Add-ons

Add-ons are optional lists that are **stacked on top of your main list**. Flip the switches you want in **📋 Lists → ➕ Add-ons**, tap **✅ Apply**, and StevenBlock downloads, merges and de-duplicates everything in one go. Each add-on shows how many entries it has and how many of them are actually new on top of your main list.

| Group | Add-on | Source | What it blocks |
|---|---|---|---|
| 🎭 Content | 🗞️ **Fake news** | StevenBlack | Sites known for publishing fabricated news stories. |
| 🎭 Content | 🎰 **Gambling** | StevenBlack | Online casinos, betting and lottery sites. |
| 🎭 Content | 🔞 **Adult content** | StevenBlack | Pornography and other adult sites. |
| 🎭 Content | 👥 **Social networks** | StevenBlack | The social networks themselves, such as Facebook, Instagram and X. |
| 🔐 Security | 🔐 **Encrypted DNS bypass** | HaGeZi | Public DNS-over-HTTPS servers, so apps can't sidestep your hosts file. |
| 🔐 Security | 🦠 **Threat Intelligence** | HaGeZi | Malware, phishing and scam domains. |
| 📱 Trackers | 📱 **Xiaomi** | HaGeZi | Telemetry built into Xiaomi, Redmi and POCO devices. |
| 📱 Trackers | 📱 **Samsung** | HaGeZi | Telemetry built into Samsung devices. |
| 📱 Trackers | 📱 **Huawei** | HaGeZi | Telemetry built into Huawei and Honor devices. |
| 📱 Trackers | 📱 **OPPO & Realme** | HaGeZi | Telemetry built into OPPO, Realme and OnePlus devices. |
| 📱 Trackers | 📱 **Vivo** | HaGeZi | Telemetry built into Vivo and iQOO devices. |
| 📱 Trackers | 📦 **Amazon** | HaGeZi | Tracking built into Amazon devices and apps. |
| 📱 Trackers | 🎵 **TikTok** | HaGeZi | Tracking and fingerprinting domains used by TikTok. |
| 📱 Trackers | 🪟 **Microsoft** | HaGeZi | Telemetry from Windows, Office and other Microsoft apps. |

- ✨ **For your device.** StevenBlock reads your device's brand and marks the matching tracker add-on with **✨ For your device**.
- 🧮 **No double counting.** The device tracker add-ons are almost completely contained in HaGeZi Pro, Pro++ and Ultimate. They add the most on top of StevenBlack Main, hBlock, HaGeZi Light and HaGeZi Normal — the **➕ new** number on each row tells you exactly how much.
- 🔐 **Encrypted DNS bypass** makes browsers and apps with their own secure DNS fall back to the system resolver, where your hosts file applies. Your Android Private DNS provider is kept reachable automatically — see [🔏 the Private DNS guard](#safety-net).
- 🐘 **Threat Intelligence is very large.** Some ROMs read the whole hosts file on every lookup, so a very large hosts file can make name resolution slower. Turn it off again if your device feels sluggish.
- 👥 **Social networks** blocks the networks themselves. Their apps and websites stop working.
- 👨‍👩‍👧 With **Family Mode** on, Adult content, Gambling and Encrypted DNS bypass stay on and are tagged **👨‍👩‍👧 Family Mode**.

### 🩹 Fix packs

Strict lists sometimes block services that apps can't work without. A fix pack lets them through with one switch, below the add-ons in **📋 Lists**. It takes effect right away — nothing is downloaded — and a toast offers **↩️ Undo**.

| Fix pack | Lets through |
|---|---|
| 🏦 **Banking & payments** | Fraud checks, 3-D Secure pages and checkout protection that banking apps and online shops rely on. |
| 🪟 **Microsoft 365 & Teams** | Configuration services that Teams, Outlook and the Office apps need to start and sign in. |
| 🏠 **Smart home** | Cloud services of Alexa, Mi Home, Smart Life, Philips Hue, SmartThings and TP-Link devices. |

Your own **⛔ Block** rules always win over a fix pack.

### 🔗 Your own lists

Tap **➕ Add a list** and paste the HTTPS address of any hosts file. StevenBlock understands classic hosts files, plain domain lists (one domain per line) and simple `||domain^` lists. You can add up to **8** custom lists, each up to **64 MB**.

> [!IMPORTANT]
> A hosts file has no wildcards. When a list was written for wildcard-capable blockers — plain domain lists and `||domain^` lists usually are — StevenBlock blocks exactly the domains that are listed, not their subdomains. Lists published in hosts format work best.

<a id="compatibility"></a>

## 📱 Compatibility

| Root manager | WebUI | Action button | How to open the WebUI |
|---|---|---|---|
| **Magisk v28+** | 🌐 In your browser | ✅ | Tap **Action ▶️** on the StevenBlock card. The WebUI opens in your browser through a private local server. |
| **KernelSU** | ✅ Built in | ✅ Your choice | Tap **WebUI** on the StevenBlock card. |
| **KernelSU Next** | ✅ Built in | ✅ Your choice | Tap **WebUI** on the StevenBlock card. |
| **SukiSU** | ✅ Built in | ✅ Your choice | Tap **WebUI** on the StevenBlock card. |
| **APatch** | ✅ Built in | ✅ Your choice | Tap **WebUI** on the StevenBlock card. |

- 🌐 **Magisk** has no built-in module WebUI. The **Action** button (Magisk v28+) starts a private server on `127.0.0.1:9090` and opens the WebUI in your browser. You can also open the WebUI natively with **KsuWebUI**, **MMRL** or **WebUI X**. Installing needs Magisk v20.4 or newer.
- ▶️ On **KernelSU, KernelSU Next, SukiSU and APatch** the Action button opens the same WebUI in your browser — or, if you choose so in **⚙️ Settings → ▶️ Action button**, pauses blocking for 15 minutes (press it again to end the pause) or updates your lists, with the result shown right in your root manager.
- ⚠️ **KernelSU, KernelSU Next and SukiSU: Make sure to disable Umount for Chrome.** Open your root manager → **Superuser** → **Chrome** → turn off **Umount modules**, and do the same for every browser you use. Otherwise the browser sees the original hosts file and ads may keep showing there. On **APatch** the same switch is called **Exclude modifications**, and on **Magisk** it's the **DenyList**.
- 🔗 **Metamodules:** recent KernelSU, SukiSU and APatch releases leave module mounting to a *metamodule* (such as meta-overlayfs). StevenBlock doesn't depend on one: right after the boot-time mount, and again when boot finishes, it checks that `/system/etc/hosts` really is its file and bind-mounts the file itself if not.
- 🧰 StevenBlock uses the BusyBox that ships with your root manager for every task, including requests from the browser WebUI. Without a root manager BusyBox it falls back to Android's own tools.
- 🌐 Lists are downloaded by a tiny bundled helper that runs on Android's own network stack through `app_process`: it uses the network's DNS servers, the system certificate store, compressed transfers and, on Android 10 and newer, TLS 1.3. If the helper can't start, StevenBlock falls back to `curl` and then to BusyBox `wget`. **🩺 Health Check** shows which one is in use.

<a id="installation"></a>

## 🛠️ Installation

1. **📥 Download** `StevenBlock.zip` from the [StevenBlock repository](https://github.com/mikropsoft/StevenBlock).
2. **📦 Install** it from your root manager: **Modules → Install from storage** → select the zip.
3. **☕ Sit back.** The installer runs on its own:
   - ✅ detects your root manager, BusyBox and downloader,
   - 🧩 warns you about conflicting hosts blockers (installation continues),
   - ⬇️ downloads, verifies and installs **StevenBlack Main** — or rebuilds your existing setup without downloading anything.
4. **🔁 Reboot.** Installing or updating the module itself is the one thing that always needs a restart.
5. **🖥️ Open the WebUI** — see [📱 Compatibility](#compatibility) for your root manager.
6. **⚠️ On KernelSU, KernelSU Next or SukiSU:** make sure to disable Umount for Chrome — **Superuser** → **Chrome** → turn off **Umount modules** — and for every other browser you use. Then run **🧰 Tools → 🛡️ Protection Test** to confirm.

> [!TIP]
> **No internet during install? No problem.** StevenBlock writes a clean localhost-only hosts file and finishes the installation anyway. After you reboot it tries the download again by itself, a few times at every boot, and you can always tap **⬇️ Download now** in the WebUI.

> [!NOTE]
> Updating keeps your main list, add-ons, custom lists, domain rules, settings and your enabled or disabled state.

<a id="webui-tour"></a>

## 🖥️ WebUI Tour

### 🛡️ Header

The StevenBlock logo, the version and a live status badge: **🟢 Active**, **⏸️ Paused**, **🔴 Disabled**, **🟡 Reboot required**, **⚠️ Overridden** or **🔴 Not active**. The 🌙 / ☀️ button switches between the dark (default) and light themes and remembers your choice. Right below, quick links jump to **Lists**, **Rules**, **Actions**, **Tools** and **Logs**.

### 🔔 Banner

The banner below the header only appears when something needs you:

- 🔁 **Saved changes are waiting for a reboot.** **🔁 Reboot now** always asks for confirmation first. With live apply you will rarely see it.
- ⏸️ **Blocking is paused.** It shows when blocking turns back on, and **▶️ Resume now** ends the pause right away.
- ⚠️ **Another module overrides the hosts file.** **🧩 Fix it** turns that module off after a confirmation, and StevenBlock takes over — live when your device allows it, otherwise after a reboot.

### 📊 Protection overview

The number of blocked domains, the main list with its level, how many add-ons are stacked on top, your rule counts, when the lists were last updated and whether the hosts file is actually applied to the system. Small tags show whether **⚡ live apply** and **🔄 auto-update** are on, whether your **🔏 Private DNS** provider is protected, and whether **👨‍👩‍👧 Family Mode**, **🩹 fix packs** or **⏳ timed rules** are active. The update time turns amber when your lists are more than a week old.

### 📣 Notices and suggestions

Cards right below the overview tell you what's going on and what's worth doing:

- ⚠️ **“Make sure to disable Umount for Chrome.”** — on KernelSU, KernelSU Next and SukiSU, with the steps, **🛡️ Check my browsers** and **👍 Got it**.
- 🧪 **A list trial** — when it switches back, with **📌 Keep it** and **↩️ Switch back now**.
- 🎬 **The Block Recorder is running** — until when, with **🎬 Open**.
- ⏰ **A scheduled profile is active.**
- 💡 **Suggestions** with a one-tap fix and **✕ Hide**: the tracker add-on for your phone, add-ons that add almost nothing on top of your main list, allow rules that don't match anything, block rules your lists already cover, old lists, live apply being off, browsers that can't see the hosts file or skip it with secure DNS, and a slow hosts file.

### 📋 Lists

Every main list as a card with its name, a short description, a level badge (🟢 / 🔵 / 🟡 / 🟠 / 🔴), the entry count and the last-update date. The active list is highlighted with a **✅ Active** badge and a colored border.

- **⬇️ Use this list** opens a confirmation with the list's details, then shows live progress: **⬇️ Download → 🔍 Verify → 🧹 Optimize → 📦 Install**, with percentage, size and speed. Your add-ons and rules are kept.
- **✖️ Cancel** stops a download safely — nothing is changed.
- **🔽 Hide** tucks the progress into a small bar at the bottom while you keep exploring. Close the WebUI and come back later — a running task is still shown.
- **🧪 Try** uses a list for a while and switches back by itself. **⚡ Cached** marks lists that switch without a download.
- **🔄 Refresh** re-reads entry counts and dates. They are cached for 6 hours.
- If a count can't be fetched, the card says **❌ Couldn't fetch entry count** with a **🔁 Retry** button.

### ➕ Add-ons

Below the main lists: one row per add-on with a switch, grouped into **🎭 Content categories**, **🔐 Security**, **📱 Device & app trackers** and **🔗 Your own lists**. Flip as many switches as you like — a bar appears with **↩️ Reset** and **✅ Apply**, and the confirmation lists exactly what will be turned on and off, including any warnings. When several lists are downloaded, the progress shows which one is in flight, for example *Downloading Gambling (2 of 3)*. The **🩹 Fix packs** follow below the add-ons, each with its own switch that takes effect right away.

### 🧩 Domain Rules

Type a domain or paste a full URL, pick how long the rule should last — **♾️ Always**, **⏳ 15 min**, **⏳ 1 hour** or **⏳ 1 day** — then tap **✅ Allow Domain** or **⛔ Block Domain**. **🔍 Check this domain** tells you whether and why a domain is blocked. Your rules appear in two tabs with a 🗑️ button to remove each one, a **⏳** tag with the end time on timed rules, a filter box once the list gets long, and **📥 Import rules** / **📤 Export rules** at the bottom. After every change a toast offers **↩️ Undo**. See the [🧩 Domain Rules Guide](#domain-rules-guide).

### ⚡ Actions

- **🔄 Update Lists** — checks your main list and every add-on, and only downloads what changed. Otherwise you'll see **✅ Already up to date**.
- **📊 Check Status** — the main list, add-ons, enabled state, total blocked domains, rule counts, last update, auto-update and live apply, whether a reboot is pending, how the hosts file is mounted, your Private DNS provider, the hosts file size, your root manager and the module version.
- **⏻ Disable / Enable Blocker** — Disable swaps in a clean localhost-only hosts file but keeps your lists and rules. Enable rebuilds the hosts file from the cache instantly, without downloading again.
- **⏸️ Pause** — The Disable dialog also offers **5 min**, **15 min**, **1 hour** and **⏱️ Custom**: any number of minutes up to 24 hours, or until a time of day. Blocking turns back on by itself when the time is up, even across a reboot. While paused, the tile reads **Resume Blocker**. Pausing needs live apply, because a pause that only starts after a reboot wouldn't help.
- **🩺 Health Check** — verifies the hosts file line by line and by checksum, the mount, conflicting modules, the cache, list age, the timer, Family Mode, the list catalog, the downloader, the connection to the list server, BusyBox, free storage and your Private DNS provider, and shows the last Speed Test and Protection Test. **📋 Report** turns it all into text you can copy into a bug report.
- **⚙️ Settings** — **⚡ Live apply** on or off, **🔔 Notifications** on or off, the **🔄 Auto-update** interval with **📶 Only on Wi-Fi**, **🔌 Only while charging** and this month's data use, the **▶️ Action button** on KernelSU, KernelSU Next, SukiSU and APatch, and **💾 Backup**: **📤 Export** shows your whole setup as text, **🔗 Share** sends it to another app, **💾 Save to Downloads** writes it to `Download/StevenBlock`, and **📥 Restore backup** brings it back on this or another device, with a preview before anything changes.
- **🛠️ Repair** — rebuilds the hosts file from your cached lists and rules, checks it again and mounts it if needed. Nothing is downloaded.

### 📜 Logs

Every operation is logged with a timestamp and a level — **ℹ️ INFO**, **⚠️ WARN** or **❌ ERROR** — color-coded and scrolled to the newest entry. Filter by **⚠️ Warnings** or **❌ Errors**, copy the log with **📋**, or **🧹 Clear logs** after a confirmation. The log keeps the latest 500 lines.

> [!TIP]
> 📋 **Long-press to copy.** Long-press a domain, a rule, a lookup result or a log line to copy it.

### 🙌 Credits

Links to the developer's GitHub and the Telegram group, plus the blocklist and font projects StevenBlock is built on. Links open in your browser.

<a id="tools"></a>

## 🧰 Tools

The **🧰 Tools** section of the WebUI holds six tools.

### 🎬 Block Recorder

Something doesn't load and you don't know which domain is to blame? Tap **🎬 Block Recorder**, pick **2**, **5** or **10 minutes**, open the app or website that misbehaves, and come back. Every blocked domain it tried to reach is listed under the app, with how often it was tried and which list or rule blocks it. Each row offers:

- **✅ Allow** — adds an allow rule.
- **⏳ 15 min** — allows it for 15 minutes, to find out whether it's the culprit.
- **🚩 Report** — opens the list maintainer's issue page with the domain filled in.

How it works: blocked domains point to `0.0.0.0`, which Android connects to the device itself. While the Recorder runs, a small helper listens on `127.0.0.1` ports 443 and 80, reads only the name of the server the app wanted — the TLS server name or the HTTP `Host` header — and closes the connection right away. It finds the app from Android's connection table. The hosts file isn't changed, nothing leaves the device, the recording stops by itself and is cleared at every boot.

> [!NOTE]
> Chrome and other Chromium browsers drop requests to `0.0.0.0` before they leave the browser, so websites in them don't show up. Apps, Firefox and its forks do. For websites in Chrome, use **🔍 Check this domain** or a timed allow rule.

### 🛡️ Protection Test

One tap checks that the protection really reaches your apps:

- 🧭 **System resolver** — looks up a blocked domain the way apps do and checks that the answer is `0.0.0.0`.
- 👀 **Browsers** — Chrome, Brave, Edge, Vivaldi, Opera, Samsung Internet, Firefox and many more. For every running browser it checks whether it sees StevenBlock's hosts file or the original one, and on Magisk it reads the DenyList. Open your browsers before the test — StevenBlock can only look inside apps that are running.
- 🔐 **Secure DNS** — finds browsers that skip the hosts file with their own DNS provider: Chromium's **Use secure DNS** with a custom provider, or Firefox's **DNS over HTTPS** in Increased or Max protection.

Every problem comes with the fix for your root manager — including **“Make sure to disable Umount for Chrome.”** on KernelSU, KernelSU Next and SukiSU.

### ⚡ Speed Test

Android reads the hosts file from top to bottom on every lookup on many ROMs. The Speed Test looks up domains near the start and near the end of your hosts file and shows the difference — the cost of your list size on this phone — with a verdict: **⚡ Fast**, **👍 Fine** or **🐢 Slow**. When it's slow, a suggestion points to a smaller list.

### ⏰ Profiles & Schedules

- 💾 **Save current lists** stores your main list and add-ons under a name such as *Work*, *Travel* or *Kids*. **▶️ Apply** switches to a profile — cached lists switch without a download. Up to 8 profiles.
- 🗓️ A **schedule** picks days, a start and an end time and a profile — for example weekdays 09:00–18:00 *Focus*, or every night 23:00–07:00 *Sleep*. StevenBlock switches to the profile when the schedule starts and back to your usual setup when it ends. Changes you make in between stay until the next switch. Up to 8 schedules.
- 🔁 Schedules keep working across reboots: if the phone was off when a schedule started or ended, StevenBlock catches up at the next boot.

### 🕘 History & Undo

Before every change of your lists, add-ons, fix packs, Family Mode or rules, StevenBlock saves your setup. **🕘 History** lists the last 30 changes — what changed and when — and **↩️ Restore** brings back the setup from before any of them. Your current setup is saved first, so a restore can be undone too. **↩️ Undo** in the toast after a rule change reverts just that change.

### 👨‍👩‍👧 Family Mode

Family Mode makes the web safer for every app on the device:

- 🔍 **SafeSearch** on Google (all of its country domains), Bing and DuckDuckGo, enforced through the addresses the providers publish for this.
- ▶️ **YouTube Restricted Mode** for the YouTube app and website, **🔒 Strict** or **🙂 Moderate**.
- 🧩 The **Adult content**, **Gambling** and **Encrypted DNS bypass** add-ons, kept on while Family Mode is on. Turning Family Mode off removes only the add-ons it turned on.

The redirects are written by StevenBlock itself, never by a list, and checked like every other line of the hosts file. Anyone who can open your root manager can still turn Family Mode off.

<a id="live-apply"></a>

## ⚡ Live Apply

Most changes take effect right away, without a reboot, whenever your device allows it:

1. **✍️ Write in place.** The new hosts file is first built and checked next to the old one, then written into the very file that is already mounted over `/system/etc/hosts`. Everything that reads the hosts file sees the new content right away.
2. **🔍 Check the result.** StevenBlock compares the live `/system/etc/hosts` with its own file. Only when they match does it report **Active now**.
3. **🔗 Mount directly if needed.** If Android is using a stale copy — some metamodules mount a copy made at install time — and no other module provides a hosts file, StevenBlock bind-mounts its own file.
4. **🔁 Fall back honestly.** If none of that works, for example because another module owns the hosts file, you get the **🟡 Reboot required** banner. Your change is saved either way.

- 🧽 After a live change StevenBlock asks Android to flush its DNS cache where the system supports it. Apps that were already open can hold on to old answers for a little while — close and reopen them if a change doesn't seem to arrive.
- 🧱 **Prefer changes to wait for a reboot?** Turn **⚡ Live apply** off in **⚙️ Settings**. StevenBlock then swaps the hosts file atomically, and the change takes effect after the next reboot.
- 📦 Installing or updating the module itself always needs a reboot, because your root manager only activates new module files at boot.

<a id="auto-update"></a>

## 🔄 Auto-update

Auto-update is **off by default**. Turn it on in **⚙️ Settings** and choose **Daily**, **3 days** or **Weekly**.

- 😴 **One small sleeping timer.** One shell process handles auto-update together with pauses, timed rules, list trials and schedules. With only auto-update on it wakes up every 15 minutes, and every minute when a pause, timed rule, trial or schedule is about to end, so it's on time even after the phone wakes up. When nothing is scheduled, it ends.
- 📶 **Only on Wi-Fi, only while charging.** Pick either or both in **⚙️ Settings**, and a due update waits until the phone is on an unmetered network or plugged in.
- 🔎 **Cheap checks.** A check asks each list's server for the first 8 KB only and compares the list's version with the one you have. A list is downloaded only when it actually changed.
- 🗜️ **Compressed downloads.** Lists are transferred compressed — in our measurements about 75–80% less data than the plain file. Only BusyBox `wget`, the last fallback, can't do this.
- ⚡ **No reboot.** With live apply, an updated list is active as soon as it is installed.
- 📊 **What changed.** After an update the result shows how many domains were added and removed, with examples.
- 🧯 **Held for review.** If a list suddenly shrinks below half or grows to more than three times its size (by at least 10,000 entries), the new version is held back and the previous one stays in use. The result shows examples from the held version — open **🔄 Update Lists** and tap **⬇️ Install anyway** if you expect the change.
- 🛑 **Polite on failure.** If an update fails, for example because you're offline, StevenBlock waits about an hour before trying again and logs it once.
- 🔔 **Notifications.** With notifications on, you're told when an automatic update installed something, was held back or failed.
- 📈 **⚙️ Settings** shows how much data StevenBlock used for downloads this month. Some lists change several times a day — **Weekly** and **📶 Only on Wi-Fi** keep mobile data use low.

<a id="domain-rules-guide"></a>

## 🧩 Domain Rules Guide

Domain rules sit on top of your lists, and they stay when you switch lists or change add-ons.

| You want to… | Rule | Example |
|---|---|---|
| Unblock a domain your lists block by mistake | ✅ Allow | `links.newsletter-service.com` |
| Unblock a domain together with all of its subdomains | ✅ Allow with a wildcard | `*.example.com` |
| Block a domain your lists don't cover | ⛔ Block | `ads.annoying-site.net` |

- 🔗 **Paste anything.** `https://Shop.Example.com/cart?id=42` becomes `shop.example.com` automatically.
- 🔡 **Lowercase is automatic**, and international domain names are converted to their `xn--` form.
- ✳️ **Wildcard allow rules.** `*.example.com` allows `example.com` **and** every subdomain your lists would block. Only allow rules can use a wildcard, and only at the very start.
- 🚫 **Not accepted:** spaces, ports (`example.com:8080`), IP addresses, wildcards in block rules and wildcards in the middle of a domain.
- ⚖️ **No contradictions.** A domain can't be both allowed and blocked. That includes wildcards: you can't block `ads.example.com` while `*.example.com` is allowed, and you can't allow `*.example.com` while one of its subdomains is in your Block list. StevenBlock tells you which rule is in the way.
- 📦 Up to **1,000** allow rules and **1,000** block rules, plus up to **200** timed rules.

### ⏳ Timed rules

Pick **⏳ 15 min**, **⏳ 1 hour** or **⏳ 1 day** before you tap **✅ Allow Domain** or **⛔ Block Domain**, and the rule removes itself on time — even across a reboot. It's the quick way to test whether a domain is the one that breaks something, or to let a site through for one visit. A timed rule shows a **⏳** tag with its end time. Adding the same timed rule again extends it. From the command line, add the minutes: `rule-add allow example.com 30`.

### 🧹 Keeping rules tidy

After every rebuild StevenBlock notes which allow rules don't match anything on your current lists and which block rules your lists already cover. A **💡 suggestion** offers to remove them in one tap, and **↩️ Undo** brings them back.

> [!IMPORTANT]
> Hosts files have **no wildcard support**, so a **Block** rule matches **exactly** the domain you enter: blocking `ads.example.com` does not block `tracker.ads.example.com`. Wildcard **allow** rules work because StevenBlock removes the matching entries while it builds the hosts file.

### 🔍 Check a domain

Type a domain, a URL or just a keyword and tap **🔍 Check this domain**:

- ⛔ **Blocked** — and by which list, add-on or rule. One tap on **✅ Allow it** fixes a false positive.
- ⏳ **Allow for 15 min** and **🚩 Report a false positive** sit next to **✅ Allow it** for domains your lists block.
- ✅ **Allowed** by one of your rules (with its end time when it's a timed rule) or by a fix pack — including which lists would block it otherwise.
- 👨‍👩‍👧 **Family Mode** — for the search and YouTube domains that are sent to their SafeSearch or Restricted Mode server.
- ✅ **Not blocked** — with **⛔ Block it** right there, and a count of blocked subdomains if there are any, plus **✅ Allow all subdomains**.
- 🔎 **A keyword** such as `facebook` lists the blocked domains that contain it. Tap one to check it.

### 📥 Import and 📤 export

**📤 Export rules** shows all of your rules as plain text to copy and keep. **📥 Import rules** takes that text back — or any list of domains:

```
allow example.com
allow *.cdn.example.com
block ads.example.net
```

Lines without `allow` or `block` are imported as the type you choose. Lines from a hosts file (`0.0.0.0 domain`) are imported as block rules, `+domain` as allow and `-domain` as block. You decide whether the import is **➕ added** to your current rules or **♻️ replaces** them, and the WebUI shows how many entries are valid before anything is saved.

After a rule change StevenBlock updates just the lines it affects, and rebuilds the hosts file from its cached copy of your lists when a change needs more — no download needed either way.

<a id="safety-net"></a>

## 🛟 Safety Net

Your hosts file is too important to gamble with, so StevenBlock checks everything twice:

1. **🔒 One task at a time.** A lock (with stale-lock detection) prevents two operations from colliding. Quick actions wait their turn for a moment; long downloads make the busy buttons unavailable.
2. **💾 Free space check** before every download.
3. **🔍 Download validation.** The server must answer **HTTP 200**, the file can't be empty or an HTML error page, it must contain enough valid entries (**at least 1,000** for a main list), it can't be larger than **64 MB**, and its size must match what the server announced. With the built-in downloader and with `curl`, lists must come over HTTPS all the way — a redirect to plain HTTP is refused.
4. **🧹 One-pass normalization** with `awk`: comments, blank lines and CRLF line endings are removed, every redirect becomes `0.0.0.0`, localhost and other system entries are skipped, invalid domains are dropped, and everything is lowercased and de-duplicated — within each list and across all of your lists.
5. **🧱 Staged changes.** New lists are prepared on the side. Nothing — not the cache, not your settings — is replaced until the new hosts file has been written and verified. If one add-on can't be refreshed during an update, its previous version stays in use and you're told about it.
6. **🗂️ Backups.** Before every list change the current hosts file is backed up, compressed. The last 3 backups are kept, and if the newest one is unusable the older ones are tried.
7. **✅ Verification.** The new file must start with the `127.0.0.1 localhost` and `::1 localhost ip6-localhost` lines and contain exactly the expected number of entries. If not, the backup is restored automatically.
8. **🧾 Checksum at every boot.** StevenBlock records a checksum after each change and compares it at boot. A truncated, tampered or missing hosts file is rebuilt from the cache before it is mounted.
9. **🔗 Mount check at every boot.** If Android isn't using StevenBlock's file and no other module provides one, StevenBlock bind-mounts it directly — `/system` itself is never written.
10. **🔏 Private DNS guard.** If Android's Private DNS is set to a provider hostname, that hostname is left out of the blocklist, so a list can never cut you off from your own DNS provider. Your own Block rule still wins if you add one.
11. **🛡️ Essential domains guard.** Android's connectivity checks, push notifications (FCM), Play services, time sync and the servers your lists are downloaded from are left out of the blocklist too, whatever a list contains. Your own Block rule still wins. **🔍 Check this domain** tells you when a domain is kept reachable this way.
12. **🧯 Unusual updates are held back.** A list that suddenly shrinks below half or grows to more than three times its size keeps its previous version until you confirm the new one.
13. **🧯 Connectivity Guard.** The connectivity check addresses your phone actually uses, read from Android's settings, and those of Xiaomi, Huawei, Honor, OPPO, OnePlus, realme and vivo are left out of the blocklist. On Android 9 and older, where a blocked check address can make Android drop the connection, StevenBlock also asks Android to check the connection after every list change and rolls back automatically when the new hosts file is to blame.
14. **🕘 History.** Your setup is saved before every change, so any of the last 30 can be brought back.
15. **📚 Signed catalog.** A list catalog downloaded from the StevenBlock repository is only used when its ECDSA signature matches the key built into the module.
16. **🧽 DNS cache flush.** StevenBlock tries the `ndc resolver` methods your Android version supports after a live change.
17. **📜 Nothing fails silently.** Every error appears in the WebUI and in the log, and **🩺 Health Check** re-verifies the whole setup whenever you ask.

<a id="privacy-security"></a>

## 🔒 Privacy & Security

- 🏠 **Local only.** When you open the WebUI with the Action button, its server listens on `127.0.0.1:9090` only — never on your network — and only while you use it. The built-in WebUI of KernelSU, KernelSU Next, SukiSU and APatch needs no server at all.
- 🔑 **Token protected.** Every server start creates a fresh random session token. It reaches your browser in the fragment of the link — the part browsers never send to a server — is removed from the address bar right away, and travels in the request body from then on. Requests without the right token, with a foreign `Host` or `Referer`, or with an unexpected method are rejected, so other apps and websites can't control StevenBlock.
- 🖼️ **No framing.** In a browser, the WebUI refuses to run inside another page.
- 🧱 **Locked-down backend.** The WebUI can only call a fixed list of commands. It never sends file paths or shell commands, and every input is validated again on the device. The only addresses it can pass along are the custom lists you add yourself: HTTPS only, a real domain name, a strict character set, and still nothing but `0.0.0.0` entries can come out of them.
- 📵 **Zero telemetry.** No analytics, no tracking, no accounts.
- 🔤 **No external requests from the WebUI.** Fonts, icons and code are all bundled in the module.
- 🌐 **The only network traffic** is downloading the lists you chose — and reading their first 8 KB for entry counts, dates and update checks — from their official sources, plus the small signed list catalog from the StevenBlock repository once a day during updates. **🚩 Report** opens GitHub in your browser only when you tap it.
- 🎬 **The Block Recorder stays on the device.** It only listens on `127.0.0.1`, reads nothing but the server name an app asked for, answers nothing, and keeps the recording in StevenBlock's private folder until you clear it or reboot.
- 🎯 **Lists can only block.** Every entry is rewritten to `0.0.0.0`, so even a tampered list can't redirect a domain to another server.
- 🔐 **Transport.** The built-in downloader and `curl` verify the server's certificate, the built-in downloader against Android's own certificate store. BusyBox `wget`, the last fallback, can't do that — which is exactly why lists can only block and never redirect.
- 🔔 **Notifications** are posted with Android's own `cmd notification` command and stay on your device. Apart from one check about a minute after each boot, nothing runs in the background for them.
- 🗄️ **Systemless.** StevenBlock never writes to `/system`. Its data lives in `/data/adb/stevenblock/` and is readable by root only.

<a id="command-line"></a>

## 💻 Command Line

Everything the WebUI does is available from a root shell — handy for Tasker, Termux or your own scripts:

```sh
su -c 'sh /data/adb/modules/stevenblock/sb.sh help'
```

Every command except `help` prints exactly one line of JSON — `{"ok":…,"code":"…","message":"…","data":{…}}` — and exits with `0` on success and `1` on failure.

| Command | What it does |
|---|---|
| `status` | Overall state: lists, counts, applied state, settings. |
| `lists` | The catalog of main lists and add-ons. |
| `apply <list>` | Switch the main list, for example `apply hagezi-pro`. |
| `try <list> [minutes]` · `try keep` · `try revert` | Try a list for 5 to 1,440 minutes (60 by default), keep it, or switch back now. |
| `update [force]` | Check every active list and download what changed. `force` also installs updates that were held back. |
| `addons <id,id,…>` | Set the active add-ons, for example `addons sb-gambling,hz-doh`. An empty value turns all of them off. |
| `packs <id,id,…>` | Set the active fix packs: `banking`, `microsoft`, `smarthome`. An empty value turns all of them off. |
| `family <0\|1> [strict\|moderate]` | Turn Family Mode on or off, or change the YouTube level. |
| `source-add <https-url> [name] [register]` · `source-del <id>` | Add or remove a custom list. `register` only saves it, without downloading. |
| `progress` · `wait [seconds]` · `cancel` | Follow, wait for or cancel the running task. |
| `rules` · `rule-add <allow\|block> <domain> [minutes]` · `rule-del <allow\|block> <domain>` | Manage domain rules. With minutes (1 to 10,080), the rule ends by itself. |
| `rules-import <allow,csv> <block,csv> [replace]` · `rules-prune <allow\|block>` | Import rules in bulk, or remove rules that no longer do anything. |
| `lookup <domain\|keyword>` | Explain whether and why a domain is blocked. |
| `enable` · `disable` | Turn blocking on or off. |
| `pause <minutes\|HH:MM>` · `resume` | Pause blocking for 1 to 1,440 minutes or until a time of day, or end the pause early. |
| `record start [minutes]` · `record stop` · `record clear` · `feed` | Run the Block Recorder for 1 to 30 minutes and read what it saw. |
| `ptest` · `bench` | Run the Protection Test or the Speed Test. |
| `advice` · `advice-dismiss <id>` | List the suggestions, or hide one. |
| `history` · `history-restore <id>` · `undo` | List earlier setups, bring one back, or undo the last change. |
| `profiles` · `profile-save <name> [id]` · `profile-put <name> <list> <id,id,…>` · `profile-apply <id>` · `profile-del <id>` | Manage profiles. |
| `schedule-add <days> <HHMM-HHMM> <profile-id>` · `schedule-del <id>` | Manage schedules. Days are digits from 1 (Monday) to 7 (Sunday), for example `schedule-add 12345 0900-1800 p-1a2b3c`. |
| `settings` · `set live <0\|1>` · `set autoupdate <0\|1\|3\|7>` · `set wifionly <0\|1>` · `set charging <0\|1>` · `set notify <0\|1>` · `set action <webui\|pause\|update>` | Read and change settings. |
| `conflict-disable <module>` | Turn off a module that also replaces the hosts file. |
| `backup [share\|save]` · `restore <list> <id,id,…> [family]` | Print, share or save your whole setup as text, or switch to the main list and add-ons of a backup. |
| `diag` · `repair` · `selftest` | Run the health check, rebuild the hosts file, or run the built-in tests in a sandbox. |
| `logs` · `logs-clear` · `reboot` | Housekeeping. |

Downloads run in the background. A typical script looks like this:

```sh
SB='sh /data/adb/modules/stevenblock/sb.sh'
su -c "$SB update" && su -c "$SB wait 300"
```

<a id="updating"></a>

## ⬆️ Updating

Your root manager shows new releases on the StevenBlock card. You can also install the new zip over the installed module by hand. Either way, reboot once afterwards.

- ♻️ **Everything is kept:** your main list, add-ons, custom lists, domain rules, settings and your enabled or disabled state. Nothing is downloaded again.
- 📝 **What changed** is listed in [CHANGELOG.md](CHANGELOG.md).

<a id="uninstall"></a>

## 🗑️ Uninstall

1. Open your root manager → **Modules** → StevenBlock → **Remove**.
2. **Reboot.**

On removal StevenBlock stops its WebUI server, its timer and the Block Recorder, then deletes `/data/adb/stevenblock/` with all of its lists, rules, profiles, history and temporary files. Because `/system` was never modified, your original hosts file is back after the reboot — no traces left. Want to keep your setup? Use **💾 Save to Downloads** in **⚙️ Settings → 💾 Backup** first.

<a id="faq"></a>

## 🧠 FAQ

<details>
<summary>❔ Can I use StevenBlock together with AdAway or Magisk's “Systemless hosts”?</summary>

Please don't. Only one module can provide `/system/etc/hosts`, so two hosts-based blockers fight over the same file. Turn off **Systemless hosts** in Magisk (it creates a module called “Systemless Hosts” — remove it in the Modules tab) and don't use AdAway's root (hosts) mode alongside StevenBlock. The installer, **📊 Check Status** and **🩺 Health Check** warn you when they spot a conflict.

</details>

<details>
<summary>❔ Do my changes need a reboot?</summary>

Usually not. With **⚡ live apply**, StevenBlock writes into the hosts file that is already mounted and then checks that Android really sees the new content. You only need a reboot when that check fails — typically because another module provides the hosts file — when you turned live apply off, or after installing or updating the module itself. The WebUI always tells you which case you're in. See [⚡ Live Apply](#live-apply).

</details>

<details>
<summary>❔ I use KernelSU, KernelSU Next, SukiSU or APatch and still see ads in Chrome. Why?</summary>

**Make sure to disable Umount for Chrome.** These managers can hide module changes from apps that aren't granted root — KernelSU, KernelSU Next and SukiSU do it by default with the **Umount modules** option. If it's active for your browser, the browser sees the original hosts file instead of StevenBlock's, and Chrome reads the hosts file itself.

**Fix:** open your root manager → **Superuser** → select **Chrome** (or Brave, Edge…) → switch the profile to **Custom** if needed → turn off **Umount modules**. On APatch the switch is called **Exclude modifications**. Then fully close and reopen the browser, and run **🧰 Tools → 🛡️ Protection Test** to confirm.

</details>

<details>
<summary>❔ Do browsers with “Secure DNS” bypass the hosts file?</summary>

They can. Chromium-based browsers (Chrome, Brave, Edge and others) have a built-in **Secure DNS** (DNS-over-HTTPS) option that can resolve domains on its own instead of through Android's resolver, which means your hosts file may be skipped.

**Fix in Chrome:** **Settings → Privacy and security → Use secure DNS → turn it off.** Or turn on the **🔐 Encrypted DNS bypass** add-on, which blocks the public DNS-over-HTTPS servers these browsers use. **🧰 Tools → 🛡️ Protection Test** finds every browser that has secure DNS with its own provider turned on. Android's own **Private DNS** setting is different: it doesn't bypass the hosts file, so you can keep using it — and StevenBlock makes sure your provider is never blocked.

</details>

<details>
<summary>❔ Is a bigger list always better?</summary>

No. Stricter lists block more but also break more, and size has a cost of its own: some ROMs read the whole hosts file on every lookup, so a file with more than a million entries can make name resolution noticeably slower. **🧰 Tools → ⚡ Speed Test** measures that cost on your phone. Start with a list that fits your needs, add the add-ons you actually want, try a stricter list with **🧪 Try** before you switch, and use **🔍 Check this domain** when something breaks.

</details>

<details>
<summary>❔ Why does the official YouTube app still show video ads?</summary>

Those ads are served from the same servers as the videos themselves. A hosts file blocks whole domains, so blocking them would also block the videos. That's a limitation of every hosts-based blocker. For ad-free YouTube, use a client with built-in ad blocking such as ReVanced. StevenBlock keeps handling everything else on your device.

</details>

<details>
<summary>❔ A website or app broke. What now?</summary>

1. 🎬 Start the **🧰 Tools → 🎬 Block Recorder**, open the app (or the website in Firefox) that broke, and come back: it lists every blocked domain the app tried to reach. Tap **⏳ 15 min** on a suspect to test it, and **✅ Allow** once you've found it.
2. 🔍 Know the domain? Type it into **🧩 Domain Rules** and tap **🔍 Check this domain**. If it or one of its subdomains is blocked, tap **✅ Allow it**, **⏳ Allow for 15 min** or **✅ Allow all subdomains**.
3. 🩹 A banking, Microsoft 365 or smart home app? Turn on the matching **🩹 fix pack**.
4. 🧪 Still not sure? **⏸️ Pause** blocking for 5 minutes and try again — with live apply that takes a second and no reboot, and blocking comes back by itself.
5. 🎚️ Using 🟠 Pro++ or 🔴 Ultimate? Step down to 🟡 Pro or 🔵 Normal — the stricter lists trade compatibility for blocking power.
6. 🚩 If a list blocks something it shouldn't, tap **🚩 Report a false positive** so the list's maintainer can fix it for everyone.

</details>

<details>
<summary>❔ Do I need a metamodule on KernelSU, SukiSU or APatch?</summary>

No. Recent releases of these root managers only mount module files through a metamodule, and some metamodules mount a copy of the module that was made during installation — so later list changes would never reach the system. StevenBlock checks at every boot, and after every change, whether `/system/etc/hosts` is its current file. If it isn't, and no other module provides a hosts file, StevenBlock bind-mounts its own file directly. **📊 Check Status** shows who mounted it under **🔗 Mounted by**.

</details>

<details>
<summary>❔ Does StevenBlock slow down my phone or drain my battery?</summary>

No background service runs for blocking — it's a static file read by Android's resolver. Downloading and processing a list takes a few seconds and only happens when you switch or update. The WebUI server only runs while you use it. Optional helpers only run for the features that need them: one sleeping timer wakes up for a moment every 15 minutes while auto-update is on (every minute when a pause, timed rule, trial or schedule is about to end); the Block Recorder runs only while it records; and with notifications on, one check runs shortly after boot. A sleeping timer doesn't keep the phone awake. Without these features, nothing runs at all.

</details>

<details>
<summary>❔ How much storage does it use?</summary>

Roughly the size of your hosts file plus a cache of similar size and three compressed backups — about 17 MB with HaGeZi Ultimate in our measurement. Lists you switched away from are kept compressed for instant switching, up to 50 MB; the least recently used ones are removed first. History, profiles and schedules take a few kilobytes.

</details>

<details>
<summary>❔ Does Family Mode work in every app?</summary>

It works for every app that looks up domains through Android's resolver or reads the hosts file — browsers and the Google, YouTube, Bing and DuckDuckGo apps included. Browsers that use their own secure DNS can get around it, which is why Family Mode turns on the **🔐 Encrypted DNS bypass** add-on, and the **🛡️ Protection Test** finds browsers with secure DNS turned on. It can't stop someone with root access from turning it off.

</details>

<details>
<summary>❔ What happens when a trial or a schedule ends while my phone is off?</summary>

StevenBlock catches up at the next boot: an expired trial switches back to your previous list, a schedule that ended brings back your usual setup, and timed rules that ran out are removed.

</details>

<a id="troubleshooting"></a>

## 🩺 Troubleshooting

Start with **🩺 Health Check** — it finds most problems on its own — and try **🛠️ Repair** when it reports one.

| Symptom | Solution |
|---|---|
| 🟡 “Not applied yet — reboot required” | Reboot. This appears when live apply is off or when Android couldn't be switched to the new file right away. |
| ⚠️ “Overridden by another module” | Another module provides `/system/etc/hosts` (often Magisk's Systemless hosts or AdAway). Tap **🧩 Fix it** in the banner to turn it off, or remove it in your root manager. **📊 Check Status** lists the conflicting modules. |
| 🔴 “Not active” | Android isn't using StevenBlock's hosts file. Tap **🛠️ Repair**, or reboot — StevenBlock mounts it at startup. If it stays, share the **📋 Report** from **🩺 Health Check** in the Telegram group. |
| 🧾 “The hosts file doesn't match what StevenBlock built” | Something else changed the file. Tap **🛠️ Repair**. |
| 🔏 “Your Private DNS provider … is blocked right now” | Tap **🛠️ Repair**. StevenBlock picks up the provider you set in Android and leaves it out of the blocklist. |
| 🔌 “WebUI server stopped” in the browser | The server stops after 10 minutes without activity. Tap **Action ▶️** again. |
| 🔑 “Session expired” or “Secure session required” | Open the WebUI from the **Action ▶️** button — each press creates a new secure link. |
| ❌ “Port 9090 is already in use by another app” | Another app is using port 9090. Close it (or reboot) and press **Action ▶️** again. |
| ❌ “BusyBox httpd isn't available” | Your BusyBox lacks `httpd`. Open the WebUI with KsuWebUI, MMRL or WebUI X instead. |
| 🌐 “Couldn't reach the list server” | Check your connection and try again. Your previous hosts file stays in place. |
| 🌐 “… couldn't be looked up (DNS lookup failed)” | The network's DNS didn't answer. The built-in downloader uses the same DNS as your apps, so check your connection or switch networks. If **🩺 Health Check** says BusyBox `wget` is in use, some networks block the DNS it uses. |
| 🔒 “… only accepts TLS 1.3 connections” | That list's server (hBlock) needs TLS 1.3, which the downloader on your device can't make. Pick another list. |
| 🧯 “… changed unusually … the previous version was kept” | A list shrank or grew far more than usual, so StevenBlock kept the version you had. If you expect the change, open **🔄 Update Lists** and tap **⬇️ Install anyway**, or run `update force`. |
| ⏸️ “Pausing needs live apply” | Pausing only works when changes take effect without a reboot. Use **⏻ Disable** instead, or turn **⚡ Live apply** on and fix what keeps it from working. |
| 🔔 No notifications appear | Make sure notifications for Android's **Shell** app are allowed in the system settings. Turning **🔔 Notifications** on sends a test notification. |
| 🧱 “The server sent a web page instead of a hosts list” | A captive portal or network filter answered instead of the list server. Sign in to the network or switch networks, then retry. |
| 🐘 “… is larger than 64 MB” | The list is too big for a hosts file. Pick a smaller edition of it. |
| 📉 “Only … valid entries were found” | The address doesn't point to a list StevenBlock can read. Use the list's hosts-format address. |
| ⏳ “Setup pending” after installing offline | Connect to the internet — StevenBlock retries automatically at boot — or tap **⬇️ Download now**. |
| ❌ “Couldn't fetch entry count” on a card | Tap **🔁 Retry** on the card or **🔄 Refresh** at the top of the list section. |
| 🔄 Auto-update is on but “the timer isn't running” | It starts at boot. Tap **🛠️ Repair**, or open **⚙️ Settings** and pick the interval again to start it right now. |
| 🔄 An automatic update doesn't run | With **📶 Only on Wi-Fi** or **🔌 Only while charging** on, a due update waits for that — the log says so once. |
| 🎬 “The Recorder couldn't start” | Another app already uses port 443 or 80 on this device. Close it and try again. The Recorder also needs active blocking and StevenBlock's Android helper. |
| 🎬 The Recorder shows nothing for a website | Chromium browsers drop blocked requests themselves. Try the site in Firefox, or use **🔍 Check this domain**. |
| 🧯 “StevenBlock rolled it back” after a list change | On Android 9 and older, Android couldn't confirm the internet connection with the new hosts file, so the previous one came back. Pick another list or check your allow rules. |
| 📺 Ads still show in a browser | **Make sure to disable Umount for Chrome** and your other browsers, and turn off their secure DNS — **🛡️ Protection Test** shows which one is to blame. See the FAQ. |

Still stuck? Open **🩺 Health Check → 📋 Report**, copy it and ask in the [Telegram group](https://t.me/stevenblockmodule).

<a id="for-developers"></a>

## 🛠️ For Developers

- 🧪 **Self-test.** `sh sb.sh selftest` runs the built-in tests — list catalog, list processing, compiling, verification, rules, incremental rule changes, timed rules, schedules, history, cache and Family Mode — in a sandbox, and the Android helper's own tests when it can start. It never touches your real setup.
- ☕ **Android helper.** `src/stevenblock/Fetch.java` is the downloader, resolver, speed test, network check, Block Recorder and signature check in one small class. `src/build.sh` tests it and rebuilds `bin/fetch.dex` (set `JAVA_HOME` and `R8_JAR`).
- 📚 **List catalog.** `catalog.txt` defines the main lists, add-ons, fix packs and notices. After editing it, raise the revision in its first line and sign it with `sh src/sign-catalog.sh <private-key.pem>`, which writes `catalog.sig`. Never remove a list from the catalog — mark it `retired` in the warning field instead, so nobody's setup breaks. The private key never goes into the repository.

<a id="credits"></a>

## 🙌 Credits

StevenBlock stands on the shoulders of these outstanding open-source projects:

- **[StevenBlack](https://github.com/StevenBlack/hosts)** — the unified hosts list behind our default, StevenBlack Main, and the fake news, gambling, adult content and social network extensions.
- **[hBlock](https://github.com/hectorm/hblock)** — merges many reputable blocklists into one hosts file.
- **[HaGeZi](https://github.com/hagezi/dns-blocklists)** — the Light, Normal, Pro, Pro++ and Ultimate lists, the Encrypted DNS bypass and Threat Intelligence feeds and the native tracker lists.
- **[Inter](https://github.com/rsms/inter)** by Rasmus Andersson — the typeface of the WebUI, bundled under the SIL Open Font License 1.1.

<a id="license"></a>

## 📄 License

StevenBlock is released under the **GNU General Public License v2.0** — see [LICENSE](LICENSE). The blocklists belong to their maintainers and are downloaded directly from their official sources. The Inter font is distributed under the SIL Open Font License 1.1; its license is included in `webroot/fonts/LICENSE.txt`.

<a id="support"></a>

## 💖 Support

StevenBlock is built and maintained in spare time. If it keeps your phone clean, fast and private, you can help:

- ⭐ **Star the repository** — it helps others find StevenBlock.
- 📣 **Share it** with friends who root their phones.
- 🐞 **Report bugs** with the **📋 Report** from **🩺 Health Check** — it contains everything that's needed, and your Private DNS address is shortened. The log part can include domains from your rules, so look it over before you share it.

<a id="community"></a>

## 💬 Community

Questions, ideas or just want to hang out with fellow performance purists? Join our **[Telegram group](https://t.me/stevenblockmodule)**! 🎉

---

<a id="watch-us-grow"></a>

## 🏆 Watch Us Grow

![Activities](https://repobeats.axiom.co/api/embed/359376e8fd59201ac45b1f13f73201c3be069b62.svg)

---

<a id="star-history"></a>

## ⭐ Star History

[![Star History Chart](https://api.star-history.com/svg?repos=mikropsoft/StevenBlock,Magisk-Modules-Alt-Repo/StevenBlock&type=Date)](https://star-history.com/#mikropsoft/StevenBlock&Magisk-Modules-Alt-Repo/StevenBlock&Date)

---

<img src="https://raw.githubusercontent.com/matfantinel/matfantinel/master/waves.svg" width="100%" height="100">
