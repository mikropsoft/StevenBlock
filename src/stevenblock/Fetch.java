package stevenblock;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.lang.reflect.Method;
import java.net.HttpURLConnection;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.net.MalformedURLException;
import java.net.ServerSocket;
import java.net.Socket;
import java.net.SocketTimeoutException;
import java.net.URL;
import java.net.UnknownHostException;
import java.security.KeyFactory;
import java.security.PublicKey;
import java.security.Signature;
import java.security.spec.X509EncodedKeySpec;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.zip.GZIPInputStream;
import javax.net.ssl.SSLContext;
import javax.net.ssl.SSLException;

public final class Fetch {
    private static final int EXIT_OK = 0;
    private static final int EXIT_DNS = 2;
    private static final int EXIT_TLS = 3;
    private static final int EXIT_NETWORK = 4;
    private static final int EXIT_INCOMPLETE = 5;
    private static final int EXIT_TOO_LARGE = 6;
    private static final int EXIT_REFUSED = 7;
    private static final int PEEK_BYTES = 8192;
    private static final int MAX_REDIRECTS = 5;
    private static final int CONNECT_TIMEOUT = 15000;
    private static final int READ_TIMEOUT = 30000;
    private static final int SINK_MAX_HANDLERS = 24;
    private static final int SINK_MAX_ENTRIES = 2000;
    private static final int NET_VALIDATED = 16;
    private static final String CATALOG_KEY = "MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEps3AKHlF7pTCfHg77Ve8Z8EXDr1FkyBeHcpTnmXZhWCHDb2J0M1R/Y3zOjONeuuIGY+TJ1UyOYfEd0UCsX5T+Q==";
    private static final String SELFTEST_SIG = "MEYCIQC5txsU401cEFeriBNWxIwwIrFvsqUcxKpoz/HifCqe5gIhANkFGq26uDBithXq4QnJI6f3b1wNhp1erZTPU60EUXt5";

    private Fetch() {
    }

    public static void main(String[] args) {
        int code;
        try {
            code = run(args);
        } catch (Throwable t) {
            code = fail(EXIT_NETWORK, "internal", t.toString());
        }
        System.out.flush();
        System.err.flush();
        System.exit(code);
    }

    private static int run(String[] args) {
        String cmd = args.length > 0 ? args[0] : "";
        if (args.length == 1 && "probe".equals(cmd)) {
            System.out.println("ok " + (tls13() ? "tls13" : "tls12"));
            return EXIT_OK;
        }
        if ("resolve".equals(cmd) && args.length > 1) {
            return resolve(args);
        }
        if ("bench".equals(cmd) && args.length == 2) {
            return bench(new File(args[1]));
        }
        if ("net".equals(cmd)) {
            return net(args);
        }
        if ("sink".equals(cmd) && args.length == 3) {
            return sink(new File(args[1]), number(args[2]));
        }
        if ("verify".equals(cmd) && args.length == 3) {
            return verify(new File(args[1]), new File(args[2]));
        }
        if ("selftest".equals(cmd) && args.length == 1) {
            return selftest();
        }
        if (args.length != 7 || !"get".equals(cmd)) {
            return fail(EXIT_REFUSED, "usage", "probe | get <peek|full> <url> <body-file> <header-file> <max-bytes> <user-agent> | resolve <host>... | bench <file> | net [recheck <seconds>] | sink <dir> <seconds> | verify <file> <signature> | selftest");
        }
        boolean peek;
        if ("peek".equals(args[1])) {
            peek = true;
        } else if ("full".equals(args[1])) {
            peek = false;
        } else {
            return fail(EXIT_REFUSED, "usage", "unknown mode " + args[1]);
        }
        long max;
        try {
            max = Long.parseLong(args[5]);
        } catch (NumberFormatException e) {
            return fail(EXIT_REFUSED, "usage", "invalid size limit");
        }
        return get(peek, args[2], new File(args[3]), new File(args[4]), max, args[6]);
    }

