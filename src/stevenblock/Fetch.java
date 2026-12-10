package stevenblock;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.MalformedURLException;
import java.net.URL;
import java.net.UnknownHostException;
import java.util.List;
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
        if (args.length == 1 && "probe".equals(args[0])) {
            System.out.println("ok " + (tls13() ? "tls13" : "tls12"));
            return EXIT_OK;
        }
        if (args.length != 7 || !"get".equals(args[0])) {
            return fail(EXIT_REFUSED, "usage", "get <peek|full> <url> <body-file> <header-file> <max-bytes> <user-agent>");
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
