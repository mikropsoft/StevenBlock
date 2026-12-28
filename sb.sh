#!/system/bin/sh

if [ "${SB_EXEC:-}" != "$$" ]; then
  for _bb in /data/adb/magisk/busybox /data/adb/ksu/bin/busybox /data/adb/ap/bin/busybox; do
    if [ -x "$_bb" ]; then
      SB_BB=$_bb
      SB_EXEC=$$
      ASH_STANDALONE=1
      export SB_BB SB_EXEC ASH_STANDALONE
      exec "$_bb" sh "$0" "$@"
    fi
  done
  SB_BB=none
  SB_EXEC=$$
  export SB_BB SB_EXEC
fi

umask 022
PATH=/system/bin:/system/xbin:/vendor/bin:${PATH:-/bin}
export PATH

SB_VER=v5.0
SB_VCODE=5000
SELF=$0
case $SELF in /*) ;; *) SELF=$(pwd)/$SELF ;; esac
MODDIR=${SB_MODDIR:-${SELF%/*}}
MODROOT=/data/adb/modules
DATA=${SB_DATA:-/data/adb/stevenblock}
CFG=$DATA/config
SEQF=$DATA/seq
PENDF=$DATA/reboot.pending
LOGF=$DATA/stevenblock.log
SRCF=$DATA/sources
SUMF=$DATA/hosts.sum
STATF=$DATA/stats
RULESD=$DATA/rules
ALLOWF=$RULESD/allow.list
BLOCKF=$RULESD/block.list
TEMPF=$RULESD/temp.list
CACHED=$DATA/cache
LISTSD=$CACHED/lists
METAD=$CACHED/meta
OLDCACHE=$CACHED/list.domains
BACKUPD=$DATA/backup
PROFD=$DATA/profiles
SCHEDF=$DATA/schedules
HISTD=$DATA/history
HUNDOD=$HISTD/.undo
USAGEF=$DATA/usage
RUND=$DATA/run
TMPD=$DATA/tmp
STAGED=$TMPD/stage
LOCKD=$RUND/lock
METALOCK=$RUND/meta.lock
OPF=$RUND/op
TIMERPID=$RUND/timer.pid
TIMERSLEEP=$RUND/timer.sleep
TIMERKICK=$RUND/timer.kick
UPDRETRY=$RUND/update.retry
RECD=$RUND/rec
RECPID=$RUND/rec.pid
FETCHF=$RUND/fetch
CATF=$MODDIR/catalog.txt
RCATF=$CACHED/catalog.txt
RCATSIG=$CACHED/catalog.sig
CATSH=$CACHED/catalog.sh
FAMF=$CACHED/family
CAPTF=$CACHED/captive
PTESTF=$CACHED/ptest
BENCHF=$CACHED/bench
UNUSEDF=$CACHED/unused
FETCH_DEX=$MODDIR/bin/fetch.dex
APP_PROCESS=/system/bin/app_process
DLPART=$TMPD/download.part
DLHDR=$TMPD/download.hdr
HOSTSD=$MODDIR/system/etc
HOSTS=$HOSTSD/hosts
PROP=$MODDIR/module.prop
SYS_HOSTS=/system/etc/hosts
INIT_HOSTS=/proc/1/root/system/etc/hosts
INIT_NS=/proc/1/ns/mnt
MOUNT_TARGET=/system/etc/hosts
MOUNTF=$RUND/mount
PORT=9090
IDLE_LIMIT=600
MAX_BYTES=67108864
RULE_MAX=1000
CUSTOM_MAX=8
LOG_MAX=500
STALE_DAYS=7
SCHED_TICK=900
PAUSE_MAX=1440
SANITY_DROP=50
SANITY_GROW=300
SANITY_MIN=10000
CACHE_MAX=52428800
HIST_MAX=30
TEMP_MAX=200
PROFILE_MAX=8
SCHED_MAX=8
REC_MAX=30
TRIAL_MAX=1440
FETCH_RETRY=600
FAMILY_TTL=604800
SETUP_TRIES=30
DL_MAX_POLLS=4500
CRIT_DOMAINS="connectivitycheck.gstatic.com connectivitycheck.android.com www.google.com clients3.google.com play.googleapis.com time.android.com android.clients.google.com play.google.com play-fe.googleapis.com accounts.google.com android.googleapis.com mtalk.google.com alt1-mtalk.google.com alt2-mtalk.google.com alt3-mtalk.google.com alt4-mtalk.google.com alt5-mtalk.google.com alt6-mtalk.google.com alt7-mtalk.google.com alt8-mtalk.google.com fcm.googleapis.com fcmregistrations.googleapis.com firebaseinstallations.googleapis.com"
OEM_CHECKS="www.gstatic.com connect.rom.miui.com connectivitycheck.platform.hicloud.com connectivitycheck.platform.hihonorcloud.com conn1.oppomobile.com conn2.oppomobile.com wifi.vivo.com.cn www.qualcomm.cn connectivitycheck.smartisan.com www.google.cn developers.google.cn"
FAMILY_ADDONS="sb-adult sb-gambling hz-doh"
FAMILY_GOOGLE="com ad ae com.af com.ag al am co.ao com.ar as at com.au az ba com.bd be bf bg com.bh bi bj com.bn com.bo com.br bs bt co.bw by com.bz ca cd cf cg ch ci co.ck cl cm cn com.co co.cr com.cu cv com.cy cz de dj dk dm com.do dz com.ec ee com.eg es com.et fi com.fj fm fr ga ge gg com.gh com.gi gl gm gr com.gt gy com.hk hn hr ht hu co.id ie co.il im co.in iq is it je com.jm jo co.jp co.ke com.kh ki kg co.kr com.kw kz la com.lb li lk co.ls lt lu lv com.ly co.ma md me mg mk ml com.mm mn com.mt mu mv mw com.mx com.my co.mz com.na com.ng com.ni ne nl no com.np nr nu co.nz com.om com.pa com.pe com.pg com.ph com.pk pl pn com.pr ps pt com.py com.qa ro rs ru rw com.sa com.sb sc se com.sg sh si sk com.sl sn so sm sr st com.sv td tg co.th com.tj tl tm tn to com.tr tt com.tw co.tz com.ua co.ug co.uk com.uy co.uz com.vc co.ve co.vi com.vn vu ws co.za co.zm co.zw cat"
FAMILY_YOUTUBE="www.youtube.com m.youtube.com youtubei.googleapis.com youtube.googleapis.com www.youtube-nocookie.com"
FAMILY_DDG="duckduckgo.com www.duckduckgo.com start.duckduckgo.com"
BROWSERS="com.android.chrome Chrome|com.chrome.beta Chrome Beta|com.chrome.dev Chrome Dev|com.chrome.canary Chrome Canary|org.chromium.chrome Chromium|com.brave.browser Brave|com.brave.browser_beta Brave Beta|com.microsoft.emmx Edge|com.vivaldi.browser Vivaldi|com.kiwibrowser.browser Kiwi|com.opera.browser Opera|com.sec.android.app.sbrowser Samsung Internet|com.mi.globalbrowser Mi Browser|com.yandex.browser Yandex Browser|com.duckduckgo.mobile.android DuckDuckGo|org.cromite.cromite Cromite|app.vanadium.browser Vanadium|com.ecosia.android Ecosia|org.mozilla.firefox Firefox|org.mozilla.firefox_beta Firefox Beta|org.mozilla.fenix Firefox Nightly|org.mozilla.focus Firefox Focus|org.mozilla.fennec_fdroid Fennec|us.spotco.fennec_dos Mull|io.github.forkmaintainers.iceraven Iceraven"
CAT_URL=https://raw.githubusercontent.com/mikropsoft/StevenBlock/main/catalog.txt
CAT_SIG_URL=https://raw.githubusercontent.com/mikropsoft/StevenBlock/main/catalog.sig
NOTE_ICON='iVBORw0KGgoAAAANSUhEUgAAAGAAAABgCAYAAADimHc4AAADQklEQVR42u2dbZGDMBCGTwISkIAEJFRCJSABB0hAQiREAhKQgIQ9mKHT3mdpsl+h787sn06vJe/DbbI02f0gog+4nUMEAAAAOAAAABwAXvJq9W71afdufw0AhP26eqC/LezvAQBGb1YfV1/ouC373zQAkOb16v3qM+XbvH9WDQDP4/oWPiLJWdy/owKAu18SQkyu3ULU5V0BbOFgYAoxHCFqsApRVktHr6a+pNUKMYHKs6ARoiSXjoNyXJecLwapJS13XO+cxHXJ+aLjnC+4lo6B3s8Cx5JWMzs9q2Vl3akAeuj+w3oAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAICvNu1j6IlvkwAAHLTul/F0AKBjwz9jCgAgayM93z4DAEbib94CgIyFg2PqAEBmtXNk28j2ngUA7MTnWIoCgKH4APBgWyg5ukkqIhO2E3/Eo4h7cnTb7Ho7uFGa+MUC+Ouirwmf1RqKXySAhZ6fCT5qR88GXwXDnyqAC8MFRybBPIhPlHiaJhVAy3DBE4NwnRPxXwmBbOcDOKzJEHBUvlausbCdkNFMmL5DeEV8rUMk6keUZiMIHsWfLQBwZpGvQDh6YFDz+FS0AMCdDXNB4Hy+I7oEzQVwERhILgQL8ZOXoLkAKuMnmV7Ep5ybJvfffXIEYTQSf8rRMBdALzywyrn4WfGfA0CjcHdVjsVPTsC4AHDmAykQrH+XmHP14wDQK8XZhvz9KNR7AFArT3iR/NSoqD0A8BCHLWzk0I4LQPuGAFpPALifDXm3yKUbJ4AWd799zbh3qJwVODWTqAd65ipaCzHXF5WomHjm82M9t15SZSunE4o/SWglWTd0OVnoaUoCoLUVRMvEmkJIly0+Q4Y8SmqkUTu65AQtSuujVTW9xEmZe6eGafn60iCoiK8JoCQIauJrAygBgqr4FgBuEDxOzJEMmvtYNrDxtEQdrXTw0BnPMmNeyLjznpdOeZNRvDfvtOepkZvmU9Tey7g9tjCMwhOtq5aGXntJbruNZ0bhZ3LQNa8kAI+T9JwpvOv2tiX1EZ7PJHxpAI525QteQ81ZAHxvGvfY0rwucSylAjiNQwQAAAA4AAAA3Mg/ASrg25p2R4xBAAAAAElFTkSuQmCC'
UA="StevenBlock/5.0 (+https://github.com/mikropsoft/StevenBlock)"
BASE_IDS=
ADDON_IDS=
PACK_IDS=
CAT_HOSTS=
CAT_REV=0
LOCAL_LINE='127.0.0.1 localhost'
LOCAL6_LINE='::1 localhost ip6-localhost'
MODE=cli
DL_TOOL=
DL_GZ=0
DL_PIDF=
NL='
'
CR=$(printf '\r')
TAB=$(printf '\t')

list_info() {
  L_KIND=base; L_GROUP=; L_LEVEL=; L_LEVELTXT=; L_ICON=; L_WARN=; L_MIN=1000; L_CUSTOM=0; L_TLS13=0; L_REPO=; L_URL=; L_NAME=; L_DESC=
  case $1 in
    c-[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]) custom_info "$1"; return ;;
    '' | *[!a-z0-9-]*) return 1 ;;
  esac
  cat_list "$1"
}

cat_list() { return 1; }
cat_pack() { return 1; }
cat_notices() { return 0; }

custom_info() {
  [ -f "$SRCF" ] || return 1
  while IFS='|' read -r _cu_i _cu_u _cu_n; do
    [ "$_cu_i" = "$1" ] || continue
    L_KIND=addon; L_GROUP=custom; L_ICON='🔗'; L_MIN=1; L_CUSTOM=1
    L_URL=$_cu_u
    L_NAME=$_cu_n
    L_DESC=${_cu_u#https://}
    return 0
  done < "$SRCF"
  return 1
}

custom_ids() {
  R_CUSTOM=
  [ -f "$SRCF" ] || return 0
  while IFS='|' read -r _ci_i _ci_u _ci_n; do
    case $_ci_i in c-????????) R_CUSTOM="$R_CUSTOM $_ci_i" ;; esac
  done < "$SRCF"
  R_CUSTOM=${R_CUSTOM# }
}

AWK_JESC='
BEGIN { ORS = ""; printf "\"" }
{
  if (NR > 1) printf "\\n"
  s = $0; o = ""; n = length(s)
  for (i = 1; i <= n; i++) {
    c = substr(s, i, 1)
    if (c == "\\") o = o "\\\\"
    else if (c == "\"") o = o "\\\""
    else if (c == "\t") o = o " "
    else if (c >= " ") o = o c
  }
  printf "%s", o
}
END { printf "\"" }'

AWK_ESC='
function esc(s,   o, i, c, n) {
  o = ""; n = length(s)
  for (i = 1; i <= n; i++) {
    c = substr(s, i, 1)
    if (c == "\\") o = o "\\\\"
    else if (c == "\"") o = o "\\\""
    else if (c >= " ") o = o c
  }
  return o
}'

AWK_RDOM='
function rdom(d,   n, i, L) {
  if (length(d) < 1 || length(d) > 253) return 0
  for (i = length(d); i > 0; i--) if (substr(d, i, 1) > "~") return 0
  n = split(d, L, ".")
  if (n < 2) return 0
  for (i = 1; i <= n; i++) {
    if (length(L[i]) < 1 || length(L[i]) > 63) return 0
    if (i < n) { if (L[i] !~ /^[a-z0-9_]([a-z0-9_-]*[a-z0-9_])?$/) return 0 }
    else if (L[i] !~ /^[a-z][a-z]+$/ && L[i] !~ /^xn--[a-z0-9]([a-z0-9-]*[a-z0-9])?$/) return 0
  }
  return 1
}'

AWK_VALID="$AWK_RDOM"'
{ exit rdom($0) ? 0 : 1 }'

AWK_CATALOG="$AWK_RDOM"'
function sq(s,   o, i, c, n) {
  o = ""; n = length(s)
  for (i = 1; i <= n; i++) {
    c = substr(s, i, 1)
    if (c == Q) o = o Q "\\" Q Q
    else if (c >= " ") o = o c
  }
  return Q o Q
}
function okid(s) { return s ~ /^[a-z0-9][a-z0-9-]*$/ && length(s) <= 32 && substr(s, 1, 2) != "c-" }
function nope() { bad = 1; exit }
BEGIN { FS = "|"; Q = sprintf("%c", 39) }
{ sub(/\r$/, "") }
NF < 2 && $1 ~ /^[ \t]*$/ { next }
!head {
  if ($1 != "catalog" || NF != 3 || $2 !~ /^[0-9]+$/ || $3 !~ /^[0-9]+$/ || $3 + 0 > vcode + 0) nope()
  head = 1; rev = $2 + 0
  next
}
$1 == "list" {
  if (NF != 14 || !okid($2) || ($2 in SEEN)) nope()
  if (($3 != "base" && $3 != "addon") || $4 !~ /^[a-z]+$/ || $5 !~ /^(green|blue|yellow|orange|red)?$/) nope()
  if ($8 !~ /^[a-z]*$/ || $9 !~ /^[0-9]+$/ || ($10 != "0" && $10 != "1")) nope()
  if ($11 != "" && $11 !~ /^[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+$/) nope()
  if ($12 !~ /^https:\/\/[A-Za-z0-9._~:\/?&=%+,@-]+$/ || length($12) > 300) nope()
  if ($13 == "" || length($13) > 60 || length($14) > 240 || length($6) > 40 || length($7) > 16) nope()
  SEEN[$2] = 1
  if ($3 == "base") BI = BI " " $2; else AI = AI " " $2
  h = $12; sub(/^https:\/\//, "", h); sub(/[\/?].*$/, "", h); sub(/:.*$/, "", h); h = tolower(h)
  if (!rdom(h)) nope()
  if (!(h in HS)) { HS[h] = 1; HO = HO " " h }
  C[++nc] = "    " $2 ") L_KIND=" $3 "; L_GROUP=" $4 "; L_LEVEL=" $5 "; L_LEVELTXT=" sq($6) "; L_ICON=" sq($7) "; L_WARN=" $8 "; L_MIN=" ($9 + 0) "; L_TLS13=" $10 "; L_REPO=" sq($11) "; L_URL=" sq($12) "; L_NAME=" sq($13) "; L_DESC=" sq($14) " ;;"
  next
}
$1 == "pack" {
  if (NF != 6 || !okid($2) || ($2 in PSEEN) || $4 == "" || length($4) > 60 || length($5) > 240 || length($3) > 16) nope()
  n = split($6, R, " ")
  if (n < 1 || n > 300) nope()
  for (i = 1; i <= n; i++) {
    r = R[i]
    if (substr(r, 1, 2) == "*.") r = substr(r, 3)
    if (!rdom(r)) nope()
  }
  PSEEN[$2] = 1
  PI = PI " " $2
  K[++nk] = "    " $2 ") P_ICON=" sq($3) "; P_NAME=" sq($4) "; P_DESC=" sq($5) "; P_RULES=" sq($6) "; P_COUNT=" n " ;;"
  next
}
$1 == "notice" {
  if (NF != 4 || !okid($2) || ($3 != "info" && $3 != "warn") || $4 == "" || length($4) > 240) nope()
  N[++nn] = $2 "|" $3 "|" $4
  next
}
{ nope() }
END {
  if (bad || !head || BI == "") exit 1
  print "CAT_STAMP=" sq(stamp)
  print "CAT_REV=" rev
  print "BASE_IDS=" sq(substr(BI, 2))
  print "ADDON_IDS=" sq(substr(AI, 2))
  print "PACK_IDS=" sq(substr(PI, 2))
  print "CAT_HOSTS=" sq(substr(HO, 2))
  print "cat_list() {"
  print "  case $1 in"
  for (i = 1; i <= nc; i++) print C[i]
  print "    *) return 1 ;;"
  print "  esac"
  print "}"
  print "cat_pack() {"
  print "  P_ICON=; P_NAME=; P_DESC=; P_RULES=; P_COUNT=0"
  print "  case $1 in"
  for (i = 1; i <= nk; i++) print K[i]
  print "    *) return 1 ;;"
  print "  esac"
  print "}"
  print "cat_notices() {"
  for (i = 1; i <= nn; i++) print "  printf " Q "%s\\n" Q " " sq(N[i])
  print "  return 0"
  print "}"
}'

AWK_NORM='
function toolong(d,   n, i, L) {
  if (length(d) > 253) return 1
  n = split(d, L, ".")
  for (i = 1; i <= n; i++) if (length(L[i]) > 63) return 1
  return 0
}
{
  if (index($0, "\r")) gsub(/\r/, "")
  c = index($0, "#")
  if (c) $0 = substr($0, 1, c - 1)
  if (NF < 2) {
    if (NF == 0) next
    s = 1
    if (substr($1, 1, 2) == "||") {
      d = $1
      if (d !~ /^\|\|[^\/^$*|]+\^$/) next
      $1 = substr(d, 3, length(d) - 3)
    }
  } else if ($1 == "0.0.0.0" || $1 == "127.0.0.1" || index($1, ":") || $1 ~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$/) s = 2
  else next
  for (f = s; f <= NF; f++) {
    d = tolower($f)
    if (d !~ /^([a-z0-9_]([a-z0-9_-]*[a-z0-9_])?\.)+[a-z]([a-z0-9-]*[a-z0-9])?$/) {
      if (substr(d, length(d)) != ".") continue
      d = substr(d, 1, length(d) - 1)
      if (d !~ /^([a-z0-9_]([a-z0-9_-]*[a-z0-9_])?\.)+[a-z]([a-z0-9-]*[a-z0-9])?$/) continue
    }
    if (seen[d]++) continue
    if (length(d) > 63 && toolong(d)) continue
    if (d == "localhost.localdomain") continue
    print d
    n++
  }
}
END { print n + 0 > cntf }'

AWK_COMPILE='
BEGIN {
  while ((getline l < allowf) > 0) {
    if (l == "" || (l in SEEN)) continue
    SEEN[l] = 1
    if (substr(l, 1, 2) == "*.") {
      l = substr(l, 3)
      AW[l] = 1
      naw++
      t = l
      while ((i = index(t, ".")) > 0) t = substr(t, i + 1)
      TL[t] = 1
    } else {
      A[l] = 1
      nae++
    }
  }
  close(allowf)
  while ((getline l < blockf) > 0) if (l != "" && !(l in B)) { B[l] = 1; BO[++nb] = l }
  close(blockf)
  k = split(guards, GL, " ")
  for (i = 1; i <= k; i++) if (GL[i] != "" && !(GL[i] in B) && !(GL[i] in G)) { G[GL[i]] = 1; ng++ }
  print local4
  print local6
  if (famf != "") {
    while ((getline l < famf) > 0) {
      split(l, FP, " ")
      if (FP[2] == "" || (FP[2] in B)) continue
      print FP[1] " " FP[2]
      F[FP[2]] = 1
      nfh++
      fl++
    }
    close(famf)
  }
  plain = (!ng && !nae && !naw && !nb && !nfh)
}
plain {
  print "0.0.0.0 " $0
  n++
  next
}
{
  d = $0
  if (nfh && (d in F)) next
  if (ng && (d in G)) { g++; next }
  if (nae && (d in A)) { na++; AH[d] = 1; next }
  if (naw && ($NF in TL)) {
    s = d
    hit = 0
    while (1) {
      if (s in AW) { hit = 1; break }
      i = index(s, ".")
      if (!i) break
      s = substr(s, i + 1)
    }
    if (hit) { na++; WH[s] = 1; next }
  }
  if (nb && (d in B)) BS[d] = 1
  print "0.0.0.0 " d
  n++
}
END {
  for (i = 1; i <= nb; i++) {
    if (BO[i] in BS) continue
    print "0.0.0.0 " BO[i]
    n++
    nbr++
  }
  printf "TOTAL=%d\nALLOWED=%d\nBLOCKED=%d\nGUARDED=%d\nFAMILY=%d\n", n, na, nbr, g, fl > statf
  if (unusedf != "") {
    printf "" > unusedf
    for (x in A) if (!(x in AH)) print "a " x > unusedf
    for (x in AW) if (!(x in WH)) print "a *." x > unusedf
    for (x in BS) print "b " x > unusedf
  }
}'

AWK_MERGE='
BEGIN {
  ns = split(addons, SF, " ")
  for (i = 1; i <= ns; i++) {
    while ((getline l < SF[i]) > 0) if (l != "" && !(l in X)) X[l] = i
    close(SF[i])
  }
}
{
  nbase++
  if ($0 in X) X[$0] = 0
}
END {
  printf "" > outf
  for (i = 1; i <= ns; i++) {
    while ((getline l < SF[i]) > 0) {
      if (l == "" || X[l] != i) continue
      print l > outf
      X[l] = -1
      C[i]++
    }
    close(SF[i])
  }
  printf "BASE=%d\n", nbase > statf
  for (i = 1; i <= ns; i++) printf "ADDON%d=%d\n", i, C[i] + 0 > statf
}'

AWK_VERIFY='
NR == 1 { if ($0 != local4) { bad = 1; exit } next }
NR == 2 { if ($0 != local6) { bad = 1; exit } next }
NR <= fam + 2 { if (NF != 2 || $1 == "0.0.0.0" || $1 !~ /^[0-9a-f.:]+$/) { bad = 1; exit } next }
{ if (NF != 2 || $1 != "0.0.0.0") { bad = 1; exit } }
END { exit (bad || NR != want + fam + 2) ? 1 : 0 }'

AWK_RULES="$AWK_RDOM"'
function covered(d,   i, s) {
  s = d
  while (1) {
    if (s in AW) return s
    i = index(s, ".")
    if (!i) return ""
    s = substr(s, i + 1)
  }
}
function blockunder(b,   k, n) {
  n = length(b)
  for (k in B) if (k == b || (length(k) > n && substr(k, length(k) - n) == "." b)) return k
  return ""
}
function rej(why, ref) { lastrej = why; lastref = ref }
BEGIN {
  if (mode != "replace") {
    while ((getline l < allowf) > 0) {
      if (l == "" || (l in A)) continue
      A[l] = 1; AO[++na] = l
      if (substr(l, 1, 2) == "*.") AW[substr(l, 3)] = 1
    }
    close(allowf)
    while ((getline l < blockf) > 0) {
      if (l == "" || (l in B)) continue
      B[l] = 1; BO[++nb] = l
    }
    close(blockf)
  }
}
{
  t = $1
  d = tolower($2)
  if (NF != 2 || (t != "a" && t != "b")) { invalid++; rej("invalid", ""); next }
  if (substr(d, length(d)) == ".") d = substr(d, 1, length(d) - 1)
  w = (substr(d, 1, 2) == "*.")
  base = w ? substr(d, 3) : d
  if (!rdom(base) || (w && t == "b")) { invalid++; rej("invalid", d); next }
  if (t == "a") {
    if (d in A) { dup++; rej("exists", d); next }
    if (!w) {
      c = covered(base)
      if (c != "") { dup++; rej("covered", "*." c); next }
      if (d in B) { conflict++; rej("conflict", d); next }
    } else {
      c = blockunder(base)
      if (c != "") { conflict++; rej("covers", c); next }
    }
    if (na >= max) { limit++; rej("limit", d); next }
    A[d] = 1; AO[++na] = d; adda++
    if (w) AW[base] = 1
  } else {
    if (d in B) { dup++; rej("exists", d); next }
    if (d in A) { conflict++; rej("conflict", d); next }
    c = covered(d)
    if (c != "") { conflict++; rej("blocked_by_wildcard", "*." c); next }
    if (nb >= max) { limit++; rej("limit", d); next }
    B[d] = 1; BO[++nb] = d; addb++
  }
}
END {
  printf "" > outa
  printf "" > outb
  for (i = 1; i <= na; i++) print AO[i] > outa
  for (i = 1; i <= nb; i++) print BO[i] > outb
  printf "ADDED_A=%d\nADDED_B=%d\nINVALID=%d\nDUP=%d\nCONFLICT=%d\nLIMIT=%d\nLASTREJ=%s\nLASTREF=%s\n", adda, addb, invalid, dup, conflict, limit, lastrej, lastref
}'

AWK_HEAD='
{ l = $0; sub(/\r$/, "", l) }
l !~ /^[ \t]*[#!]/ { next }
{ x = tolower(l) }
cnt == "" && x ~ /(number of (unique )?(domains|entries)|blocked domains|total (domains|entries)|entries)[ \t]*:/ {
  v = l; sub(/^[^:]*:[ \t]*/, "", v); gsub(/[,. _]/, "", v)
  if (v ~ /^[0-9]+$/) cnt = v
}
dt == "" && x ~ /^[ \t]*[#!][ \t]*(date|last[ -]modified|last updated|updated)[ \t]*:/ {
  v = l; sub(/^[^:]*:[ \t]*/, "", v); dt = v
}
END { print cnt; print dt }'

AWK_DATE='
function civ(y, m, d,   era, yoe, doy, doe) {
  y -= (m <= 2)
  era = int((y >= 0 ? y : y - 399) / 400)
  yoe = y - era * 400
  doy = int((153 * (m + (m > 2 ? -3 : 9)) + 2) / 5) + d - 1
  doe = yoe * 365 + int(yoe / 4) - int(yoe / 100) + doy
  return era * 146097 + doe - 719468
}
BEGIN {
  split("jan feb mar apr may jun jul aug sep oct nov dec", MN, " ")
  for (i = 1; i <= 12; i++) MI[MN[i]] = i
}
NR == 1 {
  s = tolower($0)
  gsub(/[(),]/, " ", s)
  y = 0; m = 0; d = 0; hh = 0; mm = 0; ss = 0; off = 0
  if (match(s, /[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]/)) {
    y = substr(s, RSTART, 4) + 0; m = substr(s, RSTART + 5, 2) + 0; d = substr(s, RSTART + 8, 2) + 0
    s = substr(s, 1, RSTART - 1) " " substr(s, RSTART + 10)
  }
  n = split(s, T, /[ \t]+/)
  for (i = 1; i <= n; i++) {
    t = T[i]
    sub(/^t/, "", t)
    if (t == "") continue
    if (t ~ /^[0-9]+:[0-9]+/) {
      split(t, P, ":"); hh = P[1] + 0; mm = P[2] + 0; ss = (P[3] ~ /^[0-9]/) ? int(P[3]) : 0
      if (match(t, /[+-][0-9][0-9]:?[0-9][0-9]$/)) {
        o = substr(t, RSTART); gsub(/:/, "", o)
        off = (substr(o, 2, 2) * 3600 + substr(o, 4, 2) * 60) * (substr(o, 1, 1) == "-" ? -1 : 1)
      }
    }
    else if (t ~ /^[0-9][0-9][0-9][0-9]$/ && !y) y = t + 0
    else if (t ~ /^[0-9][0-9]?$/ && !d) d = t + 0
    else if ((substr(t, 1, 3) in MI) && !m) m = MI[substr(t, 1, 3)]
    else if (t ~ /^[+-][0-9][0-9][0-9][0-9]$/) off = (substr(t, 2, 2) * 3600 + substr(t, 4, 2) * 60) * (substr(t, 1, 1) == "-" ? -1 : 1)
  }
  if (y < 1990 || m < 1 || m > 12 || d < 1 || d > 31 || hh > 23 || mm > 59) exit
  printf "%.0f\n", civ(y, m, d) * 86400 + hh * 3600 + mm * 60 + ss - off
  exit
}'

AWK_HDR='
{ l = $0; sub(/\r$/, "", l); sub(/^[ \t]+/, "", l); x = tolower(l) }
x ~ /^http\/[0-9.]+[ \t]+[0-9][0-9][0-9]/ { split(l, p, /[ \t]+/); code = p[2]; cl = ""; tot = ""; et = ""; lm = ""; enc = ""; next }
x ~ /^content-length:/ { v = l; sub(/^[^:]*:[ \t]*/, "", v); if (v ~ /^[0-9]+$/) cl = v; next }
x ~ /^content-range:/ { v = l; sub(/^.*\//, "", v); if (v ~ /^[0-9]+$/) tot = v; next }
x ~ /^content-encoding:/ { v = x; sub(/^[^:]*:[ \t]*/, "", v); if (v != "identity") enc = v; next }
x ~ /^etag:/ { v = l; sub(/^[^:]*:[ \t]*/, "", v); sub(/^[Ww]\//, "", v); et = v; next }
x ~ /^last-modified:/ { v = l; sub(/^[^:]*:[ \t]*/, "", v); lm = v; next }
END { if (tot == "" && code == "200" && enc == "") tot = cl; print code; print cl; print tot; print et; print lm; print enc }'

AWK_OPJSON="$AWK_ESC"'
{ i = index($0, "="); if (i) O[substr($0, 1, i - 1)] = substr($0, i + 1) }
END {
  while ((getline l < hdr) > 0) {
    sub(/\r$/, "", l); sub(/^[ \t]+/, "", l); x = tolower(l)
    if (x ~ /^http\/[0-9.]+[ \t]+[0-9]/) { cl = ""; enc = "" }
    else if (x ~ /^content-length:/) { v = l; sub(/^[^:]*:[ \t]*/, "", v); if (v ~ /^[0-9]+$/) cl = v }
    else if (x ~ /^content-encoding:/) { v = x; sub(/^[^:]*:[ \t]*/, "", v); if (v != "identity") enc = v }
  }
  st = O["STATE"]; run = 0
  if (st == "running") { if (alive == 1) run = 1; else st = "interrupted" }
  ph = O["PHASE"]
  tot = O["TOTAL"] + 0
  if (!tot && cl != "" && enc == "") tot = cl + 0
  can = "false"
  if (run && (ph == "prepare" || ph == "check" || ph == "download" || ph == "verify" || ph == "optimize")) can = "true"
  printf "{\"running\":%s,\"state\":\"%s\",\"kind\":\"%s\",\"list\":\"%s\",\"phase\":\"%s\",\"code\":\"%s\",\"message\":\"%s\",\"seq\":%.0f,\"bytes\":%.0f,\"total\":%.0f,\"domains\":%.0f,\"reboot\":%s,\"live\":%s,\"started\":%.0f,\"ended\":%.0f,\"cancellable\":%s,\"cancelling\":%s,\"item\":%d,\"items\":%d,\"source\":\"%s\",\"sourceName\":\"%s\",\"warn\":%d,\"held\":\"%s\",\"added\":%.0f,\"removed\":%.0f,\"diff\":\"%s\"}", (run ? "true" : "false"), esc(st), esc(O["KIND"]), esc(O["LIST"]), esc(ph), esc(O["CODE"]), esc(O["MSG"]), O["SEQ"] + 0, (run ? bytes + 0 : 0), tot, O["DOMAINS"] + 0, (O["REBOOT"] == "1" ? "true" : "false"), (O["LIVE"] == "1" ? "true" : "false"), O["START"] + 0, O["END"] + 0, can, (cancelling == 1 && run ? "true" : "false"), O["ITEM"] + 0, O["ITEMS"] + 0, esc(O["SRC"]), esc(O["SRCNAME"]), O["WARN"] + 0, esc(O["HELD"]), O["ADDED"] + 0, O["REMOVED"] + 0, esc(O["DIFF"])
}'

AWK_LOGS="$AWK_ESC"'
BEGIN { ORS = ""; printf "[" }
{
  i = index($0, "|"); if (!i) next
  t = substr($0, 1, i - 1); r = substr($0, i + 1)
  j = index(r, "|"); if (!j) next
  lv = substr(r, 1, j - 1); m = substr(r, j + 1)
  if (t !~ /^[0-9]+$/) next
  if (lv != "INFO" && lv != "WARN" && lv != "ERROR") lv = "INFO"
  printf "%s{\"t\":%s,\"l\":\"%s\",\"m\":\"%s\"}", (n++ ? "," : ""), t, lv, esc(m)
}
END { printf "]" }'

AWK_QUERY='
BEGIN {
  for (i = 32; i < 127; i++) H[sprintf("%02x", i)] = sprintf("%c", i)
  for (i = 128; i < 256; i++) H[sprintf("%02x", i)] = sprintf("\\0%03o", i)
  H["5c"] = "\\\\"
}
function dec(s,   o, i, c, h) {
  o = ""
  for (i = 1; i <= length(s); i++) {
    c = substr(s, i, 1)
    if (c == "%") {
      h = tolower(substr(s, i + 1, 2))
      if (!(h in H)) return "\001"
      c = H[h]; i += 2
    } else if (c == "+") c = " "
    else if (c == "\\") c = "\\\\"
    o = o c
  }
  return o
}
{
  n = split($0, P, "&")
  for (i = 1; i <= n; i++) {
    k = P[i]; v = ""
    j = index(k, "=")
    if (j) { v = substr(k, j + 1); k = substr(k, 1, j - 1) }
    if (k == "t" || k == "c" || k == "a" || k == "b" || k == "d") V[k] = dec(v)
  }
}
END { print V["t"]; print V["c"]; print V["a"]; print V["b"]; print V["d"] }'

AWK_JARR='
BEGIN { ORS = ""; printf "[" }
NF { printf "%s\"%s\"", (n++ ? "," : ""), $1 }
END { printf "]" }'

AWK_SCHED='
function has(days, d) { return index(days, d "") > 0 }
BEGIN { FS = "|"; best = "" }
$1 ~ /^s-[0-9a-f]+$/ && $2 ~ /^[1-7]+$/ && $3 ~ /^[0-9][0-9][0-9][0-9]$/ && $4 ~ /^[0-9][0-9][0-9][0-9]$/ {
  s = int($3 / 100) * 60 + $3 % 100
  e = int($4 / 100) * 60 + $4 % 100
  if (s == e || s >= 1440 || e >= 1440) next
  m = int(sod / 60)
  yd = (wd == 1) ? 7 : wd - 1
  if (s < e) act = has($2, wd) && m >= s && m < e
  else act = (has($2, wd) && m >= s) || (has($2, yd) && m < e)
  if (act && best == "") { best = $1; bp = $5 }
  base = now - sod
  for (k = -1; k <= 7; k++) {
    d = ((wd - 1 + k) % 7 + 7) % 7 + 1
    if (!has($2, d)) continue
    t0 = base + k * 86400 + s * 60
    t1 = base + k * 86400 + e * 60 + (e <= s ? 86400 : 0)
    if (t0 > now && (!nx || t0 < nx)) nx = t0
    if (t1 > now && (!nx || t1 < nx)) nx = t1
  }
}
END { print (best == "" ? "-" : best); printf "%.0f\n", nx + 0; print (best == "" ? "-" : bp) }'

AWK_DIFF='
NR == FNR { if ($0 != "") O[$0] = 1; next }
$0 != "" {
  if ($0 in O) delete O[$0]
  else { add++; if (add <= 5) S = S " +" $0 }
}
END {
  for (x in O) { rem++; if (rem <= 5) S = S " -" x }
  printf "ADDED=%d\nREMOVED=%d\nSAMPLE=%s\n", add, rem, substr(S, 2)
}'

AWK_FEED="$AWK_ESC"'
BEGIN {
  FS = "|"
  while ((getline l < pk) > 0) {
    split(l, P, " ")
    if (P[2] !~ /^[0-9]+$/) continue
    if (P[2] in N) NM[P[2]]++
    else N[P[2]] = P[1]
  }
  close(pk)
  while ((getline l < srcf) > 0) {
    i = index(l, "|")
    if (i > 1) S[substr(l, 1, i - 1)] = substr(l, i + 1)
  }
  close(srcf)
}
NF == 6 && $1 ~ /^-?[0-9]+$/ && $3 ~ /^[0-9]+$/ {
  u = $1 + 0
  if (!(u in T)) {
    if (nu >= 60) next
    UO[++nu] = u
    T[u] = 0
  }
  if (DC[u] >= 120) next
  T[u] += $3
  DC[u]++
  D[u] = D[u] (DC[u] > 1 ? "," : "") sprintf("{\"d\":\"%s\",\"n\":%d,\"first\":%.0f,\"last\":%.0f,\"port\":%d,\"src\":\"%s\"}", esc($2), $3, $4, $5, $6, esc(S[$2]))
}
function who(u,   a) {
  if (u < 0) return ""
  if (u == 0) return "root"
  if (u == 1000) return "android"
  a = u % 100000
  if (a >= 90000) return "isolated"
  if (a in N) return N[a] ((a in NM) ? " +" NM[a] : "")
  return "uid " u
}
END {
  ORS = ""
  printf "["
  for (i = 1; i <= nu; i++) {
    u = UO[i]
    printf "%s{\"uid\":%d,\"pkg\":\"%s\",\"total\":%d,\"domains\":[%s]}", (i > 1 ? "," : ""), u, esc(who(u)), T[u], D[u]
  }
  printf "]"
}'

AWK_TEMPJ='
BEGIN { FS = "|"; ORS = ""; printf "[" }
$1 ~ /^[0-9]+$/ && $1 > now && ($2 == "a" || $2 == "b") && $3 != "" {
  printf "%s{\"type\":\"%s\",\"domain\":\"%s\",\"until\":%s}", (n++ ? "," : ""), ($2 == "a" ? "allow" : "block"), $3, $1
}
END { printf "]" }'

AWK_HIST="$AWK_ESC"'
function flush(   id, t) {
  if (!ok) return
  id = f; sub(/^.*\//, "", id); sub(/\.txt$/, "", id)
  t = id; sub(/\..*$/, "", t)
  printf "%s{\"id\":\"%s\",\"time\":%s,\"note\":\"%s\",\"list\":\"%s\",\"addons\":%d,\"packs\":%d,\"family\":%s,\"allow\":%d,\"block\":%d,\"temp\":%d}", (n++ ? "," : ""), id, t + 0, esc(note), esc(list), na, np, (fam == "1" ? "true" : "false"), nal, nbl, nt
}
BEGIN { ORS = ""; printf "[" }
FNR == 1 { flush(); f = FILENAME; ok = ($0 == "stevenblock-snapshot 1"); note = ""; list = ""; na = 0; np = 0; fam = "0"; nal = 0; nbl = 0; nt = 0; next }
$1 == "note" { note = substr($0, 6); next }
$1 == "list" { list = $2; next }
$1 == "addons" { na = NF - 1; next }
$1 == "packs" { np = NF - 1; next }
$1 == "family" { fam = $2; next }
$1 == "allow" { nal++; next }
$1 == "block" { nbl++; next }
$1 == "temp" { if ($2 > now) nt++; next }
END { flush(); printf "]" }'

now() { date +%s; }
nap() { sleep "$1" 2>/dev/null || sleep 1; }
is_num() { case $1 in '' | *[!0-9]*) return 1 ;; esac; return 0; }
has() { command -v "$1" >/dev/null 2>&1; }
say() { [ "$MODE" = install ] && printf '%s\n' "$1"; return 0; }
fsize() { _fs=$(stat -c %s "$1" 2>/dev/null); is_num "$_fs" || _fs=0; printf '%s' "$_fs"; }
fmt_num() { printf '%s\n' "${1:-0}" | awk '{ n = $1 ""; o = ""; while (length(n) > 3) { o = "," substr(n, length(n) - 2) o; n = substr(n, 1, length(n) - 3) } print n o }'; }
fmt_mb() { awk -v b="${1:-0}" 'BEGIN { printf "%.1f MB", b / 1048576 }'; }
clean_val() { printf '%s' "$1" | tr -d '\000-\037\134\177' | cut -c1-200; }
boot_id() { cat /proc/sys/kernel/random/boot_id 2>/dev/null; }
plural() { if [ "$1" = 1 ]; then printf '%s' "$2"; else printf '%s' "$3"; fi; }

count_lines() {
  R_LINES=0
  [ -s "$1" ] || return 0
  R_LINES=$(grep -c . "$1" 2>/dev/null)
  is_num "$R_LINES" || R_LINES=0
}

word_in() {
  case " $2 " in *" $1 "*) return 0 ;; esac
  return 1
}

pid_match() { is_num "$1" && [ -d "/proc/$1" ] && grep -qE -e "$2" "/proc/$1/cmdline" 2>/dev/null; }

fmt_clock() {
  _fc=
  [ -x /system/bin/date ] && _fc=$(/system/bin/date -d "@$1" +%H:%M 2>/dev/null)
  [ -n "$_fc" ] || _fc=$(date -d "@$1" +%H:%M 2>/dev/null)
  printf '%s' "$_fc"
}

local_now() {
  _ln=
  [ -x /system/bin/date ] && _ln=$(/system/bin/date +'%s %u %H %M %S' 2>/dev/null)
  [ -n "$_ln" ] || _ln=$(date +'%s %u %H %M %S' 2>/dev/null)
  set -- $_ln
  if [ "$#" -lt 5 ]; then
    R_NOW=$(now); R_WD=1; R_SOD=0
    return 1
  fi
  R_NOW=$1
  R_WD=$2
  R_SOD=$(( ${3#0} * 3600 + ${4#0} * 60 + ${5#0} ))
}

cat_rev() {
  _cv=
  [ -s "$1" ] && IFS='|' read -r _cv_k _cv _cv_r < "$1"
  is_num "$_cv" || _cv=0
  printf '%s' "$_cv"
}

java_run() {
  _jr_t=$1
  shift
  fetch_ready || return 1
  CLASSPATH=$FETCH_DEX timeout "$_jr_t" "$APP_PROCESS" /system/bin --nice-name=sbfetch stevenblock.Fetch "$@" 2>/dev/null
}

catalog_build() {
  awk -v stamp="$2" -v vcode="$SB_VCODE" "$AWK_CATALOG" "$1" > "$3.tmp.$$" 2>/dev/null && [ -s "$3.tmp.$$" ] && mv -f "$3.tmp.$$" "$3" && return 0
  rm -f "$3.tmp.$$"
  return 1
}

catalog_load() {
  _ct_src=$CATF
  if [ -s "$RCATF" ] && [ -s "$RCATSIG" ]; then
    if [ "$(cat_rev "$RCATF")" -gt "$(cat_rev "$CATF")" ]; then
      _ct_src=$RCATF
    else
      rm -f "$RCATF" "$RCATSIG"
    fi
  fi
  while :; do
    _ct_stamp="$SB_VCODE:$_ct_src:$(fsize "$_ct_src"):$(stat -c %Y "$_ct_src" 2>/dev/null)"
    _ct_l=
    [ -s "$CATSH" ] && IFS= read -r _ct_l < "$CATSH"
    if [ "$_ct_l" = "CAT_STAMP='$_ct_stamp'" ] || { [ -d "$CACHED" ] && catalog_build "$_ct_src" "$_ct_stamp" "$CATSH"; }; then
      . "$CATSH"
      return 0
    fi
    if [ "$_ct_src" = "$CATF" ]; then
      [ -d "$CACHED" ] || return 1
      catalog_build "$CATF" "$_ct_stamp" "$TMPD/catalog.sh" && . "$TMPD/catalog.sh" && return 0
      return 1
    fi
    rm -f "$RCATF" "$RCATSIG"
    log WARN "The downloaded list catalog couldn’t be read, so the built-in catalog is used"
    _ct_src=$CATF
  done
}

catalog_refresh() {
  _cr_s=0
  [ -f "$CACHED/catalog.checked" ] && read -r _cr_s < "$CACHED/catalog.checked"
  is_num "$_cr_s" || _cr_s=0
  [ "${1:-}" = force ] || [ $(($(now) - _cr_s)) -ge 86400 ] || [ $(($(now) - _cr_s)) -lt 0 ] || return 0
  fetch_ready || return 0
  now > "$CACHED/catalog.checked"
  _cr_t=$TMPD/catalog.new
  rm -f "$_cr_t" "$_cr_t.sig"
  if ! dl_get "$CAT_URL" "$_cr_t" "$_cr_t.hdr" full || [ "$(fsize "$_cr_t")" -gt 262144 ]; then
    rm -f "$_cr_t" "$_cr_t.hdr" "$_cr_t.hdr.err"
    return 0
  fi
  _cr_r=$(awk -F'|' 'NR == 1 && $1 == "catalog" { print $2 }' "$_cr_t" 2>/dev/null)
  if ! is_num "$_cr_r" || [ "$_cr_r" -le "$CAT_REV" ] || ! dl_get "$CAT_SIG_URL" "$_cr_t.sig" "$_cr_t.hdr" full; then
    rm -f "$_cr_t" "$_cr_t.sig" "$_cr_t.hdr" "$_cr_t.hdr.err"
    return 0
  fi
  rm -f "$_cr_t.hdr" "$_cr_t.hdr.err"
  case $(java_run 20 verify "$_cr_t" "$_cr_t.sig") in
    ok) ;;
    *)
      rm -f "$_cr_t" "$_cr_t.sig"
      log WARN "A downloaded list catalog had an invalid signature and was ignored"
      return 0
      ;;
  esac
  if ! catalog_build "$_cr_t" check "$TMPD/catalog.check"; then
    rm -f "$_cr_t" "$_cr_t.sig" "$TMPD/catalog.check"
    log WARN "A downloaded list catalog couldn’t be read and was ignored"
    return 0
  fi
  rm -f "$TMPD/catalog.check"
  mv -f "$_cr_t" "$RCATF" && mv -f "$_cr_t.sig" "$RCATSIG"
  catalog_load
  log INFO "The list catalog was updated to revision $_cr_r"
  return 0
}

ensure_dirs() {
  mkdir -p "$RULESD" "$METAD" "$LISTSD" "$BACKUPD" "$PROFD" "$HISTD" "$RUND" "$TMPD" 2>/dev/null
  chmod 0700 "$DATA" 2>/dev/null
  [ -f "$ALLOWF" ] || : > "$ALLOWF"
  [ -f "$BLOCKF" ] || : > "$BLOCKF"
  [ -f "$TEMPF" ] || : > "$TEMPF"
}

log() {
  _lg_m=$2
  case $_lg_m in *"$NL"* | *"$CR"* | *"$TAB"*) _lg_m=$(printf '%s' "$_lg_m" | tr '\r\n\t' '   ') ;; esac
  [ -d "$DATA" ] || return 0
  printf '%s|%s|%s\n' "$(date +%s)" "$1" "$_lg_m" >> "$LOGF" 2>/dev/null || return 0
  _lg_n=$(wc -l < "$LOGF" 2>/dev/null)
  if is_num "$_lg_n" && [ "$_lg_n" -gt "$LOG_MAX" ]; then
    tail -n "$LOG_MAX" "$LOGF" > "$LOGF.trim.$$" 2>/dev/null && mv -f "$LOGF.trim.$$" "$LOGF"
    rm -f "$LOGF.trim.$$" 2>/dev/null
  fi
  return 0
}

js() {
  case $1 in
    *\\* | *\"* | *[[:cntrl:]]*) JS=$(printf '%s' "$1" | awk "$AWK_JESC") ;;
    *) JS="\"$1\"" ;;
  esac
}

jnum() { if is_num "$1"; then JN=$1; else JN=null; fi; }
jbool() { if [ "$1" = 1 ] || [ "$1" = true ]; then JB=true; else JB=false; fi; }

reply() {
  _rp_d=${4:-}
  [ -n "$_rp_d" ] || _rp_d='{}'
  js "$3"
  [ "$1" = true ] || SB_RC=1
  printf '{"ok":%s,"code":"%s","message":%s,"data":%s}\n' "$1" "$2" "$JS" "$_rp_d"
}

addons_clean() {
  R_ADDONS=
  for _ac in $1; do
    word_in "$_ac" "$R_ADDONS" && continue
    list_info "$_ac" || continue
    [ "$L_KIND" = addon ] || continue
    R_ADDONS="$R_ADDONS $_ac"
  done
  R_ADDONS=${R_ADDONS# }
}

cfg_load() {
  C_LIST=; C_ADDONS=; C_ENABLED=1; C_SETUP=; C_UPDATED=0; C_CHECKED=0; C_COUNT=0; C_DOMAINS=0
  C_LIVE=1; C_AUTO=0; C_GUARD=; C_ETAG=; C_SRCDATE=; C_NOTIFY=0; C_PAUSE=0
  C_FAMILY=0; C_FAMYT=strict; C_FAMADD=; C_FAMN=0; C_PACKS=; C_TRIAL=; C_TRIALPREV=; C_TRIALEND=0
  C_WIFI=0; C_CHARGE=0; C_ACTION=webui; C_KSUNOTE=0; C_DISMISS=; C_SCHEDACT=
  if [ -f "$CFG" ]; then
    while IFS= read -r _cf_l || [ -n "$_cf_l" ]; do
      _cf_v=${_cf_l#*=}
      case ${_cf_l%%=*} in
        LIST) C_LIST=$_cf_v ;;
        ADDONS) C_ADDONS=$_cf_v ;;
        ENABLED) C_ENABLED=$_cf_v ;;
        SETUP) C_SETUP=$_cf_v ;;
        UPDATED) C_UPDATED=$_cf_v ;;
        CHECKED) C_CHECKED=$_cf_v ;;
        COUNT) C_COUNT=$_cf_v ;;
        DOMAINS) C_DOMAINS=$_cf_v ;;
        LIVE) C_LIVE=$_cf_v ;;
        AUTO) C_AUTO=$_cf_v ;;
        GUARD) C_GUARD=$_cf_v ;;
        ETAG) C_ETAG=$_cf_v ;;
        SRCDATE) C_SRCDATE=$_cf_v ;;
        NOTIFY) C_NOTIFY=$_cf_v ;;
        PAUSE) C_PAUSE=$_cf_v ;;
        FAMILY) C_FAMILY=$_cf_v ;;
        FAMYT) C_FAMYT=$_cf_v ;;
        FAMADD) C_FAMADD=$_cf_v ;;
        FAMN) C_FAMN=$_cf_v ;;
        PACKS) C_PACKS=$_cf_v ;;
        TRIAL) C_TRIAL=$_cf_v ;;
        TRIALPREV) C_TRIALPREV=$_cf_v ;;
        TRIALEND) C_TRIALEND=$_cf_v ;;
        WIFI) C_WIFI=$_cf_v ;;
        CHARGE) C_CHARGE=$_cf_v ;;
        ACTION) C_ACTION=$_cf_v ;;
        KSUNOTE) C_KSUNOTE=$_cf_v ;;
        DISMISS) C_DISMISS=$_cf_v ;;
        SCHEDACT) C_SCHEDACT=$_cf_v ;;
      esac
    done < "$CFG"
  fi
  [ "$C_ENABLED" = 0 ] || C_ENABLED=1
  [ "$C_LIVE" = 0 ] || C_LIVE=1
  [ "$C_NOTIFY" = 1 ] || C_NOTIFY=0
  [ "$C_FAMILY" = 1 ] || C_FAMILY=0
  [ "$C_FAMYT" = moderate ] || C_FAMYT=strict
  [ "$C_WIFI" = 1 ] || C_WIFI=0
  [ "$C_CHARGE" = 1 ] || C_CHARGE=0
  [ "$C_KSUNOTE" = 1 ] || C_KSUNOTE=0
  case $C_ACTION in pause | update) ;; *) C_ACTION=webui ;; esac
  is_num "$C_PAUSE" || C_PAUSE=0
  [ "$C_ENABLED" = 1 ] && C_PAUSE=0
  is_num "$C_UPDATED" || C_UPDATED=0
  is_num "$C_CHECKED" || C_CHECKED=0
  is_num "$C_COUNT" || C_COUNT=0
  is_num "$C_DOMAINS" || C_DOMAINS=0
  is_num "$C_FAMN" || C_FAMN=0
  is_num "$C_TRIALEND" || C_TRIALEND=0
  case $C_AUTO in 0 | 1 | 3 | 7) ;; *) C_AUTO=0 ;; esac
  case $C_SETUP in ready | pending | failed) ;; *) C_SETUP=ready ;; esac
  case $C_GUARD in *[!a-z0-9._-]*) C_GUARD= ;; esac
  case $C_DISMISS in *[!a-z0-9._\ -]*) C_DISMISS= ;; esac
  case $C_SCHEDACT in s-[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]) ;; *) C_SCHEDACT= ;; esac
  addons_clean "$C_ADDONS"
  C_ADDONS=$R_ADDONS
  addons_clean "$C_FAMADD"
  C_FAMADD=$R_ADDONS
  packs_clean "$C_PACKS"
  C_PACKS=$R_PACKS
  if [ "$C_TRIALEND" -gt 0 ]; then
    if ! list_info "$C_TRIALPREV" || [ "$L_KIND" != base ]; then
      C_TRIAL=; C_TRIALPREV=; C_TRIALEND=0
    fi
  else
    C_TRIAL=; C_TRIALPREV=
  fi
  if ! list_info "$C_LIST" || [ "$L_KIND" != base ]; then
    C_LIST=stevenblack
    list_info "$C_LIST"
  fi
  return 0
}

cfg_save() {
  {
    printf 'LIST=%s\nADDONS=%s\nENABLED=%s\nSETUP=%s\n' "$C_LIST" "$C_ADDONS" "$C_ENABLED" "$C_SETUP"
    printf 'UPDATED=%s\nCHECKED=%s\nCOUNT=%s\nDOMAINS=%s\n' "$C_UPDATED" "$C_CHECKED" "$C_COUNT" "$C_DOMAINS"
    printf 'LIVE=%s\nAUTO=%s\nGUARD=%s\n' "$C_LIVE" "$C_AUTO" "$C_GUARD"
    printf 'NOTIFY=%s\nPAUSE=%s\n' "$C_NOTIFY" "$C_PAUSE"
    printf 'FAMILY=%s\nFAMYT=%s\nFAMADD=%s\nFAMN=%s\nPACKS=%s\n' "$C_FAMILY" "$C_FAMYT" "$C_FAMADD" "$C_FAMN" "$C_PACKS"
    printf 'TRIAL=%s\nTRIALPREV=%s\nTRIALEND=%s\n' "$C_TRIAL" "$C_TRIALPREV" "$C_TRIALEND"
    printf 'WIFI=%s\nCHARGE=%s\nACTION=%s\nKSUNOTE=%s\nDISMISS=%s\nSCHEDACT=%s\n' "$C_WIFI" "$C_CHARGE" "$C_ACTION" "$C_KSUNOTE" "$C_DISMISS" "$C_SCHEDACT"
  } > "$CFG.tmp.$$" 2>/dev/null && mv -f "$CFG.tmp.$$" "$CFG"
}

packs_clean() {
  R_PACKS=
  for _pk in $1; do
    word_in "$_pk" "$R_PACKS" && continue
    word_in "$_pk" "$PACK_IDS" || continue
    R_PACKS="$R_PACKS $_pk"
  done
  R_PACKS=${R_PACKS# }
}

src_load() {
  S_ETAG=; S_SRCDATE=; S_COUNT=0; S_SIZE=0; S_FETCHED=0
  [ -f "$LISTSD/$1.info" ] || return 1
  while IFS= read -r _sl_l || [ -n "$_sl_l" ]; do
    _sl_v=${_sl_l#*=}
    case ${_sl_l%%=*} in
      ETAG) S_ETAG=$_sl_v ;;
      SRCDATE) S_SRCDATE=$_sl_v ;;
      COUNT) S_COUNT=$_sl_v ;;
      SIZE) S_SIZE=$_sl_v ;;
      FETCHED) S_FETCHED=$_sl_v ;;
    esac
  done < "$LISTSD/$1.info"
  is_num "$S_COUNT" || S_COUNT=0
  is_num "$S_SIZE" || S_SIZE=0
  is_num "$S_FETCHED" || S_FETCHED=0
  return 0
}

src_write() {
  printf 'ETAG=%s\nSRCDATE=%s\nCOUNT=%s\nSIZE=%s\nFETCHED=%s\n' "$2" "$3" "$4" "$5" "$(now)" > "$1" 2>/dev/null
}

src_ready() { [ -s "$LISTSD/$1.domains" ] || [ -s "$LISTSD/$1.domains.gz" ]; }

src_unpack() {
  [ -s "$LISTSD/$1.domains" ] && return 0
  [ -s "$LISTSD/$1.domains.gz" ] || return 1
  if gzip -dc "$LISTSD/$1.domains.gz" > "$LISTSD/$1.domains.tmp" 2>/dev/null && [ -s "$LISTSD/$1.domains.tmp" ] && mv -f "$LISTSD/$1.domains.tmp" "$LISTSD/$1.domains"; then
    rm -f "$LISTSD/$1.domains.gz"
    return 0
  fi
  rm -f "$LISTSD/$1.domains.tmp"
  return 1
}

src_file() {
  if [ -s "$STAGED/$1.domains" ]; then
    R_FILE=$STAGED/$1.domains
  elif src_unpack "$1"; then
    R_FILE=$LISTSD/$1.domains
  else
    R_FILE=
    return 1
  fi
  return 0
}

src_drop() { rm -f "$LISTSD/$1.domains" "$LISTSD/$1.domains.gz" "$LISTSD/$1.domains.tmp" "$LISTSD/$1.info" "$LISTSD/$1.diff" "$LISTSD/$1.held"; }

cache_pack() {
  for _cp_f in "$LISTSD"/*.domains; do
    [ -f "$_cp_f" ] || continue
    _cp_id=${_cp_f##*/}
    _cp_id=${_cp_id%.domains}
    word_in "$_cp_id" "$1" && continue
    has gzip || continue
    if gzip -c "$_cp_f" > "$_cp_f.gz.tmp" 2>/dev/null && [ -s "$_cp_f.gz.tmp" ] && mv -f "$_cp_f.gz.tmp" "$_cp_f.gz"; then
      rm -f "$_cp_f"
    else
      rm -f "$_cp_f.gz.tmp"
    fi
  done
  _cp_t=0
  for _cp_f in $(ls -t "$LISTSD" 2>/dev/null); do
    case $_cp_f in *.domains | *.domains.gz) ;; *) continue ;; esac
    _cp_id=${_cp_f%.gz}
    _cp_id=${_cp_id%.domains}
    word_in "$_cp_id" "$1" && continue
    _cp_t=$((_cp_t + $(fsize "$LISTSD/$_cp_f")))
    if [ "$_cp_t" -gt "$CACHE_MAX" ]; then
      src_drop "$_cp_id"
      log INFO "Removed the cached copy of $_cp_id to keep the cache small"
    fi
  done
  return 0
}

usage_add() {
  is_num "$1" && [ "$1" -gt 0 ] || return 0
  [ -d "$DATA" ] && printf '%s %s\n' "$(date +%Y-%m)" "$1" >> "$USAGEF" 2>/dev/null
  return 0
}

usage_month() {
  R_USAGE=0
  [ -s "$USAGEF" ] || return 0
  _um=$(date +%Y-%m)
  R_USAGE=$(awk -v m="$_um" '$1 == m && $2 ~ /^[0-9]+$/ { s += $2 } END { printf "%.0f", s }' "$USAGEF" 2>/dev/null)
  is_num "$R_USAGE" || R_USAGE=0
  count_lines "$USAGEF"
  if [ "$R_LINES" -gt 400 ]; then
    awk '$2 ~ /^[0-9]+$/ { S[$1] += $2 } END { for (k in S) printf "%s %.0f\n", k, S[k] }' "$USAGEF" 2>/dev/null | sort | tail -n 3 > "$USAGEF.tmp.$$" && mv -f "$USAGEF.tmp.$$" "$USAGEF"
    rm -f "$USAGEF.tmp.$$"
  fi
  return 0
}

sources_ready() {
  src_ready "$C_LIST" || return 1
  for _sr in $C_ADDONS; do src_ready "$_sr" || return 1; done
  return 0
}

migrate_data() {
  [ -f "$OLDCACHE" ] || return 0
  mkdir -p "$LISTSD" 2>/dev/null
  cfg_load
  if [ -s "$OLDCACHE" ] && [ ! -s "$LISTSD/$C_LIST.domains" ]; then
    ln "$OLDCACHE" "$LISTSD/$C_LIST.domains" 2>/dev/null || cp -f "$OLDCACHE" "$LISTSD/$C_LIST.domains" 2>/dev/null
    if [ -s "$LISTSD/$C_LIST.domains" ]; then
      src_write "$LISTSD/$C_LIST.info" "${C_ETAG#W/}" "$C_SRCDATE" "$C_COUNT" 0
      log INFO "Migrated the cached list from the v1 layout"
    fi
  fi
  [ "${1:-}" = keep ] || rm -f "$OLDCACHE"
  return 0
}

lock_pid() { _lp=; [ -f "$1/pid" ] && read -r _lp < "$1/pid"; printf '%s' "$_lp"; }

lock_alive() {
  [ -d "$1" ] || return 1
  _la=$(lock_pid "$1")
  if [ -z "$_la" ]; then
    _la_m=$(stat -c %Y "$1" 2>/dev/null)
    is_num "$_la_m" || return 1
    [ $(($(date +%s) - _la_m)) -lt 20 ]
    return
  fi
  [ -d "/proc/$_la" ] || return 1
  grep -q 'sb\.sh' "/proc/$_la/cmdline" 2>/dev/null || return 1
  return 0
}

lock_take() {
  if mkdir "$1" 2>/dev/null; then echo "$$" > "$1/pid"; return 0; fi
  lock_alive "$1" && return 1
  if ! mkdir "$1.break" 2>/dev/null; then
    _lt_m=$(stat -c %Y "$1.break" 2>/dev/null)
    is_num "$_lt_m" && [ $(($(date +%s) - _lt_m)) -ge 20 ] && rmdir "$1.break" 2>/dev/null
    return 1
  fi
  _lt=1
  if ! lock_alive "$1"; then
    rm -rf "$1"
    mkdir "$1" 2>/dev/null && echo "$$" > "$1/pid" && _lt=0
  fi
  rmdir "$1.break" 2>/dev/null
  return "$_lt"
}

job_lock() {
  lock_take "$LOCKD" || { busy_reply; return 1; }
  cfg_load
  return 0
}

lock_wait() {
  _lw=0
  while ! lock_take "$1"; do
    op_running && return 1
    [ "$_lw" -ge "${2:-12}" ] && return 1
    nap 0.25
    _lw=$((_lw + 1))
  done
  return 0
}

lock_drop() { rm -rf "$1" 2>/dev/null; return 0; }
lock_drop_if_mine() { [ "$(lock_pid "$1")" = "$$" ] && rm -rf "$1" 2>/dev/null; return 0; }

busy_reply() { reply false busy '⏳ Another task is still running. Please wait until it finishes.'; }

op_load() {
  OP_KIND=; OP_LIST=; OP_PHASE=; OP_STATE=; OP_CODE=; OP_MSG=; OP_SEQ=0; OP_START=0; OP_END=0; OP_TOTAL=0
  OP_DOMAINS=0; OP_REBOOT=0; OP_LIVE=0; OP_ITEM=0; OP_ITEMS=0; OP_SRC=; OP_SRCNAME=; OP_WARN=0; OP_HELD=
  OP_ADDED=0; OP_REMOVED=0; OP_DIFF=
  [ -f "$OPF" ] || return 0
  while IFS= read -r _ol_l || [ -n "$_ol_l" ]; do
    _ol_v=${_ol_l#*=}
    case ${_ol_l%%=*} in
      KIND) OP_KIND=$_ol_v ;;
      LIST) OP_LIST=$_ol_v ;;
      PHASE) OP_PHASE=$_ol_v ;;
      STATE) OP_STATE=$_ol_v ;;
      CODE) OP_CODE=$_ol_v ;;
      MSG) OP_MSG=$_ol_v ;;
      SEQ) OP_SEQ=$_ol_v ;;
      START) OP_START=$_ol_v ;;
      END) OP_END=$_ol_v ;;
      TOTAL) OP_TOTAL=$_ol_v ;;
      DOMAINS) OP_DOMAINS=$_ol_v ;;
      REBOOT) OP_REBOOT=$_ol_v ;;
      LIVE) OP_LIVE=$_ol_v ;;
      ITEM) OP_ITEM=$_ol_v ;;
      ITEMS) OP_ITEMS=$_ol_v ;;
      SRC) OP_SRC=$_ol_v ;;
      SRCNAME) OP_SRCNAME=$_ol_v ;;
      WARN) OP_WARN=$_ol_v ;;
      HELD) OP_HELD=$_ol_v ;;
      ADDED) OP_ADDED=$_ol_v ;;
      REMOVED) OP_REMOVED=$_ol_v ;;
      DIFF) OP_DIFF=$_ol_v ;;
    esac
  done < "$OPF"
}

op_save() {
  [ "$MODE" = install ] && return 0
  {
    printf 'KIND=%s\nLIST=%s\nPHASE=%s\nSTATE=%s\nCODE=%s\n' "$OP_KIND" "$OP_LIST" "$OP_PHASE" "$OP_STATE" "$OP_CODE"
    printf 'MSG=%s\nSEQ=%s\nSTART=%s\nEND=%s\nTOTAL=%s\n' "$OP_MSG" "$OP_SEQ" "$OP_START" "$OP_END" "$OP_TOTAL"
    printf 'DOMAINS=%s\nREBOOT=%s\nLIVE=%s\nITEM=%s\nITEMS=%s\n' "$OP_DOMAINS" "$OP_REBOOT" "$OP_LIVE" "$OP_ITEM" "$OP_ITEMS"
    printf 'SRC=%s\nSRCNAME=%s\nWARN=%s\nHELD=%s\n' "$OP_SRC" "$OP_SRCNAME" "$OP_WARN" "$OP_HELD"
    printf 'ADDED=%s\nREMOVED=%s\nDIFF=%s\n' "$OP_ADDED" "$OP_REMOVED" "$OP_DIFF"
  } > "$OPF.tmp.$$" 2>/dev/null && mv -f "$OPF.tmp.$$" "$OPF"
}

op_begin() {
  _ob=0
  [ -f "$SEQF" ] && read -r _ob < "$SEQF"
  is_num "$_ob" || _ob=0
  _ob_n=$(now)
  if [ "$_ob_n" -gt "$_ob" ]; then _ob=$_ob_n; else _ob=$((_ob + 1)); fi
  echo "$_ob" > "$SEQF"
  OP_KIND=$1; OP_LIST=$2; OP_PHASE=prepare; OP_STATE=running; OP_CODE=; OP_MSG=
  OP_SEQ=$_ob; OP_START=$(now); OP_END=0; OP_TOTAL=0; OP_DOMAINS=0; OP_REBOOT=0; OP_LIVE=0
  OP_ITEM=0; OP_ITEMS=0; OP_SRC=; OP_SRCNAME=; OP_WARN=0; OP_HELD=; OP_ADDED=0; OP_REMOVED=0; OP_DIFF=
  rm -f "$DLPART" "$DLHDR" "$RUND/cancel"
  op_save
}

op_phase() { OP_PHASE=$1; op_save; }

op_finish() {
  OP_STATE=$1; OP_CODE=$2; OP_MSG=$3; OP_END=$(now)
  op_save
}

op_running() { [ -f "$OPF" ] && grep -q '^STATE=running$' "$OPF" 2>/dev/null; }

op_interrupt() {
  op_load
  OP_PHASE=; OP_STATE=error; OP_CODE=interrupted; OP_END=$(now); OP_MSG=$1
  op_save
}

op_reconcile() {
  op_running || return 0
  lock_alive "$LOCKD" && return 0
  op_interrupt '⚠️ The last task was interrupted. Your hosts file is intact — run it again to finish.'
  history_revert
  lock_drop "$LOCKD"
  log WARN "A background task stopped unexpectedly; its state was reset"
}

op_json() {
  op_reconcile
  if [ ! -f "$OPF" ]; then
    R_OP='{"running":false,"state":"idle","seq":0}'
    return 0
  fi
  _oj_b=0
  [ -f "$DLPART" ] && _oj_b=$(fsize "$DLPART")
  _oj_a=0
  lock_alive "$LOCKD" && _oj_a=1
  _oj_c=0
  [ -f "$RUND/cancel" ] && _oj_c=1
  R_OP=$(awk -v bytes="$_oj_b" -v alive="$_oj_a" -v cancelling="$_oj_c" -v hdr="$DLHDR" "$AWK_OPJSON" "$OPF" 2>/dev/null)
  case $R_OP in
    '{'*'}') ;;
    *)
      if [ "$_oj_a" = 1 ]; then R_OP='{"running":true,"state":"running","seq":0}'; else R_OP='{"running":false,"state":"idle","seq":0}'; fi
      ;;
  esac
}

cancel_requested() { [ -f "$RUND/cancel" ]; }

kill_tree() {
  is_num "$1" || return 0
  has pkill && pkill -P "$1" 2>/dev/null
  kill "$1" 2>/dev/null
  return 0
}

spawn() {
  _sp_out=$1
  shift
  _sp_mark=$RUND/spawn.$$.$(date +%s)
  rm -f "$_sp_mark"
  if has setsid; then
    SB_SPAWN_MARK=$_sp_mark setsid sh "$SELF" "$@" < /dev/null > "$_sp_out" 2>&1 &
  else
    SB_SPAWN_MARK=$_sp_mark nohup sh "$SELF" "$@" < /dev/null > "$_sp_out" 2>&1 &
  fi
  _sp_i=0
  while [ "$_sp_i" -lt 50 ]; do
    if [ -f "$_sp_mark" ]; then
      rm -f "$_sp_mark"
      return 0
    fi
    nap 0.1
    _sp_i=$((_sp_i + 1))
  done
  return 1
}

spawned() { [ -n "${SB_SPAWN_MARK:-}" ] && : > "$SB_SPAWN_MARK"; unset SB_SPAWN_MARK; return 0; }

fetch_ready() {
  [ -f "$FETCH_DEX" ] && [ -x "$APP_PROCESS" ] || return 1
  _fr_b=$(boot_id)
  _fr_c=; _fr_s=; _fr_t=; _fr_a=
  [ -f "$FETCHF" ] && { read -r _fr_c; read -r _fr_s; read -r _fr_t; read -r _fr_a; } < "$FETCHF"
  if [ "$_fr_s" != ok ] && [ "$_fr_c" = "$_fr_b" ]; then
    is_num "$_fr_a" || _fr_a=0
    _fr_a=$(($(now) - _fr_a))
    { [ "$_fr_a" -lt 0 ] || [ "$_fr_a" -ge "$FETCH_RETRY" ]; } && _fr_c=
  fi
  if [ -z "$_fr_b" ] || [ "$_fr_c" != "$_fr_b" ]; then
    _fr_o=$(CLASSPATH=$FETCH_DEX timeout 30 "$APP_PROCESS" /system/bin --nice-name=sbfetch stevenblock.Fetch probe 2>/dev/null)
    _fr_s=fail
    _fr_t=0
    case $_fr_o in
      *'ok tls13'*) _fr_s=ok; _fr_t=1 ;;
      *'ok '*) _fr_s=ok ;;
    esac
    [ -n "$_fr_b" ] && [ -d "$RUND" ] && printf '%s\n%s\n%s\n%s\n' "$_fr_b" "$_fr_s" "$_fr_t" "$(now)" > "$FETCHF" 2>/dev/null
  fi
  [ "$_fr_s" = ok ] || return 1
  DL_TLS13=$_fr_t
  return 0
}

dl_detect() {
  [ -n "$DL_TOOL" ] && [ "$DL_TOOL" != none ] && return 0
  DL_GZ=0
  DL_TLS13=0
  if fetch_ready; then
    DL_TOOL=java
    DL_GZ=1
  elif has curl && _dd=$(curl --version 2>/dev/null) && [ -n "$_dd" ]; then
    DL_TOOL=curl
    DL_TLS13=1
    case $_dd in *libz* | *zlib*) DL_GZ=1 ;; esac
  elif wget --help 2>&1 | grep -qi -e '--header'; then
    DL_TOOL=wget
  else
    DL_TOOL=none
    return 1
  fi
  return 0
}

hdr_parse() {
  _hp=$(awk "$AWK_HDR" "$1" 2>/dev/null)
  { read -r DL_CODE; read -r DL_CL; read -r DL_TOTAL; read -r DL_ETAG; read -r DL_LASTMOD; read -r DL_ENC; } << EOF
$_hp
EOF
  is_num "$DL_CODE" || DL_CODE=
  is_num "$DL_CL" || DL_CL=
  is_num "$DL_TOTAL" || DL_TOTAL=
  DL_ETAG=$(clean_val "$DL_ETAG")
  DL_LASTMOD=$(clean_val "$DL_LASTMOD")
  case $DL_ENC in *[!a-z0-9-]*) DL_ENC=other ;; esac
}

dl_get() {
  _dg_u=$1; _dg_o=$2; _dg_h=$3; _dg_m=$4
  rm -f "$_dg_o" "$_dg_h.err"
  : > "$_dg_h"
  DL_FAIL=; DL_ERR=; DL_CODE=; DL_CL=; DL_TOTAL=; DL_ETAG=; DL_LASTMOD=; DL_ENC=
  case $DL_TOOL in
    java)
      if [ "$_dg_m" = peek ]; then _dg_x=peek; else _dg_x=full; fi
      CLASSPATH=$FETCH_DEX "$APP_PROCESS" /system/bin --nice-name=sbfetch stevenblock.Fetch get "$_dg_x" "$_dg_u" "$_dg_o" "$_dg_h" "$MAX_BYTES" "$UA" 2> "$_dg_h.err" &
      ;;
    curl)
      set -- -sS -L -g --proto '=https' --proto-redir '=https' --connect-timeout 15 --speed-limit 1024 --speed-time 30 --max-filesize "$MAX_BYTES" -A "$UA" -D "$_dg_h" -o "$_dg_o"
      if [ "$_dg_m" = peek ]; then
        set -- "$@" -r 0-8191
      elif [ "$DL_GZ" = 1 ]; then
        set -- "$@" --compressed
      fi
      curl "$@" "$_dg_u" 2> "$_dg_h.err" &
      ;;
    wget)
      if [ "$_dg_m" = peek ]; then
        sh -c 'wget -q -S -T 15 -U "$1" -O - "$2" 2> "$3" | head -c 8192 > "$4"' sb-peek "$UA" "$_dg_u" "$_dg_h" "$_dg_o" &
      else
        wget -q -S -T 15 -U "$UA" -O "$_dg_o" "$_dg_u" 2> "$_dg_h" &
      fi
      ;;
    *)
      DL_FAIL=network
      DL_ERR='no downloader available'
      return 1
      ;;
  esac
  _dg_p=$!
  [ -n "$DL_PIDF" ] && echo "$_dg_p" > "$DL_PIDF"
  if [ "$_dg_m" = full ] || [ "$DL_TOOL" != wget ]; then
    _dg_k=0
    while kill -0 "$_dg_p" 2>/dev/null; do
      if [ "$(fsize "$_dg_o")" -gt "$MAX_BYTES" ]; then
        kill_tree "$_dg_p"
        DL_FAIL=toolarge
        break
      fi
      if [ "$_dg_k" -ge "$DL_MAX_POLLS" ]; then
        kill_tree "$_dg_p"
        DL_FAIL=incomplete
        break
      fi
      _dg_k=$((_dg_k + 1))
      if [ "$_dg_k" -le 8 ]; then nap 0.05; else nap 0.2; fi
    done
  fi
  wait "$_dg_p"
  _dg_rc=$?
  [ -n "$DL_PIDF" ] && rm -f "$DL_PIDF"
  if [ -z "$DL_FAIL" ] && [ "$(fsize "$_dg_o")" -gt "$MAX_BYTES" ]; then
    DL_FAIL=toolarge
  fi
  hdr_parse "$_dg_h"
  if [ -n "$DL_ENC" ] && is_num "$DL_CL"; then usage_add "$DL_CL"; else usage_add "$(fsize "$_dg_o")"; fi
  case $DL_TOOL in
    java)
      DL_ERR=$(grep '^sbfetch:' "$_dg_h.err" 2>/dev/null | head -n 1)
      DL_ERR=${DL_ERR#sbfetch: }
      ;;
    curl) DL_ERR=$(head -n 1 "$_dg_h.err" 2>/dev/null) ;;
    *) DL_ERR=$(grep '^wget:' "$_dg_h" 2>/dev/null | grep -v 'certificate validation' | head -n 1) ;;
  esac
  DL_ERR=$(clean_val "$DL_ERR")
  rm -f "$_dg_h.err"
  [ -z "$DL_FAIL" ] && dl_classify "$_dg_rc" "$_dg_h"
  if [ -z "$DL_FAIL" ]; then
    if [ -z "$DL_CODE" ]; then
      DL_FAIL=network
    elif [ "$DL_CODE" != 200 ] && [ "$DL_CODE" != 206 ]; then
      DL_FAIL=http
    elif [ "$_dg_rc" -ne 0 ] && [ "$_dg_m" = full ]; then
      DL_FAIL=incomplete
    fi
  fi
  [ -z "$DL_FAIL" ]
}

dl_classify() {
  case $DL_TOOL in
    java)
      case $1 in
        2) DL_FAIL=dns ;;
        3) DL_FAIL=tls ;;
        4) DL_FAIL=network ;;
        5) DL_FAIL=incomplete ;;
        6) DL_FAIL=toolarge ;;
      esac
      ;;
    curl)
      case $1 in
        6) DL_FAIL=dns ;;
        35 | 60 | 77 | 80 | 83 | 90 | 91) DL_FAIL=tls ;;
        63) DL_FAIL=toolarge ;;
      esac
      ;;
    wget)
      [ -n "$DL_CODE" ] && return 0
      _dc=$(grep '^wget:' "$2" 2>/dev/null | grep -v 'certificate validation')
      case $_dc in
        *'bad address'*) DL_FAIL=dns ;;
        *TLS* | *tls* | *SSL* | *ssl*) DL_FAIL=tls ;;
      esac
      ;;
  esac
  return 0
}

dl_reason() {
  case $DL_FAIL in
    http) printf 'HTTP %s' "$DL_CODE" ;;
    toolarge) printf 'the file is larger than %s MB' "$((MAX_BYTES / 1048576))" ;;
    incomplete) printf 'transfer interrupted%s' "${DL_ERR:+ ($DL_ERR)}" ;;
    dns) printf 'DNS lookup failed%s' "${DL_ERR:+ ($DL_ERR)}" ;;
    tls) printf 'secure connection failed%s' "${DL_ERR:+ ($DL_ERR)}" ;;
    *) printf 'no connection%s' "${DL_ERR:+ ($DL_ERR)}" ;;
  esac
}

tls13_ok() {
  dl_detect || return 1
  [ "$DL_TLS13" = 1 ]
}

dl_fetch() {
  _df_t=1
  while :; do
    dl_get "$1" "$2" "$3" "$4" && return 0
    case $DL_FAIL in
      toolarge | tls) return 1 ;;
      http) case $DL_CODE in 408 | 425 | 429 | 5??) ;; *) return 1 ;; esac ;;
    esac
    [ "$_df_t" -ge "${DL_TRIES:-3}" ] && return 1
    cancel_requested && return 1
    [ "$MODE" = install ] || [ "${DL_QUIET:-0}" = 1 ] || log WARN "Download attempt $_df_t failed: $(dl_reason). Retrying"
    nap $((_df_t * 2))
    cancel_requested && return 1
    _df_t=$((_df_t + 1))
  done
}

looks_html() {
  head -c 4096 "$1" 2>/dev/null | tr '[:upper:]' '[:lower:]' | grep -q -e '<!doctype' -e '<html' -e '<head' -e '<body' -e '<title'
}

head_info() {
  _hi=$(head -c 8192 "$1" 2>/dev/null | tr '\200-\377' ' ' | awk "$AWK_HEAD")
  { read -r HI_COUNT; read -r HI_DATE; } << EOF
$_hi
EOF
  is_num "$HI_COUNT" || HI_COUNT=
  HI_DATE=$(clean_val "$HI_DATE")
}

date_epoch() { [ -n "$1" ] && printf '%s\n' "$1" | awk "$AWK_DATE"; return 0; }

free_kb() { df -Pk "$1" 2>/dev/null | awk 'NR == 2 { print $4 }'; }

set_hosts_perm() {
  chmod 0644 "$1" 2>/dev/null
  chown 0:0 "$1" 2>/dev/null
  chcon u:object_r:system_file:s0 "$1" 2>/dev/null
  return 0
}

hosts_sane() {
  [ -s "$1" ] || return 1
  _hs_a=; _hs_b=
  { IFS= read -r _hs_a; IFS= read -r _hs_b; } < "$1"
  [ "$_hs_a" = "$LOCAL_LINE" ] && [ "$_hs_b" = "$LOCAL6_LINE" ]
}

sum_calc() {
  R_SUM=
  if has cksum; then
    R_SUM=$(cksum < "$1" 2>/dev/null)
    R_SUM=cksum:${R_SUM%% *}
  elif has md5sum; then
    R_SUM=$(md5sum < "$1" 2>/dev/null)
    R_SUM=md5:${R_SUM%% *}
  else
    R_SUM=size:$(fsize "$1")
  fi
  case $R_SUM in *:) R_SUM= ;; esac
}

sum_record() {
  sum_calc "$HOSTS"
  [ -n "$R_SUM" ] || { rm -f "$SUMF"; return 0; }
  printf 'SUM=%s\nCOUNT=%s\nSIZE=%s\n' "$R_SUM" "$1" "$(fsize "$HOSTS")" > "$SUMF.tmp.$$" 2>/dev/null && mv -f "$SUMF.tmp.$$" "$SUMF"
  return 0
}

sum_check() {
  _sc_s=; _sc_z=
  [ -f "$SUMF" ] || return 2
  while IFS= read -r _sc_l || [ -n "$_sc_l" ]; do
    case ${_sc_l%%=*} in
      SUM) _sc_s=${_sc_l#*=} ;;
      SIZE) _sc_z=${_sc_l#*=} ;;
    esac
  done < "$SUMF"
  [ -n "$_sc_s" ] || return 2
  [ "$(fsize "$HOSTS")" = "$_sc_z" ] || return 1
  case $_sc_s in
    cksum:*) has cksum || return 2 ;;
    md5:*) has md5sum || return 2 ;;
    size:*) return 0 ;;
    *) return 2 ;;
  esac
  sum_calc "$HOSTS"
  case $R_SUM in "${_sc_s%%:*}":*) ;; *) return 2 ;; esac
  [ "$R_SUM" = "$_sc_s" ]
}

stats_read() {
  ST_TOTAL=0; ST_BASE=0; ST_ALLOWED=0; ST_BLOCKED=0; ST_GUARDED=0; ST_ADDONS=; ST_IDS=
  for _st_f in "$CACHED/merge.info" "$STATF"; do
    [ -f "$_st_f" ] || continue
    while IFS= read -r _st_l || [ -n "$_st_l" ]; do
      _st_v=${_st_l#*=}
      case ${_st_l%%=*} in
        TOTAL) ST_TOTAL=$_st_v ;;
        BASE) ST_BASE=$_st_v ;;
        ALLOWED) ST_ALLOWED=$_st_v ;;
        BLOCKED) ST_BLOCKED=$_st_v ;;
        GUARDED) ST_GUARDED=$_st_v ;;
        ADDON[0-9]*) ST_ADDONS="$ST_ADDONS $_st_v" ;;
        IDS) ST_IDS=$_st_v ;;
      esac
    done < "$_st_f"
  done
  ST_ADDONS=${ST_ADDONS# }
  is_num "$ST_TOTAL" || ST_TOTAL=0
  is_num "$ST_BASE" || ST_BASE=0
  is_num "$ST_ALLOWED" || ST_ALLOWED=0
  is_num "$ST_BLOCKED" || ST_BLOCKED=0
  is_num "$ST_GUARDED" || ST_GUARDED=0
  return 0
}

guard_detect() {
  R_GUARD=
  [ -x /system/bin/settings ] || return 0
  _gd_m=$(timeout 3 /system/bin/settings get global private_dns_mode 2>/dev/null)
  [ "$_gd_m" = hostname ] || return 0
  _gd_h=$(timeout 3 /system/bin/settings get global private_dns_specifier 2>/dev/null | tr '[:upper:]' '[:lower:]' | tr -d ' \r\n')
  case $_gd_h in '' | null | *[!a-z0-9._-]*) return 0 ;; esac
  printf '%s\n' "$_gd_h" | awk "$AWK_VALID" && R_GUARD=$_gd_h
  return 0
}

url_host() {
  _uh=${1#*://}
  _uh=${_uh%%/*}
  _uh=${_uh%%\?*}
  _uh=${_uh##*@}
  _uh=${_uh%:*}
  printf '%s' "$_uh" | tr '[:upper:]' '[:lower:]'
}

captive_detect() {
  R_CAPT=
  _cd_s=0
  [ -f "$CAPTF" ] && { read -r _cd_s; read -r R_CAPT; } < "$CAPTF"
  is_num "$_cd_s" || _cd_s=0
  case $R_CAPT in *[!a-z0-9.\ _-]*) R_CAPT= ;; esac
  [ "$MODE" = boot ] && return 0
  _cd_a=$(($(now) - _cd_s))
  [ "$_cd_a" -ge 0 ] && [ "$_cd_a" -lt 86400 ] && return 0
  [ -x /system/bin/settings ] || return 0
  _cd_v=
  for _cd_k in captive_portal_http_url captive_portal_https_url captive_portal_fallback_url captive_portal_other_fallback_urls; do
    _cd_v="$_cd_v$NL$(timeout 3 /system/bin/settings get global "$_cd_k" 2>/dev/null)"
  done
  R_CAPT=$(printf '%s\n' "$_cd_v" | tr ',' '\n' | awk "$AWK_RDOM"'
{
  u = $1
  if (u !~ /^[Hh][Tt][Tt][Pp][Ss]?:\/\//) next
  sub(/^[^:]*:\/\//, "", u); sub(/[\/?#].*$/, "", u); sub(/^.*@/, "", u); sub(/:.*$/, "", u); u = tolower(u)
  if (rdom(u) && !(u in S)) { S[u] = 1; printf "%s%s", (n++ ? " " : ""), u }
}' 2>/dev/null)
  printf '%s\n%s\n' "$(now)" "$R_CAPT" > "$CAPTF" 2>/dev/null
  return 0
}

guards_build() {
  R_GUARDS="$CRIT_DOMAINS $OEM_CHECKS"
  captive_detect
  for _gb_h in $CAT_HOSTS $R_CAPT; do
    word_in "$_gb_h" "$R_GUARDS" || R_GUARDS="$R_GUARDS $_gb_h"
  done
  if [ -f "$SRCF" ]; then
    while IFS='|' read -r _gb_i _gb_u _gb_n; do
      _gb_h=$(url_host "$_gb_u")
      case $_gb_h in '' | *[!a-z0-9._-]*) continue ;; esac
      word_in "$_gb_h" "$R_GUARDS" || R_GUARDS="$R_GUARDS $_gb_h"
    done < "$SRCF"
  fi
  if [ -n "$C_GUARD" ] && ! word_in "$C_GUARD" "$R_GUARDS"; then
    R_GUARDS="$R_GUARDS $C_GUARD"
  fi
  return 0
}

rules_eff() {
  _rx_n=$(now)
  {
    cat "$ALLOWF" 2>/dev/null
    [ -s "$TEMPF" ] && awk -F'|' -v now="$_rx_n" '$1 ~ /^[0-9]+$/ && $1 > now && $2 == "a" && $3 != "" { print $3 }' "$TEMPF"
    for _rx_p in $C_PACKS; do
      cat_pack "$_rx_p" && printf '%s\n' "$P_RULES" | tr ' ' '\n'
    done
  } > "$TMPD/allow.eff" 2>/dev/null
  {
    cat "$BLOCKF" 2>/dev/null
    [ -s "$TEMPF" ] && awk -F'|' -v now="$_rx_n" '$1 ~ /^[0-9]+$/ && $1 > now && $2 == "b" && $3 != "" { print $3 }' "$TEMPF"
  } > "$TMPD/block.eff" 2>/dev/null
  return 0
}

family_ips() {
  _fi_t=0
  [ -f "$FAMF" ] && read -r _fi_t < "$FAMF"
  is_num "$_fi_t" || _fi_t=0
  _fi_n=$(now)
  _fi_a=$((_fi_n - _fi_t))
  case $MODE in boot | selftest) return 0 ;; esac
  if { [ "$_fi_a" -lt 0 ] || [ "$_fi_a" -ge "$FAMILY_TTL" ]; } && fetch_ready; then
    _fi_r=$(java_run 20 resolve forcesafesearch.google.com restrict.youtube.com restrictmoderate.youtube.com strict.bing.com safe.duckduckgo.com)
    _fi_o=
    [ -f "$FAMF" ] && _fi_o=$(sed -n '2,$p' "$FAMF")
    _fi_m=$(printf '%s\n%s\n' "$_fi_r" "$_fi_o" | awk '
function good(ip,   p) {
  if (ip ~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$/) {
    split(ip, p, ".")
    if (p[1] == 0 || p[1] == 10 || p[1] == 127 || (p[1] == 192 && p[2] == 168) || (p[1] == 172 && p[2] >= 16 && p[2] <= 31) || (p[1] == 169 && p[2] == 254)) return 0
    return p[1] <= 255 && p[2] <= 255 && p[3] <= 255 && p[4] <= 255
  }
  return ip ~ /^[0-9a-f:]+$/ && index(ip, ":") && ip != "::" && ip != "::1" && ip !~ /^(0:)+[01]$/
}
NF == 2 && !($1 in D) {
  n = split($2, L, ",")
  o = ""
  for (i = 1; i <= n; i++) if (good(L[i])) o = o (o == "" ? "" : ",") L[i]
  if (o != "") { D[$1] = 1; print $1, o }
}')
    case $_fi_r in
      *' '[0-9]*) ;;
      *) _fi_n=$((_fi_n - FAMILY_TTL + 3600)) ;;
    esac
    printf '%s\n%s\n' "$_fi_n" "$_fi_m" > "$FAMF.tmp.$$" 2>/dev/null && mv -f "$FAMF.tmp.$$" "$FAMF"
  fi
  return 0
}

family_build() {
  R_FAMF=
  [ "$C_FAMILY" = 1 ] || return 0
  family_ips
  _fb_y=restrict.youtube.com
  [ "$C_FAMYT" = moderate ] && _fb_y=restrictmoderate.youtube.com
  {
    [ -f "$FAMF" ] && sed -n '2,$p' "$FAMF"
    printf 'static forcesafesearch.google.com 216.239.38.120\nstatic restrict.youtube.com 216.239.38.120\nstatic restrictmoderate.youtube.com 216.239.38.119\nstatic strict.bing.com 204.79.197.220\n'
  } | awk -v g="$FAMILY_GOOGLE" -v yt="$FAMILY_YOUTUBE" -v y="$_fb_y" -v ddg="$FAMILY_DDG" '
$1 == "static" { if (!($2 in IP)) IP[$2] = $3; next }
NF == 2 { IP[$1] = $2 }
function emit(target, host,   n, i, L, v4, v6) {
  if (!(target in IP)) return
  n = split(IP[target], L, ",")
  for (i = 1; i <= n; i++) {
    if (index(L[i], ":")) { if (v6++ < 2) print L[i], host }
    else if (v4++ < 2) print L[i], host
  }
}
END {
  n = split(g, G, " ")
  for (i = 1; i <= n; i++) { emit("forcesafesearch.google.com", "www.google." G[i]); emit("forcesafesearch.google.com", "google." G[i]) }
  n = split(yt, Y, " ")
  for (i = 1; i <= n; i++) emit(y, Y[i])
  emit("strict.bing.com", "www.bing.com")
  n = split(ddg, D, " ")
  for (i = 1; i <= n; i++) emit("safe.duckduckgo.com", D[i])
}' > "$TMPD/family.lines" 2>/dev/null
  [ -s "$TMPD/family.lines" ] && R_FAMF=$TMPD/family.lines
  return 0
}

family_host() {
  [ "$C_FAMILY" = 1 ] || return 1
  case $1 in
    www.google.*) word_in "${1#www.google.}" "$FAMILY_GOOGLE" && return 0 ;;
    google.*) word_in "${1#google.}" "$FAMILY_GOOGLE" && return 0 ;;
  esac
  word_in "$1" "$FAMILY_YOUTUBE www.bing.com $FAMILY_DDG"
}

merge_fresh() {
  _mg_l=; _mg_i=
  [ -f "$1/merge.info" ] || return 1
  while IFS= read -r _mg_r || [ -n "$_mg_r" ]; do
    case ${_mg_r%%=*} in
      LIST) _mg_l=${_mg_r#*=} ;;
      IDS) _mg_i=${_mg_r#*=} ;;
    esac
  done < "$1/merge.info"
  [ "$_mg_l" = "$C_LIST" ] && [ "$_mg_i" = "$C_ADDONS" ] || return 1
  [ -z "$C_ADDONS" ] || [ -f "$1/extras.domains" ]
}

merge_sources() {
  _mg_d=$1
  src_file "$C_LIST" || return 1
  _mg_b=$R_FILE
  rm -f "$_mg_d/extras.domains" "$_mg_d/merge.info" "$_mg_d/merge.tmp"
  if [ -z "$C_ADDONS" ]; then
    _mg_n=$(grep -c . "$_mg_b" 2>/dev/null)
    is_num "$_mg_n" || return 1
    printf 'BASE=%s\nLIST=%s\nIDS=\n' "$_mg_n" "$C_LIST" > "$_mg_d/merge.info" 2>/dev/null || return 1
    return 0
  fi
  _mg_a=
  for _mg_x in $C_ADDONS; do
    src_file "$_mg_x" || return 1
    _mg_a="$_mg_a $R_FILE"
  done
  awk -v addons="${_mg_a# }" -v outf="$_mg_d/extras.domains" -v statf="$_mg_d/merge.tmp" "$AWK_MERGE" "$_mg_b" 2>/dev/null || { rm -f "$_mg_d/extras.domains" "$_mg_d/merge.tmp"; return 1; }
  [ -f "$_mg_d/extras.domains" ] && [ -s "$_mg_d/merge.tmp" ] || return 1
  printf 'LIST=%s\nIDS=%s\n' "$C_LIST" "$C_ADDONS" >> "$_mg_d/merge.tmp" 2>/dev/null || return 1
  mv -f "$_mg_d/merge.tmp" "$_mg_d/merge.info"
}

compile_into() {
  _ci_o=$1
  CH_COUNT=0
  CH_FAM=0
  rm -f "$TMPD/compile.stats" "$TMPD/compile.unused"
  if [ "$2" != 1 ]; then
    printf '%s\n%s\n' "$LOCAL_LINE" "$LOCAL6_LINE" > "$_ci_o" 2>/dev/null || return 1
    return 0
  fi
  src_file "$C_LIST" || return 1
  _ci_b=$R_FILE
  _ci_x=
  if merge_fresh "$STAGED"; then
    _ci_x=$STAGED/extras.domains
  else
    merge_fresh "$CACHED" || merge_sources "$CACHED" || return 1
    _ci_x=$CACHED/extras.domains
  fi
  [ -n "$C_ADDONS" ] || _ci_x=
  case $MODE in
    boot) ;;
    *) guard_detect; C_GUARD=$R_GUARD ;;
  esac
  guards_build
  rules_eff
  family_build
  awk -F. -v allowf="$TMPD/allow.eff" -v blockf="$TMPD/block.eff" -v statf="$TMPD/compile.stats" -v unusedf="$TMPD/compile.unused" -v guards="$R_GUARDS" -v famf="$R_FAMF" -v local4="$LOCAL_LINE" -v local6="$LOCAL6_LINE" "$AWK_COMPILE" "$_ci_b" $_ci_x > "$_ci_o" 2>/dev/null || return 1
  CH_COUNT=$(sed -n 's/^TOTAL=//p' "$TMPD/compile.stats" 2>/dev/null)
  CH_FAM=$(sed -n 's/^FAMILY=//p' "$TMPD/compile.stats" 2>/dev/null)
  is_num "$CH_COUNT" && is_num "$CH_FAM" || return 1
  return 0
}

stats_commit() {
  if [ -f "$TMPD/compile.stats" ]; then
    mv -f "$TMPD/compile.stats" "$STATF" 2>/dev/null
  else
    rm -f "$STATF"
  fi
  if [ -f "$TMPD/compile.unused" ]; then
    mv -f "$TMPD/compile.unused" "$UNUSEDF" 2>/dev/null
  else
    rm -f "$UNUSEDF"
  fi
  return 0
}

put_hosts() {
  if [ "${2:-}" = inplace ] && [ "$MODE" != install ] && [ -f "$HOSTS" ]; then
    if cat "$1" > "$HOSTS" 2>/dev/null && [ "$(fsize "$1")" = "$(fsize "$HOSTS")" ]; then
      rm -f "$1"
      set_hosts_perm "$HOSTS"
      return 0
    fi
  fi
  set_hosts_perm "$1"
  if mv -f "$1" "$HOSTS"; then
    set_hosts_perm "$HOSTS"
    return 0
  fi
  rm -f "$1"
  return 1
}

write_clean_hosts() {
  mkdir -p "$HOSTSD"
  printf '%s\n%s\n' "$LOCAL_LINE" "$LOCAL6_LINE" > "$HOSTSD/.hosts.sbclean" && put_hosts "$HOSTSD/.hosts.sbclean" inplace && sum_record 0
}

backup_hosts() {
  hosts_sane "$HOSTS" || return 0
  rm -f "$BACKUPD/hosts.3" "$BACKUPD/hosts.3.gz"
  for _bk in 2 1; do
    for _bk_e in '' .gz; do
      [ -f "$BACKUPD/hosts.$_bk$_bk_e" ] && mv -f "$BACKUPD/hosts.$_bk$_bk_e" "$BACKUPD/hosts.$((_bk + 1))$_bk_e"
    done
  done
  if has gzip && gzip -c "$HOSTS" > "$BACKUPD/hosts.1.gz" 2>/dev/null && [ -s "$BACKUPD/hosts.1.gz" ]; then
    return 0
  fi
  rm -f "$BACKUPD/hosts.1.gz"
  cp -f "$HOSTS" "$BACKUPD/hosts.1" 2>/dev/null || rm -f "$BACKUPD/hosts.1"
  return 0
}

restore_backup() {
  for _rb in 1 2 3; do
    rm -f "$HOSTSD/.hosts.sbrestore"
    if [ -f "$BACKUPD/hosts.$_rb.gz" ]; then
      gzip -dc "$BACKUPD/hosts.$_rb.gz" > "$HOSTSD/.hosts.sbrestore" 2>/dev/null || continue
    elif [ -f "$BACKUPD/hosts.$_rb" ]; then
      cp -f "$BACKUPD/hosts.$_rb" "$HOSTSD/.hosts.sbrestore" 2>/dev/null || continue
    else
      continue
    fi
    hosts_sane "$HOSTSD/.hosts.sbrestore" || continue
    if put_hosts "$HOSTSD/.hosts.sbrestore" inplace; then
      rm -f "$SUMF"
      log WARN "Restored the previous hosts file from backup $_rb"
      return 0
    fi
  done
  rm -f "$HOSTSD/.hosts.sbrestore"
  write_clean_hosts
  log ERROR "No usable backup was found; wrote a clean localhost-only hosts file"
  return 1
}

verify_hosts() {
  hosts_sane "$HOSTS" || return 1
  _vh=$(wc -l < "$HOSTS" 2>/dev/null)
  is_num "$_vh" && [ "$_vh" -eq $(($1 + ${2:-0} + 2)) ]
}

verify_hosts_deep() {
  [ -s "$HOSTS" ] || return 1
  awk -v want="$1" -v fam="${2:-0}" -v local4="$LOCAL_LINE" -v local6="$LOCAL6_LINE" "$AWK_VERIFY" "$HOSTS" 2>/dev/null
}

install_hosts() {
  IH_CHANGED=1
  mkdir -p "$HOSTSD"
  if [ -f "$HOSTS" ] && [ "$(fsize "$1")" = "$(fsize "$HOSTS")" ] && cmp -s "$1" "$HOSTS"; then
    rm -f "$1"
    IH_CHANGED=0
    [ -f "$SUMF" ] || sum_record "$2"
    return 0
  fi
  [ "${3:-}" = backup ] && backup_hosts
  _ih=
  [ "$C_LIVE" = 1 ] && _ih=inplace
  if ! put_hosts "$1" "$_ih"; then
    restore_backup
    return 1
  fi
  if ! verify_hosts "$2" "${CH_FAM:-0}"; then
    log ERROR "The new hosts file failed verification"
    restore_backup
    return 2
  fi
  sum_record "$2"
  return 0
}

live_hosts() {
  if head -c 1 "$INIT_HOSTS" > /dev/null 2>&1; then R_LIVE=$INIT_HOSTS; else R_LIVE=$SYS_HOSTS; fi
}

hosts_live() {
  [ -f "$HOSTS" ] || return 1
  live_hosts
  [ "$R_LIVE" -ef "$HOSTS" ] && return 0
  cmp -s "$R_LIVE" "$HOSTS"
}

mark_pending() { boot_id > "$PENDF.tmp" 2>/dev/null && mv -f "$PENDF.tmp" "$PENDF"; return 0; }

pending_flag() {
  [ -f "$PENDF" ] || return 1
  [ "$(cat "$PENDF" 2>/dev/null)" = "$(boot_id)" ]
}

repair_hosts() {
  if hosts_sane "$HOSTS"; then
    [ "${1:-}" = deep ] || return 0
    sum_check
    case $? in
      0) return 0 ;;
      2) cfg_load; sum_record "$C_DOMAINS"; return 0 ;;
    esac
    log WARN "The hosts file didn’t match its checksum; rebuilding it"
  fi
  mkdir -p "$HOSTSD"
  rm -f "$HOSTSD/.hosts.sbnew"
  cfg_load
  _rh=0
  if [ "$C_ENABLED" != 1 ]; then
    compile_into "$HOSTSD/.hosts.sbnew" 0 && _rh=1
  elif [ "$C_SETUP" = ready ] && sources_ready; then
    compile_into "$HOSTSD/.hosts.sbnew" 1 && _rh=1
  fi
  if [ "$_rh" = 1 ] && hosts_sane "$HOSTSD/.hosts.sbnew"; then
    if put_hosts "$HOSTSD/.hosts.sbnew" inplace; then
      C_DOMAINS=$CH_COUNT
      C_FAMN=$CH_FAM
      cfg_save
      stats_commit
      sum_record "$CH_COUNT"
      log WARN "The hosts file was missing or damaged; rebuilt it from the cached lists"
      return 0
    fi
  fi
  rm -f "$HOSTSD/.hosts.sbnew"
  write_clean_hosts || return 1
  log WARN "The hosts file was missing or damaged; wrote a clean localhost-only file"
  return 0
}

in_init_ns() {
  _ns_s=$(readlink /proc/self/ns/mnt 2>/dev/null)
  [ -n "$_ns_s" ] && [ "$_ns_s" = "$(readlink "$INIT_NS" 2>/dev/null)" ]
}

bind_hosts() {
  if in_init_ns; then
    mount -o bind "$HOSTS" "$MOUNT_TARGET" 2>/dev/null && return 0
  fi
  if [ "$SB_BB" != none ]; then
    "$SB_BB" nsenter -t 1 -m -- "$SB_BB" mount -o bind "$HOSTS" "$MOUNT_TARGET" 2>/dev/null && return 0
  fi
  if [ -x /system/bin/nsenter ]; then
    /system/bin/nsenter -t 1 -m -- /system/bin/mount -o bind "$HOSTS" "$MOUNT_TARGET" 2>/dev/null && return 0
  fi
  in_init_ns || mount -o bind "$HOSTS" "$MOUNT_TARGET" 2>/dev/null
}

mount_record() {
  printf '%s\n%s\n' "$(boot_id)" "$1" > "$MOUNTF.tmp.$$" 2>/dev/null && mv -f "$MOUNTF.tmp.$$" "$MOUNTF"
  return 0
}

mount_mode() {
  _mm_b=; R_MOUNT=
  [ -f "$MOUNTF" ] && { read -r _mm_b; read -r R_MOUNT; } < "$MOUNTF"
  [ "$_mm_b" = "$(boot_id)" ] || R_MOUNT=
}

conflicts_scan() {
  R_CONF=
  for _cf_d in "$MODROOT"/*; do
    [ -d "$_cf_d" ] || continue
    _cf_i=${_cf_d##*/}
    [ "$_cf_i" = stevenblock ] && continue
    [ -f "$_cf_d/system/etc/hosts" ] || continue
    [ -f "$_cf_d/disable" ] && continue
    [ -f "$_cf_d/remove" ] && continue
    [ -f "$_cf_d/skip_mount" ] && continue
    case $_cf_i in *[!A-Za-z0-9._-]*) continue ;; esac
    R_CONF="$R_CONF $_cf_i"
  done
  R_CONF=${R_CONF# }
}

module_name() {
  R_MODNAME=
  if [ "$1" = hosts ]; then
    R_MODNAME='Systemless hosts'
    return 0
  fi
  [ -f "$MODROOT/$1/module.prop" ] && R_MODNAME=$(sed -n 's/^name=//p' "$MODROOT/$1/module.prop" 2>/dev/null | head -n 1)
  R_MODNAME=$(clean_val "$R_MODNAME")
  [ -n "$R_MODNAME" ] || R_MODNAME=$1
  return 0
}

conflicts_json() {
  R_CONFJ=
  for _cj in $R_CONF; do
    module_name "$_cj"
    js "$R_MODNAME"
    R_CONFJ="$R_CONFJ{\"id\":\"$_cj\",\"name\":$JS},"
  done
  R_CONFJ="[${R_CONFJ%,}]"
}

ensure_mounted() {
  [ -f "$HOSTS" ] || return 0
  mount_mode
  if hosts_live; then
    case $R_MOUNT in manager | self) ;; *) mount_record manager ;; esac
    return 0
  fi
  conflicts_scan
  if [ -n "$R_CONF" ]; then
    [ "${1:-}" = quiet ] && return 1
    [ "$R_MOUNT" = conflict ] || log WARN "Another module also replaces /system/etc/hosts ($R_CONF), so StevenBlock left it alone"
    mount_record conflict
    return 1
  fi
  set_hosts_perm "$HOSTS"
  if bind_hosts && hosts_live; then
    mount_record self
    log INFO "The root manager didn’t apply StevenBlock’s hosts file, so StevenBlock mounted it directly"
    return 0
  fi
  [ "${1:-}" = quiet ] && return 1
  [ "$R_MOUNT" = failed ] || log ERROR "Couldn’t mount the hosts file onto /system/etc/hosts"
  mount_record failed
  return 1
}

apply_now() {
  [ "$MODE" = install ] && return 1
  if hosts_live; then
    rm -f "$PENDF"
    return 0
  fi
  [ "$C_LIVE" = 1 ] || return 1
  if ensure_mounted quiet; then
    rm -f "$PENDF"
    return 0
  fi
  return 1
}

settle_change() {
  if apply_now; then
    flush_dns
    return 0
  fi
  mark_pending
  return 1
}

applied_state() {
  if [ ! -f "$HOSTS" ]; then R_APPLIED=unknown; return 0; fi
  if hosts_live; then
    R_APPLIED=applied
  elif pending_flag; then
    R_APPLIED=pending
  else
    conflicts_scan
    if [ -n "$R_CONF" ]; then R_APPLIED=overridden; else R_APPLIED=inactive; fi
  fi
}

describe() {
  cfg_load
  case $C_SETUP in
    pending) R_DESC="🛡️ ⏳ Setup pending • $L_NAME downloads automatically once you are online"; return 0 ;;
    failed) R_DESC='🛡️ ❌ Setup incomplete • Open the WebUI and tap Download now to finish setup'; return 0 ;;
  esac
  applied_state
  _ds_x=
  if [ -n "$C_ADDONS" ]; then
    set -- $C_ADDONS
    _ds_x=" + $# $(plural "$#" add-on add-ons)"
  fi
  if [ "$R_APPLIED" = pending ]; then
    if [ "$C_ENABLED" = 1 ]; then
      R_DESC="🛡️ 🟡 Reboot required • $L_NAME$_ds_x • $(fmt_num "$C_DOMAINS") domains ready"
    else
      R_DESC='🛡️ 🟡 Reboot required • Blocking will be turned off'
    fi
  elif [ "$C_ENABLED" != 1 ] && [ "$C_PAUSE" -gt 0 ]; then
    _ds_c=$(fmt_clock "$C_PAUSE")
    R_DESC="🛡️ ⏸️ Paused • Blocking resumes${_ds_c:+ at $_ds_c}"
  elif [ "$C_ENABLED" != 1 ]; then
    R_DESC="🛡️ 🔴 Disabled • $L_NAME is turned off"
  elif [ "$R_APPLIED" = overridden ]; then
    R_DESC='🛡️ ⚠️ Overridden • Another module replaces /system/etc/hosts'
  elif [ "$R_APPLIED" = inactive ]; then
    R_DESC="🛡️ 🔴 Not active • Reboot to activate $L_NAME"
  else
    R_DESC="🛡️ 🟢 Active • $L_NAME$_ds_x • $(fmt_num "$C_DOMAINS") domains blocked"
  fi
}

set_description() {
  [ -f "$PROP" ] || return 0
  describe
  awk -v d="$R_DESC" 'BEGIN { f = 0 } /^description=/ { if (!f) print "description=" d; f = 1; next } { print } END { if (!f) print "description=" d }' "$PROP" > "$PROP.sbtmp" 2>/dev/null && mv -f "$PROP.sbtmp" "$PROP"
  chmod 0644 "$PROP" 2>/dev/null
  return 0
}

flush_dns() {
  _fd=
  if [ -x /system/bin/ndc ]; then
    case $(/system/bin/ndc resolver flushdefaultif 2>&1) in 200*) _fd='flushdefaultif' ;; esac
    _fd_ip=/system/bin/ip
    [ -x "$_fd_ip" ] || _fd_ip=ip
    for _fd_n in $("$_fd_ip" rule 2>/dev/null | awk '{ for (i = 1; i < NF; i++) if ($i == "fwmark" && $(i + 1) ~ /^0x1[0-9a-f][0-9a-f][0-9a-f][0-9a-f]\/0x1ffff$/) print substr($(i + 1), 4, 4) }' | sort -u); do
      _fd_id=$((0x$_fd_n))
      case $(/system/bin/ndc resolver flushnet "$_fd_id" 2>&1) in 200*) _fd="${_fd:+$_fd, }flushnet $_fd_id" ;; esac
    done
  fi
  [ -n "$_fd" ] && log INFO "DNS cache flushed ($_fd)"
  return 0
}

mgr_component() {
  R_MGRCOMP=
  _mc_b=$(boot_id)
  if [ -f "$RUND/mgrcomp" ]; then
    { read -r _mc_c; read -r R_MGRCOMP; } < "$RUND/mgrcomp"
    [ "$_mc_c" = "$_mc_b" ] && return 0
    R_MGRCOMP=
  fi
  _mc_p=
  [ -n "${MGR_NAME:-}" ] || detect_manager
  case $MGR_NAME in
    APatch) _mc_l=me.bmax.apatch ;;
    'SukiSU Ultra') _mc_l=com.sukisu.ultra ;;
    'KernelSU Next') _mc_l=com.rifsxd.ksunext ;;
    KernelSU) _mc_l=me.weishu.kernelsu ;;
    Magisk)
      _mc_l=$(timeout 5 magisk --sqlite "SELECT value FROM strings WHERE key='requester'" 2>/dev/null | sed -n 's/^value=//p' | head -n 1)
      _mc_l="$_mc_l com.topjohnwu.magisk"
      ;;
    *) _mc_l= ;;
  esac
  for _mc_x in $_mc_l; do
    case $_mc_x in *[!A-Za-z0-9._]*) continue ;; esac
    [ -d "/data/data/$_mc_x" ] || continue
    _mc_p=$_mc_x
    break
  done
  if [ -n "$_mc_p" ] && [ -x /system/bin/cmd ]; then
    R_MGRCOMP=$(timeout 8 /system/bin/cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.LAUNCHER "$_mc_p" 2>/dev/null | tail -n 1)
    case $R_MGRCOMP in "$_mc_p"/*) ;; *) R_MGRCOMP= ;; esac
    case $R_MGRCOMP in *[!A-Za-z0-9._/$]*) R_MGRCOMP= ;; esac
  fi
  [ -d "$RUND" ] && printf '%s\n%s\n' "$_mc_b" "$R_MGRCOMP" > "$RUND/mgrcomp" 2>/dev/null
  return 0
}

notify_post() {
  [ -x /system/bin/cmd ] || return 1
  _np_m=$1
  mgr_component
  set -- -S bigtext -t '🛡️ StevenBlock' -i "data:base64,$NOTE_ICON"
  [ -n "$R_MGRCOMP" ] && set -- "$@" -c activity "$R_MGRCOMP"
  _np=$(timeout 15 /system/bin/cmd notification post "$@" stevenblock "$_np_m" 2>&1)
  _np_rc=$?
  case $_np in *Exception* | *rror:* | *'nknown command'* | *'not found'* | *'nknown option'* | *'sage:'*) _np_rc=1 ;; esac
  if [ "$_np_rc" != 0 ]; then
    _np=$(timeout 15 /system/bin/cmd notification post -S bigtext -t '🛡️ StevenBlock' stevenblock "$_np_m" 2>&1)
    [ "$?" = 0 ] || return 1
    case $_np in *Exception* | *rror:* | *'nknown command'* | *'not found'*) return 1 ;; esac
  fi
  return 0
}

notify_grant() {
  _ng=$(getprop ro.build.version.sdk 2>/dev/null)
  is_num "$_ng" && [ "$_ng" -ge 33 ] || return 0
  [ -x /system/bin/pm ] && timeout 15 /system/bin/pm grant com.android.shell android.permission.POST_NOTIFICATIONS > /dev/null 2>&1
  return 0
}

notify() {
  [ "$C_NOTIFY" = 1 ] || return 0
  notify_post "$1" || log WARN "A notification couldn’t be shown"
  return 0
}

detect_manager() {
  MGR_NAME=; MGR_VER=; MGR_HTTPD=
  _dm_b=$(boot_id)
  if [ -f "$RUND/manager" ]; then
    { read -r _dm_c; read -r MGR_NAME; read -r MGR_VER; read -r MGR_HTTPD; } < "$RUND/manager"
    [ "$_dm_c" = "$_dm_b" ] && [ -n "$MGR_NAME" ] && [ -n "$MGR_HTTPD" ] && return 0
  fi
  _dm=
  if [ "${APATCH:-}" = true ]; then _dm=apatch
  elif [ "${KSU:-}" = true ]; then _dm=ksu
  elif [ -n "${MAGISK_VER:-}" ]; then _dm=magisk
  elif has magisk; then _dm=magisk
  elif [ -x /data/adb/apd ]; then _dm=apatch
  elif [ -x /data/adb/ksud ]; then _dm=ksu
  elif [ -d /data/adb/magisk ]; then _dm=magisk
  fi
  case $_dm in
    apatch)
      MGR_NAME=APatch
      MGR_VER=${APATCH_VER:-$(timeout 3 /data/adb/apd -V 2>/dev/null | head -n 1)}
      ;;
    ksu)
      if [ -d /data/data/com.sukisu.ultra ]; then
        MGR_NAME='SukiSU Ultra'
      elif [ -d /data/data/com.rifsxd.ksunext ]; then
        MGR_NAME='KernelSU Next'
      else
        MGR_NAME=KernelSU
      fi
      MGR_VER=${KSU_VER:-$(timeout 3 /data/adb/ksud -V 2>/dev/null | head -n 1)}
      ;;
    magisk)
      MGR_NAME=Magisk
      MGR_VER=${MAGISK_VER:-$(timeout 3 magisk -v 2>/dev/null | head -n 1)}
      MGR_VER=${MGR_VER%%:*}
      ;;
    *) MGR_NAME=Unknown ;;
  esac
  case $MGR_VER in *' '*) MGR_VER=${MGR_VER##* } ;; esac
  MGR_VER=$(clean_val "$MGR_VER")
  MGR_HTTPD=no
  [ "$SB_BB" != none ] && "$SB_BB" --list 2>/dev/null | grep -qx httpd && MGR_HTTPD=yes
  [ -d "$RUND" ] && printf '%s\n%s\n%s\n%s\n' "$_dm_b" "$MGR_NAME" "$MGR_VER" "$MGR_HTTPD" > "$RUND/manager" 2>/dev/null
  return 0
}

httpd_available() {
  [ -n "${MGR_HTTPD:-}" ] || detect_manager
  [ "$MGR_HTTPD" = yes ]
}

device_addon() {
  R_DEVADDON=
  _da_b=$(boot_id)
  if [ -f "$RUND/device" ]; then
    { read -r _da_c; read -r R_DEVADDON; } < "$RUND/device"
    [ "$_da_c" = "$_da_b" ] && return 0
  fi
  _da=$(getprop ro.product.brand 2>/dev/null; getprop ro.product.manufacturer 2>/dev/null)
  _da=$(printf '%s' "$_da" | tr '[:upper:]\n' '[:lower:] ')
  R_DEVADDON=
  case $_da in
    *xiaomi* | *redmi* | *poco*) R_DEVADDON=hz-xiaomi ;;
    *samsung*) R_DEVADDON=hz-samsung ;;
    *huawei* | *honor*) R_DEVADDON=hz-huawei ;;
    *oppo* | *realme* | *oneplus*) R_DEVADDON=hz-oppo ;;
    *vivo* | *iqoo*) R_DEVADDON=hz-vivo ;;
    *amazon*) R_DEVADDON=hz-amazon ;;
  esac
  [ -d "$RUND" ] && printf '%s\n%s\n' "$_da_b" "$R_DEVADDON" > "$RUND/device" 2>/dev/null
  return 0
}

open_url() {
  [ -x /system/bin/am ] || return 1
  _ou=$(/system/bin/am start -a android.intent.action.VIEW -d "$1" 2>&1) || return 1
  case $_ou in *Error* | *error:* | *Exception*) return 1 ;; esac
  return 0
}

meta_load() {
  M_COUNT=; M_EPOCH=; M_RAW=; M_ERR=; M_FETCHED=0; M_SIZE=
  [ -f "$METAD/$1" ] || return 1
  while IFS= read -r _ml_l || [ -n "$_ml_l" ]; do
    _ml_v=${_ml_l#*=}
    case ${_ml_l%%=*} in
      COUNT) M_COUNT=$_ml_v ;;
      EPOCH) M_EPOCH=$_ml_v ;;
      RAW) M_RAW=$_ml_v ;;
      ERR) M_ERR=$_ml_v ;;
      FETCHED) M_FETCHED=$_ml_v ;;
      SIZE) M_SIZE=$_ml_v ;;
    esac
  done < "$METAD/$1"
  is_num "$M_FETCHED" || M_FETCHED=0
  return 0
}

meta_save() {
  {
    printf 'COUNT=%s\nEPOCH=%s\nRAW=%s\n' "$2" "$3" "$4"
    printf 'ERR=%s\nFETCHED=%s\nSIZE=%s\n' "$5" "$(now)" "$6"
  } > "$METAD/$1.tmp" 2>/dev/null && mv -f "$METAD/$1.tmp" "$METAD/$1"
}

normalize() {
  case $(uname -m 2>/dev/null) in
    x86* | i?86) tr '\200-\377' '!' < "$1" | awk -v cntf="$2" "$AWK_NORM" ;;
    *) awk -v cntf="$2" "$AWK_NORM" "$1" ;;
  esac
}

meta_keep() {
  meta_load "$1"
  meta_save "$1" "$M_COUNT" "$M_EPOCH" "$M_RAW" "$2" "$M_SIZE"
}

meta_ids() {
  custom_ids
  R_META="$BASE_IDS $ADDON_IDS${R_CUSTOM:+ $R_CUSTOM}"
}

meta_fetch_one() {
  list_info "$1" || return 0
  _mf_b=$TMPD/meta.$1.body
  _mf_h=$TMPD/meta.$1.hdr
  if [ "$DL_TOOL" = none ] || [ -z "$DL_TOOL" ]; then
    meta_save "$1" '' '' '' no_downloader ''
  elif [ "$L_TLS13" = 1 ] && [ "$DL_TLS13" != 1 ]; then
    meta_save "$1" '' '' '' tls13 ''
  elif ! dl_fetch "$L_URL" "$_mf_b" "$_mf_h" peek; then
    meta_keep "$1" "${DL_FAIL:-network}"
    case $DL_FAIL in
      dns | network) echo "$1" >> "$TMPD/meta.down" ;;
      *) log WARN "Could not fetch details for $L_NAME: $(dl_reason)" ;;
    esac
  else
    head_info "$_mf_b"
    _mf_c=$HI_COUNT
    _mf_d=$HI_DATE
    _mf_s=$DL_TOTAL
    [ -n "$_mf_d" ] || _mf_d=$DL_LASTMOD
    if [ -z "$_mf_c" ] && ! looks_html "$_mf_b"; then
      _mf_full=0
      [ -n "$DL_TOTAL" ] && [ "$(fsize "$_mf_b")" = "$DL_TOTAL" ] && _mf_full=1
      if [ "$_mf_full" = 0 ] && [ "$L_KIND" = base ]; then
        dl_fetch "$L_URL" "$_mf_b" "$_mf_h" full && _mf_full=1
        [ -n "$DL_TOTAL" ] && _mf_s=$DL_TOTAL
      fi
      if [ "$_mf_full" = 1 ] && ! looks_html "$_mf_b"; then
        rm -f "$TMPD/meta.$1.count"
        normalize "$_mf_b" "$TMPD/meta.$1.count" > /dev/null 2>&1
        [ -f "$TMPD/meta.$1.count" ] && read -r _mf_c < "$TMPD/meta.$1.count"
        rm -f "$TMPD/meta.$1.count"
        is_num "$_mf_c" && [ "$_mf_c" -gt 0 ] || _mf_c=
      fi
    fi
    if [ -z "$_mf_c" ] && [ "$L_KIND" = addon ] && src_load "$1" && [ "$S_COUNT" -gt 0 ]; then
      _mf_c=$S_COUNT
    fi
    if [ -n "$_mf_c" ]; then
      meta_save "$1" "$_mf_c" "$(date_epoch "$_mf_d")" "$_mf_d" '' "$_mf_s"
    elif [ "$L_KIND" = addon ]; then
      meta_save "$1" '' "$(date_epoch "$_mf_d")" "$_mf_d" '' "$_mf_s"
    else
      meta_save "$1" '' "$(date_epoch "$_mf_d")" "$_mf_d" count_unavailable "$_mf_s"
      log WARN "Could not determine the entry count of $L_NAME"
    fi
  fi
  rm -f "$_mf_b" "$_mf_h" "$_mf_h.err" "$METAD/$1.busy"
}

meta_start() {
  lock_take "$METALOCK" || return 1
  for _ms in "$@"; do : > "$METAD/$_ms.busy"; done
  if spawn "$RUND/meta.out" _meta "$@"; then
    return 0
  fi
  for _ms in "$@"; do rm -f "$METAD/$_ms.busy"; done
  lock_drop "$METALOCK"
  return 1
}

meta_worker_main() {
  MODE=worker
  echo "$$" > "$METALOCK/pid" 2>/dev/null
  spawned
  trap 'rm -f "$METAD"/*.busy; lock_drop_if_mine "$METALOCK"' EXIT
  trap 'exit 143' TERM INT HUP
  dl_detect
  DL_TRIES=2
  DL_QUIET=1
  _mw_x=6
  [ "$DL_TOOL" = java ] && _mw_x=3
  _mw_n=0
  _mw_d=0
  rm -f "$TMPD/meta.down"
  for _mw in "$@"; do
    list_info "$_mw" || continue
    if [ "$_mw_d" = 1 ]; then
      meta_keep "$_mw" network
      rm -f "$METAD/$_mw.busy"
      continue
    fi
    (
      trap - EXIT TERM INT HUP
      meta_fetch_one "$_mw"
    ) &
    _mw_n=$((_mw_n + 1))
    if [ "$_mw_n" -ge "$_mw_x" ]; then
      wait
      _mw_n=0
      count_lines "$TMPD/meta.down"
      [ "$R_LINES" -ge "$_mw_x" ] && _mw_d=1
    fi
  done
  wait
  count_lines "$TMPD/meta.down"
  [ "$R_LINES" -gt 0 ] && log WARN "List details couldn’t be refreshed: no connection to the list servers"
  rm -f "$TMPD/meta.down"
}

addon_added() {
  R_ADDED=
  _aa_n=0
  _aa_f=0
  for _aa_x in $ST_IDS; do
    _aa_n=$((_aa_n + 1))
    if [ "$_aa_x" = "$1" ]; then _aa_f=1; break; fi
  done
  [ "$_aa_f" = 1 ] || return 0
  _aa_k=0
  for _aa_v in $ST_ADDONS; do
    _aa_k=$((_aa_k + 1))
    if [ "$_aa_k" = "$_aa_n" ]; then R_ADDED=$_aa_v; return 0; fi
  done
}

list_item_json() {
  list_info "$1"
  meta_load "$1"
  _li_host=${L_URL#*://}
  _li_host=${_li_host%%/*}
  js "$L_NAME"; _li_1=$JS
  js "$L_LEVELTXT"; _li_2=$JS
  js "$L_DESC"; _li_3=$JS
  js "$_li_host"; _li_4=$JS
  js "$M_RAW"; _li_5=$JS
  js "$M_ERR"; _li_6=$JS
  jnum "$M_COUNT"; _li_7=$JN
  jnum "$M_EPOCH"; _li_8=$JN
  jnum "$M_SIZE"; _li_9=$JN
  jnum "$M_FETCHED"
  _li_t=false
  _li_u=true
  if [ "$L_TLS13" = 1 ]; then
    _li_t=true
    [ "${LI_TLS13:-0}" = 1 ] || _li_u=false
  fi
  _li_c=false
  src_ready "$1" && _li_c=true
  _li_r=false
  [ -n "$L_REPO" ] && _li_r=true
  R_ITEM="{\"id\":\"$1\",\"name\":$_li_1,\"group\":\"$L_GROUP\",\"level\":\"$L_LEVEL\",\"levelText\":$_li_2,\"desc\":$_li_3,\"host\":$_li_4,\"count\":$_li_7,\"date\":$_li_8,\"dateRaw\":$_li_5,\"size\":$_li_9,\"error\":$_li_6,\"fetched\":$JN,\"busy\":$2,\"tls13\":$_li_t,\"usable\":$_li_u,\"cached\":$_li_c,\"report\":$_li_r,\"warn\":\"$L_WARN\"}"
}

addon_item_json() {
  list_info "$1"
  meta_load "$1"
  _ai_host=${L_URL#*://}
  _ai_host=${_ai_host%%/*}
  _ai_on=false
  _ai_inst=null
  _ai_add=null
  if word_in "$1" "$C_ADDONS"; then
    _ai_on=true
    addon_added "$1"
    jnum "$R_ADDED"; _ai_add=$JN
  fi
  if src_ready "$1" && src_load "$1"; then _ai_inst=$S_COUNT; fi
  _ai_sug=false
  [ "$1" = "$R_DEVADDON" ] && _ai_sug=true
  _ai_cus=false
  _ai_url='""'
  if [ "$L_CUSTOM" = 1 ]; then
    _ai_cus=true
    js "$L_URL"; _ai_url=$JS
  fi
  js "$L_NAME"; _ai_1=$JS
  js "$L_DESC"; _ai_3=$JS
  js "$_ai_host"; _ai_4=$JS
  js "$M_ERR"; _ai_6=$JS
  jnum "$M_COUNT"; _ai_7=$JN
  jnum "$M_EPOCH"; _ai_8=$JN
  jnum "$M_SIZE"; _ai_9=$JN
  _ai_fam=false
  [ "$C_FAMILY" = 1 ] && word_in "$1" "$FAMILY_ADDONS" && _ai_fam=true
  _ai_r=false
  [ -n "$L_REPO" ] && _ai_r=true
  R_ITEM="{\"id\":\"$1\",\"name\":$_ai_1,\"icon\":\"$L_ICON\",\"group\":\"$L_GROUP\",\"desc\":$_ai_3,\"host\":$_ai_4,\"count\":$_ai_7,\"date\":$_ai_8,\"size\":$_ai_9,\"error\":$_ai_6,\"busy\":$2,\"enabled\":$_ai_on,\"installed\":$_ai_inst,\"added\":$_ai_add,\"warn\":\"$L_WARN\",\"suggested\":$_ai_sug,\"custom\":$_ai_cus,\"url\":$_ai_url,\"family\":$_ai_fam,\"report\":$_ai_r}"
}

pl_set() { PL_CODE=$1; PL_MSG=$2; }

pl_cancelled() {
  pl_set cancelled '✖️ Cancelled. Nothing was changed.'
  log INFO "Cancelled by the user; nothing was changed"
}

pl_download_error() {
  case $DL_FAIL in
    http) pl_set http_error "🌐 The list server answered with HTTP $DL_CODE for $FS_NAME. Nothing was changed — please try again later." ;;
    toolarge) pl_set too_large "🐘 $FS_NAME is larger than $((MAX_BYTES / 1048576)) MB, so it was not downloaded. Nothing was changed." ;;
    incomplete) pl_set download_interrupted "✂️ The download of $FS_NAME was interrupted. Nothing was changed — please try again." ;;
    dns) pl_set dns_error "🌐 The address of the list server for $FS_NAME couldn’t be looked up (DNS lookup failed). Your device may be online, but this network’s DNS didn’t answer. Nothing was changed." ;;
    tls)
      if [ "$L_TLS13" = 1 ] && [ "$DL_TLS13" != 1 ]; then
        pl_set tls_error "🔒 $FS_NAME only accepts TLS 1.3 connections, which the downloader on this device can’t make. Nothing was changed."
      else
        pl_set tls_error "🔒 A secure connection to the list server for $FS_NAME couldn’t be established. Nothing was changed."
      fi
      ;;
    *) pl_set network_error "🌐 Couldn’t reach the list server. Check your connection and try again." ;;
  esac
  log ERROR "Download of $FS_NAME failed: $(dl_reason)"
}

pl_cleanup() {
  rm -f "$DLPART" "$DLHDR" "$DLHDR.err" "$TMPD/norm.count" "$TMPD/peek.body" "$TMPD/peek.hdr" "$TMPD/peek.hdr.err" "$TMPD/compile.stats" "$RUND/dl.pid" 2>/dev/null
  [ "${1:-}" = begin ] || rm -f "$RUND/cancel"
  rm -rf "$STAGED" "$TMPD/prev" 2>/dev/null
  rm -f "$HOSTSD"/.hosts.sb* 2>/dev/null
  return 0
}

sanity_off() {
  is_num "$1" && is_num "$2" && [ "$1" -gt 0 ] || return 1
  _so=$(($2 - $1))
  [ "$_so" -lt 0 ] && _so=$((0 - _so))
  [ "$_so" -ge "$SANITY_MIN" ] || return 1
  [ $(($2 * 100)) -lt $(($1 * SANITY_DROP)) ] || [ $(($2 * 100)) -gt $(($1 * SANITY_GROW)) ]
}

fetch_source() {
  list_info "$1" || return 1
  _fs_id=$1
  FS_NAME=$L_NAME
  _fs_url=$L_URL
  _fs_min=$L_MIN
  OP_SRC=$_fs_id
  OP_SRCNAME=$L_NAME
  OP_TOTAL=0
  op_phase check
  if [ "$2" = check ]; then
    say "🔎 Checking $FS_NAME for updates…"
    log INFO "Checking $FS_NAME for updates"
  fi
  _fs_et=; _fs_sd=; _fs_hc=; _fs_total=; _fs_have=0
  if dl_fetch "$_fs_url" "$TMPD/peek.body" "$TMPD/peek.hdr" peek; then
    head_info "$TMPD/peek.body"
    _fs_et=$DL_ETAG
    _fs_sd=$HI_DATE
    [ -n "$_fs_sd" ] || _fs_sd=$DL_LASTMOD
    _fs_hc=$HI_COUNT
    _fs_total=$DL_TOTAL
    [ -n "$DL_TOTAL" ] && [ "$(fsize "$TMPD/peek.body")" = "$DL_TOTAL" ] && _fs_have=1
  elif [ "$DL_FAIL" != http ] || [ "$DL_CODE" != 416 ]; then
    cancel_requested && return 3
    pl_download_error
    return 1
  fi
  if [ "$2" = check ] && src_ready "$_fs_id" && src_load "$_fs_id"; then
    _fs_same=0
    if [ -n "$_fs_et" ] && [ -n "$S_ETAG" ]; then
      [ "$_fs_et" = "$S_ETAG" ] && _fs_same=1
    elif [ -n "$_fs_sd" ] && [ -n "$S_SRCDATE" ]; then
      [ "$_fs_sd" = "$S_SRCDATE" ] && _fs_same=1
    fi
    if [ "$_fs_same" = 1 ]; then
      rm -f "$TMPD/peek.body" "$TMPD/peek.hdr"
      log INFO "$FS_NAME is already up to date"
      return 2
    fi
  fi
  cancel_requested && return 3

  _fs_need=51200
  if is_num "$_fs_total"; then
    _fs_est=$((_fs_total * 4 / 1024))
    [ "$_fs_est" -gt "$_fs_need" ] && _fs_need=$_fs_est
  fi
  _fs_free=$(free_kb "$DATA")
  if is_num "$_fs_free" && [ "$_fs_free" -lt "$_fs_need" ]; then
    pl_set no_space "💾 Not enough free storage. About $((_fs_need / 1024)) MB is needed, $((_fs_free / 1024)) MB is available."
    log ERROR "Not enough free storage: need ${_fs_need} KB, ${_fs_free} KB available"
    return 1
  fi

  OP_TOTAL=${_fs_total:-0}
  op_phase download
  say "⬇️ Downloading $FS_NAME…"
  log INFO "Downloading $FS_NAME"
  if [ "$_fs_have" = 1 ]; then
    mv -f "$TMPD/peek.body" "$DLPART"
    mv -f "$TMPD/peek.hdr" "$DLHDR"
    _fs_code=200
    _fs_cl=
    _fs_enc=
    _fs_fet=$_fs_et
  else
    rm -f "$TMPD/peek.body" "$TMPD/peek.hdr"
    DL_PIDF=$RUND/dl.pid
    if ! dl_fetch "$_fs_url" "$DLPART" "$DLHDR" full; then
      DL_PIDF=
      cancel_requested && return 3
      pl_download_error
      return 1
    fi
    DL_PIDF=
    _fs_code=$DL_CODE
    _fs_cl=$DL_CL
    _fs_enc=$DL_ENC
    _fs_fet=$DL_ETAG
    [ -n "$_fs_et" ] || _fs_et=$DL_ETAG
    [ -n "$_fs_sd" ] || _fs_sd=$DL_LASTMOD
  fi
  cancel_requested && return 3

  op_phase verify
  _fs_size=$(fsize "$DLPART")
  if [ "$_fs_code" != 200 ]; then
    pl_set http_error "🌐 The list server answered with HTTP $_fs_code instead of the list. Nothing was changed."
    log ERROR "Unexpected HTTP status $_fs_code for $FS_NAME"
    return 1
  fi
  if [ "$_fs_size" -eq 0 ]; then
    pl_set empty_file "📭 The server sent an empty file for $FS_NAME. Nothing was changed."
    log ERROR "Downloaded file for $FS_NAME was empty"
    return 1
  fi
  if looks_html "$DLPART"; then
    pl_set html_page '🧱 The server sent a web page instead of a hosts list. Nothing was changed.'
    log ERROR "Downloaded file for $FS_NAME was an HTML page"
    return 1
  fi
  _fs_want=
  if [ -z "$_fs_enc" ] && [ -n "$_fs_cl" ]; then
    _fs_want=$_fs_cl
  elif [ -n "$_fs_enc" ] && is_num "$_fs_total" && [ -n "$_fs_fet" ] && [ "$_fs_fet" = "$_fs_et" ]; then
    _fs_want=$_fs_total
  fi
  if [ -n "$_fs_want" ] && [ "$_fs_want" != "$_fs_size" ]; then
    pl_set size_mismatch "✂️ The download was incomplete ($(fmt_mb "$_fs_size") of $(fmt_mb "$_fs_want")). Nothing was changed."
    log ERROR "Incomplete download for $FS_NAME: $_fs_size of $_fs_want bytes"
    return 1
  fi
  say "✅ Downloaded $(fmt_mb "$_fs_size")"
  if [ -z "$_fs_hc" ] || [ -z "$_fs_sd" ]; then
    head_info "$DLPART"
    [ -n "$_fs_hc" ] || _fs_hc=$HI_COUNT
    [ -n "$_fs_sd" ] || _fs_sd=$HI_DATE
  fi
  cancel_requested && return 3

  op_phase optimize
  say "🧹 Cleaning and optimizing entries…"
  rm -f "$TMPD/norm.count"
  mkdir -p "$STAGED"
  if ! normalize "$DLPART" "$TMPD/norm.count" > "$STAGED/$_fs_id.domains" 2>/dev/null; then
    rm -f "$STAGED/$_fs_id.domains"
    pl_set process_failed "❌ $FS_NAME could not be processed. Nothing was changed."
    log ERROR "Processing $FS_NAME failed"
    return 1
  fi
  _fs_n=0
  [ -f "$TMPD/norm.count" ] && read -r _fs_n < "$TMPD/norm.count"
  is_num "$_fs_n" || _fs_n=0
  rm -f "$DLPART" "$DLHDR" "$TMPD/norm.count"
  if [ "$_fs_n" -lt "$_fs_min" ]; then
    rm -f "$STAGED/$_fs_id.domains"
    pl_set too_few_entries "📉 Only $(fmt_num "$_fs_n") valid entries were found in $FS_NAME (at least $(fmt_num "$_fs_min") are required). Nothing was changed."
    log ERROR "$FS_NAME had only $_fs_n valid entries"
    return 1
  fi
  if [ "$2" = check ] && [ "${PL_FORCE:-0}" != 1 ] && src_load "$_fs_id" && sanity_off "$S_COUNT" "$_fs_n"; then
    diff_compute "$_fs_id" "$LISTSD/$_fs_id.held" || rm -f "$LISTSD/$_fs_id.held"
    rm -f "$STAGED/$_fs_id.domains"
    FS_FROM=$S_COUNT
    FS_TO=$_fs_n
    log WARN "$FS_NAME changed unusually ($(fmt_num "$S_COUNT") → $(fmt_num "$_fs_n") entries), so the new version was held back"
    return 4
  fi
  say "✅ Verified $(fmt_num "$_fs_n") unique domains"
  src_write "$STAGED/$_fs_id.info" "$_fs_et" "$_fs_sd" "$_fs_n" "$_fs_size"
  meta_save "$_fs_id" "${_fs_hc:-$_fs_n}" "$(date_epoch "$_fs_sd")" "$_fs_sd" '' "$_fs_size"
  cancel_requested && return 3
  return 0
}

diff_compute() {
  DF_ADDED=0; DF_REMOVED=0; DF_SAMPLE=
  [ -s "$STAGED/$1.domains" ] || return 1
  if [ -s "$LISTSD/$1.domains" ]; then
    awk "$AWK_DIFF" "$LISTSD/$1.domains" "$STAGED/$1.domains" > "$2.tmp" 2>/dev/null || { rm -f "$2.tmp"; return 1; }
  elif [ -s "$LISTSD/$1.domains.gz" ]; then
    gzip -dc "$LISTSD/$1.domains.gz" 2>/dev/null | awk "$AWK_DIFF" - "$STAGED/$1.domains" > "$2.tmp" 2>/dev/null || { rm -f "$2.tmp"; return 1; }
  else
    return 1
  fi
  mv -f "$2.tmp" "$2" || return 1
  diff_read "$2"
}

diff_read() {
  DF_ADDED=0; DF_REMOVED=0; DF_SAMPLE=
  [ -f "$1" ] || return 1
  while IFS= read -r _dr_l; do
    case ${_dr_l%%=*} in
      ADDED) DF_ADDED=${_dr_l#*=} ;;
      REMOVED) DF_REMOVED=${_dr_l#*=} ;;
      SAMPLE) DF_SAMPLE=${_dr_l#*=} ;;
    esac
  done < "$1"
  is_num "$DF_ADDED" || DF_ADDED=0
  is_num "$DF_REMOVED" || DF_REMOVED=0
  return 0
}

net_state() {
  R_VALID=-1; R_METERED=-1; R_NONET=0
  _ns_o=$(java_run 30 net "$@") || return 1
  for _ns_w in $_ns_o; do
    case $_ns_w in
      validated=*) R_VALID=${_ns_w#validated=} ;;
      metered=*) R_METERED=${_ns_w#metered=} ;;
      network=none) R_NONET=1 ;;
    esac
  done
  case $R_VALID in 1 | 0) ;; *) R_VALID=-1 ;; esac
  case $R_METERED in 1 | 0) ;; *) R_METERED=-1 ;; esac
  return 0
}

netguard_on() {
  [ "$MODE" = install ] && return 1
  [ "$C_LIVE" = 1 ] || return 1
  _ng_s=$(getprop ro.build.version.sdk 2>/dev/null)
  is_num "$_ng_s" && [ "$_ng_s" -le 28 ] || return 1
  fetch_ready
}

pipeline() {
  PL_KIND=$1; PL_BASE=$2; PL_CODE=; PL_MSG=; PL_REBOOT=0; PL_LIVE=0; PL_DOMAINS=0; PL_WARN=0
  PL_FORCE=0; PL_HELD=; PL_HELDTXT=; PL_EXTRA=${4:-}; PL_ADDED=0; PL_REMOVED=0; PL_SAMPLE=
  [ "$PL_EXTRA" = force ] && PL_FORCE=1
  if ! list_info "$PL_BASE" || [ "$L_KIND" != base ]; then
    pl_set invalid_list '❌ Unknown list.'
    return 1
  fi
  PL_NAME=$L_NAME
  cfg_load
  _pl_fam=$C_FAMILY; _pl_famyt=$C_FAMYT; _pl_famadd=$C_FAMADD
  if [ "$PL_KIND" = family ] || { [ -n "$PL_EXTRA" ] && { [ "$PL_KIND" = restore ] || [ "$PL_KIND" = history ]; }; }; then
    IFS=: read -r _pl_fam _pl_famyt _pl_famadd << EOF
$PL_EXTRA
EOF
    [ "$_pl_fam" = 1 ] || _pl_fam=0
    [ "$_pl_famyt" = moderate ] || _pl_famyt=strict
    _pl_famadd=$(printf '%s' "$_pl_famadd" | tr ',' ' ')
  fi
  _pl_a=$3
  [ "$_pl_fam" = 1 ] && _pl_a="$_pl_a $FAMILY_ADDONS"
  addons_clean "$_pl_a"
  PL_ADDONS=$R_ADDONS
  ensure_dirs
  pl_cleanup begin
  mkdir -p "$STAGED"
  op_phase prepare

  _pl_now=$(now)
  _pl_plan=
  _pl_items=0
  for _pl_id in $PL_BASE $PL_ADDONS; do
    _pl_mode=
    if src_ready "$_pl_id"; then
      case $PL_KIND in
        update | auto | setup) _pl_mode=check ;;
        *)
          src_load "$_pl_id"
          [ $((_pl_now - S_FETCHED)) -ge $((STALE_DAYS * 86400)) ] && _pl_mode=check
          ;;
      esac
    else
      _pl_mode=full
    fi
    [ -n "$_pl_mode" ] || continue
    _pl_plan="$_pl_plan $_pl_id:$_pl_mode"
    _pl_items=$((_pl_items + 1))
  done
  OP_ITEMS=$_pl_items
  if [ "$_pl_items" -gt 0 ] && ! dl_detect; then
    pl_set no_downloader '❌ No downloader available. StevenBlock needs curl or BusyBox wget with HTTPS support.'
    log ERROR "No downloader available (curl or BusyBox wget)"
    pl_cleanup
    return 1
  fi
  case $PL_KIND in update | auto) catalog_refresh ;; esac

  _pl_i=0
  _pl_new=0
  for _pl_e in $_pl_plan; do
    _pl_id=${_pl_e%%:*}
    _pl_i=$((_pl_i + 1))
    OP_ITEM=$_pl_i
    fetch_source "$_pl_id" "${_pl_e##*:}"
    case $? in
      0)
        _pl_new=$((_pl_new + 1))
        rm -f "$LISTSD/$_pl_id.held"
        if [ "${_pl_e##*:}" = check ] && diff_compute "$_pl_id" "$STAGED/$_pl_id.diff"; then
          PL_ADDED=$((PL_ADDED + DF_ADDED))
          PL_REMOVED=$((PL_REMOVED + DF_REMOVED))
          [ -n "$PL_SAMPLE" ] || PL_SAMPLE=$DF_SAMPLE
        fi
        ;;
      2) ;;
      3)
        pl_cancelled
        pl_cleanup
        return 1
        ;;
      4)
        PL_HELD="$PL_HELD $_pl_id"
        PL_HELDTXT="$PL_HELDTXT${PL_HELDTXT:+, }$FS_NAME ($(fmt_num "$FS_FROM") → $(fmt_num "$FS_TO") entries)"
        diff_read "$LISTSD/$_pl_id.held" && [ -z "$PL_SAMPLE" ] && PL_SAMPLE=$DF_SAMPLE
        ;;
      *)
        if [ "$_pl_id" != "$PL_BASE" ] && src_ready "$_pl_id"; then
          PL_WARN=$((PL_WARN + 1))
          rm -f "$STAGED/$_pl_id.domains" "$STAGED/$_pl_id.info" "$STAGED/$_pl_id.diff"
          log WARN "$FS_NAME couldn’t be refreshed; its previous version stays in use"
        else
          pl_cleanup
          return 1
        fi
        ;;
    esac
  done
  OP_SRC=; OP_SRCNAME=; OP_TOTAL=0
  if cancel_requested; then
    pl_cancelled
    pl_cleanup
    return 1
  fi

  cfg_load
  case $PL_KIND in
    update | auto)
      if [ "$_pl_new" = 0 ] && [ "$PL_WARN" = 0 ] && [ "$C_LIST" = "$PL_BASE" ] && [ "$C_ADDONS" = "$PL_ADDONS" ] && hosts_sane "$HOSTS"; then
        C_CHECKED=$(now)
        cfg_save
        PL_DOMAINS=$C_DOMAINS
        if [ -n "$PL_HELDTXT" ]; then
          pl_set held "⚠️ $PL_HELDTXT changed unusually since the last update, so the previous version was kept. Install it anyway only if you trust the change."
        else
          pl_set up_to_date "✅ Already up to date — nothing has changed since your last update."
          log INFO "Everything is already up to date"
        fi
        pl_cleanup
        return 0
      fi
      ;;
  esac

  op_phase install
  rm -f "$RUND/cancel"
  _pl_old_list=$C_LIST; _pl_old_addons=$C_ADDONS; _pl_old_domains=$C_DOMAINS; _pl_old_famn=$C_FAMN; _pl_old_count=$C_COUNT
  _pl_old_fam=$C_FAMILY; _pl_old_famyt=$C_FAMYT; _pl_old_famadd=$C_FAMADD
  _pl_old_setup=$C_SETUP; _pl_old_enabled=$C_ENABLED; _pl_old_updated=$C_UPDATED
  _pl_old_trial=$C_TRIAL; _pl_old_trialprev=$C_TRIALPREV; _pl_old_trialend=$C_TRIALEND
  C_LIST=$PL_BASE
  C_ADDONS=$PL_ADDONS
  C_FAMILY=$_pl_fam
  C_FAMYT=$_pl_famyt
  addons_clean "$_pl_famadd"
  C_FAMADD=$R_ADDONS
  [ "$C_FAMILY" = 1 ] || C_FAMADD=
  _pl_ng=0
  if netguard_on && net_state && [ "$R_VALID" = 1 ]; then _pl_ng=1; fi
  if ! merge_sources "$STAGED" || ! compile_into "$HOSTSD/.hosts.sbnew" 1; then
    pl_set write_failed "❌ Couldn’t build the new hosts file. Nothing was changed."
    log ERROR "Could not build the hosts file for $PL_NAME"
    pl_cleanup
    return 1
  fi
  install_hosts "$HOSTSD/.hosts.sbnew" "$CH_COUNT" backup
  case $? in
    1)
      pl_set write_failed "❌ Couldn’t write the hosts file. Your previous hosts file was restored."
      log ERROR "Could not write the hosts file for $PL_NAME"
      pl_cleanup
      return 1
      ;;
    2)
      pl_set verify_failed '❌ The new hosts file failed verification. Your previous hosts file was restored.'
      pl_cleanup
      return 1
      ;;
  esac

  for _pl_f in "$STAGED"/*.domains; do
    [ -f "$_pl_f" ] || continue
    _pl_id=${_pl_f##*/}
    _pl_id=${_pl_id%.domains}
    [ "$_pl_id" = extras ] && continue
    if [ "$_pl_ng" = 1 ] && mkdir -p "$TMPD/prev" 2>/dev/null; then
      for _pl_x in domains domains.gz info; do
        [ -f "$LISTSD/$_pl_id.$_pl_x" ] && mv -f "$LISTSD/$_pl_id.$_pl_x" "$TMPD/prev/"
      done
    fi
    rm -f "$LISTSD/$_pl_id.domains.gz"
    mv -f "$_pl_f" "$LISTSD/$_pl_id.domains"
    mv -f "$STAGED/$_pl_id.info" "$LISTSD/$_pl_id.info" 2>/dev/null
    if [ -f "$STAGED/$_pl_id.diff" ]; then
      mv -f "$STAGED/$_pl_id.diff" "$LISTSD/$_pl_id.diff"
    else
      rm -f "$LISTSD/$_pl_id.diff"
    fi
  done
  cache_pack "$PL_BASE $PL_ADDONS"
  rm -f "$CACHED/extras.domains"
  [ -f "$STAGED/extras.domains" ] && mv -f "$STAGED/extras.domains" "$CACHED/extras.domains"
  mv -f "$STAGED/merge.info" "$CACHED/merge.info"
  src_load "$PL_BASE"
  C_ENABLED=1
  C_COUNT=$S_COUNT
  C_DOMAINS=$CH_COUNT
  C_FAMN=$CH_FAM
  C_SETUP=ready
  C_CHECKED=$(now)
  if [ "$_pl_new" -gt 0 ] || [ "$C_UPDATED" = 0 ]; then C_UPDATED=$C_CHECKED; fi
  case $PL_KIND in
    trial)
      [ "$C_TRIALEND" -gt 0 ] || C_TRIALPREV=$_pl_old_list
      C_TRIAL=$PL_BASE
      _pl_m=$PL_EXTRA
      is_num "$_pl_m" && [ "$_pl_m" -ge 1 ] && [ "$_pl_m" -le "$TRIAL_MAX" ] || _pl_m=60
      C_TRIALEND=$(($(now) + _pl_m * 60))
      ;;
    revert | apply | profile | history | restore) C_TRIAL=; C_TRIALPREV=; C_TRIALEND=0 ;;
  esac
  cfg_save
  stats_commit

  op_phase finish
  PL_DOMAINS=$CH_COUNT
  _pl_n=$(fmt_num "$CH_COUNT")
  case $PL_KIND in
    update | auto) _pl_msg="✅ $PL_NAME updated — $_pl_n domains." ;;
    enable) _pl_msg="🟢 Blocking is back on with $PL_NAME — $_pl_n domains." ;;
    addons) _pl_msg="✅ Add-ons updated — $_pl_n domains." ;;
    trial) _pl_msg="🧪 Trying $PL_NAME until $(fmt_clock "$C_TRIALEND") — $_pl_n domains." ;;
    revert) _pl_msg="↩️ Back to $PL_NAME — $_pl_n domains." ;;
    profile) _pl_msg="⏰ Profile applied: $PL_NAME — $_pl_n domains." ;;
    history) _pl_msg="🕘 Your earlier setup is back: $PL_NAME — $_pl_n domains." ;;
    restore) _pl_msg="📥 Your backup is restored: $PL_NAME — $_pl_n domains." ;;
    family)
      if [ "$C_FAMILY" = 1 ]; then
        _pl_msg="👨‍👩‍👧 Family Mode is on — SafeSearch and YouTube Restricted Mode are enforced, $_pl_n domains blocked."
      else
        _pl_msg="👨‍👩‍👧 Family Mode is off — $_pl_n domains blocked."
      fi
      ;;
    *) _pl_msg="✅ $PL_NAME is ready — $_pl_n domains." ;;
  esac
  if [ "$IH_CHANGED" = 1 ]; then
    if settle_change; then
      PL_LIVE=1
      _pl_msg="$_pl_msg Active now — no reboot needed."
    else
      PL_REBOOT=1
      _pl_msg="$_pl_msg Reboot to activate it."
    fi
    _pl_code=applied
  else
    apply_now
    case $PL_KIND in
      update | auto | apply | setup | enable) _pl_msg="✅ $PL_NAME is up to date — the hosts file didn’t change." ;;
    esac
    _pl_code=unchanged
  fi
  if [ "$_pl_ng" = 1 ] && [ "$PL_LIVE" = 1 ]; then
    op_phase netcheck
    net_state recheck 12
    if [ "$R_VALID" = 0 ]; then
      cp -f "$HOSTS" "$TMPD/hosts.rejected" 2>/dev/null
      restore_backup
      flush_dns
      net_state recheck 12
      if [ "$R_VALID" != 0 ]; then
        C_LIST=$_pl_old_list; C_ADDONS=$_pl_old_addons; C_DOMAINS=$_pl_old_domains; C_FAMN=$_pl_old_famn; C_COUNT=$_pl_old_count
        C_FAMILY=$_pl_old_fam; C_FAMYT=$_pl_old_famyt; C_FAMADD=$_pl_old_famadd
        C_SETUP=$_pl_old_setup; C_ENABLED=$_pl_old_enabled; C_UPDATED=$_pl_old_updated
        C_TRIAL=$_pl_old_trial; C_TRIALPREV=$_pl_old_trialprev; C_TRIALEND=$_pl_old_trialend
        cfg_save
        sum_record "$C_DOMAINS"
        for _pl_f in "$TMPD/prev"/*; do
          [ -f "$_pl_f" ] || continue
          _pl_id=${_pl_f##*/}
          case $_pl_id in *.domains.gz) rm -f "$LISTSD/${_pl_id%.gz}" ;; esac
          mv -f "$_pl_f" "$LISTSD/$_pl_id"
        done
        rm -f "$STATF" "$UNUSEDF" "$TMPD/hosts.rejected" "$CACHED/merge.info" "$CACHED/extras.domains"
        set_description
        pl_set netguard "🧯 With the new hosts file, Android couldn’t confirm the internet connection on this network, so StevenBlock rolled it back. Your previous setup is active again."
        log WARN "Connectivity Guard: Android’s connection check failed with the new hosts file; rolled back to the previous one"
        pl_cleanup
        return 1
      fi
      if [ -s "$TMPD/hosts.rejected" ] && cat "$TMPD/hosts.rejected" > "$HOSTS" 2>/dev/null; then
        set_hosts_perm "$HOSTS"
        sum_record "$CH_COUNT"
        flush_dns
        log INFO "Connectivity Guard: the connection check fails with either hosts file, so the network is the cause and the new hosts file stays"
      fi
      rm -f "$TMPD/hosts.rejected"
    fi
  fi
  if [ "$PL_WARN" -gt 0 ]; then
    _pl_msg="$_pl_msg ⚠️ $PL_WARN $(plural "$PL_WARN" add-on add-ons) couldn’t be refreshed and kept the previous version."
  fi
  if [ -n "$PL_HELDTXT" ]; then
    _pl_msg="$_pl_msg ⚠️ $PL_HELDTXT changed unusually, so the previous version was kept."
  fi
  set_description
  pl_set "$_pl_code" "$_pl_msg"
  set -- $PL_ADDONS
  _pl_d=
  if [ "$PL_ADDED" -gt 0 ] || [ "$PL_REMOVED" -gt 0 ]; then
    _pl_d=" (+$(fmt_num "$PL_ADDED") / −$(fmt_num "$PL_REMOVED"))"
  fi
  log INFO "$PL_NAME installed with $# $(plural "$#" add-on add-ons): $_pl_n domains$_pl_d$( [ "$PL_LIVE" = 1 ] && printf ', applied live')$( [ "$PL_REBOOT" = 1 ] && printf ', reboot required')"
  pl_cleanup
  return 0
}

rebuild() {
  RB_CHANGED=0; RB_STATE=ok; RB_LIVE=0
  cfg_load
  if [ "$C_ENABLED" != 1 ]; then RB_STATE=disabled; return 0; fi
  if [ "$C_SETUP" != ready ] || ! sources_ready; then RB_STATE=nocache; return 0; fi
  if ! compile_into "$HOSTSD/.hosts.sbnew" 1; then
    rm -f "$HOSTSD/.hosts.sbnew" "$TMPD/compile.stats"
    RB_STATE=write_failed
    return 1
  fi
  install_hosts "$HOSTSD/.hosts.sbnew" "$CH_COUNT"
  case $? in
    1) RB_STATE=write_failed; return 1 ;;
    2) RB_STATE=verify_failed; return 1 ;;
  esac
  RB_CHANGED=$IH_CHANGED
  C_DOMAINS=$CH_COUNT
  C_FAMN=$CH_FAM
  cfg_save
  stats_commit
  if [ "$RB_CHANGED" = 1 ]; then
    settle_change && RB_LIVE=1
  fi
  set_description
  return 0
}

change_note() {
  if [ "$RB_CHANGED" != 1 ]; then R_NOTE=
  elif [ "$RB_LIVE" = 1 ]; then R_NOTE=' Active now.'
  else R_NOTE=' Reboot to apply.'
  fi
}

extract_domain() {
  _ed=$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')
  _ed=${_ed#"${_ed%%[! 	]*}"}
  _ed=${_ed%"${_ed##*[! 	]}"}
  _ed_w=
  case $_ed in '*.'*) _ed_w='*.'; _ed=${_ed#'*.'} ;; esac
  case $_ed in
    *://*)
      _ed=${_ed#*://}
      _ed=${_ed%%/*}
      _ed=${_ed%%\?*}
      _ed=${_ed%%#*}
      _ed=${_ed##*@}
      case $_ed in \[*) ;; *:*) _ed=${_ed%:*} ;; esac
      ;;
    */* | *\?* | *#*)
      _ed=${_ed%%/*}
      _ed=${_ed%%\?*}
      _ed=${_ed%%#*}
      ;;
  esac
  printf '%s' "$_ed_w${_ed%.}"
}

domain_problem() {
  _dp=$1
  if [ -z "$_dp" ]; then printf '✏️ Enter a domain first.'; return 0; fi
  case $_dp in
    '*.'*)
      if [ "$2" != allow ]; then
        printf "🚫 Hosts files can’t block wildcards. Enter the exact domain to block."
        return 0
      fi
      _dp=${_dp#'*.'}
      ;;
  esac
  case $_dp in
    *"$NL"* | *"$CR"*) printf "🚫 That doesn’t look like a valid domain. Example: ads.example.com"; return 0 ;;
    *' '* | *"$TAB"*) printf "🚫 Spaces aren’t allowed in a domain."; return 0 ;;
    *'*'*) printf "🚫 A wildcard only works at the start of an allow rule, like *.example.com."; return 0 ;;
    \[* | *:*) printf "🚫 Ports and IPv6 addresses aren’t allowed. Enter just the domain, like example.com."; return 0 ;;
  esac
  case $_dp in *[!0-9.]*) ;; *) printf "🚫 IP addresses aren’t allowed. Enter a domain name instead."; return 0 ;; esac
  if ! printf '%s\n' "$_dp" | awk "$AWK_VALID"; then
    printf "🚫 That doesn’t look like a valid domain. Example: ads.example.com"
  fi
  return 0
}

rules_json() {
  _rj_a='[]'
  _rj_b='[]'
  _rj_t='[]'
  [ -s "$ALLOWF" ] && _rj_a=$(awk "$AWK_JARR" "$ALLOWF")
  [ -s "$BLOCKF" ] && _rj_b=$(awk "$AWK_JARR" "$BLOCKF")
  [ -s "$TEMPF" ] && _rj_t=$(awk -v now="$(now)" "$AWK_TEMPJ" "$TEMPF")
  R_RULES="{\"allow\":$_rj_a,\"block\":$_rj_b,\"temp\":$_rj_t}"
}

rules_engine() {
  RE_ADDED_A=0; RE_ADDED_B=0; RE_INVALID=0; RE_DUP=0; RE_CONFLICT=0; RE_LIMIT=0; RE_LASTREJ=; RE_LASTREF=
  rm -f "$TMPD/rules.a.new" "$TMPD/rules.b.new"
  _re=$(awk -v mode="$1" -v allowf="${3:-$ALLOWF}" -v blockf="${4:-$BLOCKF}" -v outa="$TMPD/rules.a.new" -v outb="$TMPD/rules.b.new" -v max="$RULE_MAX" "$AWK_RULES" "$2" 2>/dev/null) || return 1
  [ -f "$TMPD/rules.a.new" ] && [ -f "$TMPD/rules.b.new" ] || return 1
  while IFS= read -r _re_l; do
    _re_v=${_re_l#*=}
    case ${_re_l%%=*} in
      ADDED_A) RE_ADDED_A=$_re_v ;;
      ADDED_B) RE_ADDED_B=$_re_v ;;
      INVALID) RE_INVALID=$_re_v ;;
      DUP) RE_DUP=$_re_v ;;
      CONFLICT) RE_CONFLICT=$_re_v ;;
      LIMIT) RE_LIMIT=$_re_v ;;
      LASTREJ) RE_LASTREJ=$_re_v ;;
      LASTREF) RE_LASTREF=$_re_v ;;
    esac
  done << EOF
$_re
EOF
  return 0
}

rules_with_temp() {
  _rw_n=$(now)
  {
    cat "$ALLOWF" 2>/dev/null
    [ -s "$TEMPF" ] && awk -F'|' -v now="$_rw_n" '$1 ~ /^[0-9]+$/ && $1 > now && $2 == "a" && $3 != "" { print $3 }' "$TEMPF"
  } > "$TMPD/rules.va" 2>/dev/null
  {
    cat "$BLOCKF" 2>/dev/null
    [ -s "$TEMPF" ] && awk -F'|' -v now="$_rw_n" '$1 ~ /^[0-9]+$/ && $1 > now && $2 == "b" && $3 != "" { print $3 }' "$TEMPF"
  } > "$TMPD/rules.vb" 2>/dev/null
}

rules_backup() {
  cp -f "$ALLOWF" "$ALLOWF.undo" 2>/dev/null
  cp -f "$BLOCKF" "$BLOCKF.undo" 2>/dev/null
  cp -f "$TEMPF" "$TEMPF.undo" 2>/dev/null
  return 0
}

rules_commit() {
  rules_backup
  if ! mv -f "$TMPD/rules.a.new" "$ALLOWF" || ! mv -f "$TMPD/rules.b.new" "$BLOCKF"; then
    rules_rollback
    return 1
  fi
  return 0
}

rules_rollback() {
  [ -f "$ALLOWF.undo" ] && mv -f "$ALLOWF.undo" "$ALLOWF"
  [ -f "$BLOCKF.undo" ] && mv -f "$BLOCKF.undo" "$BLOCKF"
  [ -f "$TEMPF.undo" ] && mv -f "$TEMPF.undo" "$TEMPF"
  rm -f "$TMPD/rules.a.new" "$TMPD/rules.b.new"
  return 0
}

rules_done() { rm -f "$ALLOWF.undo" "$BLOCKF.undo" "$TEMPF.undo" "$TMPD/rules.a.new" "$TMPD/rules.b.new" "$TMPD/rules.in" "$TMPD/rules.va" "$TMPD/rules.vb"; return 0; }

stat_fast() {
  [ -f "$STATF" ] || return 0
  awk -v k="$1" -v d="$2" -v t="$3" 'BEGIN { FS = OFS = "=" } $1 == k { $2 = $2 + d; if ($2 < 0) $2 = 0 } $1 == "TOTAL" { $2 = t } { print }' "$STATF" > "$STATF.tmp" 2>/dev/null && mv -f "$STATF.tmp" "$STATF"
  return 0
}

unused_mark() {
  [ -f "$UNUSEDF" ] || return 0
  if [ "$3" = add ]; then
    grep -qxF -e "$1 $2" "$UNUSEDF" 2>/dev/null || printf '%s %s\n' "$1" "$2" >> "$UNUSEDF"
  else
    grep -vxF -e "$1 $2" "$UNUSEDF" > "$UNUSEDF.tmp" 2>/dev/null
    mv -f "$UNUSEDF.tmp" "$UNUSEDF"
  fi
  return 0
}

allow_covers() {
  awk -v d="$1" '
$0 == d { f = 1 }
substr($0, 1, 2) == "*." { b = substr($0, 3); if (d == b || (length(d) > length(b) && substr(d, length(d) - length(b)) == "." b)) f = 1 }
END { exit f ? 0 : 1 }' "$2" 2>/dev/null
}

rebuild_fast() {
  RB_CHANGED=0; RB_STATE=ok; RB_LIVE=0
  cfg_load
  [ "$C_ENABLED" = 1 ] && [ "$C_SETUP" = ready ] && sources_ready || return 2
  hosts_sane "$HOSTS" && verify_hosts "$C_DOMAINS" "$C_FAMN" || return 2
  _rf_d=$3
  _rf_w=0
  case $_rf_d in '*.'*) _rf_w=1; _rf_d=${_rf_d#'*.'} ;; esac
  family_host "$_rf_d" && return 2
  guard_detect
  C_GUARD=$R_GUARD
  guards_build
  word_in "$_rf_d" "$R_GUARDS" && return 2
  merge_fresh "$CACHED" || return 2
  src_file "$C_LIST" || return 2
  _rf_l=$R_FILE
  _rf_x=
  [ -n "$C_ADDONS" ] && _rf_x=$CACHED/extras.domains
  rules_eff
  _rf_new=$HOSTSD/.hosts.sbnew
  _rf_n=$C_DOMAINS
  [ "$2" = del ] && unused_mark "$1" "$3" del
  case "$1:$2:$_rf_w" in
    b:add:0)
      if grep -qxF -e "0.0.0.0 $_rf_d" "$HOSTS" 2>/dev/null; then
        unused_mark b "$_rf_d" add
        return 0
      fi
      cp -f "$HOSTS" "$_rf_new" && printf '0.0.0.0 %s\n' "$_rf_d" >> "$_rf_new" || return 1
      _rf_n=$((_rf_n + 1))
      _rf_k=BLOCKED; _rf_v=1
      ;;
    b:del:0)
      grep -qxF -e "$_rf_d" "$TMPD/block.eff" 2>/dev/null && return 0
      if grep -qxF -e "$_rf_d" "$_rf_l" $_rf_x 2>/dev/null; then
        allow_covers "$_rf_d" "$TMPD/allow.eff" && return 2
        return 0
      fi
      grep -qxF -e "0.0.0.0 $_rf_d" "$HOSTS" 2>/dev/null || return 0
      grep -vxF -e "0.0.0.0 $_rf_d" "$HOSTS" > "$_rf_new" 2>/dev/null
      [ $? -le 1 ] || return 1
      _rf_n=$((_rf_n - 1))
      _rf_k=BLOCKED; _rf_v=-1
      ;;
    a:add:*)
      rm -f "$TMPD/fast.count"
      awk -v d="$_rf_d" -v w="$_rf_w" -v blockf="$TMPD/block.eff" -v cntf="$TMPD/fast.count" '
BEGIN { while ((getline l < blockf) > 0) B[l] = 1; close(blockf); n = length(d) }
NR <= 2 || $1 != "0.0.0.0" { print; next }
{
  x = $2
  hit = (x == d) || (w == 1 && length(x) > n && substr(x, length(x) - n) == "." d)
  if (hit && !(x in B)) { r++; next }
  print
}
END { print r + 0 > cntf }' "$HOSTS" > "$_rf_new" 2>/dev/null || return 1
      _rf_r=0
      [ -f "$TMPD/fast.count" ] && read -r _rf_r < "$TMPD/fast.count"
      rm -f "$TMPD/fast.count"
      is_num "$_rf_r" || return 1
      if [ "$_rf_r" = 0 ]; then
        rm -f "$_rf_new"
        unused_mark a "$3" add
        return 0
      fi
      _rf_n=$((_rf_n - _rf_r))
      _rf_k=ALLOWED; _rf_v=$_rf_r
      ;;
    a:del:0)
      allow_covers "$_rf_d" "$TMPD/allow.eff" && return 0
      grep -qxF -e "$_rf_d" "$_rf_l" $_rf_x 2>/dev/null || return 0
      grep -qxF -e "0.0.0.0 $_rf_d" "$HOSTS" 2>/dev/null && return 0
      cp -f "$HOSTS" "$_rf_new" && printf '0.0.0.0 %s\n' "$_rf_d" >> "$_rf_new" || return 1
      _rf_n=$((_rf_n + 1))
      _rf_k=ALLOWED; _rf_v=-1
      ;;
    *) return 2 ;;
  esac
  CH_FAM=$C_FAMN
  install_hosts "$_rf_new" "$_rf_n"
  case $? in
    1) RB_STATE=write_failed; return 1 ;;
    2) RB_STATE=verify_failed; return 1 ;;
  esac
  RB_CHANGED=$IH_CHANGED
  C_DOMAINS=$_rf_n
  cfg_save
  stat_fast "$_rf_k" "$_rf_v" "$_rf_n"
  if [ "$RB_CHANGED" = 1 ]; then
    settle_change && RB_LIVE=1
  fi
  set_description
  return 0
}

rules_apply() {
  rebuild_fast "$@" && return 0
  rebuild
}

timer_alive() {
  _ta=
  [ -f "$TIMERPID" ] && read -r _ta < "$TIMERPID"
  pid_match "$_ta" '_timer'
}

timer_needed() {
  [ "$C_TRIALEND" -gt 0 ] && return 0
  [ -s "$TEMPF" ] && return 0
  if [ "$C_ENABLED" != 1 ]; then
    [ "$C_PAUSE" -gt 0 ]
    return
  fi
  [ "$C_SETUP" = ready ] || return 1
  [ "$C_AUTO" -gt 0 ] && return 0
  [ -s "$SCHEDF" ] && return 0
  [ -n "$C_SCHEDACT" ] && return 0
  return 1
}

timer_kick() {
  : > "$TIMERKICK"
  _tk=
  [ -f "$TIMERSLEEP" ] && read -r _tk < "$TIMERSLEEP"
  pid_match "$_tk" 'sleep|_timer' && kill "$_tk" 2>/dev/null
  return 0
}

timer_sync() {
  [ "$MODE" = selftest ] && return 0
  if timer_needed; then
    if timer_alive; then
      timer_kick
      return 0
    fi
    spawn "$RUND/timer.out" _timer
    return
  fi
  timer_alive && timer_kick
  return 0
}

timer_stop() {
  _ts=
  [ -f "$TIMERPID" ] && read -r _ts < "$TIMERPID"
  pid_match "$_ts" '_timer' && kill "$_ts" 2>/dev/null
  rm -f "$TIMERPID" "$TIMERSLEEP" "$TIMERKICK"
  return 0
}

next_at() {
  is_num "$1" && [ "$1" -gt 0 ] || return 0
  if [ "$2" = 1 ] && { [ "$R_PNEXT" = 0 ] || [ "$1" -lt "$R_PNEXT" ]; }; then R_PNEXT=$1; fi
  if [ "$R_NEXT" = 0 ] || [ "$1" -lt "$R_NEXT" ]; then R_NEXT=$1; fi
  return 0
}

words_json() {
  R_WORDS='['
  for _wj in $1; do
    R_WORDS="$R_WORDS\"$_wj\","
  done
  R_WORDS="${R_WORDS%,}]"
}

cmd_status() {
  op_json
  cfg_load
  _st_name=$L_NAME; _st_level=$L_LEVEL; _st_ltxt=$L_LEVELTXT
  detect_manager
  applied_state
  conflicts_scan
  mount_mode
  words_json "$R_CONF"; _st_cfj=$R_WORDS
  conflicts_json; _st_cmj=$R_CONFJ
  jbool "$C_NOTIFY"; _st_nt=$JB
  jbool "$C_ENABLED"; _st_en=$JB
  _st_rb=false; [ "$R_APPLIED" = pending ] && _st_rb=true
  _st_hd=false; [ "$MGR_HTTPD" = yes ] && _st_hd=true
  _st_aa=false; [ -d /data/data/org.adaway ] && _st_aa=true
  jbool "$C_LIVE"; _st_lv=$JB
  _st_ta=false; timer_alive && _st_ta=true
  _st_sc=false; [ "$C_AUTO" -gt 0 ] && [ "$_st_ta" = true ] && _st_sc=true
  count_lines "$ALLOWF"; _st_al=$R_LINES
  count_lines "$BLOCKF"; _st_bl=$R_LINES
  stats_read
  _st_ad=
  for _st_i in $C_ADDONS; do
    list_info "$_st_i" || continue
    addon_added "$_st_i"
    jnum "$R_ADDED"
    js "$L_NAME"
    _st_fl=false
    [ "$C_FAMILY" = 1 ] && word_in "$_st_i" "$FAMILY_ADDONS" && _st_fl=true
    _st_ad="$_st_ad{\"id\":\"$_st_i\",\"name\":$JS,\"icon\":\"$L_ICON\",\"added\":$JN,\"family\":$_st_fl},"
  done
  _st_ad="[${_st_ad%,}]"
  _st_tc=0; _st_tn=0
  if [ -s "$TEMPF" ]; then
    _st_tx=$(awk -F'|' -v now="$(now)" '$1 ~ /^[0-9]+$/ && $1 > now { n++; if (!m || $1 < m) m = $1 } END { printf "%d %.0f", n, m + 0 }' "$TEMPF")
    read -r _st_tc _st_tn << EOF
$_st_tx
EOF
    is_num "$_st_tc" || _st_tc=0
    is_num "$_st_tn" || _st_tn=0
  fi
  _st_tr=null
  if [ "$C_TRIALEND" -gt 0 ]; then
    list_info "$C_TRIAL"; js "$L_NAME"; _st_t1=$JS
    list_info "$C_TRIALPREV"; js "$L_NAME"; _st_t2=$JS
    _st_tr="{\"list\":\"$C_TRIAL\",\"name\":$_st_t1,\"prev\":\"$C_TRIALPREV\",\"prevName\":$_st_t2,\"until\":$C_TRIALEND}"
  fi
  _st_rc=null
  if rec_alive; then
    rec_state
    _st_rc="{\"started\":$R_RECSTART,\"until\":$R_RECEND}"
  fi
  _st_pn='""'
  if [ -n "$C_SCHEDACT" ] && [ -s "$SCHEDF" ]; then
    _st_pid=$(awk -F'|' -v s="$C_SCHEDACT" '$1 == s { print $5; exit }' "$SCHEDF")
    prof_load "$_st_pid" && { js "$P_NAME"; _st_pn=$JS; }
  fi
  _st_ks=false; _st_am=false
  case $MGR_NAME in
    KernelSU* | SukiSU*) _st_ks=true; _st_am=true ;;
    APatch) _st_am=true ;;
  esac
  jbool "$C_KSUNOTE"; _st_kn=$JB
  jbool "$C_FAMILY"; _st_fm=$JB
  jbool "$C_WIFI"; _st_wf=$JB
  jbool "$C_CHARGE"; _st_ch=$JB
  words_json "$C_PACKS"; _st_pk=$R_WORDS
  S_SRCDATE=
  src_load "$C_LIST"
  js "$_st_name"; _st_1=$JS
  js "$_st_ltxt"; _st_2=$JS
  js "$MGR_NAME"; _st_3=$JS
  js "$MGR_VER"; _st_4=$JS
  js "$S_SRCDATE"; _st_5=$JS
  _st_hs=0
  [ -f "$HOSTS" ] && _st_hs=$(fsize "$HOSTS")
  reply true status '' "{\"version\":\"$SB_VER\",\"versionCode\":$SB_VCODE,\"manager\":$_st_3,\"managerVersion\":$_st_4,\"enabled\":$_st_en,\"list\":\"$C_LIST\",\"listName\":$_st_1,\"level\":\"$_st_level\",\"levelText\":$_st_2,\"domains\":$C_DOMAINS,\"listCount\":$C_COUNT,\"allow\":$_st_al,\"block\":$_st_bl,\"updated\":$C_UPDATED,\"checked\":$C_CHECKED,\"sourceDate\":$_st_5,\"reboot\":$_st_rb,\"applied\":\"$R_APPLIED\",\"mount\":\"$R_MOUNT\",\"setup\":\"$C_SETUP\",\"conflicts\":$_st_cfj,\"adaway\":$_st_aa,\"httpd\":$_st_hd,\"addons\":$_st_ad,\"live\":$_st_lv,\"autoupdate\":$C_AUTO,\"sched\":$_st_sc,\"timer\":$_st_ta,\"notify\":$_st_nt,\"paused\":$C_PAUSE,\"conflictModules\":$_st_cmj,\"guard\":\"$C_GUARD\",\"hostsSize\":$_st_hs,\"staleDays\":$STALE_DAYS,\"now\":$(now),\"family\":$_st_fm,\"familyYt\":\"$C_FAMYT\",\"familyLines\":$C_FAMN,\"packs\":$_st_pk,\"temp\":$_st_tc,\"tempNext\":$_st_tn,\"trial\":$_st_tr,\"recording\":$_st_rc,\"profile\":$_st_pn,\"ksu\":$_st_ks,\"ksuNote\":$_st_kn,\"action\":\"$C_ACTION\",\"actionModes\":$_st_am,\"wifiOnly\":$_st_wf,\"chargingOnly\":$_st_ch,\"catalog\":$CAT_REV,\"stats\":{\"base\":${ST_BASE:-0},\"allowed\":${ST_ALLOWED:-0},\"blocked\":${ST_BLOCKED:-0},\"guarded\":${ST_GUARDED:-0}},\"op\":$R_OP}"
}

cmd_progress() { op_json; reply true progress '' "$R_OP"; }

cmd_wait() {
  _wt=${1:-600}
  is_num "$_wt" || _wt=600
  [ "$_wt" -gt 3600 ] && _wt=3600
  _wt_e=$(($(now) + _wt))
  while :; do
    op_json
    case $R_OP in *'"running":true'*) ;; *) break ;; esac
    [ "$(now)" -ge "$_wt_e" ] && break
    nap 0.5
  done
  case $R_OP in
    *'"running":true'*) reply false timeout '⏳ The task is still running.' "$R_OP" ;;
    *'"state":"error"'* | *'"state":"interrupted"'*) reply false failed '' "$R_OP" ;;
    *) reply true finished '' "$R_OP" ;;
  esac
}

cmd_lists() {
  _cl_now=$(now)
  _cl_stale=
  meta_ids
  _cl_ids=$R_META
  for _cl_id in $_cl_ids; do
    if meta_load "$_cl_id"; then
      _cl_age=$((_cl_now - M_FETCHED))
      if [ -n "$M_ERR" ]; then
        [ "$_cl_age" -ge 900 ] && _cl_stale="$_cl_stale $_cl_id"
      elif [ "$_cl_age" -ge 21600 ] || [ "$_cl_age" -lt 0 ]; then
        _cl_stale="$_cl_stale $_cl_id"
      fi
    else
      _cl_stale="$_cl_stale $_cl_id"
    fi
  done
  _cl_ref=false
  if lock_alive "$METALOCK"; then
    _cl_ref=true
  elif [ -n "$_cl_stale" ]; then
    meta_start $_cl_stale && _cl_ref=true
  fi
  cfg_load
  device_addon
  stats_read
  LI_TLS13=0
  tls13_ok && LI_TLS13=1
  _cl_items=
  for _cl_id in $BASE_IDS; do
    _cl_busy=false
    [ "$_cl_ref" = true ] && [ -f "$METAD/$_cl_id.busy" ] && _cl_busy=true
    list_item_json "$_cl_id" "$_cl_busy"
    _cl_items="$_cl_items$R_ITEM,"
  done
  _cl_add=
  for _cl_id in $ADDON_IDS $R_CUSTOM; do
    _cl_busy=false
    [ "$_cl_ref" = true ] && [ -f "$METAD/$_cl_id.busy" ] && _cl_busy=true
    addon_item_json "$_cl_id" "$_cl_busy"
    _cl_add="$_cl_add$R_ITEM,"
  done
  _cl_pk=
  for _cl_id in $PACK_IDS; do
    cat_pack "$_cl_id" || continue
    js "$P_NAME"; _cl_p1=$JS
    js "$P_DESC"; _cl_p2=$JS
    js "$P_ICON"; _cl_p3=$JS
    _cl_po=false
    word_in "$_cl_id" "$C_PACKS" && _cl_po=true
    _cl_pk="$_cl_pk{\"id\":\"$_cl_id\",\"name\":$_cl_p1,\"desc\":$_cl_p2,\"icon\":$_cl_p3,\"count\":$P_COUNT,\"enabled\":$_cl_po},"
  done
  jbool "$C_FAMILY"; _cl_fm=$JB
  jbool "$C_ENABLED"
  reply true lists '' "{\"lists\":[${_cl_items%,}],\"addons\":[${_cl_add%,}],\"packs\":[${_cl_pk%,}],\"refreshing\":$_cl_ref,\"active\":\"$C_LIST\",\"enabled\":$JB,\"setup\":\"$C_SETUP\",\"customMax\":$CUSTOM_MAX,\"family\":$_cl_fm,\"catalog\":$CAT_REV}"
}

cmd_meta_refresh() {
  if [ -n "$1" ]; then
    if ! list_info "$1"; then reply false invalid_list '❌ Unknown list.'; return 0; fi
    _mr=$1
  else
    meta_ids
    _mr=$R_META
  fi
  if lock_alive "$METALOCK"; then
    reply true refreshing '🔄 Already refreshing list details…' '{"refreshing":true}'
    return 0
  fi
  if meta_start $_mr; then
    reply true refreshing '🔄 Refreshing list details…' '{"refreshing":true}'
  else
    reply false refresh_failed "❌ Couldn’t start refreshing list details. Please try again." '{"refreshing":false}'
  fi
}

start_job() {
  op_begin "$1" "$2"
  if spawn "$RUND/worker.out" _worker "$1" "$2" "$3" "${4:-}"; then
    return 0
  fi
  op_finish error spawn_failed "❌ Couldn’t start the background task. Please try again."
  lock_drop "$LOCKD"
  log ERROR "Could not start a background task"
  return 1
}

job_reply() {
  op_json
  reply true started "$1" "{\"op\":$R_OP}"
}

spawn_failed_reply() { reply false spawn_failed "❌ Couldn’t start the background task. Please try again."; }

cmd_apply() {
  if ! list_info "$1" || [ "$L_KIND" != base ]; then reply false invalid_list '❌ Unknown list.'; return 0; fi
  _ap_id=$1
  cfg_load
  if [ "$C_ENABLED" != 1 ]; then reply false blocker_disabled '⏻ Enable the blocker first.'; return 0; fi
  if [ "$C_LIST" = "$_ap_id" ] && [ "$C_SETUP" = ready ] && src_ready "$_ap_id"; then
    reply false already_active '⚠️ This list is already active. Use Update lists instead.'
    return 0
  fi
  list_info "$_ap_id"
  if [ "$L_TLS13" = 1 ] && ! tls13_ok; then
    reply false tls13_required "🔒 $L_NAME only accepts TLS 1.3 connections, which the downloader on this device can’t make. Pick another list."
    return 0
  fi
  job_lock || return 0
  list_info "$_ap_id"
  snap_take "Switched to $L_NAME"
  log INFO "Switching to $L_NAME"
  if start_job apply "$_ap_id" "$C_ADDONS"; then
    job_reply "⬇️ Downloading $L_NAME…"
  else
    spawn_failed_reply
  fi
}

cmd_update() {
  _up_f=
  [ "${1:-}" = force ] && _up_f=force
  cfg_load
  if [ "$C_ENABLED" != 1 ]; then reply false blocker_disabled '⏻ Enable the blocker first.'; return 0; fi
  job_lock || return 0
  _up_kind=update
  [ "$C_SETUP" = ready ] && src_ready "$C_LIST" || _up_kind=setup
  _up_name=$L_NAME
  [ -n "$_up_f" ] && log INFO "Installing list updates that were held back"
  if start_job "$_up_kind" "$C_LIST" "$C_ADDONS" "$_up_f"; then
    job_reply "🔄 Checking $_up_name for updates…"
  else
    spawn_failed_reply
  fi
}

cmd_addons() {
  case $1 in
    *[!a-z0-9,\ -]*) reply false invalid_list '❌ Unknown add-on.'; return 0 ;;
  esac
  _ad_new=
  for _ad in $(printf '%s' "$1" | tr ',' ' '); do
    if ! list_info "$_ad" || [ "$L_KIND" != addon ]; then
      reply false invalid_list '❌ Unknown add-on.'
      return 0
    fi
    word_in "$_ad" "$_ad_new" || _ad_new="$_ad_new $_ad"
  done
  _ad_new=${_ad_new# }
  cfg_load
  if [ "$C_FAMILY" = 1 ]; then
    for _ad in $FAMILY_ADDONS; do word_in "$_ad" "$_ad_new" || _ad_new="$_ad_new $_ad"; done
    _ad_new=${_ad_new# }
  fi
  if [ "$C_ENABLED" != 1 ]; then reply false blocker_disabled '⏻ Enable the blocker first.'; return 0; fi
  if [ "$C_SETUP" != ready ] || ! src_ready "$C_LIST"; then
    reply false setup_pending '⏳ Download your main list first, then add add-ons.'
    return 0
  fi
  _ad_same=1
  for _ad in $_ad_new; do word_in "$_ad" "$C_ADDONS" || _ad_same=0; done
  for _ad in $C_ADDONS; do word_in "$_ad" "$_ad_new" || _ad_same=0; done
  if [ "$_ad_same" = 1 ] && sources_ready; then
    reply false unchanged '✅ These add-ons are already active.'
    return 0
  fi
  job_lock || return 0
  snap_take 'Changed add-ons'
  set -- $_ad_new
  log INFO "Changing add-ons to: ${_ad_new:-none}"
  if start_job addons "$C_LIST" "$_ad_new"; then
    job_reply "🧩 Applying $# $(plural "$#" add-on add-ons)…"
  else
    spawn_failed_reply
  fi
}

custom_id_for() {
  if has md5sum; then
    R_CID=$(printf '%s' "$1" | md5sum 2>/dev/null | cut -c1-8)
  else
    R_CID=$(printf '%s' "$1" | cksum 2>/dev/null | awk '{ printf "%08x", $1 }')
  fi
  case $R_CID in [0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]) R_CID=c-$R_CID; return 0 ;; esac
  R_CID=
  return 1
}

cmd_source_add() {
  _sa_u=$1
  _sa_raw=${2:-}
  case $_sa_u in
    https://*) ;;
    *) reply false source_invalid '🚫 Enter a full HTTPS address, like https://example.com/hosts.txt'; return 0 ;;
  esac
  case $_sa_u in
    *[!A-Za-z0-9._~:/?\&=%+,@-]*) reply false source_invalid '🚫 That address contains characters that aren’t allowed.'; return 0 ;;
  esac
  if [ "${#_sa_u}" -gt 300 ]; then reply false source_invalid '🚫 That address is too long.'; return 0; fi
  _sa_h=${_sa_u#https://}
  _sa_h=${_sa_h%%/*}
  _sa_h=${_sa_h%%\?*}
  case $_sa_h in *@*) reply false source_invalid '🚫 Addresses with a user name aren’t allowed.'; return 0 ;; esac
  case $_sa_h in *:*) _sa_p=${_sa_h##*:}; _sa_h=${_sa_h%:*}; is_num "$_sa_p" || _sa_h= ;; esac
  _sa_h=$(printf '%s' "$_sa_h" | tr '[:upper:]' '[:lower:]')
  if [ -z "$_sa_h" ] || ! printf '%s\n' "$_sa_h" | awk "$AWK_VALID"; then
    reply false source_invalid '🚫 The address needs a real domain name. IP addresses and local hosts aren’t allowed.'
    return 0
  fi
  for _sa_i in $BASE_IDS $ADDON_IDS; do
    list_info "$_sa_i"
    if [ "$L_URL" = "$_sa_u" ]; then
      reply false source_exists "⚠️ That address is already built in as $L_NAME."
      return 0
    fi
  done
  custom_ids
  set -- $R_CUSTOM
  if [ -f "$SRCF" ] && grep -qF "|$_sa_u|" "$SRCF" 2>/dev/null; then
    reply false source_exists '⚠️ That list is already in your custom lists.'
    return 0
  fi
  if [ "$#" -ge "$CUSTOM_MAX" ]; then
    reply false source_limit "📦 You can add up to $CUSTOM_MAX custom lists. Remove one first."
    return 0
  fi
  if ! custom_id_for "$_sa_u" || custom_info "$R_CID"; then
    reply false source_invalid '❌ Couldn’t register that address. Please try a different one.'
    return 0
  fi
  _sa_n=$(printf '%s' "$_sa_raw" | tr -cd 'A-Za-z0-9 ._()+\200-\377-')
  _sa_n=${_sa_n#"${_sa_n%%[! ]*}"}
  _sa_n=${_sa_n%"${_sa_n##*[! ]}"}
  _sa_c=$(printf '%s' "$_sa_n" | tr -d '\200-\277' | wc -c)
  if [ "$((_sa_c + 0))" -gt 40 ]; then
    reply false source_invalid '🚫 That name is too long. Use up to 40 characters.'
    return 0
  fi
  [ -n "$_sa_n" ] || _sa_n=$_sa_h
  lock_take "$LOCKD" || { busy_reply; return 0; }
  if ! printf '%s|%s|%s\n' "$R_CID" "$_sa_u" "$_sa_n" >> "$SRCF"; then
    lock_drop "$LOCKD"
    reply false write_failed "❌ Couldn’t save the custom list. Please try again."
    return 0
  fi
  log INFO "Custom list added: $_sa_n ($_sa_h)"
  if [ "${3:-}" = register ]; then
    lock_drop "$LOCKD"
    reply true source_added "🔗 $_sa_n was added." "{\"id\":\"$R_CID\"}"
    return 0
  fi
  cfg_load
  if [ "$C_ENABLED" = 1 ] && [ "$C_SETUP" = ready ] && src_ready "$C_LIST"; then
    if start_job addons "$C_LIST" "$C_ADDONS $R_CID"; then
      op_json
      reply true started "⬇️ Downloading $_sa_n…" "{\"id\":\"$R_CID\",\"op\":$R_OP}"
    else
      spawn_failed_reply
    fi
    return 0
  fi
  lock_drop "$LOCKD"
  reply true source_added "🔗 $_sa_n was added. Turn it on in Add-ons once the blocker is ready." "{\"id\":\"$R_CID\"}"
}

cmd_source_del() {
  case $1 in
    c-[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]) ;;
    *) reply false invalid_list '❌ Unknown custom list.'; return 0 ;;
  esac
  if ! custom_info "$1"; then reply false invalid_list '❌ Unknown custom list.'; return 0; fi
  _sd_n=$L_NAME
  lock_wait "$LOCKD" || { busy_reply; return 0; }
  cfg_load
  _sd_note=
  if word_in "$1" "$C_ADDONS"; then
    _sd_keep=
    for _sd_i in $C_ADDONS; do [ "$_sd_i" = "$1" ] || _sd_keep="$_sd_keep $_sd_i"; done
    _sd_old=$C_ADDONS
    C_ADDONS=${_sd_keep# }
    cfg_save
    if ! rebuild; then
      cfg_load
      C_ADDONS=$_sd_old
      cfg_save
      lock_drop "$LOCKD"
      reply false "$RB_STATE" "❌ Couldn’t rebuild the hosts file, so the custom list was kept."
      return 0
    fi
    change_note
    _sd_note=$R_NOTE
  fi
  grep -v "^$1|" "$SRCF" > "$SRCF.tmp.$$" 2>/dev/null
  mv -f "$SRCF.tmp.$$" "$SRCF" 2>/dev/null
  src_drop "$1"
  rm -f "$METAD/$1" "$METAD/$1.busy"
  lock_drop "$LOCKD"
  log INFO "Custom list removed: $_sd_n"
  reply true source_removed "🗑️ Removed $_sd_n.$_sd_note"
}

cmd_cancel() {
  op_reconcile
  op_load
  if [ "$OP_STATE" != running ]; then
    reply false not_running 'ℹ️ There is nothing to cancel.'
    return 0
  fi
  case $OP_PHASE in
    prepare | check | download | verify | optimize)
      : > "$RUND/cancel"
      _cc=
      [ -f "$RUND/dl.pid" ] && read -r _cc < "$RUND/dl.pid"
      pid_match "$_cc" 'sbfetch|curl|wget|sb-peek' && kill_tree "$_cc"
      log INFO "Cancel requested"
      reply true cancelling '✖️ Cancelling…'
      ;;
    *)
      reply false too_late "⏳ Almost done — the new hosts file is being installed and can’t be cancelled now."
      ;;
  esac
}

cmd_rules() { rules_json; reply true rules '' "$R_RULES"; }

rule_names() {
  case $1 in
    allow) RF=$ALLOWF; RF_KEY=a; RF_NAME=Allow; RF_OTHERNAME=Block ;;
    block) RF=$BLOCKF; RF_KEY=b; RF_NAME=Block; RF_OTHERNAME=Allow ;;
    *) return 1 ;;
  esac
  return 0
}

dur_text() {
  if [ "$1" -ge 1440 ] && [ $(($1 % 1440)) = 0 ]; then
    printf '%s %s' "$(($1 / 1440))" "$(plural "$(($1 / 1440))" day days)"
  elif [ "$1" -ge 60 ] && [ $(($1 % 60)) = 0 ]; then
    printf '%s %s' "$(($1 / 60))" "$(plural "$(($1 / 60))" hour hours)"
  else
    printf '%s %s' "$1" "$(plural "$1" minute minutes)"
  fi
}

rule_reject() {
  case $RE_LASTREJ in
    exists) reply false rule_exists "⚠️ $1 is already in your $RF_NAME list." ;;
    covered) reply false rule_exists "⚠️ $1 is already allowed by your rule $RE_LASTREF." ;;
    conflict) reply false rule_conflict "⚠️ Already in $RF_OTHERNAME list. Remove $1 there first." ;;
    covers) reply false rule_conflict "⚠️ $1 would also allow $RE_LASTREF, which is in your Block list. Remove it there first." ;;
    blocked_by_wildcard) reply false rule_conflict "⚠️ $1 is covered by your allow rule $RE_LASTREF. Remove that rule first." ;;
    limit) reply false rule_limit "📦 You’ve reached the limit of $(fmt_num "$RULE_MAX") rules for this list. Remove some first." ;;
    *) reply false rule_invalid "🚫 That doesn’t look like a valid domain. Example: ads.example.com" ;;
  esac
}

rule_message() {
  if [ "$1" = allow ]; then _rm_e='✅'; _rm_v=allowed; else _rm_e='⛔'; _rm_v=blocked; fi
  case $RB_STATE in
    disabled) R_MSG="$_rm_e $2 saved to your $RF_NAME list. It applies when you enable the blocker." ;;
    nocache) R_MSG="$_rm_e $2 saved to your $RF_NAME list. It applies once your list is downloaded." ;;
    *)
      change_note
      if [ "$RB_CHANGED" = 1 ]; then
        R_MSG="$_rm_e $2 $_rm_v${3:+ $3}.$R_NOTE"
      elif [ "$1" = allow ]; then
        R_MSG="$_rm_e $2 allowed${3:+ $3}. It isn’t on your current lists, so nothing changes right now."
      else
        R_MSG="$_rm_e $2 blocked${3:+ $3}. Your current lists already block it."
      fi
      ;;
  esac
}

cmd_rule_add() {
  if ! rule_names "$1"; then reply false invalid_type '❌ Unknown rule type.'; return 0; fi
  _ra=$(extract_domain "$2")
  _ra_p=$(domain_problem "$_ra" "$1")
  if [ -n "$_ra_p" ]; then reply false rule_invalid "$_ra_p"; return 0; fi
  _ra_m=${3:-}
  if [ -n "$_ra_m" ] && { ! is_num "$_ra_m" || [ "$_ra_m" -lt 1 ] || [ "$_ra_m" -gt 10080 ]; }; then
    reply false invalid_value '❌ Choose a duration between 1 minute and 7 days.'
    return 0
  fi
  lock_wait "$LOCKD" || { busy_reply; return 0; }
  cfg_load
  rules_with_temp
  _ra_u=0
  if [ -n "$_ra_m" ]; then
    _ra_u=$(($(now) + _ra_m * 60))
    if awk -F'|' -v k="$RF_KEY" -v d="$_ra" -v now="$(now)" '$1 > now && $2 == k && $3 == d { f = 1 } END { exit !f }' "$TEMPF" 2>/dev/null; then
      snap_take "Changed the timer of $_ra"
      rules_backup
      awk -F'|' -v k="$RF_KEY" -v d="$_ra" -v u="$_ra_u" 'BEGIN { OFS = "|" } $2 == k && $3 == d { $1 = u } { print }' "$TEMPF" > "$TEMPF.tmp" 2>/dev/null && mv -f "$TEMPF.tmp" "$TEMPF"
      rules_done
      lock_drop "$LOCKD"
      timer_sync
      rules_json
      reply true rule_added "⏳ $_ra now stays ${1}ed until $(fmt_clock "$_ra_u")." "{\"rules\":$R_RULES,\"changed\":false,\"live\":false,\"until\":$_ra_u}"
      return 0
    fi
    count_lines "$TEMPF"
    if [ "$R_LINES" -ge "$TEMP_MAX" ]; then
      rules_done
      lock_drop "$LOCKD"
      reply false rule_limit "📦 You have $(fmt_num "$TEMP_MAX") timed rules. Remove some first."
      return 0
    fi
  fi
  printf '%s\t%s\n' "$RF_KEY" "$_ra" > "$TMPD/rules.in"
  if ! rules_engine merge "$TMPD/rules.in" "$TMPD/rules.va" "$TMPD/rules.vb"; then
    rules_done
    lock_drop "$LOCKD"
    reply false write_failed "❌ Couldn’t save the rule. Please try again."
    return 0
  fi
  if [ "$((RE_ADDED_A + RE_ADDED_B))" != 1 ]; then
    rules_done
    lock_drop "$LOCKD"
    rule_reject "$_ra"
    return 0
  fi
  if [ -n "$_ra_m" ]; then
    snap_take "Added $_ra to your $RF_NAME list for $(dur_text "$_ra_m")"
    rules_backup
    if ! printf '%s|%s|%s\n' "$_ra_u" "$RF_KEY" "$_ra" >> "$TEMPF"; then
      rules_rollback
      rules_done
      lock_drop "$LOCKD"
      reply false write_failed "❌ Couldn’t save the rule. Please try again."
      return 0
    fi
  else
    if ! rules_engine merge "$TMPD/rules.in"; then
      rules_done
      lock_drop "$LOCKD"
      reply false write_failed "❌ Couldn’t save the rule. Please try again."
      return 0
    fi
    snap_take "Added $_ra to your $RF_NAME list"
    if ! rules_commit; then
      rules_done
      lock_drop "$LOCKD"
      reply false write_failed "❌ Couldn’t save the rule. Please try again."
      return 0
    fi
  fi
  if ! rules_apply "$RF_KEY" add "$_ra"; then
    rules_rollback
    rebuild
    lock_drop "$LOCKD"
    log ERROR "Rebuilding the hosts file failed after adding $_ra; the rule was rolled back"
    reply false "$RB_STATE" "❌ Couldn’t rebuild the hosts file, so the rule was not added. Your previous hosts file is in place."
    return 0
  fi
  rules_done
  lock_drop "$LOCKD"
  _ra_w=
  if [ -n "$_ra_m" ]; then
    _ra_w="until $(fmt_clock "$_ra_u")"
    timer_sync
    log INFO "$RF_NAME rule added for $(dur_text "$_ra_m"): $_ra"
  else
    log INFO "$RF_NAME rule added: $_ra"
  fi
  rule_message "$1" "$_ra" "$_ra_w"
  rules_json
  jbool "$RB_CHANGED"; _ra_c=$JB
  jbool "$RB_LIVE"
  reply true rule_added "$R_MSG" "{\"rules\":$R_RULES,\"changed\":$_ra_c,\"live\":$JB,\"until\":$_ra_u}"
}

cmd_rule_del() {
  if ! rule_names "$1"; then reply false invalid_type '❌ Unknown rule type.'; return 0; fi
  _rd=$(extract_domain "$2")
  case $_rd in
    '' | *[!a-z0-9._*-]*) _rd= ;;
  esac
  _rd_t=0
  if [ -n "$_rd" ] && ! grep -qxF -e "$_rd" "$RF" 2>/dev/null; then
    awk -F'|' -v k="$RF_KEY" -v d="$_rd" '$2 == k && $3 == d { f = 1 } END { exit !f }' "$TEMPF" 2>/dev/null && _rd_t=1
    [ "$_rd_t" = 1 ] || _rd=
  fi
  if [ -z "$_rd" ]; then
    reply false rule_missing "⚠️ That domain isn’t in your $RF_NAME list."
    return 0
  fi
  lock_wait "$LOCKD" || { busy_reply; return 0; }
  cfg_load
  snap_take "Removed $_rd from your $RF_NAME list"
  rules_backup
  if [ "$_rd_t" = 1 ]; then
    awk -F'|' -v k="$RF_KEY" -v d="$_rd" '!($2 == k && $3 == d)' "$TEMPF" > "$TEMPF.tmp" 2>/dev/null && mv -f "$TEMPF.tmp" "$TEMPF"
  else
    grep -vxF -e "$_rd" "$RF" > "$RF.tmp" 2>/dev/null
    if [ $? -gt 1 ] || ! mv -f "$RF.tmp" "$RF"; then
      rm -f "$RF.tmp"
      rules_done
      lock_drop "$LOCKD"
      reply false write_failed "❌ Couldn’t remove the rule. Please try again."
      return 0
    fi
  fi
  if ! rules_apply "$RF_KEY" del "$_rd"; then
    rules_rollback
    rebuild
    lock_drop "$LOCKD"
    log ERROR "Rebuilding the hosts file failed after removing $_rd; the rule was restored"
    reply false "$RB_STATE" "❌ Couldn’t rebuild the hosts file, so the rule was kept. Your previous hosts file is in place."
    return 0
  fi
  rules_done
  lock_drop "$LOCKD"
  [ "$_rd_t" = 1 ] && timer_sync
  log INFO "$RF_NAME rule removed: $_rd"
  change_note
  rules_json
  jbool "$RB_CHANGED"; _rd_c=$JB
  jbool "$RB_LIVE"
  reply true rule_removed "🗑️ Removed $_rd from your $RF_NAME list.$R_NOTE" "{\"rules\":$R_RULES,\"changed\":$_rd_c,\"live\":$JB}"
}

cmd_rules_import() {
  _ri_mode=merge
  [ "${3:-}" = replace ] && _ri_mode=replace
  if [ -z "$1$2" ] && [ "$_ri_mode" != replace ]; then
    reply false import_empty '✏️ There is nothing to import.'
    return 0
  fi
  lock_wait "$LOCKD" || { busy_reply; return 0; }
  {
    printf '%s' "$1" | tr ', ' '\n\n' | awk 'NF { print "a\t" $1 }'
    printf '%s' "$2" | tr ', ' '\n\n' | awk 'NF { print "b\t" $1 }'
  } > "$TMPD/rules.in" 2>/dev/null
  if ! rules_engine "$_ri_mode" "$TMPD/rules.in"; then
    rules_done
    lock_drop "$LOCKD"
    reply false write_failed "❌ Couldn’t import the rules. Nothing was changed."
    return 0
  fi
  _ri_add=$((RE_ADDED_A + RE_ADDED_B))
  _ri_skip=$((RE_INVALID + RE_DUP + RE_CONFLICT + RE_LIMIT))
  _ri_d="\"added\":$_ri_add,\"addedAllow\":$RE_ADDED_A,\"addedBlock\":$RE_ADDED_B,\"invalid\":$RE_INVALID,\"duplicate\":$RE_DUP,\"conflict\":$RE_CONFLICT,\"limit\":$RE_LIMIT"
  if [ "$_ri_add" = 0 ] && [ "$_ri_mode" != replace ]; then
    rules_done
    lock_drop "$LOCKD"
    rules_json
    reply false import_nothing "ℹ️ Nothing new to import — $_ri_skip $(plural "$_ri_skip" entry entries) skipped." "{$_ri_d,\"rules\":$R_RULES}"
    return 0
  fi
  cfg_load
  if [ "$_ri_mode" = replace ]; then snap_take 'Replaced all rules'; else snap_take "Imported $_ri_add $(plural "$_ri_add" rule rules)"; fi
  if ! rules_commit; then
    rules_done
    lock_drop "$LOCKD"
    reply false write_failed "❌ Couldn’t import the rules. Nothing was changed."
    return 0
  fi
  if ! rebuild; then
    rules_rollback
    lock_drop "$LOCKD"
    log ERROR "Rebuilding the hosts file failed after importing rules; the import was rolled back"
    reply false "$RB_STATE" "❌ Couldn’t rebuild the hosts file, so nothing was imported. Your previous hosts file is in place."
    return 0
  fi
  rules_done
  lock_drop "$LOCKD"
  change_note
  if [ "$_ri_mode" = replace ]; then
    _ri_m="📥 Rules replaced — $_ri_add $(plural "$_ri_add" rule rules) imported."
  else
    _ri_m="📥 Imported $_ri_add $(plural "$_ri_add" rule rules)."
  fi
  [ "$_ri_skip" -gt 0 ] && _ri_m="$_ri_m $_ri_skip skipped."
  log INFO "Rules imported ($_ri_mode): $RE_ADDED_A allow, $RE_ADDED_B block, $_ri_skip skipped"
  rules_json
  jbool "$RB_CHANGED"; _ri_c=$JB
  jbool "$RB_LIVE"
  reply true rules_imported "$_ri_m$R_NOTE" "{$_ri_d,\"rules\":$R_RULES,\"changed\":$_ri_c,\"live\":$JB}"
}

cmd_rules_prune() {
  case ${1:-} in
    allow) _rp_k=a; _rp_f=$ALLOWF; _rp_n=allow ;;
    block) _rp_k=b; _rp_f=$BLOCKF; _rp_n=block ;;
    *) reply false invalid_type '❌ Unknown rule type.'; return 0 ;;
  esac
  [ -s "$UNUSEDF" ] || { reply false nothing_to_prune 'ℹ️ There are no unused rules right now.'; return 0; }
  lock_wait "$LOCKD" || { busy_reply; return 0; }
  awk -v k="$_rp_k" '$1 == k && NF == 2 { print $2 }' "$UNUSEDF" > "$TMPD/prune.list" 2>/dev/null
  grep -vxFf "$TMPD/prune.list" "$_rp_f" > "$_rp_f.prune" 2>/dev/null
  _rp_old=$(grep -c . "$_rp_f" 2>/dev/null)
  _rp_new=$(grep -c . "$_rp_f.prune" 2>/dev/null)
  is_num "$_rp_old" || _rp_old=0
  is_num "$_rp_new" || _rp_new=0
  _rp_x=$((_rp_old - _rp_new))
  if [ ! -s "$TMPD/prune.list" ] || [ "$_rp_x" -le 0 ]; then
    rm -f "$TMPD/prune.list" "$_rp_f.prune"
    lock_drop "$LOCKD"
    reply false nothing_to_prune 'ℹ️ There are no unused rules right now.'
    return 0
  fi
  cfg_load
  snap_take "Removed $_rp_x unused $_rp_n $(plural "$_rp_x" rule rules)"
  rules_backup
  mv -f "$_rp_f.prune" "$_rp_f"
  rm -f "$TMPD/prune.list"
  if ! rebuild; then
    rules_rollback
    lock_drop "$LOCKD"
    reply false "$RB_STATE" "❌ Couldn’t rebuild the hosts file, so your rules were kept."
    return 0
  fi
  rules_done
  lock_drop "$LOCKD"
  log INFO "Removed $_rp_x unused $_rp_n rules"
  change_note
  rules_json
  reply true rules_pruned "🧹 Removed $_rp_x unused $_rp_n $(plural "$_rp_x" rule rules).$R_NOTE" "{\"rules\":$R_RULES,\"removed\":$_rp_x}"
}

pack_cover() {
  R_PACKNAME=
  for _pc_p in $C_PACKS; do
    cat_pack "$_pc_p" || continue
    if printf '%s\n' "$P_RULES" | tr ' ' '\n' | allow_covers "$1" -; then
      R_PACKNAME=$P_NAME
      return 0
    fi
  done
  return 1
}

cmd_lookup() {
  _lk=$(extract_domain "$1")
  case $_lk in '*.'*) _lk=${_lk#'*.'} ;; esac
  if [ -z "$_lk" ]; then reply false lookup_invalid '✏️ Enter a domain or a keyword first.'; return 0; fi
  cfg_load
  applied_state
  jbool "$C_ENABLED"; _lk_en=$JB
  _lk_p=$(domain_problem "$_lk" block)
  if [ -n "$_lk_p" ]; then
    case $_lk in
      *[!a-z0-9-]* | ?? | ?) reply false lookup_invalid "$_lk_p"; return 0 ;;
    esac
    _lk_n=0
    _lk_m='[]'
    if [ "$C_ENABLED" = 1 ] && [ -f "$HOSTS" ]; then
      _lk_o=$(grep -F -e "$_lk" "$HOSTS" 2>/dev/null | awk '$1 == "0.0.0.0" { n++; if (n <= 40) print $2 } END { print n + 0 }')
      _lk_n=${_lk_o##*"$NL"}
      is_num "$_lk_n" || _lk_n=0
      [ "$_lk_n" -gt 0 ] && _lk_m=$(printf '%s\n' "$_lk_o" | awk -v n="$_lk_n" 'NR <= 40 && NR <= n' | awk "$AWK_JARR")
    fi
    if [ "$_lk_n" = 0 ]; then
      _lk_msg="🔍 No blocked domain contains “$_lk”."
    else
      _lk_msg="🔍 $(fmt_num "$_lk_n") blocked $(plural "$_lk_n" 'domain contains' 'domains contain') “$_lk”."
    fi
    reply true lookup "$_lk_msg" "{\"type\":\"keyword\",\"query\":\"$_lk\",\"matchCount\":$_lk_n,\"matches\":$_lk_m,\"enabled\":$_lk_en,\"applied\":\"$R_APPLIED\"}"
    return 0
  fi
  _lk_rule=
  _lk_ref=
  _lk_until=0
  if grep -qxF -e "$_lk" "$ALLOWF" 2>/dev/null; then
    _lk_rule=allow
    _lk_ref=$_lk
  else
    _lk_s=$_lk
    while :; do
      if grep -qxF -e "*.$_lk_s" "$ALLOWF" 2>/dev/null; then
        _lk_rule=allow
        _lk_ref="*.$_lk_s"
        break
      fi
      case $_lk_s in *.*) _lk_s=${_lk_s#*.} ;; *) break ;; esac
    done
  fi
  if [ -z "$_lk_rule" ] && grep -qxF -e "$_lk" "$BLOCKF" 2>/dev/null; then
    _lk_rule=block
    _lk_ref=$_lk
  fi
  if [ -z "$_lk_rule" ] && [ -s "$TEMPF" ]; then
    _lk_tt=$(awk -F'|' -v now="$(now)" -v d="$_lk" '
$1 ~ /^[0-9]+$/ && $1 > now {
  if ($3 == d) { print $2, $1, $3; exit }
  if ($2 == "a" && substr($3, 1, 2) == "*.") { b = substr($3, 3); if (d == b || (length(d) > length(b) && substr(d, length(d) - length(b)) == "." b)) { print $2, $1, $3; exit } }
}' "$TEMPF")
    if [ -n "$_lk_tt" ]; then
      read -r _lk_tk _lk_until _lk_ref << EOF
$_lk_tt
EOF
      case $_lk_tk in a) _lk_rule=allow ;; *) _lk_rule=block ;; esac
      is_num "$_lk_until" || _lk_until=0
    fi
  fi
  _lk_pack=
  [ -z "$_lk_rule" ] && pack_cover "$_lk" && _lk_pack=$R_PACKNAME
  _lk_fam=false
  family_host "$_lk" && _lk_fam=true
  _lk_src=
  _lk_names=
  _lk_rep=
  for _lk_i in $C_LIST $C_ADDONS; do
    src_file "$_lk_i" || continue
    grep -qxF -e "$_lk" "$R_FILE" 2>/dev/null || continue
    list_info "$_lk_i"
    js "$L_NAME"
    _lk_src="$_lk_src$JS,"
    _lk_names="$_lk_names${_lk_names:+, }$L_NAME"
    [ -z "$_lk_rep" ] && [ -n "$L_REPO" ] && _lk_rep=$_lk_i
  done
  _lk_src="[${_lk_src%,}]"
  _lk_in=false
  [ "$C_ENABLED" = 1 ] && grep -qxF -e "0.0.0.0 $_lk" "$HOSTS" 2>/dev/null && _lk_in=true
  _lk_n=0
  _lk_m='[]'
  if [ "$C_ENABLED" = 1 ] && [ -f "$HOSTS" ]; then
    _lk_o=$(grep -F -e ".$_lk" "$HOSTS" 2>/dev/null | awk -v s=".$_lk" '$1 == "0.0.0.0" && length($2) > length(s) && substr($2, length($2) - length(s) + 1) == s { n++; if (n <= 8) print $2 } END { print n + 0 }')
    _lk_n=${_lk_o##*"$NL"}
    is_num "$_lk_n" || _lk_n=0
    [ "$_lk_n" -gt 0 ] && _lk_m=$(printf '%s\n' "$_lk_o" | awk -v n="$_lk_n" 'NR <= 8 && NR <= n' | awk "$AWK_JARR")
  fi
  _lk_t=
  [ "$_lk_until" -gt 0 ] && _lk_t=" until $(fmt_clock "$_lk_until")"
  if [ "$C_ENABLED" != 1 ]; then
    _lk_st=disabled
    _lk_msg="🔴 The blocker is off, so $_lk isn’t blocked right now."
  elif [ "$_lk_fam" = true ] && [ "$_lk_rule" != block ]; then
    _lk_st=family
    _lk_msg="👨‍👩‍👧 Family Mode sends $_lk to its SafeSearch or Restricted Mode server."
  elif [ "$_lk_in" = true ]; then
    _lk_st=blocked
    if [ "$_lk_rule" = block ] && [ -n "$_lk_t" ]; then
      _lk_msg="⏳ $_lk is blocked$_lk_t by your timed Block rule."
    elif [ "$_lk_rule" = block ]; then
      _lk_msg="⛔ $_lk is blocked by your Block rule."
    else
      _lk_msg="⛔ $_lk is blocked by ${_lk_names:-your lists}."
    fi
  elif [ "$_lk_rule" = allow ]; then
    _lk_st=allowed
    if [ -n "$_lk_names" ]; then
      _lk_msg="✅ $_lk is allowed$_lk_t by your rule $_lk_ref. Without it, $_lk_names would block it."
    else
      _lk_msg="✅ $_lk is allowed$_lk_t by your rule $_lk_ref."
    fi
  elif [ -n "$_lk_pack" ] && [ -n "$_lk_names" ]; then
    _lk_st=allowed
    _lk_msg="🩹 $_lk is on $_lk_names, but your $_lk_pack fix pack lets it through."
  elif [ -n "$_lk_names" ]; then
    _lk_st=protected
    if [ -n "$C_GUARD" ] && [ "$_lk" = "$C_GUARD" ]; then
      _lk_msg="🛡️ $_lk is on $_lk_names, but it’s your Private DNS provider, so StevenBlock keeps it reachable."
    elif word_in "$_lk" "$CRIT_DOMAINS $OEM_CHECKS"; then
      _lk_msg="🛡️ $_lk is on $_lk_names, but Android needs it, so StevenBlock keeps it reachable."
    else
      _lk_msg="🛡️ $_lk is on $_lk_names, but it’s needed to download your lists or to check the connection, so it stays reachable."
    fi
  else
    _lk_st=clear
    _lk_msg="✅ $_lk isn’t blocked."
  fi
  [ "$_lk_st" = blocked ] && [ "$_lk_rule" != block ] || _lk_rep=
  _lk_r=$_lk_ref
  case $_lk_r in *[!a-z0-9.*_-]*) _lk_r= ;; esac
  reply true lookup "$_lk_msg" "{\"type\":\"domain\",\"query\":\"$_lk\",\"domain\":\"$_lk\",\"status\":\"$_lk_st\",\"rule\":\"$_lk_rule\",\"ref\":\"$_lk_r\",\"until\":$_lk_until,\"sources\":$_lk_src,\"report\":\"$_lk_rep\",\"subCount\":$_lk_n,\"subs\":$_lk_m,\"enabled\":$_lk_en,\"applied\":\"$R_APPLIED\"}"
}

blocker_off() {
  BO_LIVE=0
  if ! compile_into "$HOSTSD/.hosts.sbnew" 0; then
    rm -f "$HOSTSD/.hosts.sbnew"
    return 1
  fi
  install_hosts "$HOSTSD/.hosts.sbnew" 0 || return 2
  C_ENABLED=0
  cfg_save
  if [ "$IH_CHANGED" = 1 ]; then
    settle_change && BO_LIVE=1
  else
    apply_now && BO_LIVE=1
  fi
  set_description
  return 0
}

blocker_on() {
  BO_LIVE=0
  if ! compile_into "$HOSTSD/.hosts.sbnew" 1; then
    rm -f "$HOSTSD/.hosts.sbnew"
    return 1
  fi
  install_hosts "$HOSTSD/.hosts.sbnew" "$CH_COUNT" || return 2
  C_ENABLED=1
  C_PAUSE=0
  C_DOMAINS=$CH_COUNT
  C_FAMN=$CH_FAM
  cfg_save
  stats_commit
  if [ "$IH_CHANGED" = 1 ]; then
    settle_change && BO_LIVE=1
  else
    apply_now && BO_LIVE=1
  fi
  set_description
  return 0
}

cmd_disable() {
  cfg_load
  if [ "$C_ENABLED" != 1 ]; then
    if [ "$C_PAUSE" -gt 0 ]; then
      lock_wait "$LOCKD" || { busy_reply; return 0; }
      cfg_load
      C_PAUSE=0
      cfg_save
      set_description
      lock_drop "$LOCKD"
      timer_sync
      log INFO "The pause was turned into a full stop; blocking stays off"
      reply true disabled '🔴 Blocking stays off until you turn it back on. Your lists and rules are kept.' '{"live":true}'
      return 0
    fi
    reply false already_disabled '🔴 The blocker is already disabled.'
    return 0
  fi
  lock_wait "$LOCKD" || { busy_reply; return 0; }
  cfg_load
  C_PAUSE=0
  blocker_off
  case $? in
    1)
      lock_drop "$LOCKD"
      reply false write_failed "❌ Couldn’t write the hosts file. Nothing was changed."
      return 0
      ;;
    2)
      lock_drop "$LOCKD"
      reply false write_failed "❌ Couldn’t write the hosts file. Your previous hosts file was restored."
      return 0
      ;;
  esac
  lock_drop "$LOCKD"
  timer_sync
  log INFO "Blocker disabled; lists and rules are kept"
  if [ "$BO_LIVE" = 1 ]; then
    reply true disabled '🔴 Blocker disabled. Blocking is off now — your lists and rules are kept.' '{"live":true}'
  else
    reply true disabled '🔴 Blocker disabled. Reboot to stop blocking. Your lists and rules are kept.' '{"live":false}'
  fi
}

cmd_enable() {
  cfg_load
  if [ "$C_ENABLED" = 1 ]; then reply false already_enabled '🟢 The blocker is already enabled.'; return 0; fi
  lock_wait "$LOCKD" || { busy_reply; return 0; }
  cfg_load
  if [ "$C_ENABLED" = 1 ]; then
    lock_drop "$LOCKD"
    reply false already_enabled '🟢 The blocker is already enabled.'
    return 0
  fi
  _en_name=$L_NAME
  if [ "$C_SETUP" = ready ] && sources_ready; then
    blocker_on
    case $? in
      1)
        lock_drop "$LOCKD"
        reply false write_failed "❌ Couldn’t build the hosts file. Nothing was changed."
        return 0
        ;;
      2)
        lock_drop "$LOCKD"
        reply false write_failed "❌ Couldn’t write the hosts file. Your previous hosts file was restored."
        return 0
        ;;
    esac
    lock_drop "$LOCKD"
    cfg_load
    timer_sync
    log INFO "Blocker enabled with $_en_name ($(fmt_num "$CH_COUNT") domains)"
    if [ "$BO_LIVE" = 1 ]; then
      reply true enabled "🟢 Blocker enabled — $(fmt_num "$CH_COUNT") domains. Active now." '{"live":true}'
    else
      reply true enabled "🟢 Blocker enabled — $(fmt_num "$CH_COUNT") domains. Reboot to apply." '{"live":false}'
    fi
    return 0
  fi
  log INFO "Blocker enable requested; a cached list is missing, downloading it again"
  if start_job enable "$C_LIST" "$C_ADDONS"; then
    job_reply "⬇️ Downloading $_en_name to turn blocking back on…"
  else
    spawn_failed_reply
  fi
}

cmd_pause() {
  _pz=${1:-}
  case $_pz in
    [0-9]:[0-5][0-9] | [01][0-9]:[0-5][0-9] | 2[0-3]:[0-5][0-9])
      local_now
      _pz_h=${_pz%%:*}
      _pz_m=${_pz#*:}
      _pz=$(( ${_pz_h#0} * 60 + ${_pz_m#0} - R_SOD / 60 ))
      [ "$_pz" -le 0 ] && _pz=$((_pz + 1440))
      ;;
  esac
  if ! is_num "$_pz" || [ "$_pz" -lt 1 ] || [ "$_pz" -gt "$PAUSE_MAX" ]; then
    reply false invalid_value "❌ Choose a pause between 1 and $(fmt_num "$PAUSE_MAX") minutes."
    return 0
  fi
  cfg_load
  if [ "$C_ENABLED" != 1 ]; then reply false already_disabled '🔴 The blocker is already off.'; return 0; fi
  if [ "$C_SETUP" != ready ] || ! sources_ready; then
    reply false setup_pending '⏳ Download your main list first.'
    return 0
  fi
  if [ "$C_LIVE" != 1 ] || ! hosts_live; then
    reply false pause_unavailable '⏸️ Pausing needs live apply, and right now changes on this device only take effect after a reboot. Turn blocking off instead.'
    return 0
  fi
  lock_wait "$LOCKD" || { busy_reply; return 0; }
  cfg_load
  if [ "$C_ENABLED" != 1 ]; then
    lock_drop "$LOCKD"
    reply false already_disabled '🔴 The blocker is already off.'
    return 0
  fi
  C_PAUSE=$(($(now) + _pz * 60))
  blocker_off
  case $? in
    0) ;;
    2)
      lock_drop "$LOCKD"
      reply false write_failed "❌ Couldn’t pause blocking. Your previous hosts file was restored."
      return 0
      ;;
    *)
      lock_drop "$LOCKD"
      reply false write_failed "❌ Couldn’t pause blocking. Nothing was changed."
      return 0
      ;;
  esac
  if ! timer_sync; then
    blocker_on
    lock_drop "$LOCKD"
    log ERROR "The pause timer couldn’t be started, so blocking was turned back on"
    reply false spawn_failed '❌ The pause timer couldn’t be started, so blocking stays on. Please try again.'
    return 0
  fi
  lock_drop "$LOCKD"
  _pz_c=$(fmt_clock "$C_PAUSE")
  _pz_m=$(dur_text "$_pz")
  log INFO "Blocking paused for $_pz_m"
  jbool "$BO_LIVE"
  if [ "$BO_LIVE" = 1 ]; then
    reply true paused "⏸️ Blocking is paused for $_pz_m${_pz_c:+ and turns back on at $_pz_c}." "{\"paused\":$C_PAUSE,\"live\":$JB}"
  else
    reply true paused "⏸️ Blocking is paused for $_pz_m, but this device needs a reboot before the pause takes effect." "{\"paused\":$C_PAUSE,\"live\":$JB}"
  fi
}

cmd_resume() {
  cfg_load
  if [ "$C_ENABLED" = 1 ] || [ "$C_PAUSE" -le 0 ]; then
    reply false not_paused 'ℹ️ Blocking isn’t paused.'
    return 0
  fi
  cmd_enable
}

resume_now() {
  lock_wait "$LOCKD" 40 || return 1
  cfg_load
  if [ "$C_ENABLED" = 1 ] || [ "$C_PAUSE" -le 0 ]; then
    lock_drop "$LOCKD"
    return 0
  fi
  if [ "$C_SETUP" = ready ] && sources_ready && blocker_on; then
    lock_drop "$LOCKD"
    log INFO "The pause is over; blocking is back on"
    notify '▶️ The pause is over. Blocking is back on.'
    return 0
  fi
  C_PAUSE=0
  cfg_save
  if [ "$C_SETUP" = ready ]; then
    op_begin enable "$C_LIST"
    if run_job enable "$C_LIST" "$C_ADDONS"; then
      lock_drop "$LOCKD"
      log INFO "The pause is over; blocking is back on"
      notify '▶️ The pause is over. Blocking is back on.'
      return 0
    fi
  fi
  set_description
  lock_drop "$LOCKD"
  log ERROR "The pause is over, but blocking couldn’t be turned back on. Turn it on in the WebUI."
  notify '❌ The pause is over, but blocking couldn’t be turned back on. Open StevenBlock and turn it on.'
  return 0
}

cmd_conflict_disable() {
  case ${1:-} in
    '' | *[!A-Za-z0-9._-]*) reply false invalid_module '❓ Unknown module.'; return 0 ;;
  esac
  conflicts_scan
  if ! word_in "$1" "$R_CONF"; then
    reply false invalid_module '❓ That module doesn’t replace the hosts file, or it’s already turned off.'
    return 0
  fi
  module_name "$1"
  _cd_n=$R_MODNAME
  if ! printf '' > "$MODROOT/$1/disable" 2>/dev/null; then
    reply false write_failed "❌ Couldn’t turn off $_cd_n."
    return 0
  fi
  log INFO "Turned off the conflicting module $_cd_n ($1)"
  _cd_live=false
  if lock_wait "$LOCKD"; then
    cfg_load
    if [ "$C_SETUP" = ready ] && apply_now; then
      _cd_live=true
      flush_dns
    fi
    set_description
    lock_drop "$LOCKD"
  fi
  if [ "$_cd_live" = true ]; then
    reply true conflict_disabled "✅ $_cd_n is turned off and StevenBlock’s hosts file is active now. The module stays off after a reboot." '{"live":true}'
  else
    reply true conflict_disabled "✅ $_cd_n is turned off. Reboot to let StevenBlock’s hosts file take over." '{"live":false}'
  fi
}

backup_text() {
  R_BACKUP=$(
    printf 'stevenblock-backup 1\nlist %s\naddons %s\n' "$C_LIST" "$C_ADDONS"
    if [ -f "$SRCF" ]; then
      while IFS='|' read -r _bk_i _bk_u _bk_n; do
        case $_bk_i in c-????????) printf 'source %s %s %s\n' "$_bk_i" "$_bk_u" "$_bk_n" ;; esac
      done < "$SRCF"
    fi
    printf 'set live %s\nset autoupdate %s\nset notify %s\nset wifionly %s\nset charging %s\nset action %s\n' "$C_LIVE" "$C_AUTO" "$C_NOTIFY" "$C_WIFI" "$C_CHARGE" "$C_ACTION"
    printf 'family %s %s %s\n' "$C_FAMILY" "$C_FAMYT" "$(printf '%s' "$C_FAMADD" | tr ' ' ',')"
    printf 'packs %s\n' "$C_PACKS"
    for _bk_f in "$PROFD"/p-*.txt; do
      [ -f "$_bk_f" ] || continue
      _bk_id=${_bk_f##*/}
      _bk_id=${_bk_id%.txt}
      prof_load "$_bk_id" || continue
      printf 'profile %s %s %s %s\n' "$_bk_id" "$P_LIST" "$(printf '%s' "${P_ADDONS:--}" | tr ' ' ',')" "$P_NAME"
    done
    [ -s "$SCHEDF" ] && awk -F'|' 'NF == 5 { printf "schedule %s %s %s-%s %s\n", $1, $2, $3, $4, $5 }' "$SCHEDF"
    [ -s "$ALLOWF" ] && awk 'NF { print "allow " $1 }' "$ALLOWF"
    [ -s "$BLOCKF" ] && awk 'NF { print "block " $1 }' "$BLOCKF"
  )
}

download_dir() {
  R_DLDIR=
  for _dd_b in /sdcard/Download /storage/emulated/0/Download /data/media/0/Download; do
    [ -d "$_dd_b" ] || continue
    mkdir -p "$_dd_b/StevenBlock" 2>/dev/null || continue
    [ -w "$_dd_b/StevenBlock" ] || continue
    R_DLDIR=$_dd_b/StevenBlock
    return 0
  done
  return 1
}

cmd_backup() {
  cfg_load
  backup_text
  case ${1:-} in
    share)
      if [ ! -x /system/bin/am ]; then
        reply false share_failed '❌ Sharing isn’t available on this device.'
        return 0
      fi
      _bk_o=$(/system/bin/am start -a android.intent.action.SEND -t text/plain --es android.intent.extra.SUBJECT 'StevenBlock backup' --es android.intent.extra.TEXT "$R_BACKUP" 2>&1)
      case $_bk_o in
        *Error* | *error:* | *Exception*) reply false share_failed '❌ Android couldn’t open the share menu. Use Copy instead.' ;;
        *) reply true shared '📤 Choose where to send your backup.' ;;
      esac
      return 0
      ;;
    save)
      if ! download_dir; then
        reply false save_failed '❌ The Download folder isn’t reachable right now. Unlock your device and try again.'
        return 0
      fi
      _bk_n=stevenblock-backup-$(date +%Y%m%d-%H%M%S).txt
      if ! printf '%s\n' "$R_BACKUP" > "$R_DLDIR/$_bk_n" 2>/dev/null; then
        reply false save_failed '❌ Couldn’t save the backup file.'
        return 0
      fi
      case $R_DLDIR in
        /data/media/*)
          chown 1023:1023 "$R_DLDIR" "$R_DLDIR/$_bk_n" 2>/dev/null
          chmod 0664 "$R_DLDIR/$_bk_n" 2>/dev/null
          chcon u:object_r:media_rw_data_file:s0 "$R_DLDIR" "$R_DLDIR/$_bk_n" 2>/dev/null
          ;;
      esac
      [ -x /system/bin/am ] && /system/bin/am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d "file://$R_DLDIR/$_bk_n" > /dev/null 2>&1
      log INFO "Backup saved to Download/StevenBlock/$_bk_n"
      js "Download/StevenBlock/$_bk_n"
      reply true saved "💾 Saved to Download/StevenBlock/$_bk_n" "{\"path\":$JS}"
      return 0
      ;;
  esac
  js "$R_BACKUP"
  _bk_t=$JS
  count_lines "$ALLOWF"; _bk_a=$R_LINES
  count_lines "$BLOCKF"; _bk_b=$R_LINES
  custom_ids
  set -- $R_CUSTOM
  reply true backup '' "{\"text\":$_bk_t,\"allow\":$_bk_a,\"block\":$_bk_b,\"sources\":$#}"
}

cmd_restore() {
  if ! list_info "${1:-}" || [ "$L_KIND" != base ]; then reply false invalid_list '❌ Unknown list.'; return 0; fi
  _rs_l=$1
  case ${2:-} in
    *[!a-z0-9,\ -]*) reply false invalid_list '❌ Unknown add-on.'; return 0 ;;
  esac
  _rs_a=
  for _rs in $(printf '%s' "${2:-}" | tr ',' ' '); do
    if ! list_info "$_rs" || [ "$L_KIND" != addon ]; then
      reply false invalid_list "❌ Unknown add-on: $_rs."
      return 0
    fi
    word_in "$_rs" "$_rs_a" || _rs_a="$_rs_a $_rs"
  done
  _rs_a=${_rs_a# }
  cfg_load
  _rs_f=$C_FAMILY; _rs_y=$C_FAMYT; _rs_x=$C_FAMADD
  if [ -n "${3:-}" ]; then
    IFS=: read -r _rs_f _rs_y _rs_x << EOF
$3
EOF
    [ "$_rs_f" = 1 ] || _rs_f=0
    [ "$_rs_y" = moderate ] || _rs_y=strict
    case $_rs_x in *[!a-z0-9,-]*) _rs_x= ;; esac
    _rs_x=$(printf '%s' "$_rs_x" | tr ',' ' ')
  fi
  if [ "$C_ENABLED" != 1 ]; then reply false blocker_disabled '⏻ Enable the blocker first.'; return 0; fi
  _rs_same=1
  [ "$C_LIST" = "$_rs_l" ] || _rs_same=0
  [ "$C_FAMILY" = "$_rs_f" ] && [ "$C_FAMYT" = "$_rs_y" ] || _rs_same=0
  for _rs in $_rs_a; do word_in "$_rs" "$C_ADDONS" || _rs_same=0; done
  for _rs in $C_ADDONS; do word_in "$_rs" "$_rs_a" || _rs_same=0; done
  if [ "$_rs_same" = 1 ] && [ "$C_SETUP" = ready ] && sources_ready; then
    reply true unchanged '✅ Your lists already match the backup.'
    return 0
  fi
  list_info "$_rs_l"
  if [ "$L_TLS13" = 1 ] && ! tls13_ok; then
    reply false tls13_required "🔒 $L_NAME only accepts TLS 1.3 connections, which the downloader on this device can’t make. Pick another list."
    return 0
  fi
  job_lock || return 0
  list_info "$_rs_l"
  snap_take 'Restored a backup'
  log INFO "Restoring lists from a backup: $L_NAME${_rs_a:+ with $_rs_a}"
  if start_job restore "$_rs_l" "$_rs_a" "$_rs_f:$_rs_y:$(printf '%s' "$_rs_x" | tr ' ' ',')"; then
    job_reply "⬇️ Restoring your lists…"
  else
    spawn_failed_reply
  fi
}

settings_json() {
  jbool "$C_LIVE"; _sj_l=$JB
  jbool "$C_NOTIFY"; _sj_n=$JB
  jbool "$C_WIFI"; _sj_w=$JB
  jbool "$C_CHARGE"; _sj_c=$JB
  _sj_s=false; [ "$C_AUTO" -gt 0 ] && timer_alive && _sj_s=true
  usage_month
  R_SETTINGS="{\"live\":$_sj_l,\"autoupdate\":$C_AUTO,\"sched\":$_sj_s,\"notify\":$_sj_n,\"wifiOnly\":$_sj_w,\"chargingOnly\":$_sj_c,\"action\":\"$C_ACTION\",\"usage\":$R_USAGE}"
}

cmd_settings() { cfg_load; settings_json; reply true settings '' "$R_SETTINGS"; }

cmd_set() {
  case $1 in
    live)
      case $2 in 0 | 1) ;; *) reply false invalid_value '❌ Unknown value.'; return 0 ;; esac
      lock_wait "$LOCKD" || { busy_reply; return 0; }
      cfg_load
      C_LIVE=$2
      cfg_save
      if [ "$2" = 1 ]; then
        _se_m='⚡ Live apply is on. Changes take effect right away whenever your device allows it.'
        if [ "$C_SETUP" = ready ] && ! hosts_live; then
          if apply_now; then
            flush_dns
            _se_m='⚡ Live apply is on — your pending changes are active now.'
          else
            _se_m='⚡ Live apply is on. Your pending changes still need one reboot.'
          fi
        fi
      else
        _se_m='🔁 Live apply is off. Changes take effect after a reboot.'
      fi
      set_description
      lock_drop "$LOCKD"
      log INFO "Live apply turned $([ "$2" = 1 ] && printf on || printf off)"
      ;;
    autoupdate)
      case $2 in 0 | 1 | 3 | 7) ;; *) reply false invalid_value '❌ Unknown value.'; return 0 ;; esac
      lock_wait "$LOCKD" || { busy_reply; return 0; }
      cfg_load
      C_AUTO=$2
      cfg_save
      lock_drop "$LOCKD"
      timer_sync
      case $2 in
        0) _se_m='🔕 Auto-update is off.' ;;
        1) _se_m='🔄 Auto-update is on. Your lists are checked every day.' ;;
        *) _se_m="🔄 Auto-update is on. Your lists are checked every $2 days." ;;
      esac
      log INFO "Auto-update set to $2 $(plural "$2" day days)"
      ;;
    notify)
      case $2 in 0 | 1) ;; *) reply false invalid_value '❌ Unknown value.'; return 0 ;; esac
      lock_wait "$LOCKD" || { busy_reply; return 0; }
      cfg_load
      C_NOTIFY=$2
      cfg_save
      lock_drop "$LOCKD"
      if [ "$2" = 1 ]; then
        notify_grant
        if notify_post '🔔 Notifications are on. StevenBlock lets you know when something needs your attention.'; then
          _se_m='🔔 Notifications are on. A test notification was sent.'
        else
          _se_m='🔔 Notifications are on, but Android didn’t show the test notification. Check that notifications for the Shell app are allowed.'
          log WARN "The test notification couldn’t be shown"
        fi
      else
        _se_m='🔕 Notifications are off.'
      fi
      log INFO "Notifications turned $([ "$2" = 1 ] && printf on || printf off)"
      ;;
    wifionly | charging)
      case $2 in 0 | 1) ;; *) reply false invalid_value '❌ Unknown value.'; return 0 ;; esac
      lock_wait "$LOCKD" || { busy_reply; return 0; }
      cfg_load
      if [ "$1" = wifionly ]; then
        C_WIFI=$2
        if [ "$2" = 1 ]; then _se_m='📶 Automatic updates now wait for Wi-Fi or another unmetered network.'; else _se_m='📶 Automatic updates use any network.'; fi
      else
        C_CHARGE=$2
        if [ "$2" = 1 ]; then _se_m='🔌 Automatic updates now wait until your device is charging.'; else _se_m='🔌 Automatic updates run on battery too.'; fi
      fi
      cfg_save
      lock_drop "$LOCKD"
      timer_sync
      log INFO "Automatic update condition changed: $1 = $2"
      ;;
    action)
      case $2 in webui | pause | update) ;; *) reply false invalid_value '❌ Unknown value.'; return 0 ;; esac
      lock_wait "$LOCKD" || { busy_reply; return 0; }
      cfg_load
      C_ACTION=$2
      cfg_save
      lock_drop "$LOCKD"
      case $2 in
        pause) _se_m='▶️ The Action button now pauses blocking for 15 minutes, or resumes it.' ;;
        update) _se_m='▶️ The Action button now updates your lists.' ;;
        *) _se_m='▶️ The Action button opens the WebUI in your browser.' ;;
      esac
      log INFO "Action button set to $2"
      ;;
    ksunote)
      case $2 in 0 | 1) ;; *) reply false invalid_value '❌ Unknown value.'; return 0 ;; esac
      lock_wait "$LOCKD" || { busy_reply; return 0; }
      cfg_load
      C_KSUNOTE=$2
      cfg_save
      lock_drop "$LOCKD"
      _se_m='👍 Got it.'
      ;;
    *) reply false invalid_setting '❌ Unknown setting.'; return 0 ;;
  esac
  settings_json
  reply true setting_saved "$_se_m" "$R_SETTINGS"
}

diag_add() {
  js "$3"; _dg_t=$JS
  js "$4"
  DG="$DG{\"id\":\"$2\",\"level\":\"$1\",\"title\":$_dg_t,\"detail\":$JS},"
  case $1 in
    ok) DG_OK=$((DG_OK + 1)) ;;
    warn) DG_WARN=$((DG_WARN + 1)) ;;
    err) DG_ERR=$((DG_ERR + 1)) ;;
  esac
}

cmd_diag() {
  DG=; DG_OK=0; DG_WARN=0; DG_ERR=0
  cfg_load
  _dg_name=$L_NAME
  _dg_url=$L_URL
  detect_manager
  applied_state
  conflicts_scan
  mount_mode
  _dg_now=$(now)

  if [ "$C_SETUP" != ready ]; then
    diag_add warn setup '⏳ Setup' "The first list hasn’t been downloaded yet. Tap Download now."
  elif [ "$C_ENABLED" != 1 ] && [ "$C_PAUSE" -gt 0 ]; then
    _dg_pc=$(fmt_clock "$C_PAUSE")
    diag_add warn blocker '🛡️ Blocker' "Paused. Blocking turns back on${_dg_pc:+ at $_dg_pc}."
  elif [ "$C_ENABLED" != 1 ]; then
    diag_add warn blocker '🛡️ Blocker' 'The blocker is turned off, so nothing is blocked.'
  else
    diag_add ok blocker '🛡️ Blocker' "On with $_dg_name and $(fmt_num "$C_DOMAINS") blocked domains."
  fi

  if [ ! -f "$HOSTS" ]; then
    diag_add err integrity '🧾 Hosts file' 'The hosts file is missing. Tap Repair to rebuild it.'
  else
    _dg_want=$C_DOMAINS
    _dg_fam=$C_FAMN
    if [ "$C_ENABLED" != 1 ] || [ "$C_SETUP" != ready ]; then _dg_want=0; _dg_fam=0; fi
    if ! verify_hosts_deep "$_dg_want" "$_dg_fam"; then
      diag_add err integrity '🧾 Hosts file' 'The hosts file doesn’t match what StevenBlock built. Tap Repair to rebuild it.'
    else
      sum_check
      case $? in
        1) diag_add err integrity '🧾 Hosts file' 'The checksum doesn’t match. Tap Repair to rebuild it.' ;;
        *) diag_add ok integrity '🧾 Hosts file' "Verified: $(fmt_num "$_dg_want") entries, $(fmt_mb "$(fsize "$HOSTS")"), checksum matches." ;;
      esac
    fi
  fi

  case $R_APPLIED in
    applied)
      case $R_MOUNT in
        self) diag_add ok applied '🧪 Applied to the system' 'Android is using StevenBlock’s hosts file. StevenBlock mounted it directly.' ;;
        *) diag_add ok applied '🧪 Applied to the system' 'Android is using StevenBlock’s hosts file.' ;;
      esac
      ;;
    pending) diag_add warn applied '🧪 Applied to the system' 'Your latest changes become active after a reboot.' ;;
    overridden) diag_add err applied '🧪 Applied to the system' "Another module provides /system/etc/hosts: $R_CONF. Disable it and reboot." ;;
    inactive) diag_add err applied '🧪 Applied to the system' 'Android isn’t using StevenBlock’s hosts file. Reboot, or tap Repair to mount it now.' ;;
    *) diag_add warn applied '🧪 Applied to the system' 'The system hosts file couldn’t be checked.' ;;
  esac

  if [ -n "$R_CONF" ] && [ "$R_APPLIED" != overridden ]; then
    diag_add warn conflicts '🧩 Other hosts modules' "These modules also carry a hosts file: $R_CONF."
  elif [ -z "$R_CONF" ]; then
    if [ -d /data/data/org.adaway ]; then
      diag_add warn conflicts '🧩 Other hosts modules' 'AdAway is installed. Don’t use its root mode together with StevenBlock.'
    else
      diag_add ok conflicts '🧩 Other hosts modules' 'No conflicting hosts module was found.'
    fi
  fi

  if [ "$C_SETUP" = ready ]; then
    _dg_miss=
    for _dg_i in $C_LIST $C_ADDONS; do
      src_ready "$_dg_i" && continue
      list_info "$_dg_i"
      _dg_miss="$_dg_miss${_dg_miss:+, }$L_NAME"
    done
    if [ -n "$_dg_miss" ]; then
      diag_add warn caches '🗂️ Cached lists' "Missing from the cache: $_dg_miss. Tap Update lists to download again."
    else
      set -- $C_ADDONS
      diag_add ok caches '🗂️ Cached lists' "$_dg_name and $# $(plural "$#" add-on add-ons) are cached for instant rebuilds."
    fi
    _dg_age=$(((_dg_now - C_UPDATED) / 86400))
    if [ "$C_UPDATED" = 0 ]; then
      diag_add warn freshness '🕒 List age' 'The lists have never been updated.'
    elif [ "$_dg_age" -ge "$STALE_DAYS" ]; then
      diag_add warn freshness '🕒 List age' "Last updated $_dg_age days ago. Tap Update lists, or turn on auto-update."
    elif [ "$_dg_age" -le 0 ]; then
      diag_add ok freshness '🕒 List age' 'Last updated less than a day ago.'
    else
      diag_add ok freshness '🕒 List age' "Last updated $_dg_age $(plural "$_dg_age" day days) ago."
    fi
  fi

  if [ "$C_AUTO" -gt 0 ]; then
    _dg_cond=
    [ "$C_WIFI" = 1 ] && _dg_cond=' on Wi-Fi'
    [ "$C_CHARGE" = 1 ] && _dg_cond="$_dg_cond while charging"
    if timer_alive; then
      diag_add ok scheduler '🔄 Auto-update' "On, every $C_AUTO $(plural "$C_AUTO" day days)$_dg_cond. The timer is running."
    else
      diag_add warn scheduler '🔄 Auto-update' 'On, but the timer isn’t running. It starts again at the next boot, or when you save the setting again.'
    fi
  else
    diag_add info scheduler '🔄 Auto-update' 'Off. Lists only update when you tap Update lists.'
  fi
  if [ "$C_TRIALEND" -gt 0 ] || [ -s "$TEMPF" ] || [ -s "$SCHEDF" ]; then
    if timer_alive; then
      diag_add ok timer '⏱️ Timer' 'Running. It handles timed rules, list trials and schedules.'
    else
      diag_add warn timer '⏱️ Timer' 'Not running, so timed rules, trials and schedules wait. Tap Repair to start it again.'
    fi
  fi
  if [ "$C_FAMILY" = 1 ]; then
    if [ "$C_FAMN" -gt 0 ]; then
      diag_add ok family '👨‍👩‍👧 Family Mode' "On. $(fmt_num "$C_FAMN") redirects enforce SafeSearch and YouTube Restricted Mode."
    else
      diag_add warn family '👨‍👩‍👧 Family Mode' 'On, but no SafeSearch redirect is in the hosts file yet. Tap Repair.'
    fi
  fi
  if [ -n "$C_PACKS" ]; then
    _dg_pn=
    for _dg_p in $C_PACKS; do cat_pack "$_dg_p" && _dg_pn="$_dg_pn${_dg_pn:+, }$P_NAME"; done
    diag_add info packs '🩹 Fix packs' "On: $_dg_pn."
  fi
  if [ -s "$RCATF" ]; then
    diag_add ok catalog '📚 List catalog' "Revision $CAT_REV, updated online and signature-checked."
  else
    diag_add info catalog '📚 List catalog' "Revision $CAT_REV, built into this version."
  fi
  if [ -f "$BENCHF" ]; then
    bench_load
    case $B_VERDICT in
      slow) diag_add warn speed '⚡ Lookup speed' "Last test: about $B_DELTA ms extra per lookup with this hosts file. A smaller list would make apps load faster." ;;
      *) diag_add ok speed '⚡ Lookup speed' "Last test: about $B_DELTA ms extra per lookup with this hosts file." ;;
    esac
  fi
  if [ -f "$PTESTF" ]; then
    ptest_load
    if [ -n "$T_HIDDEN" ]; then
      diag_add warn protection '🛡️ Protection Test' "Last test: $T_HIDDEN can’t see StevenBlock’s hosts file. Open 🛡️ Protection Test for the fix."
    elif [ -n "$T_DOH" ]; then
      diag_add warn protection '🛡️ Protection Test' "Last test: secure DNS in $T_DOH skips the hosts file. Open 🛡️ Protection Test for the fix."
    else
      diag_add ok protection '🛡️ Protection Test' 'Last test: every checked browser sees StevenBlock.'
    fi
  fi
  case $MGR_NAME in
    KernelSU* | SukiSU*) diag_add info umount '⚠️ Umount for Chrome' "Make sure to disable Umount for Chrome. Open $MGR_NAME → Superuser → Chrome and turn off Umount modules, otherwise Chrome may keep showing ads." ;;
  esac

  if [ "$C_LIVE" = 1 ]; then
    diag_add info live '⚡ Live apply' 'On. Changes are written in place and take effect without a reboot when possible.'
  else
    diag_add info live '⚡ Live apply' 'Off. Changes take effect after a reboot.'
  fi

  if [ "$C_NOTIFY" = 1 ]; then
    diag_add info notify '🔔 Notifications' 'On. StevenBlock tells you about automatic updates, held updates, ended pauses and trials, schedules and problems after a reboot. Tap one to open your root manager.'
  else
    diag_add info notify '🔔 Notifications' 'Off.'
  fi

  if dl_detect; then
    case $DL_TOOL in
      java)
        if [ "$DL_TLS13" = 1 ]; then
          diag_add ok downloader '⬇️ Downloader' 'Android’s own network stack: the system DNS, TLS 1.3, the system certificates and compressed transfers.'
        else
          diag_add ok downloader '⬇️ Downloader' 'Android’s own network stack: the system DNS, the system certificates and compressed transfers. This Android version has no TLS 1.3, so hBlock isn’t available.'
        fi
        ;;
      curl)
        if [ "$DL_GZ" = 1 ]; then
          diag_add ok downloader '⬇️ Downloader' 'curl with compressed transfers.'
        else
          diag_add ok downloader '⬇️ Downloader' 'curl.'
        fi
        ;;
      *)
        if [ -f "$FETCH_DEX" ]; then
          diag_add warn downloader '⬇️ Downloader' 'StevenBlock’s Android downloader couldn’t start, so BusyBox wget is used. It can’t use TLS 1.3, so hBlock isn’t available, and some networks block its DNS lookups.'
        else
          diag_add warn downloader '⬇️ Downloader' 'BusyBox wget. It can’t use TLS 1.3, so hBlock isn’t available, and some networks block its DNS lookups.'
        fi
        ;;
    esac
    if dl_get "$_dg_url" "$TMPD/diag.body" "$TMPD/diag.hdr" peek; then
      diag_add ok network '🌐 List server' "Reachable (HTTP $DL_CODE)."
    else
      diag_add warn network '🌐 List server' "Couldn’t reach the server of $_dg_name: $(dl_reason)."
    fi
    rm -f "$TMPD/diag.body" "$TMPD/diag.hdr" "$TMPD/diag.hdr.err"
  else
    diag_add err downloader '⬇️ Downloader' 'Neither curl nor BusyBox wget is available, so lists can’t be downloaded.'
  fi

  if [ "$SB_BB" = none ]; then
    diag_add warn busybox '🧰 BusyBox' 'No root manager BusyBox was found. StevenBlock is using system tools.'
  elif [ "$MGR_HTTPD" = yes ]; then
    diag_add ok busybox '🧰 BusyBox' "$SB_BB with httpd for the browser WebUI."
  else
    diag_add warn busybox '🧰 BusyBox' "$SB_BB has no httpd, so the Action button can’t open the WebUI in a browser."
  fi

  _dg_free=$(free_kb "$DATA")
  if is_num "$_dg_free"; then
    if [ "$_dg_free" -lt 51200 ]; then
      diag_add warn storage '💾 Storage' "Only $((_dg_free / 1024)) MB free. Updates need at least 50 MB."
    else
      diag_add ok storage '💾 Storage' "$((_dg_free / 1024)) MB free."
    fi
  fi

  guard_detect
  if [ -n "$R_GUARD" ]; then
    live_hosts
    if grep -qxF -e "0.0.0.0 $R_GUARD" "$R_LIVE" 2>/dev/null; then
      diag_add err privatedns '🔏 Private DNS' "Your Private DNS provider $R_GUARD is blocked right now. Tap Repair to fix it."
    else
      diag_add ok privatedns '🔏 Private DNS' "Your provider $R_GUARD is protected from being blocked."
    fi
  fi

  if [ "$C_ENABLED" = 1 ] && [ "$C_SETUP" = ready ]; then
    guards_build
    live_hosts
    _dg_e=$(awk -v g="$R_GUARDS" -v skip="$C_GUARD" -v blockf="$BLOCKF" 'BEGIN { n = split(g, L, " "); for (i = 1; i <= n; i++) if (L[i] != skip) G[L[i]] = 1; while ((getline l < blockf) > 0) if (l in G) delete G[l]; close(blockf) } $1 == "0.0.0.0" && ($2 in G) { printf "%s%s", (c++ ? ", " : ""), $2 }' "$R_LIVE" 2>/dev/null)
    if [ -n "$_dg_e" ]; then
      diag_add err essentials '🛡️ Essential domains' "Blocked right now: $_dg_e. Tap Repair to fix it."
    else
      diag_add ok essentials '🛡️ Essential domains' 'Connectivity checks of Android and your device maker, push notifications, Play services and your list servers stay reachable.'
    fi
  fi

  count_lines "$ALLOWF"; _dg_a=$R_LINES
  count_lines "$BLOCKF"; _dg_b=$R_LINES
  diag_add info rules '🧩 Domain rules' "$_dg_a allow and $_dg_b block $(plural "$((_dg_a + _dg_b))" rule rules)."

  _dg_v=
  [ -n "$MGR_VER" ] && _dg_v=" $MGR_VER"
  diag_add info environment '📦 Environment' "StevenBlock $SB_VER ($SB_VCODE) on $MGR_NAME$_dg_v, Android $(getprop ro.build.version.release 2>/dev/null)."

  reply true diag '' "{\"checks\":[${DG%,}],\"summary\":{\"ok\":$DG_OK,\"warn\":$DG_WARN,\"err\":$DG_ERR}}"
}

cmd_repair() {
  lock_wait "$LOCKD" || { busy_reply; return 0; }
  cfg_load
  rm -f "$SUMF"
  _rp_ok=1
  if [ "$C_ENABLED" != 1 ]; then
    if compile_into "$HOSTSD/.hosts.sbnew" 0 && install_hosts "$HOSTSD/.hosts.sbnew" 0; then :; else _rp_ok=0; fi
    rm -f "$HOSTSD/.hosts.sbnew"
  elif [ "$C_SETUP" = ready ] && sources_ready; then
    if compile_into "$HOSTSD/.hosts.sbnew" 1 && install_hosts "$HOSTSD/.hosts.sbnew" "$CH_COUNT"; then
      C_DOMAINS=$CH_COUNT
      C_FAMN=$CH_FAM
      cfg_save
      stats_commit
    else
      _rp_ok=0
    fi
    rm -f "$HOSTSD/.hosts.sbnew"
  else
    hosts_sane "$HOSTS" || write_clean_hosts || _rp_ok=0
  fi
  if [ "$_rp_ok" = 0 ]; then
    lock_drop "$LOCKD"
    log ERROR "Repair failed: the hosts file could not be rebuilt"
    reply false write_failed "❌ Couldn’t rebuild the hosts file. Check 📜 Logs for details."
    return 0
  fi
  [ -f "$SUMF" ] || sum_record "$C_DOMAINS"
  _rp_live=false
  if apply_now; then
    _rp_live=true
    flush_dns
  else
    mark_pending
  fi
  set_description
  lock_drop "$LOCKD"
  timer_sync
  log INFO "Repair finished: the hosts file was rebuilt and checked"
  if [ "$C_SETUP" != ready ]; then
    reply true repaired '🛠️ Repaired. Tap Download now to fetch your list.' "{\"live\":$_rp_live}"
  elif [ "$_rp_live" = true ]; then
    reply true repaired '🛠️ Repaired — the hosts file was rebuilt and is active.' "{\"live\":$_rp_live}"
  else
    reply true repaired '🛠️ Repaired — the hosts file was rebuilt. Reboot to activate it.' "{\"live\":$_rp_live}"
  fi
}

cmd_logs() {
  if [ -s "$LOGF" ]; then
    reply true logs '' "{\"logs\":$(awk "$AWK_LOGS" "$LOGF")}"
  else
    reply true logs '' '{"logs":[]}'
  fi
}

cmd_logs_clear() {
  : > "$LOGF"
  reply true logs_cleared '🧹 Logs cleared.'
}

cmd_reboot() {
  if [ ! -x /system/bin/svc ] && [ ! -x /system/bin/reboot ]; then
    reply false reboot_failed "❌ Rebooting isn’t possible from here. Please reboot your device manually."
    return 0
  fi
  log INFO "Reboot requested from the WebUI"
  reply true rebooting '🔁 Rebooting your device…'
  if has setsid; then
    setsid sh -c 'sleep 2; /system/bin/svc power reboot || /system/bin/reboot || /system/bin/setprop sys.powerctl reboot' < /dev/null > /dev/null 2>&1 &
  else
    sh -c 'sleep 2; /system/bin/svc power reboot || /system/bin/reboot || /system/bin/setprop sys.powerctl reboot' < /dev/null > /dev/null 2>&1 &
  fi
}

cmd_open() {
  case $1 in
    github) _op=https://github.com/mikropsoft ;;
    telegram) _op=https://t.me/stevenblockmodule ;;
    repo) _op=https://github.com/mikropsoft/StevenBlock ;;
    stevenblack) _op=https://github.com/StevenBlack/hosts ;;
    hblock) _op=https://github.com/hectorm/hblock ;;
    hagezi) _op=https://github.com/hagezi/dns-blocklists ;;
    geist) _op=https://github.com/vercel/geist-font ;;
    report)
      if ! list_info "${2:-}" || [ -z "$L_REPO" ]; then reply false invalid_link '❓ That list has no place to report problems.'; return 0; fi
      _op_d=$(extract_domain "${3:-}")
      if [ -z "$_op_d" ] || ! printf '%s\n' "$_op_d" | awk "$AWK_VALID"; then reply false invalid_link '🚫 That doesn’t look like a valid domain.'; return 0; fi
      _op_t=$(url_enc "False positive: $_op_d")
      _op_b=$(url_enc "Domain: $_op_d
List: $L_NAME

What stops working when it is blocked:

Reported with StevenBlock $SB_VER")
      _op="https://github.com/$L_REPO/issues/new?title=$_op_t&body=$_op_b"
      ;;
    *) reply false invalid_link '❓ Unknown link.'; return 0 ;;
  esac
  if open_url "$_op"; then
    reply true opened '🌐 Opening in your browser…'
  else
    reply false open_failed "❌ Couldn’t open your browser. Visit $_op manually."
  fi
}

bench_load() {
  B_DELTA=; B_VERDICT=
  [ -f "$BENCHF" ] || return 1
  while IFS= read -r _bl_l; do
    _bl_v=${_bl_l#*=}
    case ${_bl_l%%=*} in
      DELTA) B_DELTA=$_bl_v ;;
      VERDICT) B_VERDICT=$_bl_v ;;
    esac
  done < "$BENCHF"
  return 0
}

ptest_load() {
  T_HIDDEN=; T_DOH=
  [ -f "$PTESTF" ] || return 1
  while IFS= read -r _tl_l; do
    _tl_v=${_tl_l#*=}
    case ${_tl_l%%=*} in
      HIDDEN) T_HIDDEN=$_tl_v ;;
      DOH) T_DOH=$_tl_v ;;
    esac
  done < "$PTESTF"
  return 0
}

rec_alive() {
  _ra_p=
  [ -f "$RECPID" ] && read -r _ra_p < "$RECPID"
  pid_match "$_ra_p" 'sbsink'
}

rec_state() {
  R_RECSTART=0; R_RECEND=0
  [ -f "$RECD/state" ] && { read -r R_RECSTART; read -r R_RECEND; } < "$RECD/state"
  is_num "$R_RECSTART" || R_RECSTART=0
  is_num "$R_RECEND" || R_RECEND=0
}

rec_files() { rm -f "$RECD/feed" "$RECD/feed.tmp" "$RECD/ready" "$RECD/stop" "$RECD/done" "$RECD/src" "$RECD/new" "$RECD/new.src" "$RECD/sink.out"; }

rec_stop() {
  if rec_alive; then
    : > "$RECD/stop"
    _rs_i=0
    while [ "$_rs_i" -lt 15 ] && rec_alive; do
      nap 0.2
      _rs_i=$((_rs_i + 1))
    done
    if rec_alive; then
      _rs_p=
      read -r _rs_p < "$RECPID"
      kill "$_rs_p" 2>/dev/null
    fi
  fi
  rm -f "$RECPID"
  return 0
}

rec_sources() {
  awk -F'|' -v srcf="$RECD/src" '
BEGIN { while ((getline l < srcf) > 0) { i = index(l, "|"); if (i > 1) S[substr(l, 1, i - 1)] = 1 }; close(srcf) }
NF == 6 && !($2 in S) && !($2 in Q) { Q[$2] = 1; print $2 }' "$RECD/feed" > "$RECD/new" 2>/dev/null
  [ -s "$RECD/new" ] || { rm -f "$RECD/new"; return 0; }
  {
    grep -xFf "$RECD/new" "$BLOCKF" 2>/dev/null | sed 's/$/|rule/'
    [ -s "$TEMPF" ] && awk -F'|' -v now="$(now)" '$1 > now && $2 == "b" { print $3 }' "$TEMPF" | grep -xFf "$RECD/new" 2>/dev/null | sed 's/$/|temp/'
    for _rs_i in $C_LIST $C_ADDONS; do
      src_file "$_rs_i" || continue
      grep -xFf "$RECD/new" "$R_FILE" 2>/dev/null | sed "s/\$/|$_rs_i/"
    done
  } > "$RECD/new.src"
  awk -F'|' -v a="$RECD/new.src" '
FILENAME == a { if (!($1 in F)) F[$1] = $2; next }
{ print $1 "|" (($1 in F) ? F[$1] : "") }' "$RECD/new.src" "$RECD/new" >> "$RECD/src" 2>/dev/null
  rm -f "$RECD/new" "$RECD/new.src"
  return 0
}

cmd_record() {
  case ${1:-} in
    start)
      _rr_m=${2:-5}
      if ! is_num "$_rr_m" || [ "$_rr_m" -lt 1 ] || [ "$_rr_m" -gt "$REC_MAX" ]; then
        reply false invalid_value "❌ Choose a recording time between 1 and $REC_MAX minutes."
        return 0
      fi
      cfg_load
      if [ "$C_ENABLED" != 1 ] || [ "$C_SETUP" != ready ]; then
        reply false blocker_disabled '⏻ Turn blocking on first — the Recorder shows what your active lists block.'
        return 0
      fi
      if ! hosts_live; then
        reply false not_applied '🔁 StevenBlock’s hosts file isn’t active yet. Reboot first, then start the Recorder.'
        return 0
      fi
      if ! fetch_ready; then
        reply false no_helper '❌ The Recorder needs StevenBlock’s Android helper, which can’t start on this device.'
        return 0
      fi
      if rec_alive; then
        rec_state
        reply true recording '🎬 The Recorder is already running.' "{\"started\":$R_RECSTART,\"until\":$R_RECEND}"
        return 0
      fi
      mkdir -p "$RECD" 2>/dev/null
      rec_files
      _rr_s=$(now)
      _rr_e=$((_rr_s + _rr_m * 60))
      printf '%s\n%s\n' "$_rr_s" "$_rr_e" > "$RECD/state"
      if has setsid; then
        CLASSPATH=$FETCH_DEX setsid "$APP_PROCESS" /system/bin --nice-name=sbsink stevenblock.Fetch sink "$RECD" "$((_rr_m * 60))" < /dev/null > "$RECD/sink.out" 2>&1 &
      else
        CLASSPATH=$FETCH_DEX nohup "$APP_PROCESS" /system/bin --nice-name=sbsink stevenblock.Fetch sink "$RECD" "$((_rr_m * 60))" < /dev/null > "$RECD/sink.out" 2>&1 &
      fi
      echo "$!" > "$RECPID"
      _rr_i=0
      while [ "$_rr_i" -lt 40 ] && [ ! -s "$RECD/ready" ]; do
        nap 0.2
        _rr_i=$((_rr_i + 1))
      done
      _rr_r=
      [ -s "$RECD/ready" ] && read -r _rr_r < "$RECD/ready"
      case $_rr_r in
        ok*) ;;
        *)
          rec_stop
          rm -f "$RECD/state"
          log ERROR "The Block Recorder couldn’t start${_rr_r:+ ($_rr_r)}"
          reply false record_failed '❌ The Recorder couldn’t start. Another app may already use ports 443 and 80 on this device.'
          return 0
          ;;
      esac
      _rr_p=${_rr_r#ok }
      _rr_p=${_rr_p%% missed*}
      log INFO "Block Recorder started for $(dur_text "$_rr_m")"
      reply true recording "🎬 Recording for $(dur_text "$_rr_m"). Open the app or website that misbehaves, then come back here." "{\"started\":$_rr_s,\"until\":$_rr_e,\"ports\":\"$_rr_p\"}"
      ;;
    stop)
      if ! rec_alive; then reply false not_recording 'ℹ️ The Recorder isn’t running.'; return 0; fi
      rec_stop
      rec_state
      printf '%s\n%s\n' "$R_RECSTART" "$(now)" > "$RECD/state"
      log INFO "Block Recorder stopped"
      reply true stopped '⏹️ Recording stopped.'
      ;;
    clear)
      rec_stop
      rec_files
      rm -f "$RECD/state"
      reply true cleared '🧹 The recording was cleared.'
      ;;
    *) reply false invalid_value '❌ Use record start <minutes>, record stop or record clear.' ;;
  esac
}

cmd_feed() {
  rec_state
  _fd_r=false
  rec_alive && _fd_r=true
  _fd_a='[]'
  if [ -s "$RECD/feed" ]; then
    cfg_load
    rec_sources
    _fd_a=$(awk -v pk=/data/system/packages.list -v srcf="$RECD/src" "$AWK_FEED" "$RECD/feed" 2>/dev/null)
    case $_fd_a in '['*']') ;; *) _fd_a='[]' ;; esac
  fi
  reply true feed '' "{\"recording\":$_fd_r,\"started\":$R_RECSTART,\"until\":$R_RECEND,\"now\":$(now),\"apps\":$_fd_a}"
}

browser_doh() {
  R_DOH=
  for _bd_f in /data/data/"$1"/app_*/"Local State"; do
    [ -f "$_bd_f" ] || continue
    R_DOH=$(awk '{ i = index($0, "\"dns_over_https\""); if (i) { s = substr($0, i, 600); if (match(s, /"mode":"[a-z]+"/)) { print substr(s, RSTART + 8, RLENGTH - 9); exit } } }' "$_bd_f" 2>/dev/null)
    [ -n "$R_DOH" ] || R_DOH=automatic
    return 0
  done
  for _bd_f in /data/data/"$1"/files/mozilla/*/prefs.js; do
    [ -f "$_bd_f" ] || continue
    _bd_m=$(sed -n 's/^user_pref("network\.trr\.mode", *\([0-9]\));.*/\1/p' "$_bd_f" 2>/dev/null | tail -n 1)
    case $_bd_m in
      2) R_DOH=increased ;;
      3) R_DOH=max ;;
      *) R_DOH=off ;;
    esac
    return 0
  done
  return 1
}

umount_fix() {
  case $MGR_NAME in
    KernelSU* | SukiSU*) R_FIX="Make sure to disable Umount for Chrome: open $MGR_NAME → Superuser → $1 and turn off Umount modules. Do the same for every browser you use." ;;
    APatch) R_FIX="Open APatch → Superuser → $1 and turn off Exclude modifications. Do the same for every browser you use." ;;
    Magisk) R_FIX="It’s on Magisk’s DenyList, or a module such as Shamiko hides modules from it. Open Magisk → Settings → Configure DenyList and uncheck it." ;;
    *) R_FIX="Your root manager hides modules from it. Turn that off for your browsers." ;;
  esac
}

cmd_ptest() {
  DG=; DG_OK=0; DG_WARN=0; DG_ERR=0
  cfg_load
  detect_manager
  applied_state
  _pt_on=0
  [ "$C_ENABLED" = 1 ] && [ "$C_SETUP" = ready ] && [ "$R_APPLIED" = applied ] && _pt_on=1
  _pt_res=skipped
  if [ "$_pt_on" = 1 ]; then
    _pt_d=$(awk -v f="$C_FAMN" 'NR > f + 2 && $1 == "0.0.0.0" { print $2; exit }' "$HOSTS" 2>/dev/null)
    _pt_ip=
    if [ -n "$_pt_d" ]; then
      fetch_ready && _pt_ip=$(java_run 20 resolve "$_pt_d" | awk -v d="$_pt_d" '$1 == d { print $2; exit }')
      if [ -z "$_pt_ip" ] || [ "$_pt_ip" = - ]; then
        _pt_ip=$(ping -c 1 -W 2 "$_pt_d" 2>&1 | sed -n '1s/^PING [^(]*(\([0-9a-fA-F.:]*\)).*/\1/p')
      fi
    fi
    case $_pt_ip in
      0.0.0.0* | 127.* | ::* | 0:0:0:0:0:0:0:0*)
        _pt_res=ok
        diag_add ok resolver '🧭 System resolver' "Apps that ask Android for $_pt_d get 0.0.0.0, so the block works."
        ;;
      '' | -)
        _pt_res=unknown
        diag_add warn resolver '🧭 System resolver' "The test lookup of ${_pt_d:-a blocked domain} gave no answer, so it couldn’t be checked."
        ;;
      *)
        _pt_res=bypass
        diag_add err resolver '🧭 System resolver' "Android answered $_pt_d with $_pt_ip instead of 0.0.0.0, so blocked domains still load. Reboot, or tap Repair."
        ;;
    esac
  else
    diag_add warn resolver '🧭 System resolver' 'Blocking isn’t active right now, so it couldn’t be tested. Turn it on (and reboot if asked), then run the test again.'
  fi
  live_hosts
  _pt_sz=$(fsize "$HOSTS")
  _pt_dl=
  if [ "$MGR_NAME" = Magisk ] && has magisk && magisk --denylist status > /dev/null 2>&1; then
    _pt_dl=$(magisk --denylist ls 2>/dev/null | cut -d'|' -f1 | sort -u | tr '\n' ' ')
  fi
  _pt_seen=; _pt_chk=; _pt_hid=; _pt_hid1=; _pt_norun=; _pt_doh=; _pt_dohw=
  printf '%s\n' "$BROWSERS" | tr '|' '\n' > "$TMPD/browsers"
  while read -r _pt_p _pt_n; do
    [ -n "$_pt_p" ] && [ -d "/data/data/$_pt_p" ] || continue
    _pt_seen="$_pt_seen${_pt_seen:+, }$_pt_n"
    if browser_doh "$_pt_p"; then
      case $R_DOH in
        secure) _pt_doh="$_pt_doh${_pt_doh:+, }$_pt_n" ;;
        max | increased) _pt_dohw="$_pt_dohw${_pt_dohw:+, }$_pt_n" ;;
      esac
    fi
    [ "$_pt_on" = 1 ] || continue
    _pt_pid=$(pidof "$_pt_p" 2>/dev/null)
    _pt_pid=${_pt_pid%% *}
    if is_num "$_pt_pid"; then
      _pt_f=/proc/$_pt_pid/root/system/etc/hosts
      if [ "$_pt_f" -ef "$R_LIVE" ] || [ "$(stat -L -c %s "$_pt_f" 2>/dev/null)" = "$_pt_sz" ]; then
        _pt_chk="$_pt_chk${_pt_chk:+, }$_pt_n"
      else
        _pt_hid="$_pt_hid${_pt_hid:+, }$_pt_n"
        [ -n "$_pt_hid1" ] || _pt_hid1=$_pt_n
      fi
    elif word_in "$_pt_p" "$_pt_dl"; then
      _pt_hid="$_pt_hid${_pt_hid:+, }$_pt_n"
      [ -n "$_pt_hid1" ] || _pt_hid1=$_pt_n
    else
      _pt_norun="$_pt_norun${_pt_norun:+, }$_pt_n"
    fi
  done < "$TMPD/browsers"
  rm -f "$TMPD/browsers"
  if [ -z "$_pt_seen" ]; then
    diag_add info browsers '🌐 Browsers' 'No common browser was found on this device.'
  elif [ "$_pt_on" = 1 ]; then
    if [ -n "$_pt_hid" ]; then
      umount_fix "$_pt_hid1"
      diag_add err visibility '🙈 Browsers that can’t see StevenBlock' "$_pt_hid can’t see StevenBlock’s hosts file, so ads may still show there. $R_FIX"
    fi
    [ -n "$_pt_chk" ] && diag_add ok visibility '👀 Browsers that see StevenBlock' "$_pt_chk."
    if [ -n "$_pt_norun" ]; then
      _pt_nn=$(printf '%s\n' "$_pt_norun" | awk -F', ' '{ print NF }')
      diag_add info notrunning '💤 Not running' "$_pt_norun $(plural "$_pt_nn" "isn’t" "aren’t") running, so $(plural "$_pt_nn" it they) couldn’t be checked. Open $(plural "$_pt_nn" it them), then run the test again."
    fi
  else
    diag_add info browsers '🌐 Browsers' "Found: $_pt_seen."
  fi
  if [ -n "$_pt_doh" ]; then
    diag_add err securedns '🔐 Secure DNS' "Secure DNS with a custom provider is on in $_pt_doh, so it skips the hosts file. Open its Settings → Privacy and security → Use secure DNS and turn it off."
  fi
  if [ -n "$_pt_dohw" ]; then
    diag_add warn securedns '🔐 DNS over HTTPS' "DNS over HTTPS is on in $_pt_dohw, so it may skip the hosts file. Open its Settings → Privacy and security → DNS over HTTPS and choose Off."
  fi
  if [ -n "$_pt_seen" ] && [ -z "$_pt_doh$_pt_dohw" ]; then
    diag_add ok securedns '🔐 Secure DNS' 'No browser uses its own secure DNS provider.'
  fi
  guard_detect
  [ -n "$R_GUARD" ] && diag_add ok privatedns '🔏 Private DNS' "Android’s Private DNS is on. That’s fine: Android reads the hosts file before it asks $R_GUARD."
  _pt_ks=false
  case $MGR_NAME in
    KernelSU* | SukiSU*)
      _pt_ks=true
      [ -n "$_pt_hid" ] || diag_add info umount '⚠️ Umount for Chrome' "Make sure to disable Umount for Chrome. Open $MGR_NAME → Superuser → Chrome and turn off Umount modules, otherwise ads may keep showing in Chrome."
      ;;
  esac
  printf 'TIME=%s\nHIDDEN=%s\nDOH=%s\nRESOLVER=%s\n' "$(now)" "$_pt_hid" "$_pt_doh${_pt_doh:+${_pt_dohw:+, }}$_pt_dohw" "$_pt_res" > "$PTESTF" 2>/dev/null
  js "$_pt_hid"; _pt_hj=$JS
  log INFO "Protection Test: resolver $_pt_res${_pt_hid:+, hidden from $_pt_hid}${_pt_doh:+, secure DNS in $_pt_doh}"
  reply true ptest '' "{\"checks\":[${DG%,}],\"summary\":{\"ok\":$DG_OK,\"warn\":$DG_WARN,\"err\":$DG_ERR},\"hidden\":$_pt_hj,\"ksu\":$_pt_ks,\"resolver\":\"$_pt_res\"}"
}

cmd_bench() {
  cfg_load
  applied_state
  if [ "$C_ENABLED" != 1 ] || [ "$C_SETUP" != ready ] || [ "$R_APPLIED" != applied ]; then
    reply false not_applied '⚡ The speed test needs active blocking. Turn blocking on (and reboot if asked) first.'
    return 0
  fi
  if ! fetch_ready; then
    reply false no_helper '❌ The speed test needs StevenBlock’s Android helper, which can’t start on this device.'
    return 0
  fi
  if [ "$C_DOMAINS" -lt 100 ]; then
    reply false too_small '⚡ Your hosts file is too small to measure.'
    return 0
  fi
  {
    awk -v f="$C_FAMN" 'NR > f + 2 && $1 == "0.0.0.0" { n++; if (n <= 2) print "w " $2; else if (n <= 14) print "f " $2; else exit }' "$HOSTS"
    tail -n 12 "$HOSTS" | awk '$1 == "0.0.0.0" { print "b " $2 }'
  } > "$TMPD/bench.in" 2>/dev/null
  _bh_o=$(java_run 120 bench "$TMPD/bench.in")
  rm -f "$TMPD/bench.in"
  _bh_f=; _bh_b=; _bh_x=0
  set -- $_bh_o
  while [ "$#" -ge 2 ]; do
    case $1 in
      front) _bh_f=$2 ;;
      back) _bh_b=$2 ;;
      missed) _bh_x=$2 ;;
    esac
    shift 2
  done
  case $_bh_f$_bh_b in
    '' | *[!0-9.]*)
      reply false bench_failed '❌ The speed test couldn’t measure your hosts file. Please try again.'
      return 0
      ;;
  esac
  _bh_d=$(awk -v f="$_bh_f" -v b="$_bh_b" 'BEGIN { d = b - f; if (d < 0) d = 0; printf "%.1f", d }')
  _bh_v=$(awk -v d="$_bh_d" 'BEGIN { if (d < 8) print "fast"; else if (d < 30) print "fine"; else print "slow" }')
  _bh_s=$(fsize "$HOSTS")
  printf 'TIME=%s\nFRONT=%s\nBACK=%s\nDELTA=%s\nSIZE=%s\nDOMAINS=%s\nVERDICT=%s\n' "$(now)" "$_bh_f" "$_bh_b" "$_bh_d" "$_bh_s" "$C_DOMAINS" "$_bh_v" > "$BENCHF" 2>/dev/null
  case $_bh_v in
    fast) _bh_m="⚡ Fast. A lookup near the end of your $(fmt_mb "$_bh_s") hosts file takes about $_bh_d ms longer than one near the start. Nothing to worry about." ;;
    fine) _bh_m="👍 Fine. A lookup near the end of your $(fmt_mb "$_bh_s") hosts file takes about $_bh_d ms longer than one near the start." ;;
    *) _bh_m="🐢 Slow. A lookup near the end of your $(fmt_mb "$_bh_s") hosts file takes about $_bh_d ms longer than one near the start. A smaller list would make apps load faster on this ROM." ;;
  esac
  log INFO "Lookup speed: ${_bh_f} ms at the start, ${_bh_b} ms at the end of the hosts file"
  reply true bench "$_bh_m" "{\"front\":$_bh_f,\"back\":$_bh_b,\"delta\":$_bh_d,\"size\":$_bh_s,\"domains\":$C_DOMAINS,\"verdict\":\"$_bh_v\",\"missed\":${_bh_x:-0}}"
}

adv_add() {
  word_in "$1" "$C_DISMISS" && return 0
  js "$4"; _av_t=$JS
  js "$7"; _av_l=$JS
  AD="$AD{\"id\":\"$1\",\"level\":\"$2\",\"icon\":\"$3\",\"text\":$_av_t,\"cmd\":\"$5\",\"arg\":\"$6\",\"label\":$_av_l},"
}

cmd_advice() {
  AD=
  cfg_load
  _av_list=$L_NAME
  _av_retired=$L_WARN
  if [ "$C_SETUP" = ready ] && [ "$C_ENABLED" = 1 ]; then
    device_addon
    if [ -n "$R_DEVADDON" ] && ! word_in "$R_DEVADDON" "$C_ADDONS" && list_info "$R_DEVADDON"; then
      adv_add "device-$R_DEVADDON" tip '📱' "Your phone has telemetry built in. The $L_NAME add-on blocks it." addons "$(printf '%s' "$C_ADDONS $R_DEVADDON" | sed 's/^ //' | tr ' ' ',')" '➕ Turn it on'
    fi
    stats_read
    for _av_i in $C_ADDONS; do
      word_in "$_av_i" "$C_FAMADD" && continue
      [ "$C_FAMILY" = 1 ] && word_in "$_av_i" "$FAMILY_ADDONS" && continue
      list_info "$_av_i" || continue
      [ "$L_CUSTOM" = 1 ] && continue
      addon_added "$_av_i"
      is_num "$R_ADDED" || continue
      [ "$R_ADDED" -lt 10 ] || continue
      _av_k=
      for _av_j in $C_ADDONS; do [ "$_av_j" = "$_av_i" ] || _av_k="$_av_k,$_av_j"; done
      adv_add "overlap-$_av_i" tip '🧩' "$L_NAME adds only $R_ADDED $(plural "$R_ADDED" domain domains) on top of $_av_list. You can turn it off." addons "${_av_k#,}" '➖ Turn it off'
    done
    if [ -s "$UNUSEDF" ]; then
      awk '$1 == "a" { print $2 }' "$UNUSEDF" > "$TMPD/adv.a" 2>/dev/null
      awk '$1 == "b" { print $2 }' "$UNUSEDF" > "$TMPD/adv.b" 2>/dev/null
      _av_ua=0; _av_ub=0
      [ -s "$TMPD/adv.a" ] && _av_ua=$(grep -cxFf "$TMPD/adv.a" "$ALLOWF" 2>/dev/null)
      [ -s "$TMPD/adv.b" ] && _av_ub=$(grep -cxFf "$TMPD/adv.b" "$BLOCKF" 2>/dev/null)
      rm -f "$TMPD/adv.a" "$TMPD/adv.b"
      is_num "$_av_ua" || _av_ua=0
      is_num "$_av_ub" || _av_ub=0
      [ "$_av_ua" -gt 0 ] && adv_add unused-allow tip '🧹' "$_av_ua allow $(plural "$_av_ua" rule rules) don’t match anything on your current lists." rules-prune allow '🧹 Remove them'
      [ "$_av_ub" -gt 0 ] && adv_add redundant-block tip '🧹' "$_av_ub block $(plural "$_av_ub" rule rules) are already covered by your lists." rules-prune block '🧹 Remove them'
    fi
    _av_age=$((($(now) - C_UPDATED) / 86400))
    if [ "$C_AUTO" = 0 ] && [ "$C_UPDATED" -gt 0 ] && [ "$_av_age" -ge "$STALE_DAYS" ]; then
      adv_add stale warn '🕒' "Your lists are $_av_age days old. Turn on daily updates to stay protected." set autoupdate:1 '🔄 Update daily'
    fi
    [ "$C_LIVE" = 0 ] && adv_add live-off tip '⚡' 'Live apply is off, so every change needs a reboot.' set live:1 '⚡ Turn it on'
    [ "$_av_retired" = retired ] && adv_add "retired-$C_LIST" warn '📋' "$_av_list isn’t maintained anymore. Pick another main list." ui lists '📋 Show lists'
  fi
  if ptest_load; then
    [ -n "$T_HIDDEN" ] && adv_add hidden warn '🙈' "$T_HIDDEN can’t see StevenBlock’s hosts file, so ads may still show there." ui ptest '🛡️ Show the fix'
    [ -n "$T_DOH" ] && adv_add securedns warn '🔐' "Secure DNS in $T_DOH skips StevenBlock’s hosts file." ui ptest '🛡️ Show the fix'
  fi
  if bench_load && [ "$B_VERDICT" = slow ]; then
    adv_add slow tip '🐢' "Lookups take about $B_DELTA ms longer with your current hosts file. A smaller list would be faster." ui lists '📋 Show lists'
  fi
  cat_notices > "$TMPD/notices" 2>/dev/null
  while IFS='|' read -r _av_n _av_v _av_x; do
    [ -n "$_av_n" ] || continue
    adv_add "notice-$_av_n" "$_av_v" '📣' "$_av_x" '' '' ''
  done < "$TMPD/notices"
  rm -f "$TMPD/notices"
  reply true advice '' "{\"items\":[${AD%,}]}"
}

cmd_advice_dismiss() {
  case ${1:-} in '' | *[!a-z0-9._-]*) reply false invalid_value '❌ Unknown suggestion.'; return 0 ;; esac
  lock_wait "$LOCKD" || { busy_reply; return 0; }
  cfg_load
  word_in "$1" "$C_DISMISS" || C_DISMISS="$C_DISMISS $1"
  C_DISMISS=$(printf '%s' "$C_DISMISS" | tr ' ' '\n' | awk 'NF' | tail -n 40 | tr '\n' ' ')
  C_DISMISS=${C_DISMISS% }
  cfg_save
  lock_drop "$LOCKD"
  reply true dismissed '👌 Hidden.'
}

snap_take() {
  [ -d "$HISTD" ] || mkdir -p "$HISTD" 2>/dev/null || return 0
  _sn_t=$(now)
  _sn_l=$(ls "$HISTD" 2>/dev/null | grep '\.txt$' | sort | tail -n 1)
  _sn_e=${_sn_l%%.*}
  _sn_n=100
  if is_num "$_sn_e" && [ "$_sn_e" -ge "$_sn_t" ]; then
    _sn_n=${_sn_l#*.}
    _sn_n=${_sn_n%.txt}
    _sn_t=$_sn_e
    if is_num "$_sn_n" && [ "${#_sn_n}" = 3 ] && [ "$_sn_n" -lt 999 ]; then
      _sn_n=$((_sn_n + 1))
    else
      _sn_t=$((_sn_e + 1))
      _sn_n=100
    fi
  fi
  _sn_f=$HISTD/$_sn_t.$_sn_n.txt
  {
    printf 'stevenblock-snapshot 1\nnote %s\nlist %s\naddons %s\npacks %s\n' "$(printf '%s' "$1" | tr -d '\000-\037')" "$C_LIST" "$C_ADDONS" "$C_PACKS"
    printf 'family %s %s %s\n' "$C_FAMILY" "$C_FAMYT" "$(printf '%s' "$C_FAMADD" | tr ' ' ',')"
    awk 'NF { print "allow " $1 }' "$ALLOWF" 2>/dev/null
    awk 'NF { print "block " $1 }' "$BLOCKF" 2>/dev/null
    awk -F'|' -v now="$(now)" '$1 ~ /^[0-9]+$/ && $1 > now && ($2 == "a" || $2 == "b") && $3 != "" { print "temp " $1 " " $2 " " $3 }' "$TEMPF" 2>/dev/null
    :
  } > "$_sn_f.tmp" 2>/dev/null || { rm -f "$_sn_f.tmp"; return 0; }
  if [ -n "$_sn_l" ] && cmp -s "$HISTD/$_sn_l" "$_sn_f.tmp"; then
    rm -f "$_sn_f.tmp"
    return 0
  fi
  mv -f "$_sn_f.tmp" "$_sn_f" 2>/dev/null || return 0
  _sn_n=$(ls "$HISTD" 2>/dev/null | grep -c '\.txt$')
  if is_num "$_sn_n" && [ "$_sn_n" -gt "$HIST_MAX" ]; then
    ls "$HISTD" | grep '\.txt$' | sort | head -n $((_sn_n - HIST_MAX)) | while IFS= read -r _sn_o; do
      rm -f "$HISTD/$_sn_o"
    done
  fi
  return 0
}

snap_read() {
  SN_LIST=; SN_ADDONS=; SN_PACKS=; SN_FAM=0; SN_FAMYT=strict; SN_FAMADD=; SN_OK=0
  [ -f "$1" ] || return 1
  awk -v now="$(now)" -v fa="$TMPD/snap.allow" -v fb="$TMPD/snap.block" -v ft="$TMPD/snap.temp" '
BEGIN { printf "" > fa; printf "" > fb; printf "" > ft }
NR == 1 { ok = ($0 == "stevenblock-snapshot 1"); next }
!ok { exit }
$1 == "note" { sub(/^note ?/, ""); print "NOTE=" $0; next }
$1 == "list" { print "LIST=" $2; next }
$1 == "addons" { sub(/^addons ?/, ""); print "ADDONS=" $0; next }
$1 == "packs" { sub(/^packs ?/, ""); print "PACKS=" $0; next }
$1 == "family" { print "FAM=" $2; print "FAMYT=" $3; print "FAMADD=" $4; next }
$1 == "allow" && NF == 2 { print $2 > fa; next }
$1 == "block" && NF == 2 { print $2 > fb; next }
$1 == "temp" && NF == 4 && $2 ~ /^[0-9]+$/ && $2 > now && ($3 == "a" || $3 == "b") { print $2 "|" $3 "|" $4 > ft; next }
END { print "OK=" (ok ? 1 : 0) }' "$1" > "$TMPD/snap.vars" 2>/dev/null || return 1
  while IFS= read -r _sr_l; do
    _sr_v=${_sr_l#*=}
    case ${_sr_l%%=*} in
      OK) SN_OK=$_sr_v ;;
      LIST) SN_LIST=$_sr_v ;;
      ADDONS) SN_ADDONS=$_sr_v ;;
      PACKS) SN_PACKS=$_sr_v ;;
      FAM) SN_FAM=$_sr_v ;;
      FAMYT) SN_FAMYT=$_sr_v ;;
      FAMADD) SN_FAMADD=$_sr_v ;;
    esac
  done < "$TMPD/snap.vars"
  rm -f "$TMPD/snap.vars"
  [ "$SN_OK" = 1 ] || return 1
  list_info "$SN_LIST" && [ "$L_KIND" = base ] || return 1
  addons_clean "$SN_ADDONS"
  SN_ADDONS=$R_ADDONS
  packs_clean "$SN_PACKS"
  SN_PACKS=$R_PACKS
  [ "$SN_FAM" = 1 ] || SN_FAM=0
  [ "$SN_FAMYT" = moderate ] || SN_FAMYT=strict
  case $SN_FAMADD in *[!a-z0-9,-]*) SN_FAMADD= ;; esac
  return 0
}

history_forget() { rm -rf "${HUNDOD:?}" 2>/dev/null; return 0; }

history_keep() {
  history_forget
  mkdir -p "$HUNDOD" 2>/dev/null || return 0
  cp -f "$ALLOWF" "$HUNDOD/allow" 2>/dev/null
  cp -f "$BLOCKF" "$HUNDOD/block" 2>/dev/null
  cp -f "$TEMPF" "$HUNDOD/temp" 2>/dev/null
  printf '%s\n' "$C_PACKS" > "$HUNDOD/packs" 2>/dev/null
  if [ -n "$1" ]; then
    cp -f "$2" "$HUNDOD/snap" 2>/dev/null
    printf '%s\n' "$1" > "$HUNDOD/name" 2>/dev/null
  fi
  return 0
}

history_revert() {
  [ -d "$HUNDOD" ] || return 0
  if [ -f "$HUNDOD/allow" ] && [ -f "$HUNDOD/block" ] && [ -f "$HUNDOD/temp" ] && [ -f "$HUNDOD/packs" ]; then
    mv -f "$HUNDOD/allow" "$ALLOWF"
    mv -f "$HUNDOD/block" "$BLOCKF"
    mv -f "$HUNDOD/temp" "$TEMPF"
    cfg_load
    read -r C_PACKS < "$HUNDOD/packs"
    packs_clean "$C_PACKS"
    C_PACKS=$R_PACKS
    cfg_save
    _hv=
    [ -f "$HUNDOD/name" ] && read -r _hv < "$HUNDOD/name"
    case $_hv in
      '' | *[!0-9.tx]*) ;;
      *) [ -f "$HUNDOD/snap" ] && mv -f "$HUNDOD/snap" "$HISTD/$_hv" ;;
    esac
  fi
  history_forget
}

history_apply() {
  if ! snap_read "$1"; then
    lock_drop "$LOCKD"
    reply false invalid_snapshot '❌ That saved setup couldn’t be read.'
    return 1
  fi
  {
    awk 'NF { print "a\t" $1 }' "$TMPD/snap.allow"
    awk 'NF { print "b\t" $1 }' "$TMPD/snap.block"
  } > "$TMPD/rules.in" 2>/dev/null
  if ! rules_engine replace "$TMPD/rules.in"; then
    rules_done
    lock_drop "$LOCKD"
    reply false write_failed '❌ Couldn’t restore your rules. Nothing was changed.'
    return 1
  fi
  [ -n "$2" ] && snap_take "$2"
  history_keep "${3:-}" "$1"
  rules_commit || { rules_done; history_revert; lock_drop "$LOCKD"; reply false write_failed '❌ Couldn’t restore your rules. Nothing was changed.'; return 1; }
  awk -F'|' 'NF == 3' "$TMPD/snap.temp" > "$TEMPF" 2>/dev/null
  rm -f "$TMPD/snap.allow" "$TMPD/snap.block" "$TMPD/snap.temp"
  rules_done
  _ha_o="$C_LIST|$C_ADDONS|$C_PACKS|$C_FAMILY|$C_FAMYT|$C_FAMADD|$C_TRIAL|$C_TRIALPREV|$C_TRIALEND"
  _ha_same=1
  [ "$C_LIST" = "$SN_LIST" ] || _ha_same=0
  [ "$C_FAMILY" = "$SN_FAM" ] && [ "$C_FAMYT" = "$SN_FAMYT" ] || _ha_same=0
  for _ha_a in $SN_ADDONS; do word_in "$_ha_a" "$C_ADDONS" || _ha_same=0; done
  for _ha_a in $C_ADDONS; do word_in "$_ha_a" "$SN_ADDONS" || _ha_same=0; done
  C_PACKS=$SN_PACKS
  cfg_save
  if [ "$_ha_same" = 0 ] && [ "$C_ENABLED" = 1 ]; then
    if start_job history "$SN_LIST" "$SN_ADDONS" "$SN_FAM:$SN_FAMYT:$SN_FAMADD"; then
      timer_sync
      job_reply '🕘 Bringing back your earlier setup…'
      return 0
    fi
    history_revert
    spawn_failed_reply
    return 1
  fi
  if [ "$_ha_same" = 0 ]; then
    C_LIST=$SN_LIST; C_ADDONS=$SN_ADDONS; C_FAMILY=$SN_FAM; C_FAMYT=$SN_FAMYT
    C_FAMADD=$(printf '%s' "$SN_FAMADD" | tr ',' ' ')
    C_TRIAL=; C_TRIALPREV=; C_TRIALEND=0
    cfg_save
  fi
  if ! rebuild; then
    _ha_s=$RB_STATE
    cfg_load
    IFS='|' read -r C_LIST C_ADDONS C_PACKS C_FAMILY C_FAMYT C_FAMADD C_TRIAL C_TRIALPREV C_TRIALEND << EOF
$_ha_o
EOF
    cfg_save
    history_revert
    rebuild
    lock_drop "$LOCKD"
    log ERROR "Rebuilding the hosts file failed while going back to an earlier setup; nothing was changed"
    reply false "$_ha_s" '❌ Couldn’t rebuild the hosts file, so your setup was kept as it is.'
    return 1
  fi
  history_forget
  lock_drop "$LOCKD"
  timer_sync
  change_note
  rules_json
  reply true restored "🕘 Your earlier setup is back.$R_NOTE" "{\"rules\":$R_RULES}"
  return 0
}

cmd_history() {
  _hs='[]'
  _hs_f=$(ls "$HISTD" 2>/dev/null | grep '\.txt$' | sort -r | sed "s|^|$HISTD/|")
  if [ -n "$_hs_f" ]; then
    _hs=$(awk -v now="$(now)" "$AWK_HIST" $_hs_f 2>/dev/null)
    case $_hs in '['*']') ;; *) _hs='[]' ;; esac
  fi
  reply true history '' "{\"items\":$_hs,\"max\":$HIST_MAX}"
}

cmd_history_restore() {
  case ${1:-} in
    [0-9]*.[0-9]*) ;;
    *) reply false invalid_snapshot '❌ Unknown entry.'; return 0 ;;
  esac
  case $1 in *[!0-9.]*) reply false invalid_snapshot '❌ Unknown entry.'; return 0 ;; esac
  [ -f "$HISTD/$1.txt" ] || { reply false invalid_snapshot '❌ That entry isn’t in your history anymore.'; return 0; }
  job_lock || return 0
  _hr_c=$(fmt_clock "${1%%.*}")
  log INFO "Restoring the setup from before a change at $_hr_c"
  history_apply "$HISTD/$1.txt" "Restored the setup from $_hr_c"
}

cmd_undo() {
  _ud=$(ls "$HISTD" 2>/dev/null | grep '\.txt$' | sort | tail -n 1)
  [ -n "$_ud" ] || { reply false nothing_to_undo 'ℹ️ There is nothing to undo.'; return 0; }
  job_lock || return 0
  if ! mv -f "$HISTD/$_ud" "$TMPD/undo.snap" 2>/dev/null; then
    lock_drop "$LOCKD"
    reply false nothing_to_undo 'ℹ️ There is nothing to undo.'
    return 0
  fi
  log INFO "Undo: going back to the setup before the last change"
  history_apply "$TMPD/undo.snap" '' "$_ud"
  rm -f "$TMPD/undo.snap"
  return 0
}

id_new() {
  _in=$(printf '%s %s %s' "$1" "$(now)" "$$" | md5sum 2>/dev/null | cut -c1-6)
  case $_in in [0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]) R_ID=$1-$_in; return 0 ;; esac
  _in=$(printf '%s %s %s' "$1" "$(now)" "$$" | cksum 2>/dev/null | awk '{ printf "%06x", $1 % 16777216 }')
  R_ID=$1-$_in
}

prof_load() {
  P_NAME=; P_LIST=; P_ADDONS=
  case ${1:-} in
    base) _pf=$PROFD/.base ;;
    p-[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]) _pf=$PROFD/$1.txt ;;
    *) return 1 ;;
  esac
  [ -f "$_pf" ] || return 1
  while IFS= read -r _pf_l || [ -n "$_pf_l" ]; do
    case $_pf_l in
      'name '*) P_NAME=${_pf_l#name } ;;
      'list '*) P_LIST=${_pf_l#list } ;;
      addons*) P_ADDONS=${_pf_l#addons} ;;
    esac
  done < "$_pf"
  list_info "$P_LIST" && [ "$L_KIND" = base ] || return 1
  addons_clean "$P_ADDONS"
  P_ADDONS=$R_ADDONS
  return 0
}

prof_write() {
  printf 'name %s\nlist %s\naddons %s\n' "$2" "$3" "$4" > "$1.tmp" 2>/dev/null && mv -f "$1.tmp" "$1"
}

own_addons() {
  R_OWN=
  for _oa in $C_ADDONS; do word_in "$_oa" "$C_FAMADD" || R_OWN="$R_OWN $_oa"; done
  R_OWN=${R_OWN# }
}

same_set() {
  for _ss_x in $1; do word_in "$_ss_x" "$2" || return 1; done
  for _ss_x in $2; do word_in "$_ss_x" "$1" || return 1; done
  return 0
}

name_clean() {
  R_NAME=$(printf '%s' "$1" | tr -cd 'A-Za-z0-9 ._()+&\200-\377-')
  R_NAME=${R_NAME#"${R_NAME%%[! ]*}"}
  R_NAME=${R_NAME%"${R_NAME##*[! ]}"}
  _nc_c=$(printf '%s' "$R_NAME" | tr -d '\200-\277' | wc -c)
  [ -n "$R_NAME" ] && [ "$((_nc_c + 0))" -le 24 ]
}

cmd_profiles() {
  _pr=
  for _pr_f in "$PROFD"/p-*.txt; do
    [ -f "$_pr_f" ] || continue
    _pr_i=${_pr_f##*/}
    _pr_i=${_pr_i%.txt}
    prof_load "$_pr_i" || continue
    js "$P_NAME"; _pr_n=$JS
    list_info "$P_LIST"
    js "$L_NAME"; _pr_l=$JS
    words_json "$P_ADDONS"
    _pr="$_pr{\"id\":\"$_pr_i\",\"name\":$_pr_n,\"list\":\"$P_LIST\",\"listName\":$_pr_l,\"addons\":$R_WORDS},"
  done
  _sc=
  if [ -s "$SCHEDF" ]; then
    _sc=$(awk -F'|' 'NF == 5 && $1 ~ /^s-[0-9a-f]+$/ { printf "{\"id\":\"%s\",\"days\":\"%s\",\"start\":\"%s\",\"end\":\"%s\",\"profile\":\"%s\"},", $1, $2, $3, $4, $5 }' "$SCHEDF")
  fi
  cfg_load
  _pr_b=false
  [ -f "$PROFD/.base" ] && _pr_b=true
  reply true profiles '' "{\"profiles\":[${_pr%,}],\"schedules\":[${_sc%,}],\"active\":\"$C_SCHEDACT\",\"base\":$_pr_b,\"max\":$PROFILE_MAX,\"schedMax\":$SCHED_MAX}"
}

cmd_profile_save() {
  if ! name_clean "${1:-}"; then
    reply false invalid_name '✏️ Give the profile a name of up to 24 characters.'
    return 0
  fi
  _ps_n=$R_NAME
  _ps_i=${2:-}
  if [ -n "$_ps_i" ]; then
    case $_ps_i in p-[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]) ;; *) reply false invalid_profile '❌ Unknown profile.'; return 0 ;; esac
    [ -f "$PROFD/$_ps_i.txt" ] || { reply false invalid_profile '❌ Unknown profile.'; return 0; }
  else
    _ps_c=$(ls "$PROFD" 2>/dev/null | grep -c '^p-.*\.txt$')
    if is_num "$_ps_c" && [ "$_ps_c" -ge "$PROFILE_MAX" ]; then
      reply false profile_limit "📦 You can keep up to $PROFILE_MAX profiles. Delete one first."
      return 0
    fi
    id_new p
    _ps_i=$R_ID
  fi
  cfg_load
  own_addons
  mkdir -p "$PROFD" 2>/dev/null
  if ! prof_write "$PROFD/$_ps_i.txt" "$_ps_n" "$C_LIST" "$R_OWN"; then
    reply false write_failed '❌ Couldn’t save the profile.'
    return 0
  fi
  log INFO "Profile saved: $_ps_n ($L_NAME)"
  reply true profile_saved "💾 Saved your current lists as $_ps_n." "{\"id\":\"$_ps_i\"}"
}

cmd_profile_put() {
  if ! name_clean "${1:-}"; then reply false invalid_name '✏️ Give the profile a name of up to 24 characters.'; return 0; fi
  _pp_n=$R_NAME
  if ! list_info "${2:-}" || [ "$L_KIND" != base ]; then reply false invalid_list '❌ Unknown list.'; return 0; fi
  addons_clean "$(printf '%s' "${3:-}" | tr ',' ' ')"
  _pp_c=$(ls "$PROFD" 2>/dev/null | grep -c '^p-.*\.txt$')
  if is_num "$_pp_c" && [ "$_pp_c" -ge "$PROFILE_MAX" ]; then
    reply false profile_limit "📦 You can keep up to $PROFILE_MAX profiles. Delete one first."
    return 0
  fi
  id_new p
  mkdir -p "$PROFD" 2>/dev/null
  prof_write "$PROFD/$R_ID.txt" "$_pp_n" "$2" "$R_ADDONS" || { reply false write_failed '❌ Couldn’t save the profile.'; return 0; }
  reply true profile_saved "💾 Profile $_pp_n saved." "{\"id\":\"$R_ID\"}"
}

cmd_profile_apply() {
  if ! prof_load "${1:-}" || [ "$1" = base ]; then reply false invalid_profile '❌ Unknown profile.'; return 0; fi
  cfg_load
  if [ "$C_ENABLED" != 1 ]; then reply false blocker_disabled '⏻ Enable the blocker first.'; return 0; fi
  own_addons
  if [ "$P_LIST" = "$C_LIST" ] && same_set "$P_ADDONS" "$R_OWN" && [ "$C_SETUP" = ready ] && sources_ready; then
    reply true unchanged "✅ $P_NAME is already active."
    return 0
  fi
  list_info "$P_LIST"
  if [ "$L_TLS13" = 1 ] && ! tls13_ok; then
    reply false tls13_required "🔒 $L_NAME only accepts TLS 1.3 connections, which the downloader on this device can’t make."
    return 0
  fi
  lock_take "$LOCKD" || { busy_reply; return 0; }
  snap_take "Applied the profile $P_NAME"
  log INFO "Applying the profile $P_NAME"
  if start_job profile "$P_LIST" "$P_ADDONS"; then
    job_reply "⏰ Applying $P_NAME…"
  else
    spawn_failed_reply
  fi
}

cmd_profile_del() {
  if ! prof_load "${1:-}" || [ "$1" = base ]; then reply false invalid_profile '❌ Unknown profile.'; return 0; fi
  lock_wait "$LOCKD" || { busy_reply; return 0; }
  rm -f "$PROFD/$1.txt"
  _pd_n=0
  if [ -s "$SCHEDF" ]; then
    _pd_n=$(awk -F'|' -v p="$1" '$5 == p { n++ } END { print n + 0 }' "$SCHEDF")
    awk -F'|' -v p="$1" '$5 != p' "$SCHEDF" > "$SCHEDF.tmp" 2>/dev/null && mv -f "$SCHEDF.tmp" "$SCHEDF"
  fi
  lock_drop "$LOCKD"
  cfg_load
  timer_sync
  log INFO "Profile deleted: $P_NAME"
  _pd_m="🗑️ Deleted $P_NAME."
  [ "$_pd_n" -gt 0 ] && _pd_m="$_pd_m Its $_pd_n $(plural "$_pd_n" schedule schedules) were removed too."
  reply true profile_deleted "$_pd_m"
}

cmd_schedule_add() {
  _sa_d=$(printf '%s\n' "${1:-}" | awk '{ for (i = 1; i <= 7; i++) if (index($0, i)) o = o i; print o }')
  case ${2:-} in
    [0-2][0-9][0-5][0-9]-[0-2][0-9][0-5][0-9]) ;;
    *) reply false invalid_value '❌ Use a time range like 0900-1800.'; return 0 ;;
  esac
  _sa_s=${2%-*}
  _sa_e=${2#*-}
  if [ -z "$_sa_d" ] || [ "${_sa_s%??}" -gt 23 ] || [ "${_sa_e%??}" -gt 23 ] || [ "$_sa_s" = "$_sa_e" ]; then
    reply false invalid_value '❌ Pick at least one day and two different times.'
    return 0
  fi
  if ! prof_load "${3:-}" || [ "$3" = base ]; then reply false invalid_profile '❌ Unknown profile.'; return 0; fi
  count_lines "$SCHEDF"
  if [ "$R_LINES" -ge "$SCHED_MAX" ]; then
    reply false schedule_limit "📦 You can keep up to $SCHED_MAX schedules. Delete one first."
    return 0
  fi
  lock_wait "$LOCKD" || { busy_reply; return 0; }
  id_new s
  printf '%s|%s|%s|%s|%s\n' "$R_ID" "$_sa_d" "$_sa_s" "$_sa_e" "$3" >> "$SCHEDF"
  lock_drop "$LOCKD"
  cfg_load
  timer_sync
  log INFO "Schedule added: $P_NAME on days $_sa_d from $_sa_s to $_sa_e"
  reply true schedule_added "⏰ $P_NAME is scheduled. StevenBlock switches to it by itself." "{\"id\":\"$R_ID\"}"
}

cmd_schedule_del() {
  case ${1:-} in s-[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]) ;; *) reply false invalid_value '❌ Unknown schedule.'; return 0 ;; esac
  [ -s "$SCHEDF" ] && grep -q "^$1|" "$SCHEDF" || { reply false invalid_value '❌ Unknown schedule.'; return 0; }
  lock_wait "$LOCKD" || { busy_reply; return 0; }
  grep -v "^$1|" "$SCHEDF" > "$SCHEDF.tmp" 2>/dev/null
  mv -f "$SCHEDF.tmp" "$SCHEDF"
  lock_drop "$LOCKD"
  cfg_load
  timer_sync
  log INFO "Schedule removed"
  if [ "$C_SCHEDACT" = "$1" ]; then
    reply true schedule_deleted '🗑️ Schedule removed. Your usual setup comes back in a moment.'
  else
    reply true schedule_deleted '🗑️ Schedule removed.'
  fi
}

cmd_try() {
  cfg_load
  case ${1:-} in
    keep)
      [ "$C_TRIALEND" -gt 0 ] || { reply false not_trial 'ℹ️ No list trial is running.'; return 0; }
      lock_wait "$LOCKD" || { busy_reply; return 0; }
      cfg_load
      _ty_n=$L_NAME
      C_TRIAL=; C_TRIALPREV=; C_TRIALEND=0
      cfg_save
      lock_drop "$LOCKD"
      timer_sync
      log INFO "Trial kept: $_ty_n stays the main list"
      reply true trial_kept "📌 $_ty_n stays your main list."
      return 0
      ;;
    revert)
      [ "$C_TRIALEND" -gt 0 ] || { reply false not_trial 'ℹ️ No list trial is running.'; return 0; }
      if [ "$C_ENABLED" != 1 ]; then reply false blocker_disabled '⏻ Enable the blocker first.'; return 0; fi
      job_lock || return 0
      list_info "$C_TRIALPREV"
      log INFO "Ending the trial early; switching back to $L_NAME"
      if start_job revert "$C_TRIALPREV" "$C_ADDONS"; then
        job_reply "↩️ Switching back to $L_NAME…"
      else
        spawn_failed_reply
      fi
      return 0
      ;;
  esac
  if ! list_info "${1:-}" || [ "$L_KIND" != base ]; then reply false invalid_list '❌ Unknown list.'; return 0; fi
  _ty_l=$1
  _ty_m=${2:-60}
  if ! is_num "$_ty_m" || [ "$_ty_m" -lt 5 ] || [ "$_ty_m" -gt "$TRIAL_MAX" ]; then
    reply false invalid_value "❌ Choose a trial between 5 minutes and $(dur_text "$TRIAL_MAX")."
    return 0
  fi
  if [ "$C_ENABLED" != 1 ]; then reply false blocker_disabled '⏻ Enable the blocker first.'; return 0; fi
  if [ "$C_SETUP" != ready ]; then reply false setup_pending '⏳ Download your main list first.'; return 0; fi
  if [ "$C_LIST" = "$_ty_l" ]; then reply false already_active '⚠️ This list is already active.'; return 0; fi
  list_info "$_ty_l"
  if [ "$L_TLS13" = 1 ] && ! tls13_ok; then
    reply false tls13_required "🔒 $L_NAME only accepts TLS 1.3 connections, which the downloader on this device can’t make. Pick another list."
    return 0
  fi
  job_lock || return 0
  list_info "$_ty_l"
  snap_take "Started trying $L_NAME"
  log INFO "Trying $L_NAME for $(dur_text "$_ty_m")"
  if start_job trial "$_ty_l" "$C_ADDONS" "$_ty_m"; then
    job_reply "🧪 Getting $L_NAME ready for a trial of $(dur_text "$_ty_m")…"
  else
    spawn_failed_reply
  fi
}

cmd_family() {
  case ${1:-} in 0 | 1) ;; *) reply false invalid_value '❌ Use family 1 or family 0.'; return 0 ;; esac
  _fm_y=${2:-}
  cfg_load
  [ -n "$_fm_y" ] || _fm_y=$C_FAMYT
  case $_fm_y in strict | moderate) ;; *) reply false invalid_value '❌ YouTube can be strict or moderate.'; return 0 ;; esac
  if [ "$C_ENABLED" != 1 ]; then reply false blocker_disabled '⏻ Enable the blocker first.'; return 0; fi
  if [ "$C_SETUP" != ready ]; then reply false setup_pending '⏳ Download your main list first.'; return 0; fi
  if [ "$1" = "$C_FAMILY" ] && { [ "$1" = 0 ] || [ "$_fm_y" = "$C_FAMYT" ]; }; then
    if [ "$1" = 1 ]; then reply true unchanged '👨‍👩‍👧 Family Mode is already on.'; else reply true unchanged '👨‍👩‍👧 Family Mode is already off.'; fi
    return 0
  fi
  if [ "$1" = 1 ] && [ "$C_FAMILY" = 1 ]; then
    lock_wait "$LOCKD" || { busy_reply; return 0; }
    cfg_load
    snap_take 'Changed the YouTube level of Family Mode'
    C_FAMYT=$_fm_y
    cfg_save
    if ! rebuild; then
      lock_drop "$LOCKD"
      reply false "$RB_STATE" '❌ Couldn’t rebuild the hosts file.'
      return 0
    fi
    lock_drop "$LOCKD"
    change_note
    if [ "$_fm_y" = moderate ]; then _fm_t=moderate; else _fm_t=strict; fi
    log INFO "Family Mode: YouTube Restricted Mode set to $_fm_t"
    reply true family_saved "▶️ YouTube Restricted Mode is $_fm_t now.$R_NOTE"
    return 0
  fi
  job_lock || return 0
  if [ "$1" = 1 ]; then
    _fm_add=
    for _fm_a in $FAMILY_ADDONS; do word_in "$_fm_a" "$C_ADDONS" || _fm_add="$_fm_add $_fm_a"; done
    _fm_add=${_fm_add# }
    snap_take 'Turned Family Mode on'
    log INFO "Turning Family Mode on"
    if start_job family "$C_LIST" "$C_ADDONS" "1:$_fm_y:$(printf '%s' "$_fm_add" | tr ' ' ',')"; then
      job_reply '👨‍👩‍👧 Turning Family Mode on…'
    else
      spawn_failed_reply
    fi
  else
    own_addons
    snap_take 'Turned Family Mode off'
    log INFO "Turning Family Mode off"
    if start_job family "$C_LIST" "$R_OWN" "0:$C_FAMYT:"; then
      job_reply '👨‍👩‍👧 Turning Family Mode off…'
    else
      spawn_failed_reply
    fi
  fi
}

cmd_packs() {
  case ${1:-} in *[!a-z0-9,-]*) reply false invalid_value '❌ Unknown fix pack.'; return 0 ;; esac
  _pk_n=
  for _pk in $(printf '%s' "${1:-}" | tr ',' ' '); do
    if ! cat_pack "$_pk"; then reply false invalid_value '❌ Unknown fix pack.'; return 0; fi
    word_in "$_pk" "$_pk_n" || _pk_n="$_pk_n $_pk"
  done
  _pk_n=${_pk_n# }
  lock_wait "$LOCKD" || { busy_reply; return 0; }
  cfg_load
  if same_set "$_pk_n" "$C_PACKS"; then
    lock_drop "$LOCKD"
    reply true unchanged '✅ These fix packs are already on.'
    return 0
  fi
  snap_take 'Changed fix packs'
  _pk_o=$C_PACKS
  C_PACKS=$_pk_n
  cfg_save
  if ! rebuild; then
    cfg_load
    C_PACKS=$_pk_o
    cfg_save
    lock_drop "$LOCKD"
    reply false "$RB_STATE" '❌ Couldn’t rebuild the hosts file, so your fix packs were kept.'
    return 0
  fi
  lock_drop "$LOCKD"
  change_note
  log INFO "Fix packs: ${_pk_n:-none}"
  set -- $_pk_n
  if [ "$#" = 0 ]; then
    reply true packs_saved "🩹 Fix packs are off.$R_NOTE"
  else
    reply true packs_saved "🩹 $# $(plural "$#" 'fix pack is' 'fix packs are') on.$R_NOTE"
  fi
}

url_enc() {
  printf '%s\n' "$1" | awk '
BEGIN { s = "-_.~0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"; for (i = 32; i < 127; i++) { c = sprintf("%c", i); H[c] = index(s, c) ? c : sprintf("%%%02X", i) } }
{ if (NR > 1) printf "%%0A"; n = length($0); for (i = 1; i <= n; i++) { c = substr($0, i, 1); if (c in H) printf "%s", H[c] } }'
}

st_ok() { ST_PASS=$((ST_PASS + 1)); }
st_fail() { ST_FAIL=$((ST_FAIL + 1)); ST_FAILS="$ST_FAILS\"$1\","; }
st_eq() { if [ "$2" = "$3" ]; then st_ok; else st_fail "$1"; fi; }
st_true() { _sq_n=$1; shift; if "$@"; then st_ok; else st_fail "$_sq_n"; fi; }

st_same() {
  compile_into "$TMPD/st.full" 1 || return 1
  sort "$TMPD/st.full" > "$TMPD/st.a"
  sort "$HOSTS" > "$TMPD/st.b"
  cmp -s "$TMPD/st.a" "$TMPD/st.b"
}

selftest_main() {
  MODE=selftest
  ST_PASS=0; ST_FAIL=0; ST_FAILS=
  ensure_dirs
  mkdir -p "$HOSTSD"
  st_true catalog-load catalog_load
  list_info hagezi-pro
  st_eq catalog-list "$L_NAME|$L_KIND|$L_LEVEL|$L_REPO" 'HaGeZi Pro|base|yellow|hagezi/dns-blocklists'
  st_true catalog-addons word_in hz-doh "$ADDON_IDS"
  cat_pack banking
  st_true catalog-pack [ "$P_COUNT" -gt 0 ]
  printf 'catalog|9|1\nlist|evil|base|x||A|||1|0||https://e.example/h|N%s; touch injected; %s|D\n' "'" "'" > "$TMPD/st.cat"
  if catalog_build "$TMPD/st.cat" check "$TMPD/st.sh"; then
    _st_n=$(cd "$TMPD" && . "$TMPD/st.sh" && cat_list evil && printf '%s' "$L_NAME")
    st_eq catalog-escape "$_st_n" "N'; touch injected; '"
    st_true catalog-noexec [ ! -e "$TMPD/injected" ]
  else
    st_fail catalog-escape
  fi
  printf 'catalog|9|1\nlist|bad|base|x||A|||1|0||http://e.example/h|N|D\n' > "$TMPD/st.cat"
  st_true catalog-reject-http eval '! catalog_build "$TMPD/st.cat" check "$TMPD/st.sh"'
  printf 'catalog|9|99999999\nlist|new|base|x||A|||1|0||https://e.example/h|N|D\n' > "$TMPD/st.cat"
  st_true catalog-reject-version eval '! catalog_build "$TMPD/st.cat" check "$TMPD/st.sh"'

  printf '# comment\n0.0.0.0 Ads.Example.com\n127.0.0.1 t.example.net # x\n||pixel.example.org^\nplain.example.io\n0.0.0.0 bad_domain\n0.0.0.0 localhost.localdomain\n0.0.0.0 ads.example.com\n' > "$TMPD/st.in"
  normalize "$TMPD/st.in" "$TMPD/st.cnt" > "$TMPD/st.out"
  st_eq norm-output "$(tr '\n' ' ' < "$TMPD/st.out")" 'ads.example.com t.example.net pixel.example.org plain.example.io '
  st_eq norm-count "$(cat "$TMPD/st.cnt")" 4

  printf '%s\n' a.com b.com c.ads.com d.com keep.com www.google.com > "$TMPD/st.base"
  printf '%s\n' b.com '*.ads.com' > "$TMPD/st.allow"
  printf '%s\n' x.com d.com > "$TMPD/st.block"
  printf '1.2.3.4 www.google.com\n' > "$TMPD/st.fam"
  awk -F. -v allowf="$TMPD/st.allow" -v blockf="$TMPD/st.block" -v statf="$TMPD/st.stats" -v unusedf="$TMPD/st.unused" -v guards="keep.com" -v famf="$TMPD/st.fam" -v local4="$LOCAL_LINE" -v local6="$LOCAL6_LINE" "$AWK_COMPILE" "$TMPD/st.base" > "$TMPD/st.hosts"
  st_eq compile-hosts "$(tr '\n' '|' < "$TMPD/st.hosts")" "$LOCAL_LINE|$LOCAL6_LINE|1.2.3.4 www.google.com|0.0.0.0 a.com|0.0.0.0 d.com|0.0.0.0 x.com|"
  st_eq compile-stats "$(tr '\n' ' ' < "$TMPD/st.stats")" 'TOTAL=3 ALLOWED=2 BLOCKED=1 GUARDED=1 FAMILY=1 '
  st_eq compile-unused "$(cat "$TMPD/st.unused")" 'b d.com'
  st_true verify-ok awk -v want=3 -v fam=1 -v local4="$LOCAL_LINE" -v local6="$LOCAL6_LINE" "$AWK_VERIFY" "$TMPD/st.hosts"
  st_true verify-family eval '! awk -v want=3 -v fam=0 -v local4="$LOCAL_LINE" -v local6="$LOCAL6_LINE" "$AWK_VERIFY" "$TMPD/st.hosts"'

  printf 'deny.example.com\n' > "$TMPD/st.rb"
  printf '' > "$TMPD/st.ra"
  printf 'a\tdeny.example.com\n' > "$TMPD/st.rin"
  rules_engine merge "$TMPD/st.rin" "$TMPD/st.ra" "$TMPD/st.rb"
  st_eq rules-conflict "$RE_ADDED_A:$RE_LASTREJ" '0:conflict'
  printf 'a\t*.wild.example.com\n' > "$TMPD/st.rin"
  printf 'x.wild.example.com\n' > "$TMPD/st.rb"
  rules_engine merge "$TMPD/st.rin" "$TMPD/st.ra" "$TMPD/st.rb"
  st_eq rules-covers "$RE_ADDED_A:$RE_LASTREJ" '0:covers'
  rm -f "$TMPD/rules.a.new" "$TMPD/rules.b.new"

  st_eq sched-day "$(printf 's-000001|12345|0900|1800|p-000001\n' | awk -v now=1000000 -v wd=3 -v sod=36000 "$AWK_SCHED" | head -n 1)" 's-000001'
  st_eq sched-night "$(printf 's-000002|1|2300|0700|p-000002\n' | awk -v now=1000000 -v wd=2 -v sod=3600 "$AWK_SCHED" | head -n 1)" 's-000002'
  st_eq sched-off "$(printf 's-000003|67|0900|1800|p-000003\n' | awk -v now=1000000 -v wd=3 -v sod=36000 "$AWK_SCHED" | head -n 1)" '-'
  st_eq sched-next "$(printf 's-000004|1234567|1200|1300|p-000004\n' | awk -v now=1000000 -v wd=3 -v sod=36000 "$AWK_SCHED" | sed -n 2p)" 1007200

  printf '%s\n' a.com b.com c.com > "$TMPD/st.old"
  printf '%s\n' b.com c.com d.com e.com > "$TMPD/st.new"
  st_eq diff "$(awk "$AWK_DIFF" "$TMPD/st.old" "$TMPD/st.new" | tr '\n' ' ')" 'ADDED=2 REMOVED=1 SAMPLE=+d.com +e.com -a.com '

  js 'say "hi" \ there'
  st_eq json-escape "$JS" '"say \"hi\" \\ there"'
  js "$(printf 'a\033[1mb\001c')"
  st_eq json-control "$JS" '"a[1mbc"'
  st_eq url-encode "$(url_enc 'a b&c/d')" 'a%20b%26c%2Fd'

  printf 'LIST=stevenblack\nADDONS=\nENABLED=1\nSETUP=ready\nLIVE=0\n' > "$CFG"
  printf '%s\n' a.com b.com c.ads.com d.com x2.com > "$LISTSD/stevenblack.domains"
  src_write "$LISTSD/stevenblack.info" '' '' 5 100
  : > "$ALLOWF"; : > "$BLOCKF"; : > "$TEMPF"
  cfg_load
  st_true fast-base rebuild
  printf 'z.com\n' >> "$BLOCKF"
  rules_apply b add z.com
  st_true fast-block-add st_same
  printf 'a.com\n' >> "$ALLOWF"
  rules_apply a add a.com
  st_true fast-allow-add st_same
  printf '*.ads.com\n' >> "$ALLOWF"
  rules_apply a add '*.ads.com'
  st_true fast-wildcard-add st_same
  grep -vxF z.com "$BLOCKF" > "$BLOCKF.t"; mv -f "$BLOCKF.t" "$BLOCKF"
  rules_apply b del z.com
  st_true fast-block-del st_same
  grep -vxF a.com "$ALLOWF" > "$ALLOWF.t"; mv -f "$ALLOWF.t" "$ALLOWF"
  rules_apply a del a.com
  st_true fast-allow-del st_same
  printf 'd.com\n' >> "$BLOCKF"
  rules_apply b add d.com
  st_true fast-block-listed st_same
  grep -vxF d.com "$BLOCKF" > "$BLOCKF.t"; mv -f "$BLOCKF.t" "$BLOCKF"
  rules_apply b del d.com
  st_true fast-block-listed-del st_same
  printf '%s|a|b.com\n' "$(($(now) + 600))" >> "$TEMPF"
  rules_apply a add b.com
  st_true temp-allow st_same
  st_true temp-allow-effect eval '! grep -qxF "0.0.0.0 b.com" "$HOSTS"'
  printf '%s|a|b.com\n' "$(($(now) - 5))" > "$TEMPF"
  rules_apply a del b.com
  st_true temp-expired st_same
  st_true temp-expired-effect grep -qxF "0.0.0.0 b.com" "$HOSTS"

  C_PACKS=microsoft
  cfg_save
  printf '%s\n' ecs.office.com a.teams.microsoft.com >> "$LISTSD/stevenblack.domains"
  rm -f "$CACHED/merge.info"
  C_PACKS=
  cfg_save
  rebuild
  st_true pack-off grep -qxF '0.0.0.0 ecs.office.com' "$HOSTS"
  C_PACKS=microsoft
  cfg_save
  rebuild
  st_true pack-allow eval '! grep -q "teams.microsoft.com\|ecs.office.com" "$HOSTS"'
  printf 'ecs.office.com\n' >> "$BLOCKF"
  rules_apply b add ecs.office.com
  st_true pack-block-add st_same
  grep -vxF ecs.office.com "$BLOCKF" > "$BLOCKF.t"; mv -f "$BLOCKF.t" "$BLOCKF"
  rules_apply b del ecs.office.com
  st_true pack-block-del st_same
  st_true pack-block-effect eval '! grep -qxF "0.0.0.0 ecs.office.com" "$HOSTS"'

  snap_take 'selftest'
  printf 'q.com\n' >> "$BLOCKF"
  rebuild
  _st_h=$(ls "$HISTD" | grep '\.txt$' | sort | tail -n 1)
  st_true history-saved [ -n "$_st_h" ]
  lock_take "$LOCKD"
  history_apply "$HISTD/$_st_h" '' > /dev/null
  st_true history-restore eval '! grep -qxF q.com "$BLOCKF" && ! grep -qxF "0.0.0.0 q.com" "$HOSTS"'

  if has gzip; then
    printf '%s\n' one.com two.com > "$LISTSD/hblock.domains"
    cache_pack "stevenblack"
    st_true cache-pack eval '[ -s "$LISTSD/hblock.domains.gz" ] && [ ! -f "$LISTSD/hblock.domains" ]'
    st_true cache-ready src_ready hblock
    src_unpack hblock
    st_eq cache-unpack "$(tr '\n' ' ' < "$LISTSD/hblock.domains")" 'one.com two.com '
  fi

  C_FAMILY=1
  family_build
  st_true family-lines grep -qx '216.239.38.120 www.google.com' "$TMPD/family.lines"
  st_true family-youtube grep -qx '216.239.38.120 www.youtube.com' "$TMPD/family.lines"
  C_FAMILY=0

  if fetch_ready; then
    st_eq java-selftest "$(java_run 30 selftest | cut -d' ' -f1)" ok
  fi

  _st_ok=true
  [ "$ST_FAIL" = 0 ] || _st_ok=false
  [ "$ST_FAIL" = 0 ] || SB_RC=1
  printf '{"ok":%s,"code":"selftest","message":"%s","data":{"passed":%d,"failed":%d,"failures":[%s]}}\n' "$_st_ok" "🧪 $ST_PASS passed, $ST_FAIL failed." "$ST_PASS" "$ST_FAIL" "${ST_FAILS%,}"
}

cmd_selftest() {
  _sx=$TMPD/selftest.$$
  mkdir -p "$_sx/mod/system/etc" "$_sx/mod/bin" "$_sx/data" || { reply false selftest_failed '❌ Couldn’t prepare the self-test.'; return 0; }
  cp -f "$CATF" "$_sx/mod/catalog.txt" 2>/dev/null
  [ -f "$FETCH_DEX" ] && cp -f "$FETCH_DEX" "$_sx/mod/bin/fetch.dex" 2>/dev/null
  _sx_o=$(SB_DATA="$_sx/data" SB_MODDIR="$_sx/mod" sh "$SELF" _selftest 2>/dev/null | tail -n 1)
  rm -rf "$_sx"
  case $_sx_o in
    '{"ok":true'*) printf '%s\n' "$_sx_o" ;;
    '{"ok":false'*) printf '%s\n' "$_sx_o"; SB_RC=1 ;;
    *) reply false selftest_failed '❌ The self-test didn’t finish.' ;;
  esac
}

cmd_bundle() {
  _bn_o=
  for _bn in $(printf '%s' "${1:-}" | tr ',' ' '); do
    case $_bn in
      status) _bn_r=$(cmd_status) ;;
      lists) _bn_r=$(cmd_lists) ;;
      rules) _bn_r=$(cmd_rules) ;;
      logs) _bn_r=$(cmd_logs) ;;
      advice) _bn_r=$(cmd_advice) ;;
      *) reply false invalid_value '❌ Unknown value.'; return 0 ;;
    esac
    case $_bn_r in '{'*'}') _bn_o="$_bn_o\"$_bn\":$_bn_r," ;; esac
  done
  printf '{"ok":true,"code":"bundle","message":"","data":{%s}}\n' "${_bn_o%,}"
}

cmd_help() {
  cat << EOF
🛡️ StevenBlock $SB_VER — command line
Usage: sh $SELF <command> [arguments]
Every command except help prints one line of JSON and exits 0 on success, 1 on failure.

  status                     overall state
  bundle <name,name,...>     status, lists, rules, logs and advice in one reply
  lists                      catalog of lists, add-ons and fix packs
  apply <list>               switch the main list
  try <list> [minutes]       try a list for a while, then switch back by itself
  try keep | try revert      keep the list you are trying, or switch back now
  update [force]             check every active list and download what changed
                             (force also installs updates that were held back)
  addons <id,id,...>         set the active add-ons (empty turns all off)
  packs <id,id,...>          set the active fix packs (empty turns all off)
  family <0|1> [strict|moderate]
                             Family Mode with SafeSearch and YouTube Restricted Mode
  source-add <https-url> [name] [register]
                             add and enable a custom list (register only saves it)
  source-del <id>            remove a custom list
  progress                   state of the running task
  wait [seconds]             block until the running task has finished
  cancel                     cancel the running download
  rules                      show allow, block and timed rules
  rule-add <allow|block> <domain> [minutes]
                             add a rule, or a timed rule that ends by itself
  rule-del <allow|block> <domain>
  rules-import <allow,csv> <block,csv> [replace]
  rules-prune <allow|block>  remove rules that no longer do anything
  lookup <domain|keyword>    explain whether and why a domain is blocked
  enable | disable           turn blocking on or off
  pause <minutes|HH:MM> | resume
                             pause blocking for a while, or end the pause early
  record start [minutes] | record stop | record clear
                             Block Recorder: see what each app tries to reach
  feed                       what the Block Recorder has seen
  ptest                      Protection Test for the resolver and your browsers
  bench                      measure how fast lookups are with your hosts file
  advice | advice-dismiss <id>
                             suggestions for your setup
  history | history-restore <id> | undo
                             earlier setups, and going back to one
  profiles                   profiles and schedules
  profile-save <name> [id]   save the current lists as a profile
  profile-put <name> <list> <id,id,...>
                             save a profile with the given lists
  profile-apply <id> | profile-del <id>
  schedule-add <days> <HHMM-HHMM> <profile-id>
                             days are digits, 1 is Monday and 7 is Sunday
  schedule-del <id>
  settings                   show settings
  set live <0|1>             apply changes without a reboot
  set autoupdate <0|1|3|7>   check for updates every N days
  set wifionly <0|1>         automatic updates only on unmetered networks
  set charging <0|1>         automatic updates only while charging
  set notify <0|1>           show notifications for updates and problems
  set action <webui|pause|update>
                             what the Action button does on KernelSU and APatch
  conflict-disable <module>  turn off a module that also replaces the hosts file
  backup [share|save]        print, share or save your whole setup as text
  restore <list> <id,id,...> [family]
                             switch to the list and add-ons of a backup
  diag                       run the health check
  repair                     rebuild the hosts file and re-check the mount
  selftest                   run the built-in tests in a sandbox
  logs | logs-clear
  reboot
EOF
}

dispatch() {
  case ${1:-} in
    status) cmd_status ;;
    bundle) cmd_bundle "${2:-}" ;;
    progress) cmd_progress ;;
    wait) cmd_wait "${2:-}" ;;
    lists) cmd_lists ;;
    meta-refresh) cmd_meta_refresh "${2:-}" ;;
    apply) cmd_apply "${2:-}" ;;
    try) cmd_try "${2:-}" "${3:-}" ;;
    update) cmd_update "${2:-}" ;;
    addons) cmd_addons "${2:-}" ;;
    packs) cmd_packs "${2:-}" ;;
    family) cmd_family "${2:-}" "${3:-}" ;;
    source-add) cmd_source_add "${2:-}" "${3:-}" "${4:-}" ;;
    source-del) cmd_source_del "${2:-}" ;;
    cancel) cmd_cancel ;;
    rules) cmd_rules ;;
    rule-add) cmd_rule_add "${2:-}" "${3:-}" "${4:-}" ;;
    rule-del) cmd_rule_del "${2:-}" "${3:-}" ;;
    rules-import) cmd_rules_import "${2:-}" "${3:-}" "${4:-}" ;;
    rules-prune) cmd_rules_prune "${2:-}" ;;
    lookup) cmd_lookup "${2:-}" ;;
    disable) cmd_disable ;;
    enable) cmd_enable ;;
    pause) cmd_pause "${2:-}" ;;
    resume) cmd_resume ;;
    record) cmd_record "${2:-}" "${3:-}" ;;
    feed) cmd_feed ;;
    ptest) cmd_ptest ;;
    bench) cmd_bench ;;
    advice) cmd_advice ;;
    advice-dismiss) cmd_advice_dismiss "${2:-}" ;;
    history) cmd_history ;;
    history-restore) cmd_history_restore "${2:-}" ;;
    undo) cmd_undo ;;
    profiles) cmd_profiles ;;
    profile-save) cmd_profile_save "${2:-}" "${3:-}" ;;
    profile-put) cmd_profile_put "${2:-}" "${3:-}" "${4:-}" ;;
    profile-apply) cmd_profile_apply "${2:-}" ;;
    profile-del) cmd_profile_del "${2:-}" ;;
    schedule-add) cmd_schedule_add "${2:-}" "${3:-}" "${4:-}" ;;
    schedule-del) cmd_schedule_del "${2:-}" ;;
    conflict-disable) cmd_conflict_disable "${2:-}" ;;
    backup) cmd_backup "${2:-}" ;;
    restore) cmd_restore "${2:-}" "${3:-}" "${4:-}" ;;
    settings) cmd_settings ;;
    set) cmd_set "${2:-}" "${3:-}" ;;
    diag) cmd_diag ;;
    repair) cmd_repair ;;
    selftest) cmd_selftest ;;
    logs) cmd_logs ;;
    logs-clear) cmd_logs_clear ;;
    reboot) cmd_reboot ;;
    open) cmd_open "${2:-}" "${3:-}" "${4:-}" ;;
    ping) reply true pong '' ;;
    help | -h | --help) cmd_help ;;
    *) reply false unknown_command '❓ Unknown command. Run help to see what is available.' ;;
  esac
}

port_listening() {
  _pl_x=$(printf ':%04X' "$PORT")
  for _pl_f in /proc/net/tcp /proc/net/tcp6; do
    [ -r "$_pl_f" ] || continue
    awk -v p="$_pl_x" 'NR > 1 && $4 == "0A" && substr($2, length($2) - 4) == p { f = 1 } END { exit !f }' "$_pl_f" && return 0
  done
  return 1
}

server_running() {
  _sr_w=; _sr_h=
  [ -f "$RUND/watchdog.pid" ] && read -r _sr_w < "$RUND/watchdog.pid"
  [ -f "$RUND/httpd.pid" ] && read -r _sr_h < "$RUND/httpd.pid"
  pid_match "$_sr_w" '_serve' && pid_match "$_sr_h" "$RUND/www" && [ -s "$RUND/token" ] && port_listening
}

gen_token() {
  _gt=$(od -An -N16 -tx1 /dev/urandom 2>/dev/null | tr -dc '0-9a-f')
  [ "${#_gt}" -eq 32 ] || _gt=$(tr -dc '0-9a-f' < /proc/sys/kernel/random/uuid)
  printf '%s' "$_gt"
}

server_prepare() {
  rm -rf "$RUND/www"
  mkdir -p "$RUND/www/cgi-bin" || return 1
  cp -r "$MODDIR/webroot/." "$RUND/www/" || return 1
  printf '#!/system/bin/sh\nexec /system/bin/sh "%s" cgi\n' "$MODDIR/sb.sh" > "$RUND/www/cgi-bin/api" || return 1
  chmod 0755 "$RUND/www/cgi-bin/api"
  {
    printf 'A:127.0.0.1\nD:*\n'
    printf '.woff2:font/woff2\n.js:text/javascript\n.css:text/css\n'
  } > "$RUND/httpd.conf"
  ( umask 077; gen_token > "$RUND/token" )
  chmod 0600 "$RUND/token"
  [ "$(wc -c < "$RUND/token")" -eq 32 ]
}

touch_activity() {
  date +%s > "$RUND/last_request.$$" 2>/dev/null && mv -f "$RUND/last_request.$$" "$RUND/last_request"
  rm -f "$RUND/last_request.$$" 2>/dev/null
  return 0
}

server_cleanup() {
  rm -rf "$RUND/www" 2>/dev/null
  rm -f "$RUND/token" "$RUND/httpd.pid" "$RUND/watchdog.pid" "$RUND/last_request" "$RUND"/last_request.* "$RUND/httpd.conf" 2>/dev/null
  return 0
}

server_stop() {
  _ss_w=; _ss_h=
  [ -f "$RUND/watchdog.pid" ] && read -r _ss_w < "$RUND/watchdog.pid"
  [ -f "$RUND/httpd.pid" ] && read -r _ss_h < "$RUND/httpd.pid"
  pid_match "$_ss_h" "$RUND/www" && kill "$_ss_h" 2>/dev/null
  pid_match "$_ss_w" '_serve' && kill "$_ss_w" 2>/dev/null
  server_cleanup
}

serve_main() {
  MODE=worker
  echo "$$" > "$RUND/watchdog.pid"
  "$SB_BB" httpd -f -p "127.0.0.1:$PORT" -h "$RUND/www" -c "$RUND/httpd.conf" &
  _sv_h=$!
  echo "$_sv_h" > "$RUND/httpd.pid"
  touch_activity
  spawned
  _sv_s=
  trap 'kill "$_sv_h" $_sv_s 2>/dev/null; server_cleanup; exit 0' TERM INT HUP
  log INFO "Local WebUI server started on 127.0.0.1:$PORT"
  while kill -0 "$_sv_h" 2>/dev/null; do
    sleep 15 &
    _sv_s=$!
    wait "$_sv_s"
    _sv_s=
    if [ ! -f "$RUND/last_request" ]; then
      kill "$_sv_h" 2>/dev/null
      break
    fi
    _sv_l=
    read -r _sv_l < "$RUND/last_request"
    is_num "$_sv_l" || continue
    if [ $(($(date +%s) - _sv_l)) -ge "$IDLE_LIMIT" ]; then
      log INFO "Local WebUI server stopped after 10 minutes of inactivity"
      kill "$_sv_h" 2>/dev/null
      break
    fi
  done
  wait "$_sv_h" 2>/dev/null
  server_cleanup
}

cgi_headers() {
  printf 'Content-Type: application/json; charset=utf-8\r\nCache-Control: no-store\r\nX-Content-Type-Options: nosniff\r\nX-Frame-Options: DENY\r\nReferrer-Policy: no-referrer\r\n\r\n'
}

cgi_deny() {
  printf 'HTTP/1.0 403 Forbidden\r\n'
  cgi_headers
  reply false unauthorized "$1"
}

cgi_main() {
  case ${REQUEST_METHOD:-} in
    POST)
      _cg_n=${CONTENT_LENGTH:-0}
      if ! is_num "$_cg_n" || [ "$_cg_n" -gt 262144 ]; then cgi_deny '🚫 Request rejected.'; return 0; fi
      _cg_q=
      [ "$_cg_n" -gt 0 ] && _cg_q=$(head -c "$_cg_n")
      ;;
    *)
      cgi_deny '🚫 Request rejected.'
      return 0
      ;;
  esac
  _cg_p=$(printf '%s\n' "$_cg_q" | awk "$AWK_QUERY")
  { IFS= read -r Q_T; IFS= read -r Q_C; IFS= read -r Q_A; IFS= read -r Q_B; IFS= read -r Q_D; } << EOF
$_cg_p
EOF
  case $Q_A in *\\*) Q_A=$(printf '%b' "$Q_A") ;; esac
  case $Q_B in *\\*) Q_B=$(printf '%b' "$Q_B") ;; esac
  case $Q_D in *\\*) Q_D=$(printf '%b' "$Q_D") ;; esac
  _cg_t=
  [ -f "$RUND/token" ] && read -r _cg_t < "$RUND/token"
  if [ "${#_cg_t}" -ne 32 ] || [ "$Q_T" != "$_cg_t" ]; then
    cgi_deny '🔑 This session has expired. Press the Action button on StevenBlock in your root manager to open a new one.'
    return 0
  fi
  case ${HTTP_HOST:-} in
    '' | "127.0.0.1:$PORT" | "localhost:$PORT") ;;
    *) cgi_deny '🚫 Request rejected.'; return 0 ;;
  esac
  case ${HTTP_REFERER:-} in
    '' | "http://127.0.0.1:$PORT/"* | "http://localhost:$PORT/"*) ;;
    *) cgi_deny '🚫 Request rejected.'; return 0 ;;
  esac
  touch_activity
  cgi_headers
  dispatch "$Q_C" "$Q_A" "$Q_B" "$Q_D"
}

action_main() {
  MODE=action
  ensure_dirs
  detect_manager
  printf '\n🛡️ StevenBlock %s\n' "$SB_VER"
  printf '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n'
  describe
  printf '%s\n\n' "${R_DESC#🛡️ }"
  case $MGR_NAME in
    KernelSU* | SukiSU* | APatch) _ac_ksu=1 ;;
    *) _ac_ksu=0 ;;
  esac
  cfg_load
  if [ "$_ac_ksu" = 1 ] && [ "$C_ACTION" != webui ]; then
    action_quick
    return 0
  fi
  if ! httpd_available; then
    printf '%s\n' "❌ BusyBox httpd isn’t available on this device, so the local WebUI server can’t start."
    if [ "$_ac_ksu" = 1 ]; then
      printf '💡 Use the WebUI button on the StevenBlock card instead.\n'
    else
      printf '💡 KsuWebUI, MMRL or WebUI X can open the StevenBlock WebUI without the local server.\n'
    fi
    log ERROR "Local WebUI server unavailable: BusyBox httpd was not found"
    return 0
  fi
  if server_running; then
    read -r _ac_t < "$RUND/token"
    touch_activity
    printf '♻️ The WebUI server is already running — reopening it.\n'
  else
    server_stop
    if port_listening; then
      printf '❌ Port %s is already in use by another app.\n' "$PORT"
      printf '💡 Close that app or reboot, then press Action again.\n'
      log ERROR "Port $PORT is already in use by another app; the WebUI server was not started"
      return 0
    fi
    printf '🚀 Starting the local WebUI server…\n'
    if ! server_prepare; then
      server_cleanup
      printf '%s\n' "❌ Couldn’t prepare the WebUI files. Please try again."
      log ERROR "Could not prepare the WebUI server files"
      return 0
    fi
    if ! spawn "$RUND/server.out" _serve; then
      server_stop
      printf '❌ The WebUI server failed to start. Please try again.\n'
      log ERROR "The WebUI server process did not start"
      return 0
    fi
    _ac_i=0
    while [ "$_ac_i" -lt 30 ] && ! port_listening; do
      nap 0.2
      _ac_i=$((_ac_i + 1))
    done
    if ! port_listening; then
      server_stop
      printf '❌ The WebUI server failed to start. Please try again.\n'
      log ERROR "The WebUI server did not start listening on port $PORT"
      return 0
    fi
    read -r _ac_t < "$RUND/token"
    printf '✅ Server running at http://127.0.0.1:%s (this device only)\n' "$PORT"
    printf '🔐 Protected with a one-time session token\n'
  fi
  _ac_u="http://127.0.0.1:$PORT/#t=$_ac_t"
  printf '🌐 Opening your browser…\n'
  if ! open_url "$_ac_u"; then
    printf '%s\n%s\n' "⚠️ Couldn’t open a browser automatically. Open this address manually:" "$_ac_u"
  fi
  printf '⏱️ The server stops by itself after 10 minutes without activity.\n'
  if [ "$_ac_ksu" = 1 ]; then
    printf '💡 Tip: the WebUI button on the StevenBlock card opens the same interface inside %s.\n' "$MGR_NAME"
  fi
  printf '\n'
}

json_message() {
  awk '{
  s = $0; m = ""; k = "\"message\":\""
  while ((i = index(s, k)) > 0) {
    s = substr(s, i + length(k)); o = ""
    for (j = 1; j <= length(s); j++) {
      c = substr(s, j, 1)
      if (c == "\\") { j++; c = substr(s, j, 1); if (c == "n") c = " "; o = o c; continue }
      if (c == "\"") break
      o = o c
    }
    if (o != "") m = o
    s = substr(s, j + 1)
  }
  print m
}'
}

action_quick() {
  case $C_ACTION in
    pause)
      if [ "$C_ENABLED" != 1 ] && [ "$C_PAUSE" -gt 0 ]; then
        printf '▶️ Ending the pause…\n'
        _aq=$(cmd_resume)
        case $_aq in *'"code":"started"'*) _aq=$(cmd_wait 600) ;; esac
      else
        printf '⏸️ Pausing blocking for 15 minutes…\n'
        _aq=$(cmd_pause 15)
      fi
      ;;
    update)
      printf '🔄 Checking your lists for updates…\n'
      _aq=$(cmd_update)
      case $_aq in *'"code":"started"'*) _aq=$(cmd_wait 900) ;; esac
      ;;
  esac
  printf '%s\n' "$(printf '%s\n' "$_aq" | json_message)"
  printf '💡 Change what this button does in the WebUI: ⚙️ Settings → Action button.\n\n'
}

run_job() {
  if pipeline "$1" "$2" "$3" "${4:-}"; then
    OP_DOMAINS=$PL_DOMAINS
    OP_REBOOT=$PL_REBOOT
    OP_LIVE=$PL_LIVE
    OP_WARN=$PL_WARN
    OP_HELD=$PL_HELDTXT
    OP_ADDED=$PL_ADDED
    OP_REMOVED=$PL_REMOVED
    OP_DIFF=$PL_SAMPLE
    op_finish success "$PL_CODE" "$PL_MSG"
    return 0
  fi
  if [ "$PL_CODE" = cancelled ]; then
    op_finish cancelled "$PL_CODE" "$PL_MSG"
    return 2
  fi
  op_finish error "$PL_CODE" "$PL_MSG"
  return 1
}

worker_exit() {
  [ "$(lock_pid "$LOCKD")" = "$$" ] || return 0
  pl_cleanup
  op_running && op_interrupt '⚠️ The task was stopped before it finished. Your hosts file is intact.'
  history_revert
  lock_drop_if_mine "$LOCKD"
}

worker_main() {
  MODE=worker
  echo "$$" > "$LOCKD/pid" 2>/dev/null
  op_load
  spawned
  trap 'worker_exit' EXIT
  trap 'exit 143' TERM INT HUP
  [ "$1" = history ] || history_forget
  if run_job "$1" "$2" "$3" "${4:-}"; then history_forget; else history_revert; fi
  pl_cleanup
  lock_drop_if_mine "$LOCKD"
  cfg_load
  timer_sync
}

wait_boot() {
  _wb=0
  while [ "$(getprop sys.boot_completed 2>/dev/null)" != 1 ] && [ "$_wb" -lt 300 ]; do
    sleep 5
    _wb=$((_wb + 5))
  done
}

setup_main() {
  MODE=worker
  spawned
  wait_boot
  _su_try=1
  while :; do
    cfg_load
    [ "$C_SETUP" != ready ] && [ "$C_ENABLED" = 1 ] || return 0
    if lock_take "$LOCKD"; then
      trap 'worker_exit' EXIT
      trap 'exit 143' TERM INT HUP
      op_begin setup "$C_LIST"
      run_job setup "$C_LIST" "$C_ADDONS"
      _su_rc=$?
      trap - EXIT TERM INT HUP
      lock_drop "$LOCKD"
      if [ "$_su_rc" != 1 ]; then
        cfg_load
        timer_sync
        return 0
      fi
    fi
    if [ "$_su_try" = 5 ] && lock_wait "$LOCKD" 40; then
      cfg_load
      if [ "$C_SETUP" = pending ]; then
        C_SETUP=failed
        cfg_save
        set_description
        log ERROR "The first download failed 5 times; StevenBlock keeps trying every 30 minutes"
        notify '❌ Your blocklist couldn’t be downloaded yet. StevenBlock keeps trying, or open it and tap Download now.'
      fi
      lock_drop "$LOCKD"
    fi
    if [ "$_su_try" -ge "$SETUP_TRIES" ]; then
      log WARN "The first download was given up for now; it starts again after a reboot"
      return 0
    fi
    if [ "$_su_try" -lt 5 ]; then
      log WARN "First download attempt $_su_try failed; retrying later"
      sleep $((30 * _su_try))
    else
      sleep 1800
    fi
    _su_try=$((_su_try + 1))
  done
}

charging() {
  for _cg in /sys/class/power_supply/*/status; do
    [ -r "$_cg" ] || continue
    case $(cat "$_cg" 2>/dev/null) in Charging | Full) return 0 ;; esac
  done
  [ -x /system/bin/dumpsys ] && timeout 10 /system/bin/dumpsys battery 2>/dev/null | grep -qE '(AC|USB|Wireless|Dock) powered: true'
}

update_allowed() {
  R_WHY=
  net_state
  if [ "$R_NONET" = 1 ]; then
    R_WHY=offline
  elif [ "$C_WIFI" = 1 ]; then
    if [ "$R_METERED" = -1 ] && [ -x /system/bin/ip ]; then
      _ua_d=$(/system/bin/ip route get 1.1.1.1 2>/dev/null | awk '{ for (i = 1; i < NF; i++) if ($i == "dev") { print $(i + 1); exit } }')
      case $_ua_d in wlan* | swlan* | eth*) R_METERED=0 ;; '') ;; *) R_METERED=1 ;; esac
    fi
    [ "$R_METERED" = 1 ] && R_WHY=metered
  fi
  if [ -z "$R_WHY" ] && [ "$C_CHARGE" = 1 ] && ! charging; then R_WHY=battery; fi
  if [ -z "$R_WHY" ]; then
    rm -f "$RUND/update.deferred"
    return 0
  fi
  _ua_o=
  [ -f "$RUND/update.deferred" ] && read -r _ua_o < "$RUND/update.deferred"
  if [ "$_ua_o" != "$R_WHY" ]; then
    echo "$R_WHY" > "$RUND/update.deferred"
    if [ "$R_WHY" = metered ]; then
      log INFO "Auto-update is due and waits for Wi-Fi or another unmetered network"
    elif [ "$R_WHY" = offline ]; then
      log INFO "Auto-update is due and waits until the device is online"
    else
      log INFO "Auto-update is due and waits until the device is charging"
    fi
  fi
  return 1
}

auto_tick() {
  [ "$C_AUTO" -gt 0 ] && [ "$C_ENABLED" = 1 ] && [ "$C_SETUP" = ready ] || return 0
  _at_l=$C_CHECKED
  [ "$C_UPDATED" -gt "$_at_l" ] && _at_l=$C_UPDATED
  _at_d=$((_at_l + C_AUTO * 86400))
  _at_r=0
  [ -f "$UPDRETRY" ] && read -r _at_r < "$UPDRETRY"
  is_num "$_at_r" || _at_r=0
  [ "$_at_r" -gt "$_at_d" ] && _at_d=$_at_r
  _at_n=$(now)
  if [ "$_at_n" -lt "$_at_d" ]; then
    next_at "$_at_d" 0
    return 0
  fi
  if ! update_allowed; then
    next_at $((_at_n + SCHED_TICK)) 0
    return 0
  fi
  if ! lock_take "$LOCKD"; then
    next_at $((_at_n + 300)) 0
    return 0
  fi
  log INFO "Auto-update: checking for new list versions"
  _at_x=0
  [ -f "$UPDRETRY" ] && _at_x=1
  op_begin auto "$C_LIST"
  if run_job auto "$C_LIST" "$C_ADDONS"; then
    rm -f "$UPDRETRY"
    if [ -n "$PL_HELDTXT" ] || [ "$PL_CODE" = applied ]; then
      notify "$PL_MSG"
    fi
  else
    echo $(($(now) + 3600)) > "$UPDRETRY"
    log WARN "Auto-update didn’t finish; trying again in about an hour"
    if [ "$_at_x" = 0 ] && [ "$PL_CODE" != cancelled ]; then
      notify "❌ The automatic update didn’t finish. ${PL_MSG#* } StevenBlock tries again in about an hour."
    fi
  fi
  pl_cleanup
  lock_drop "$LOCKD"
  cfg_load
  _at_l=$C_CHECKED
  [ "$C_UPDATED" -gt "$_at_l" ] && _at_l=$C_UPDATED
  _at_d=$((_at_l + C_AUTO * 86400))
  _at_r=0
  [ -f "$UPDRETRY" ] && read -r _at_r < "$UPDRETRY"
  is_num "$_at_r" && [ "$_at_r" -gt 0 ] && _at_d=$_at_r
  next_at "$_at_d" 0
}

temp_expire() {
  lock_take "$LOCKD" || return 1
  _te_n=$(now)
  awk -F'|' -v now="$_te_n" '$1 ~ /^[0-9]+$/ && $1 <= now' "$TEMPF" > "$TMPD/temp.expired" 2>/dev/null
  awk -F'|' -v now="$_te_n" '$1 ~ /^[0-9]+$/ && $1 > now' "$TEMPF" > "$TEMPF.tmp" 2>/dev/null && mv -f "$TEMPF.tmp" "$TEMPF"
  count_lines "$TMPD/temp.expired"
  _te_c=$R_LINES
  if [ "$_te_c" = 1 ]; then
    IFS='|' read -r _te_u _te_k _te_d < "$TMPD/temp.expired"
    rules_apply "$_te_k" del "$_te_d"
    log INFO "The timed rule for $_te_d ended"
  elif [ "$_te_c" -gt 1 ]; then
    rebuild
    log INFO "$_te_c timed rules ended"
  fi
  rm -f "$TMPD/temp.expired"
  lock_drop "$LOCKD"
  return 0
}

trial_revert_auto() {
  lock_take "$LOCKD" || return 1
  cfg_load
  if [ "$C_TRIALEND" -le 0 ]; then
    lock_drop "$LOCKD"
    return 0
  fi
  _tv_t=$L_NAME
  list_info "$C_TRIALPREV"
  _tv_p=$L_NAME
  if [ "$C_ENABLED" != 1 ] || [ "$C_SETUP" != ready ]; then
    C_LIST=$C_TRIALPREV
    C_TRIAL=; C_TRIALPREV=; C_TRIALEND=0
    cfg_save
    lock_drop "$LOCKD"
    log INFO "The trial ended while blocking was off; $_tv_p is the main list again"
    return 0
  fi
  op_begin revert "$C_TRIALPREV"
  if run_job revert "$C_TRIALPREV" "$C_ADDONS"; then
    lock_drop "$LOCKD"
    log INFO "The trial of $_tv_t ended; back to $_tv_p"
    notify "🧪 Your trial of $_tv_t is over. StevenBlock switched back to $_tv_p."
    return 0
  fi
  pl_cleanup
  lock_drop "$LOCKD"
  log WARN "The trial of $_tv_t ended, but switching back to $_tv_p failed; trying again in 5 minutes"
  return 1
}

sched_eval() {
  R_WIN=; R_WNEXT=0; R_WPID=
  [ -s "$SCHEDF" ] || return 0
  local_now
  _se_o=$(awk -v now="$R_NOW" -v wd="$R_WD" -v sod="$R_SOD" "$AWK_SCHED" "$SCHEDF" 2>/dev/null)
  { read -r R_WIN; read -r R_WNEXT; read -r R_WPID; } << EOF
$_se_o
EOF
  [ "$R_WIN" = - ] && R_WIN=
  [ "$R_WPID" = - ] && R_WPID=
  is_num "$R_WNEXT" || R_WNEXT=0
  return 0
}

sched_switch() {
  lock_take "$LOCKD" || return 1
  cfg_load
  if [ "$C_ENABLED" != 1 ] || [ "$C_SETUP" != ready ]; then
    lock_drop "$LOCKD"
    return 0
  fi
  own_addons
  if [ -n "$1" ]; then
    if ! prof_load "$2"; then
      C_SCHEDACT=$1
      cfg_save
      lock_drop "$LOCKD"
      return 0
    fi
    [ -n "$C_SCHEDACT" ] && [ -f "$PROFD/.base" ] || prof_write "$PROFD/.base" Base "$C_LIST" "$R_OWN"
    _sw_n="the $P_NAME profile"
  else
    if ! prof_load base; then
      C_SCHEDACT=
      cfg_save
      lock_drop "$LOCKD"
      return 0
    fi
    _sw_n='your usual setup'
  fi
  if [ "$P_LIST" = "$C_LIST" ] && same_set "$P_ADDONS" "$R_OWN"; then
    C_SCHEDACT=$1
    cfg_save
    [ -n "$1" ] || rm -f "$PROFD/.base"
    lock_drop "$LOCKD"
    return 0
  fi
  op_begin profile "$P_LIST"
  if run_job profile "$P_LIST" "$P_ADDONS"; then
    cfg_load
    C_SCHEDACT=$1
    cfg_save
    [ -n "$1" ] || rm -f "$PROFD/.base"
    lock_drop "$LOCKD"
    log INFO "Schedule: switched to $_sw_n"
    notify "⏰ Schedule: switched to $_sw_n."
    return 0
  fi
  pl_cleanup
  lock_drop "$LOCKD"
  log WARN "Schedule: couldn’t switch to $_sw_n; trying again in 5 minutes"
  return 1
}

timer_tick() {
  R_NEXT=0; R_PNEXT=0
  cfg_load
  _tt_n=$(now)
  if [ "$C_ENABLED" != 1 ] && [ "$C_PAUSE" -gt 0 ]; then
    if [ "$_tt_n" -ge "$C_PAUSE" ]; then
      resume_now
      cfg_load
      [ "$C_ENABLED" != 1 ] && [ "$C_PAUSE" -gt 0 ] && next_at $((_tt_n + 60)) 1
    else
      next_at "$C_PAUSE" 1
    fi
  fi
  if [ -s "$TEMPF" ]; then
    _tt_x=$(awk -F'|' -v now="$_tt_n" '$1 ~ /^[0-9]+$/ { if ($1 <= now) e = 1; else if (!m || $1 < m) m = $1 } END { printf "%d %.0f\n", e, m + 0 }' "$TEMPF")
    read -r _tt_e _tt_m << EOF
$_tt_x
EOF
    if [ "$_tt_e" = 1 ]; then
      temp_expire || next_at $((_tt_n + 60)) 1
    fi
    next_at "$_tt_m" 1
  fi
  cfg_load
  if [ "$C_TRIALEND" -gt 0 ]; then
    if [ "$_tt_n" -ge "$C_TRIALEND" ]; then
      trial_revert_auto || next_at $((_tt_n + 300)) 1
    else
      next_at "$C_TRIALEND" 1
    fi
  fi
  cfg_load
  if [ "$C_ENABLED" = 1 ] && [ "$C_SETUP" = ready ] && { [ -s "$SCHEDF" ] || [ -n "$C_SCHEDACT" ]; }; then
    sched_eval
    if [ "$R_WIN" != "$C_SCHEDACT" ]; then
      sched_switch "$R_WIN" "$R_WPID" || next_at $((_tt_n + 300)) 1
    fi
    next_at "$R_WNEXT" 1
  fi
  cfg_load
  auto_tick
  return 0
}

timer_main() {
  MODE=worker
  echo "$$" > "$TIMERPID"
  spawned
  _tm_s=
  trap 'kill $_tm_s 2>/dev/null; lock_drop_if_mine "$LOCKD"; [ "$(cat "$TIMERPID" 2>/dev/null)" = "$$" ] && rm -f "$TIMERPID" "$TIMERSLEEP"; exit 0' TERM INT HUP
  log INFO "Timer started"
  wait_boot
  while :; do
    _tm_p=
    [ -f "$TIMERPID" ] && read -r _tm_p < "$TIMERPID"
    [ "$_tm_p" = "$$" ] || return 0
    rm -f "$TIMERKICK"
    timer_tick
    cfg_load
    if ! timer_needed || [ "$R_NEXT" -le 0 ]; then
      [ -f "$TIMERKICK" ] && continue
      break
    fi
    _tm_n=$(now)
    _tm_w=$((R_NEXT - _tm_n))
    [ "$_tm_w" -lt 1 ] && _tm_w=1
    _tm_c=$SCHED_TICK
    if [ "$R_PNEXT" -gt 0 ]; then
      if [ $((R_PNEXT - _tm_n)) -le 3600 ]; then _tm_c=60; else _tm_c=300; fi
    fi
    [ "$_tm_w" -gt "$_tm_c" ] && _tm_w=$_tm_c
    sleep "$_tm_w" &
    _tm_s=$!
    echo "$_tm_s" > "$TIMERSLEEP"
    [ -f "$TIMERKICK" ] && kill "$_tm_s" 2>/dev/null
    wait "$_tm_s"
    _tm_s=
    rm -f "$TIMERSLEEP"
  done
  rm -f "$TIMERPID" "$TIMERSLEEP"
  if [ -f "$TIMERKICK" ]; then
    rm -f "$TIMERKICK"
    cfg_load
    if timer_needed; then
      timer_sync
      return 0
    fi
  fi
  log INFO "Timer stopped: nothing is scheduled"
}

bootnote_main() {
  MODE=worker
  spawned
  wait_boot
  sleep 60
  cfg_load
  [ "$C_NOTIFY" = 1 ] && [ "$C_ENABLED" = 1 ] && [ "$C_SETUP" = ready ] || return 0
  applied_state
  case $R_APPLIED in
    overridden)
      _bn=
      for _bn_i in $R_CONF; do
        module_name "$_bn_i"
        _bn="$_bn${_bn:+, }$R_MODNAME"
      done
      notify "⚠️ $_bn also replaces the hosts file, so StevenBlock isn’t blocking anything. Open StevenBlock to turn it off."
      ;;
    inactive) notify '🔴 Android isn’t using StevenBlock’s hosts file, so nothing is blocked. Open StevenBlock and tap Repair.' ;;
  esac
  return 0
}

boot_main() {
  MODE=boot
  ensure_dirs
  op_running && op_interrupt '⚠️ A task was interrupted by a reboot. Your hosts file is intact — run it again if needed.'
  rm -rf "$LOCKD" "$METALOCK" "$LOCKD.break" "$METALOCK.break" "$RUND/www" 2>/dev/null
  history_revert
  rm -f "$RUND"/spawn.* "$RUND/cancel" "$RUND/dl.pid" "$RUND/token" "$RUND/httpd.pid" "$RUND/watchdog.pid" "$RUND/last_request" "$RUND"/last_request.* "$RUND/httpd.conf" "$RUND/manager" "$RUND/mgrcomp" "$RUND/device" "$TIMERPID" "$TIMERSLEEP" "$TIMERKICK" "$UPDRETRY" "$RUND/update.deferred" "$RECPID" "$PENDF" "$FETCHF" 2>/dev/null
  rm -f "$RECD"/* "$RUND/sched.pid" "$RUND/sched.retry" "$RUND/sched.out" "$RUND/pause.pid" "$RUND/pause.out" 2>/dev/null
  rm -f "$METAD"/*.busy "$METAD"/*.tmp "$HOSTSD"/.hosts.sb* "$RULESD"/*.undo "$RULESD"/*.tmp 2>/dev/null
  rm -rf "$TMPD" 2>/dev/null
  mkdir -p "$TMPD"
  migrate_data
  cfg_load
  if [ ! -f "$CFG" ]; then
    C_SETUP=pending
    cfg_save
    log WARN "Settings were missing; the default list will be downloaded again"
  elif [ "$C_SETUP" = failed ]; then
    C_SETUP=pending
    cfg_save
  elif [ "$C_SETUP" = ready ] && ! sources_ready; then
    C_SETUP=pending
    cfg_save
    log WARN "A cached list was missing; it will be downloaded again"
  fi
  repair_hosts deep
  ensure_mounted
  set_description
  cfg_load
  if [ "$C_ENABLED" != 1 ] && [ "$C_PAUSE" -gt 0 ]; then
    if [ "$(now)" -ge "$C_PAUSE" ]; then
      if [ "$C_SETUP" = ready ] && sources_ready && blocker_on; then
        log INFO "Boot: the pause ended while the device was off; blocking is back on"
      else
        cfg_load
        C_PAUSE=0
        cfg_save
        set_description
        log WARN "Boot: the pause ended, but blocking couldn’t be turned back on"
      fi
      cfg_load
    fi
  fi
  if [ "$C_SETUP" = pending ]; then
    log INFO "Boot: waiting for network to download $L_NAME"
    spawn "$RUND/setup.out" _setup || log ERROR "Could not start the first-boot download"
  elif [ "$C_ENABLED" = 1 ]; then
    applied_state
    log INFO "Boot: $L_NAME active with $(fmt_num "$C_DOMAINS") domains ($R_APPLIED)"
  elif [ "$C_PAUSE" -gt 0 ]; then
    log INFO "Boot: blocking is paused"
  else
    log INFO "Boot: blocker is disabled"
  fi
  if timer_needed; then
    spawn "$RUND/timer.out" _timer || log ERROR "Could not start the timer"
  fi
  if [ "$C_NOTIFY" = 1 ]; then
    spawn "$RUND/note.out" _bootnote || log WARN "Could not start the boot check for notifications"
  fi
}

mount_main() {
  MODE=boot
  ensure_dirs
  repair_hosts
  ensure_mounted
  return 0
}

uninstall_main() {
  server_stop
  timer_stop
  rec_stop
  for _un in "$LOCKD" "$METALOCK"; do
    lock_alive "$_un" && kill_tree "$(lock_pid "$_un")"
  done
  rm -rf "$DATA"
}

install_main() {
  MODE=install
  ensure_dirs
  rm -rf "$LOCKD" "$METALOCK" "$LOCKD.break" "$METALOCK.break" "$STAGED" 2>/dev/null
  rm -f "$RUND"/spawn.* "$FETCHF" "$RUND/manager" "$METAD"/*.busy 2>/dev/null
  detect_manager
  printf '🔎 Checking your setup…\n'
  if [ -n "$MGR_VER" ]; then
    printf '✅ Root manager: %s (%s)\n' "$MGR_NAME" "$MGR_VER"
  else
    printf '✅ Root manager: %s\n' "$MGR_NAME"
  fi
  if [ "$SB_BB" != none ]; then
    printf '✅ BusyBox: %s\n' "$SB_BB"
  else
    printf '⚠️ BusyBox not found — falling back to system tools\n'
  fi
  if dl_detect; then
    case $DL_TOOL in
      java) printf '✅ Downloader: Android network stack\n' ;;
      curl)
        if [ "$DL_GZ" = 1 ]; then printf '✅ Downloader: curl (compressed transfers)\n'; else printf '✅ Downloader: curl\n'; fi
        ;;
      *) printf '%s\n' "⚠️ Downloader: BusyBox wget (no TLS 1.3, so hBlock isn’t available)" ;;
    esac
  else
    printf '❌ No downloader found (curl or BusyBox wget)\n'
  fi
  if ! httpd_available; then
    printf '%s\n' "⚠️ BusyBox httpd not found — the Action button can’t open the WebUI in a browser"
  fi
  log INFO "Installing StevenBlock $SB_VER with $MGR_NAME $MGR_VER"

  printf '\n🧩 Looking for other hosts blockers…\n'
  _in_cf=0
  conflicts_scan
  for _in_m in $R_CONF; do
    _in_cf=1
    if [ "$_in_m" = hosts ]; then
      printf '%s\n' "⚠️ Systemless hosts is enabled. Turn it off in your root manager (it’s the \"hosts\" module)."
    else
      printf '⚠️ The module "%s" also replaces /system/etc/hosts. Disable it to avoid conflicts.\n' "$_in_m"
    fi
    log WARN "Conflicting hosts module found: $_in_m"
  done
  if [ -d /data/data/org.adaway ]; then
    _in_cf=1
    printf '%s\n' "⚠️ AdAway is installed. Don’t use its root or systemless mode together with StevenBlock."
    log WARN "AdAway app detected"
  fi
  [ "$_in_cf" = 0 ] && printf '✅ No conflicting hosts blockers found\n'

  printf '\n🧹 Cleaning up older versions…\n'
  _in_old=
  _in_legacy=0
  if [ -f "$DATA/config.txt" ]; then
    _in_legacy=$(sed -n 's/^ACTIVE_LIST=//p' "$DATA/config.txt" 2>/dev/null | head -n 1)
    is_num "$_in_legacy" || _in_legacy=0
  fi
  for _in_f in config.txt hosts.bak hosts.tmp hosts.tmp.clean hosts.tmp.clean.sort; do
    if [ -e "$DATA/$_in_f" ]; then
      rm -f "$DATA/$_in_f"
      _in_old="$_in_old $_in_f"
    fi
  done
  _in_v1=0
  [ -f "$OLDCACHE" ] && _in_v1=1
  migrate_data keep
  rm -f "$BACKUPD/hosts.1" "$BACKUPD/hosts.2" "$BACKUPD/hosts.3" "$BACKUPD/hosts.original" 2>/dev/null
  if [ -n "$_in_old" ]; then
    printf '✅ Removed files of an old layout:%s\n' "$_in_old"
    log INFO "Removed files of an old layout:$_in_old"
  fi
  if [ "$_in_v1" = 1 ]; then
    printf '✅ Moved your older data to the current layout\n'
  fi
  [ -z "$_in_old" ] && [ "$_in_v1" = 0 ] && printf '✅ Nothing to clean up\n'
  if [ "$_in_legacy" -gt 1 ] 2>/dev/null; then
    printf 'ℹ️ Energized lists are no longer offered, so StevenBlock starts with StevenBlack Main\n'
  fi

  printf '\n📋 Preparing your blocklist…\n'
  cfg_load
  _in_keep=0
  if [ -f "$CFG" ] && [ "$C_SETUP" = ready ] && sources_ready; then
    _in_name=$L_NAME
    rm -f "$HOSTSD/.hosts.sbnew"
    if compile_into "$HOSTSD/.hosts.sbnew" "$C_ENABLED"; then
      if mv -f "$HOSTSD/.hosts.sbnew" "$HOSTS" && set_hosts_perm "$HOSTS" && verify_hosts "$CH_COUNT" "$CH_FAM"; then
        _in_keep=1
        C_FAMN=$CH_FAM
        [ "$C_ENABLED" = 1 ] && C_DOMAINS=$CH_COUNT
        cfg_save
        [ "$C_ENABLED" = 1 ] && stats_commit
        if [ "$C_ENABLED" = 1 ]; then
          printf '♻️ Keeping your current setup: %s • %s domains\n' "$_in_name" "$(fmt_num "$CH_COUNT")"
        else
          printf '♻️ Keeping your current setup: %s (blocker disabled)\n' "$_in_name"
        fi
        set -- $C_ADDONS
        [ "$#" -gt 0 ] && printf '✅ %s %s kept\n' "$#" "$(plural "$#" add-on add-ons)"
        count_lines "$ALLOWF"; _in_r=$R_LINES
        count_lines "$BLOCKF"; _in_r=$((_in_r + R_LINES))
        [ "$_in_r" -gt 0 ] && printf '✅ %s domain %s kept\n' "$_in_r" "$(plural "$_in_r" rule rules)"
        log INFO "Kept the existing setup: $_in_name"
      fi
    fi
    rm -f "$HOSTSD/.hosts.sbnew" "$TMPD/compile.stats"
  fi
  if [ "$_in_keep" = 0 ]; then
    cfg_load
    C_ENABLED=1
    C_SETUP=pending
    cfg_save
    _in_name=$L_NAME
    if [ "${BOOTMODE:-true}" != false ] && pipeline setup "$C_LIST" "$C_ADDONS"; then
      printf '✅ Hosts file ready: %s domains blocked after reboot\n' "$(fmt_num "$PL_DOMAINS")"
    else
      if [ "${BOOTMODE:-true}" = false ]; then
        printf '⚠️ Installing from recovery: no network, so the list downloads after reboot\n'
        log WARN "Installed from recovery; the first download is postponed"
      else
        printf '⚠️ %s\n' "${PL_MSG#* }"
      fi
      write_clean_hosts
      cfg_load
      C_ENABLED=1
      C_SETUP=pending
      cfg_save
      printf '🧩 Wrote a clean localhost-only hosts file for now\n'
      printf '%s\n' "🔁 StevenBlock will retry automatically after reboot, once you’re online"
      log WARN "The first download failed during install; it will be retried after reboot"
    fi
  fi
  set_hosts_perm "$HOSTS"
  rm -f "$SUMF"
  mark_pending
  set_description

  printf '\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n'
  printf '🎉 StevenBlock %s is installed!\n' "$SB_VER"
  printf '🔁 Reboot your device to activate it.\n'
  printf '⚡ New in v5.0: a WebUI rebuilt from scratch, a faster engine and many reliability fixes.\n'
  case $MGR_NAME in
    KernelSU* | SukiSU*)
      printf '⚠️ Make sure to disable Umount for Chrome:\n'
      printf '   %s → Superuser → Chrome → turn off Umount modules.\n' "$MGR_NAME"
      printf '   Do the same for every browser you use, or ads may still show there.\n'
      ;;
  esac
  case $MGR_NAME in
    KernelSU* | SukiSU* | APatch)
      printf '🔗 Works with or without a metamodule: StevenBlock checks the mount at every boot.\n'
      printf '🖥️ After reboot, tap the WebUI button on the StevenBlock card.\n'
      printf '▶️ The Action button opens the same WebUI in your browser.\n'
      ;;
    *)
      printf '▶️ After reboot, tap the Action button on the StevenBlock card —\n'
      printf '   the WebUI opens in your browser.\n'
      printf '💡 KsuWebUI, MMRL or WebUI X can also open the WebUI.\n'
      ;;
  esac
  printf '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n'
}

[ -d "$TMPD" ] && [ -d "$LISTSD" ] || ensure_dirs
catalog_load
SB_RC=0

case ${1:-} in
  cgi) cgi_main; SB_RC=0 ;;
  _worker) worker_main "${2:-}" "${3:-}" "${4:-}" "${5:-}" ;;
  _bootnote) bootnote_main ;;
  _meta) shift; meta_worker_main "$@" ;;
  _setup) setup_main ;;
  _serve) serve_main ;;
  _action) action_main ;;
  _install) install_main ;;
  _boot) boot_main ;;
  _timer) timer_main ;;
  _selftest) selftest_main ;;
  _mount) mount_main ;;
  _uninstall) uninstall_main ;;
  *) dispatch "$@" ;;
esac
exit "$SB_RC"