    private static int get(boolean peek, String address, File out, File headers, long max, String agent) {
        StringBuilder trace = new StringBuilder();
        URL url;
        try {
            url = new URL(address);
        } catch (MalformedURLException e) {
            return fail(EXIT_REFUSED, "url", "invalid address");
        }
        for (int hop = 0; ; hop++) {
            if (!"https".equalsIgnoreCase(url.getProtocol())) {
                return fail(EXIT_REFUSED, "url", "only HTTPS addresses are allowed");
            }
            HttpURLConnection c = null;
            try {
                c = (HttpURLConnection) url.openConnection();
                c.setInstanceFollowRedirects(false);
                c.setUseCaches(false);
                c.setConnectTimeout(CONNECT_TIMEOUT);
                c.setReadTimeout(READ_TIMEOUT);
                c.setRequestProperty("User-Agent", agent);
                if (peek) {
                    c.setRequestProperty("Range", "bytes=0-" + (PEEK_BYTES - 1));
                    c.setRequestProperty("Accept-Encoding", "identity");
                } else {
                    c.setRequestProperty("Accept-Encoding", "gzip");
                }
                int status = c.getResponseCode();
                record(trace, c, status);
                if (!write(headers, trace.toString())) {
                    return fail(EXIT_INCOMPLETE, "write", "could not write " + headers.getPath());
                }
                String location = c.getHeaderField("Location");
                if (status >= 300 && status < 400 && location != null) {
                    if (hop >= MAX_REDIRECTS) {
                        empty(out);
                        return fail(EXIT_REFUSED, "redirect", "too many redirects");
                    }
                    URL next;
                    try {
                        next = new URL(url, location);
                    } catch (MalformedURLException e) {
                        empty(out);
                        return fail(EXIT_REFUSED, "redirect", "invalid redirect address");
                    }
                    if (!"https".equalsIgnoreCase(next.getProtocol())) {
                        empty(out);
                        return fail(EXIT_REFUSED, "redirect", "a redirect to a non-HTTPS address was refused");
                    }
                    url = next;
                    continue;
                }
                return body(c, status, peek, out, max);
            } catch (UnknownHostException e) {
                return fail(EXIT_DNS, "dns", "could not resolve " + url.getHost());
            } catch (SSLException e) {
                return fail(EXIT_TLS, "tls", describe(e));
            } catch (IOException e) {
                return fail(EXIT_NETWORK, "network", describe(e));
            } finally {
                if (c != null) {
                    c.disconnect();
                }
            }
        }
    }

    private static int body(HttpURLConnection c, int status, boolean peek, File out, long max) {
        OutputStream o = null;
        InputStream in = null;
        try {
            o = new FileOutputStream(out);
            if (status != 200 && status != 206) {
                return EXIT_OK;
            }
            long declared = number(c.getHeaderField("Content-Length"));
            String encoding = c.getHeaderField("Content-Encoding");
            boolean gzip = !peek && encoding != null && "gzip".equalsIgnoreCase(encoding.trim());
            if (!peek && !gzip && declared > max) {
                return fail(EXIT_TOO_LARGE, "size", "the file is larger than the limit");
            }
            in = c.getInputStream();
            if (gzip) {
                in = new GZIPInputStream(in, 65536);
            }
            byte[] buf = new byte[65536];
            long total = 0;
            boolean cut = false;
            while (true) {
                int want = buf.length;
                if (peek) {
                    long left = PEEK_BYTES - total;
                    if (left <= 0) {
                        cut = true;
                        break;
                    }
                    if (left < want) {
                        want = (int) left;
                    }
                }
                int n = in.read(buf, 0, want);
                if (n < 0) {
                    break;
                }
                if (!peek && total + n > max) {
                    return fail(EXIT_TOO_LARGE, "size", "the file is larger than the limit");
                }
                o.write(buf, 0, n);
                total += n;
            }
            if (!cut && !gzip && declared >= 0 && total != declared) {
                return fail(EXIT_INCOMPLETE, "transfer", "received " + total + " of " + declared + " bytes");
            }
            return EXIT_OK;
        } catch (IOException e) {
            return fail(EXIT_INCOMPLETE, "transfer", describe(e));
        } finally {
            close(in);
            close(o);
        }
    }

