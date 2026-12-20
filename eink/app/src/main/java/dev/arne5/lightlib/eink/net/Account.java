package dev.arne5.lightlib.eink.net;

import android.content.Context;
import android.content.SharedPreferences;

import org.json.JSONException;
import org.json.JSONObject;

import java.io.IOException;

import okhttp3.MediaType;
import okhttp3.Request;
import okhttp3.RequestBody;
import okhttp3.Response;

/**
 * The owner's account on this device: a session of its own, got with a
 * link code (the project's device-link function, made on a signed-in
 * phone or the web) and kept fresh with its refresh token. Nothing of
 * the owner's sign-in (Google) is here.
 */
public final class Account {
    /** The project, and its publishable key (meant for apps; the tables answer the owner only). */
    public static final String PROJECT = "https://ggagbhdqdrmomrednwfx.supabase.co";
    public static final String KEY = "sb_publishable_7KVy0_UhuKc4YscNOk9XuA_UvUELu2P";
    /** The books' files: Cloudflare R2 through the Worker (cloudflare/files.js), the same key and token. */
    public static final String FILES = "https://lightlib.4rnne5.workers.dev/files/v1";
    static final MediaType JSON = MediaType.parse("application/json; charset=utf-8");

    public static final class BadCode extends IOException {
        BadCode() {
            super("bad_code");
        }
    }

    public static final class TooMany extends IOException {
        TooMany() {
            super("too_many_attempts");
        }
    }

    public static final class SignedOut extends IOException {
        SignedOut() {
            super("signed_out");
        }
    }

    private static Account instance;
    private final SharedPreferences prefs;

    private Account(Context context) {
        prefs = context.getApplicationContext().getSharedPreferences("account", Context.MODE_PRIVATE);
    }

    public static synchronized Account get(Context context) {
        if (instance == null) instance = new Account(context);
        return instance;
    }

    public boolean linked() {
        return prefs.getString("refresh", null) != null;
    }

    public String userId() {
        return prefs.getString("user", null);
    }

    public String email() {
        return prefs.getString("email", "");
    }

    /** Links this device with a code from the phone or the web. */
    public void link(String code) throws IOException {
        JSONObject body = new JSONObject();
        try {
            body.put("action", "redeem");
            body.put("code", code);
        } catch (JSONException e) {
            throw new IOException(e);
        }
        Request req = new Request.Builder()
                .url(PROJECT + "/functions/v1/device-link")
                .header("apikey", KEY)
                .post(RequestBody.create(JSON, body.toString()))
                .build();
        Response res = Http.client().newCall(req).execute();
        try {
            String text = res.body() == null ? "" : res.body().string();
            if (res.code() == 400 && text.contains("bad_code")) throw new BadCode();
            if (res.code() == 429) throw new TooMany();
            if (!res.isSuccessful()) throw new IOException("HTTP " + res.code() + " " + text);
            save(new JSONObject(text));
        } catch (JSONException e) {
            throw new IOException(e);
        } finally {
            res.close();
        }
    }

    private synchronized void save(JSONObject s) throws JSONException {
        long expiresIn = s.optLong("expires_in", 3600);
        SharedPreferences.Editor e = prefs.edit()
                .putString("access", s.getString("access_token"))
                .putString("refresh", s.getString("refresh_token"))
                .putLong("expires", System.currentTimeMillis() + expiresIn * 1000L);
        JSONObject user = s.optJSONObject("user");
        if (user != null) {
            if (user.optString("id", null) != null) e.putString("user", user.getString("id"));
            if (user.has("email")) e.putString("email", user.optString("email", ""));
        }
        e.commit();
    }

    /** A token that is good for a minute at least, refreshed when it is not. */
    public synchronized String accessToken(boolean forceRefresh) throws IOException {
        String refresh = prefs.getString("refresh", null);
        if (refresh == null) throw new SignedOut();
        long expires = prefs.getLong("expires", 0);
        String access = prefs.getString("access", null);
        if (!forceRefresh && access != null && System.currentTimeMillis() < expires - 60_000) return access;
        JSONObject body = new JSONObject();
        try {
            body.put("refresh_token", refresh);
        } catch (JSONException e) {
            throw new IOException(e);
        }
        Request req = new Request.Builder()
                .url(PROJECT + "/auth/v1/token?grant_type=refresh_token")
                .header("apikey", KEY)
                .post(RequestBody.create(JSON, body.toString()))
                .build();
        Response res = Http.client().newCall(req).execute();
        try {
            String text = res.body() == null ? "" : res.body().string();
            if (res.code() == 400 || res.code() == 401 || res.code() == 403) {
                // The session was ended elsewhere (signed out, revoked): link again.
                String t = text.toLowerCase(java.util.Locale.ROOT);
                if (t.contains("refresh_token") || t.contains("refresh token") || t.contains("invalid_grant")
                        || t.contains("session")) {
                    clear();
                    throw new SignedOut();
                }
            }
            if (!res.isSuccessful()) throw new IOException("HTTP " + res.code() + " " + text);
            JSONObject s = new JSONObject(text);
            save(s);
            return s.getString("access_token");
        } catch (JSONException e) {
            throw new IOException(e);
        } finally {
            res.close();
        }
    }

    /** Ends this device's session (on the project too, when it answers). */
    public void signOut() {
        String access = prefs.getString("access", null);
        if (access != null) {
            try {
                Request req = new Request.Builder()
                        .url(PROJECT + "/auth/v1/logout?scope=local")
                        .header("apikey", KEY)
                        .header("Authorization", "Bearer " + access)
                        .post(RequestBody.create(JSON, "{}"))
                        .build();
                Http.client().newCall(req).execute().close();
            } catch (IOException ignored) {
                // Offline: the session ends here anyway.
            }
        }
        clear();
    }

    private synchronized void clear() {
        prefs.edit().clear().commit();
    }
}
