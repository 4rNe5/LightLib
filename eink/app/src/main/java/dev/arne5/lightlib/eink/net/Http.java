package dev.arne5.lightlib.eink.net;

import android.content.Context;

import java.io.IOException;
import java.io.InputStream;
import java.security.KeyStore;
import java.security.Provider;
import java.security.Security;
import java.security.cert.CertificateException;
import java.security.cert.CertificateFactory;
import java.security.cert.X509Certificate;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.Date;
import java.util.List;
import java.util.Locale;
import java.util.TimeZone;
import java.util.concurrent.TimeUnit;

import javax.net.ssl.SSLContext;
import javax.net.ssl.TrustManager;
import javax.net.ssl.TrustManagerFactory;
import javax.net.ssl.X509TrustManager;

import okhttp3.ConnectionSpec;
import okhttp3.Interceptor;
import okhttp3.OkHttpClient;
import okhttp3.Protocol;
import okhttp3.Response;

import org.conscrypt.Conscrypt;

/**
 * The one HTTP client. Android 4.4 has TLS 1.2 switched off and the
 * root certificates of 2013 - the project's address is signed by roots it
 * does not know (Let's Encrypt's ISRG X1 came in 7.1.1). So TLS is
 * Conscrypt's (BoringSSL, in the app), and a certificate is checked
 * against Mozilla's roots of today shipped in the app (assets/certs,
 * certifi's cacert.pem), then the system's.
 */
public final class Http {
    private Http() {}

    private static volatile OkHttpClient client;
    /** The server's clock less this device's, from the answers' Date (an e-ink reader's clock drifts). */
    private static volatile long clockOffset;

    public static synchronized void init(Context context) {
        if (client != null) return;
        try {
            Provider conscrypt = Conscrypt.newProvider();
            Security.insertProviderAt(conscrypt, 1);
            X509TrustManager trust = trustManager(context, conscrypt);
            SSLContext ssl = SSLContext.getInstance("TLS", conscrypt);
            ssl.init(null, new TrustManager[] {trust}, null);
            client = new OkHttpClient.Builder()
                    .sslSocketFactory(ssl.getSocketFactory(), trust)
                    .connectionSpecs(Arrays.asList(ConnectionSpec.MODERN_TLS))
                    // HTTP/2 needs ALPN of the platform's own sockets: one protocol less to go wrong.
                    .protocols(Collections.singletonList(Protocol.HTTP_1_1))
                    .connectTimeout(20, TimeUnit.SECONDS)
                    .readTimeout(60, TimeUnit.SECONDS)
                    .writeTimeout(60, TimeUnit.SECONDS)
                    .addNetworkInterceptor(new Interceptor() {
                        @Override
                        public Response intercept(Chain chain) throws IOException {
                            Response r = chain.proceed(chain.request());
                            noteClock(r.header("Date"));
                            return r;
                        }
                    })
                    .build();
        } catch (Exception e) {
            throw new IllegalStateException("TLS setup failed", e);
        }
    }

    public static OkHttpClient client() {
        if (client == null) throw new IllegalStateException("Http.init not called");
        return client;
    }

    /** Now by the server's clock, in milliseconds. */
    public static long now() {
        return System.currentTimeMillis() + clockOffset;
    }

    static void noteClock(String date) {
        if (date == null) return;
        try {
            SimpleDateFormat f = new SimpleDateFormat("EEE, dd MMM yyyy HH:mm:ss zzz", Locale.US);
            f.setTimeZone(TimeZone.getTimeZone("GMT"));
            Date d = f.parse(date);
            // (A second's precision: only drift beyond that matters.)
            long off = d.getTime() - System.currentTimeMillis();
            clockOffset = Math.abs(off) < 2000 ? 0 : off;
        } catch (ParseException ignored) {
            // Kept as it was.
        }
    }

    private static X509TrustManager trustManager(Context context, Provider conscrypt) throws Exception {
        KeyStore roots = KeyStore.getInstance(KeyStore.getDefaultType());
        roots.load(null, null);
        CertificateFactory cf = CertificateFactory.getInstance("X.509");
        InputStream in = context.getAssets().open("certs/roots.pem");
        try {
            int i = 0;
            for (java.security.cert.Certificate c : cf.generateCertificates(in)) {
                roots.setCertificateEntry("root" + (i++), c);
            }
        } finally {
            in.close();
        }
        final List<X509TrustManager> managers = new ArrayList<>();
        TrustManagerFactory shipped = TrustManagerFactory.getInstance(TrustManagerFactory.getDefaultAlgorithm());
        shipped.init(roots);
        for (TrustManager tm : shipped.getTrustManagers()) {
            if (tm instanceof X509TrustManager) managers.add((X509TrustManager) tm);
        }
        TrustManagerFactory system = TrustManagerFactory.getInstance(TrustManagerFactory.getDefaultAlgorithm());
        system.init((KeyStore) null);
        for (TrustManager tm : system.getTrustManagers()) {
            if (tm instanceof X509TrustManager) managers.add((X509TrustManager) tm);
        }
        return new X509TrustManager() {
            @Override
            public void checkClientTrusted(X509Certificate[] chain, String authType) throws CertificateException {
                throw new CertificateException("no client certificates here");
            }

            @Override
            public void checkServerTrusted(X509Certificate[] chain, String authType) throws CertificateException {
                CertificateException last = null;
                for (X509TrustManager tm : managers) {
                    try {
                        tm.checkServerTrusted(chain, authType);
                        return;
                    } catch (CertificateException e) {
                        last = e;
                    }
                }
                throw last != null ? last : new CertificateException("no trust manager");
            }

            @Override
            public X509Certificate[] getAcceptedIssuers() {
                List<X509Certificate> all = new ArrayList<>();
                for (X509TrustManager tm : managers) all.addAll(Arrays.asList(tm.getAcceptedIssuers()));
                return all.toArray(new X509Certificate[0]);
            }
        };
    }

    // --- times as the project writes them ---------------------------------

    /** An ISO 8601 time of the project ("2026-12-01T11:54:50.425+00:00", microseconds too) in ms, or 0. */
    public static long parseTime(String s) {
        if (s == null || s.length() < 19) return 0;
        try {
            String t = s.replace(' ', 'T');
            String base = t.substring(0, 19);
            int i = 19;
            long ms = 0;
            if (i < t.length() && t.charAt(i) == '.') {
                int j = i + 1;
                StringBuilder frac = new StringBuilder();
                while (j < t.length() && Character.isDigit(t.charAt(j))) frac.append(t.charAt(j++));
                String f = (frac.toString() + "000").substring(0, 3);
                ms = Long.parseLong(f);
                i = j;
            }
            String zone = i < t.length() ? t.substring(i) : "Z";
            SimpleDateFormat f = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss", Locale.US);
            f.setTimeZone(TimeZone.getTimeZone("UTC"));
            long at = f.parse(base).getTime() + ms;
            if (!zone.equals("Z") && !zone.isEmpty()) {
                int sign = zone.charAt(0) == '-' ? -1 : 1;
                String z = zone.substring(1).replace(":", "");
                int hh = Integer.parseInt(z.substring(0, 2));
                int mm = z.length() >= 4 ? Integer.parseInt(z.substring(2, 4)) : 0;
                at -= sign * (hh * 3600000L + mm * 60000L);
            }
            return at;
        } catch (Exception e) {
            return 0;
        }
    }

    public static String formatTime(long ms) {
        SimpleDateFormat f = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", Locale.US);
        f.setTimeZone(TimeZone.getTimeZone("UTC"));
        return f.format(new Date(ms));
    }
}