    private static int resolve(String[] args) {
        for (int i = 1; i < args.length; i++) {
            String host = args[i];
            if (!validHost(host)) {
                System.out.println(host + " -");
                continue;
            }
            StringBuilder b = new StringBuilder();
            try {
                InetAddress[] all = InetAddress.getAllByName(host);
                for (InetAddress a : all) {
                    String ip = a.getHostAddress();
                    int pct = ip.indexOf('%');
                    if (pct > 0) {
                        ip = ip.substring(0, pct);
                    }
                    if (b.length() > 0) {
                        b.append(',');
                    }
                    b.append(ip);
                }
            } catch (Exception e) {
                b.setLength(0);
            }
            System.out.println(host + " " + (b.length() > 0 ? b.toString() : "-"));
        }
        return EXIT_OK;
    }

    private static int bench(File list) {
        String text = readText(list, 65536);
        if (text == null) {
            return fail(EXIT_REFUSED, "bench", "could not read " + list.getPath());
        }
        List<Double> front = new ArrayList<Double>();
        List<Double> back = new ArrayList<Double>();
        int missed = 0;
        for (String raw : text.split("\n")) {
            String line = raw.trim();
            if (line.length() < 3 || line.charAt(1) != ' ') {
                continue;
            }
            char group = line.charAt(0);
            String host = line.substring(2).trim();
            if (!validHost(host)) {
                continue;
            }
            long t0 = System.nanoTime();
            if (!lookup(host)) {
                missed++;
            }
            double ms = (System.nanoTime() - t0) / 1000000.0;
            if (group == 'f') {
                front.add(ms);
            } else if (group == 'b') {
                back.add(ms);
            }
        }
        if (front.isEmpty() || back.isEmpty()) {
            return fail(EXIT_REFUSED, "bench", "not enough domains to measure");
        }
        System.out.println(String.format(Locale.US, "front %.1f back %.1f n %d missed %d", median(front), median(back), front.size() + back.size(), missed));
        return EXIT_OK;
    }

    private static boolean lookup(String host) {
        try {
            return InetAddress.getAllByName(host).length > 0;
        } catch (Exception e) {
            return false;
        }
    }

    private static double median(List<Double> v) {
        List<Double> s = new ArrayList<Double>(v);
        Collections.sort(s);
        int n = s.size();
        if (n % 2 == 1) {
            return s.get(n / 2);
        }
        return (s.get(n / 2 - 1) + s.get(n / 2)) / 2.0;
    }

    private static int net(String[] args) {
        Object cm = connectivity();
        if (cm == null) {
            System.out.println("validated=-1 metered=-1");
            return EXIT_OK;
        }
        Object network;
        int metered = -1;
        try {
            network = call(cm, "getActiveNetwork");
            Object m = call(cm, "isActiveNetworkMetered");
            if (m instanceof Boolean) {
                metered = ((Boolean) m) ? 1 : 0;
            }
        } catch (Throwable t) {
            System.out.println("validated=-1 metered=" + metered);
            return EXIT_OK;
        }
        if (network == null) {
            System.out.println("validated=0 metered=" + metered + " network=none");
            return EXIT_OK;
        }
        int validated = validated(cm, network);
        if (args.length == 3 && "recheck".equals(args[1]) && validated == 1) {
            long wait = number(args[2]);
            if (wait < 1 || wait > 60) {
                wait = 12;
            }
            try {
                call(cm, "reportNetworkConnectivity", network, Boolean.FALSE);
                long end = System.currentTimeMillis() + wait * 1000L;
                while (System.currentTimeMillis() < end) {
                    pause(500);
                    if (validated(cm, network) == 0) {
                        validated = 0;
                        break;
                    }
                }
            } catch (Throwable t) {
                validated = -1;
            }
        }
        System.out.println("validated=" + validated + " metered=" + metered);
        return EXIT_OK;
    }

    private static Object connectivity() {
        try {
            Class<?> sm = Class.forName("android.os.ServiceManager");
            Object binder = sm.getMethod("getService", String.class).invoke(null, "connectivity");
            if (binder == null) {
                return null;
            }
            Class<?> ib = Class.forName("android.os.IBinder");
            Class<?> stub = Class.forName("android.net.IConnectivityManager$Stub");
            return stub.getMethod("asInterface", ib).invoke(null, binder);
        } catch (Throwable t) {
            return null;
        }
    }

    private static int validated(Object cm, Object network) {
        String[] callers = {"com.android.shell", "android", "root"};
        for (String caller : callers) {
            Object caps = capabilities(cm, network, caller);
            if (caps == null) {
                continue;
            }
            try {
                Object v = call(caps, "hasCapability", Integer.valueOf(NET_VALIDATED));
                if (v instanceof Boolean) {
                    return ((Boolean) v) ? 1 : 0;
                }
            } catch (Throwable t) {
                return -1;
            }
        }
        return -1;
    }

    private static Object capabilities(Object cm, Object network, String caller) {
        for (Method m : cm.getClass().getMethods()) {
            Class<?>[] t = m.getParameterTypes();
            if (!"getNetworkCapabilities".equals(m.getName()) || t.length < 1 || !t[0].isInstance(network)) {
                continue;
            }
            Object[] a = new Object[t.length];
            a[0] = network;
            boolean usable = true;
            for (int i = 1; i < t.length; i++) {
                if (t[i] != String.class) {
                    usable = false;
                    break;
                }
                a[i] = i == 1 ? caller : null;
            }
            if (!usable) {
                continue;
            }
            try {
                return m.invoke(cm, a);
            } catch (Throwable e) {
                return null;
            }
        }
        return null;
    }

    private static Object call(Object target, String name, Object... args) throws Exception {
        for (Method m : target.getClass().getMethods()) {
            Class<?>[] t = m.getParameterTypes();
            if (!m.getName().equals(name) || t.length != args.length) {
                continue;
            }
            boolean usable = true;
            for (int i = 0; i < t.length; i++) {
                if (!fits(t[i], args[i])) {
                    usable = false;
                    break;
                }
            }
            if (usable) {
                return m.invoke(target, args);
            }
        }
        throw new NoSuchMethodException(name);
    }

    private static boolean fits(Class<?> t, Object v) {
        if (v == null) {
            return !t.isPrimitive();
        }
        if (t == boolean.class) {
            return v instanceof Boolean;
        }
        if (t == int.class) {
            return v instanceof Integer;
        }
        return t.isInstance(v);
    }

    private static int sink(File dir, long seconds) {
        if (seconds < 10 || seconds > 1800) {
            return fail(EXIT_REFUSED, "sink", "invalid duration");
        }
        File stop = new File(dir, "stop");
        File ready = new File(dir, "ready");
        File feed = new File(dir, "feed");
        long deadline = System.currentTimeMillis() + seconds * 1000L;
        int[] ports = {443, 80};
        List<ServerSocket> servers = new ArrayList<ServerSocket>();
        StringBuilder bound = new StringBuilder();
        StringBuilder missed = new StringBuilder();
        for (int port : ports) {
            try {
                ServerSocket s = new ServerSocket();
                s.setReuseAddress(true);
                s.bind(new InetSocketAddress(InetAddress.getByAddress(new byte[] {127, 0, 0, 1}), port), 64);
                s.setSoTimeout(500);
                servers.add(s);
                bound.append(' ').append(port);
            } catch (IOException e) {
                missed.append(' ').append(port);
            }
        }
        if (servers.isEmpty()) {
            write(ready, "fail" + missed + "\n");
            return fail(EXIT_NETWORK, "sink", "could not listen on ports 443 and 80");
        }
        write(ready, "ok" + bound + (missed.length() > 0 ? " missed" + missed : "") + "\n");
        Recorder rec = new Recorder(feed);
        List<Thread> threads = new ArrayList<Thread>();
        for (ServerSocket s : servers) {
            Thread t = new Thread(new Acceptor(s, rec, deadline, stop));
            t.setDaemon(true);
            t.start();
            threads.add(t);
        }
        while (System.currentTimeMillis() < deadline && !stop.exists()) {
            pause(500);
            rec.flush();
        }
        for (ServerSocket s : servers) {
            close(s);
        }
        for (Thread t : threads) {
            try {
                t.join(1500);
            } catch (InterruptedException e) {
                break;
            }
        }
        rec.flush();
        write(new File(dir, "done"), String.valueOf(System.currentTimeMillis() / 1000) + "\n");
        return EXIT_OK;
    }

    private static final class Acceptor implements Runnable {
        private final ServerSocket server;
        private final Recorder rec;
        private final long deadline;
        private final File stop;

        Acceptor(ServerSocket server, Recorder rec, long deadline, File stop) {
            this.server = server;
            this.rec = rec;
            this.deadline = deadline;
            this.stop = stop;
        }

        @Override
        public void run() {
            int port = server.getLocalPort();
            while (System.currentTimeMillis() < deadline && !stop.exists() && !server.isClosed()) {
                Socket c;
                try {
                    c = server.accept();
                } catch (SocketTimeoutException e) {
                    continue;
                } catch (IOException e) {
                    break;
                }
                int uid = uidFor(c.getPort(), port);
                if (!rec.enter()) {
                    close(c);
                    continue;
                }
                Thread t = new Thread(new Handler(c, port, uid, rec));
                t.setDaemon(true);
                try {
                    t.start();
                } catch (Throwable e) {
                    rec.leave();
                    close(c);
                }
            }
        }
    }

    private static final class Handler implements Runnable {
        private final Socket socket;
        private final int port;
        private final int uid;
        private final Recorder rec;

        Handler(Socket socket, int port, int uid, Recorder rec) {
            this.socket = socket;
            this.port = port;
            this.uid = uid;
            this.rec = rec;
        }

        @Override
        public void run() {
            String host = read();
            close(socket);
            rec.leave();
            if (host != null) {
                rec.add(uid, host, port);
            }
        }

        private String read() {
            try {
                socket.setSoTimeout(2500);
                byte[] buf = new byte[16384];
                int n = 0;
                InputStream in = socket.getInputStream();
                while (n < buf.length) {
                    int r = in.read(buf, n, buf.length - n);
                    if (r < 0) {
                        break;
                    }
                    n += r;
                    if (port == 443) {
                        if (n >= 5 && (buf[0] != 0x16 || n >= 5 + u16(buf, 3))) {
                            break;
                        }
                    } else if (headerEnd(buf, n)) {
                        break;
                    }
                }
                return port == 443 ? sni(buf, n) : httpHost(buf, n);
            } catch (IOException e) {
                return null;
            }
        }
    }

    private static final class Recorder {
        private final File out;
        private final Map<String, long[]> seen = new HashMap<String, long[]>();
        private boolean dirty;
        private int active;

        Recorder(File out) {
            this.out = out;
        }

        synchronized boolean enter() {
            if (active >= SINK_MAX_HANDLERS) {
                return false;
            }
            active++;
            return true;
        }

        synchronized void leave() {
            if (active > 0) {
                active--;
            }
        }

        synchronized void add(int uid, String host, int port) {
            String key = uid + "|" + host;
            long now = System.currentTimeMillis() / 1000;
            long[] v = seen.get(key);
            if (v == null) {
                if (seen.size() >= SINK_MAX_ENTRIES) {
                    return;
                }
                v = new long[] {0, now, now, port};
                seen.put(key, v);
            }
            v[0]++;
            v[2] = now;
            dirty = true;
        }

        synchronized void flush() {
            if (!dirty) {
                return;
            }
            StringBuilder b = new StringBuilder();
            for (Map.Entry<String, long[]> e : seen.entrySet()) {
                long[] v = e.getValue();
                b.append(e.getKey()).append('|').append(v[0]).append('|').append(v[1]).append('|').append(v[2]).append('|').append(v[3]).append('\n');
            }
            File tmp = new File(out.getPath() + ".tmp");
            if (!write(tmp, b.toString())) {
                return;
            }
            if (tmp.renameTo(out) || (out.delete() && tmp.renameTo(out))) {
                dirty = false;
            }
        }
    }

    static int uidFor(int clientPort, int serverPort) {
        String[] files = {"/proc/net/tcp6", "/proc/net/tcp"};
        for (String f : files) {
            String text = readText(new File(f), 4 << 20);
            if (text == null) {
                continue;
            }
            int uid = uidIn(text, clientPort, serverPort);
            if (uid >= 0) {
                return uid;
            }
        }
        return -1;
    }

    static int uidIn(String table, int clientPort, int serverPort) {
        String[] lines = table.split("\n");
        for (int i = 1; i < lines.length; i++) {
            String[] p = lines[i].trim().split("\\s+");
            if (p.length < 8) {
                continue;
            }
            int lp = portOf(p[1]);
            int rp = portOf(p[2]);
            if (lp == clientPort && rp == serverPort) {
                try {
                    return Integer.parseInt(p[7]);
                } catch (NumberFormatException e) {
                    return -1;
                }
            }
        }
        return -1;
    }

    private static int portOf(String addr) {
        int c = addr.lastIndexOf(':');
        if (c < 0) {
            return -1;
        }
        try {
            return Integer.parseInt(addr.substring(c + 1), 16);
        } catch (NumberFormatException e) {
            return -1;
        }
    }

    static String sni(byte[] b, int n) {
        if (n < 9 || b[0] != 0x16 || b[5] != 0x01) {
            return null;
        }
        int p = 9;
        p += 2 + 32;
        if (p >= n) {
            return null;
        }
        p += 1 + (b[p] & 0xff);
        if (p + 2 > n) {
            return null;
        }
        p += 2 + u16(b, p);
        if (p + 1 > n) {
            return null;
        }
        p += 1 + (b[p] & 0xff);
        if (p + 2 > n) {
            return null;
        }
        int end = Math.min(n, p + 2 + u16(b, p));
        p += 2;
        while (p + 4 <= end) {
            int type = u16(b, p);
            int len = u16(b, p + 2);
            p += 4;
            if (type == 0) {
                if (p + 2 > end) {
                    return null;
                }
                int q = p + 2;
                int listEnd = Math.min(end, q + u16(b, p));
                while (q + 3 <= listEnd) {
                    int kind = b[q] & 0xff;
                    int nl = u16(b, q + 1);
                    q += 3;
                    if (kind == 0 && q + nl <= listEnd) {
                        return cleanHost(new String(b, q, nl, java.nio.charset.Charset.forName("US-ASCII")));
                    }
                    q += nl;
                }
                return null;
            }
            p += len;
        }
        return null;
    }

    static String httpHost(byte[] b, int n) {
        String head = new String(b, 0, n, java.nio.charset.Charset.forName("ISO-8859-1"));
        String[] lines = head.split("\r?\n");
        for (int i = 1; i < lines.length; i++) {
            String l = lines[i];
            if (l.length() == 0) {
                break;
            }
            int c = l.indexOf(':');
            if (c > 0 && "host".equalsIgnoreCase(l.substring(0, c).trim())) {
                String h = l.substring(c + 1).trim();
                if (h.startsWith("[")) {
                    return null;
                }
                int colon = h.indexOf(':');
                if (colon >= 0) {
                    h = h.substring(0, colon);
                }
                return cleanHost(h);
            }
        }
        return null;
    }

    private static boolean headerEnd(byte[] b, int n) {
        for (int i = 3; i < n; i++) {
            if (b[i] == '\n' && (b[i - 1] == '\n' || (b[i - 1] == '\r' && b[i - 2] == '\n'))) {
                return true;
            }
        }
        return false;
    }

    private static String cleanHost(String h) {
        String s = h.trim().toLowerCase(Locale.US);
        if (s.endsWith(".")) {
            s = s.substring(0, s.length() - 1);
        }
        return validHost(s) ? s : null;
    }

    static boolean validHost(String s) {
        if (s == null || s.length() < 3 || s.length() > 253 || s.indexOf('.') < 0) {
            return false;
        }
        String[] labels = s.split("\\.", -1);
        for (int i = 0; i < labels.length; i++) {
            String l = labels[i];
            if (l.length() < 1 || l.length() > 63) {
                return false;
            }
            for (int j = 0; j < l.length(); j++) {
                char c = l.charAt(j);
                boolean ok = (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') || c == '_' || (c == '-' && j > 0 && j < l.length() - 1);
                if (!ok) {
                    return false;
                }
            }
        }
        String tld = labels[labels.length - 1];
        return tld.startsWith("xn--") || tld.matches("[a-z][a-z]+");
    }

    private static int u16(byte[] b, int p) {
        return ((b[p] & 0xff) << 8) | (b[p + 1] & 0xff);
    }

    private static int verify(File data, File sig) {
        byte[] d = readBytes(data, 1 << 20);
        byte[] s = readBytes(sig, 4096);
        if (d == null || s == null) {
            System.out.println("bad");
            return EXIT_REFUSED;
        }
        if (signed(d, s)) {
            System.out.println("ok");
            return EXIT_OK;
        }
        System.out.println("bad");
        return EXIT_REFUSED;
    }

    static boolean signed(byte[] data, byte[] sig) {
        try {
            KeyFactory kf = KeyFactory.getInstance("EC");
            PublicKey key = kf.generatePublic(new X509EncodedKeySpec(base64(CATALOG_KEY)));
            Signature v = Signature.getInstance("SHA256withECDSA");
            v.initVerify(key);
            v.update(data);
            return v.verify(sig);
        } catch (Exception e) {
            return false;
        }
    }

    static byte[] base64(String s) {
        String alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
        byte[] out = new byte[s.length() * 3 / 4 + 3];
        int bits = 0;
        int acc = 0;
        int n = 0;
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (c == '=') {
                break;
            }
            int v = alphabet.indexOf(c);
            if (v < 0) {
                continue;
            }
            acc = (acc << 6) | v;
            bits += 6;
            if (bits >= 8) {
                bits -= 8;
                out[n++] = (byte) ((acc >> bits) & 0xff);
            }
        }
        byte[] r = new byte[n];
        System.arraycopy(out, 0, r, 0, n);
        return r;
    }

    private static int selftest() {
        List<String> failed = new ArrayList<String>();
        int total = 0;
        byte[] hello = clientHello("ads.example.com");
        total++;
        if (!"ads.example.com".equals(sni(hello, hello.length))) {
            failed.add("sni");
        }
        total++;
        if (sni(hello, 20) != null) {
            failed.add("sni-truncated");
        }
        byte[] http = "GET / HTTP/1.1\r\nUser-Agent: x\r\nHost: Tracker.Example.NET:80\r\n\r\n".getBytes(java.nio.charset.Charset.forName("US-ASCII"));
        total++;
        if (!"tracker.example.net".equals(httpHost(http, http.length))) {
            failed.add("http-host");
        }
        String table = "  sl  local_address rem_address   st tx_queue rx_queue tr tm->when retrnsmt   uid  timeout inode\n"
            + "   0: 0100007F:01BB 0100007F:C350 01 00000000:00000000 00:00000000 00000000     0        0 1 1\n"
            + "   1: 0100007F:C350 0100007F:01BB 01 00000000:00000000 00:00000000 00000000 10123        0 2 1\n";
        total++;
        if (uidIn(table, 0xC350, 443) != 10123) {
            failed.add("uid");
        }
        total++;
        if (validHost("192.168.0.1") || validHost("-bad.example.com") || !validHost("xn--bcher-kva.example") || !validHost("a_b.example.co")) {
            failed.add("host-validation");
        }
        total++;
        byte[] b = base64("TWFu");
        if (b.length != 3 || b[0] != 'M' || b[1] != 'a' || b[2] != 'n') {
            failed.add("base64");
        }
        byte[] vector = base64(SELFTEST_SIG);
        total++;
        if (!signed("stevenblock-selftest".getBytes(java.nio.charset.Charset.forName("US-ASCII")), vector)) {
            failed.add("signature");
        }
        total++;
        if (signed("stevenblock-selftesT".getBytes(java.nio.charset.Charset.forName("US-ASCII")), vector)) {
            failed.add("signature-tampered");
        }
        if (failed.isEmpty()) {
            System.out.println("ok " + total);
            return EXIT_OK;
        }
        System.out.println("fail " + failed);
        return EXIT_REFUSED;
    }

    private static byte[] clientHello(String host) {
        byte[] name = host.getBytes(java.nio.charset.Charset.forName("US-ASCII"));
        int ext = 2 + 1 + 2 + name.length;
        int exts = 4 + ext + 4;
        int body = 2 + 32 + 1 + 2 + 2 + 1 + 1 + 2 + exts;
        byte[] b = new byte[5 + 4 + body];
        int p = 0;
        b[p++] = 0x16;
        b[p++] = 0x03;
        b[p++] = 0x01;
        b[p++] = (byte) ((4 + body) >> 8);
        b[p++] = (byte) (4 + body);
        b[p++] = 0x01;
        b[p++] = 0;
        b[p++] = (byte) (body >> 8);
        b[p++] = (byte) body;
        b[p++] = 0x03;
        b[p++] = 0x03;
        p += 32;
        b[p++] = 0;
        b[p++] = 0;
        b[p++] = 2;
        b[p++] = 0x13;
        b[p++] = 0x01;
        b[p++] = 1;
        b[p++] = 0;
        b[p++] = (byte) (exts >> 8);
        b[p++] = (byte) exts;
        b[p++] = 0x00;
        b[p++] = 0x2b;
        b[p++] = 0;
        b[p++] = 0;
        b[p++] = 0;
        b[p++] = 0;
        b[p++] = (byte) (ext >> 8);
        b[p++] = (byte) ext;
        b[p++] = (byte) ((ext - 2) >> 8);
        b[p++] = (byte) (ext - 2);
        b[p++] = 0;
        b[p++] = (byte) (name.length >> 8);
        b[p++] = (byte) name.length;
        System.arraycopy(name, 0, b, p, name.length);
        return b;
    }

    private static void record(StringBuilder trace, HttpURLConnection c, int status) {
        trace.append("HTTP/1.1 ").append(status).append('\n');
        Map<String, List<String>> fields = c.getHeaderFields();
        for (Map.Entry<String, List<String>> e : fields.entrySet()) {
            String name = e.getKey();
            if (name == null || name.length() == 0) {
                continue;
            }
            List<String> values = e.getValue();
            if (values == null) {
                continue;
            }
            for (String v : values) {
                trace.append(name).append(": ").append(clean(v)).append('\n');
            }
        }
        trace.append('\n');
    }

    private static boolean write(File f, String text) {
        OutputStream o = null;
        try {
            o = new FileOutputStream(f);
            o.write(text.getBytes("UTF-8"));
            return true;
        } catch (IOException e) {
            return false;
        } finally {
            close(o);
        }
    }

    private static byte[] readBytes(File f, int max) {
        InputStream in = null;
        try {
            in = new FileInputStream(f);
            byte[] buf = new byte[max + 1];
            int n = 0;
            while (n < buf.length) {
                int r = in.read(buf, n, buf.length - n);
                if (r < 0) {
                    break;
                }
                n += r;
            }
            if (n > max) {
                return null;
            }
            byte[] out = new byte[n];
            System.arraycopy(buf, 0, out, 0, n);
            return out;
        } catch (IOException e) {
            return null;
        } finally {
            close(in);
        }
    }

    private static String readText(File f, int max) {
        byte[] b = readBytes(f, max);
        if (b == null) {
            return null;
        }
        return new String(b, java.nio.charset.Charset.forName("ISO-8859-1"));
    }

    private static void empty(File f) {
        write(f, "");
    }

    private static long number(String s) {
        if (s == null) {
            return -1;
        }
        try {
            return Long.parseLong(s.trim());
        } catch (NumberFormatException e) {
            return -1;
        }
    }

    private static void pause(long ms) {
        try {
            Thread.sleep(ms);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }

    private static boolean tls13() {
        try {
            String[] protocols = SSLContext.getDefault().getDefaultSSLParameters().getProtocols();
            for (String p : protocols) {
                if ("TLSv1.3".equals(p)) {
                    return true;
                }
            }
        } catch (Exception e) {
            return false;
        }
        return false;
    }

    private static String describe(Throwable t) {
        String m = t.getMessage();
        if (m == null || m.trim().length() == 0) {
            return t.getClass().getSimpleName();
        }
        return t.getClass().getSimpleName() + ": " + m;
    }

    private static String clean(String s) {
        if (s == null) {
            return "";
        }
        StringBuilder b = new StringBuilder(s.length());
        for (int i = 0; i < s.length() && b.length() < 300; i++) {
            char ch = s.charAt(i);
            b.append(ch < 32 || ch == 127 ? ' ' : ch);
        }
        return b.toString();
    }

    private static int fail(int code, String kind, String detail) {
        System.err.println("sbfetch: " + kind + ": " + clean(detail));
        return code;
    }

    private static void close(java.io.Closeable c) {
        if (c == null) {
            return;
        }
        try {
            c.close();
        } catch (IOException e) {
            return;
        }
    }
}
