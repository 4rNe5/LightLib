package dev.arne5.lightlib.eink.data;

import android.content.Context;
import android.content.SharedPreferences;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

import dev.arne5.lightlib.eink.net.Remote;

/**
 * What this device keeps: the account's book list (to show without a
 * network), each book's reading state, the books and covers fetched, and
 * the reader's settings.
 */
public final class Store {
    /** A book's place: as the account keeps it, with whether it still has to go up. */
    public static final class Reading {
        /** The CFI (without the account's "foliate:" prefix), or "" before any reading. */
        public String cfi = "";
        public double fraction;
        public boolean completed;
        /** When it was read here or saved elsewhere, by the server's clock. */
        public long at;
        /** Changed here and not yet on the account. */
        public boolean dirty;

        JSONObject toJson() throws JSONException {
            return new JSONObject().put("cfi", cfi).put("fraction", fraction).put("completed", completed)
                    .put("at", at).put("dirty", dirty);
        }

        static Reading fromJson(JSONObject o) {
            Reading r = new Reading();
            r.cfi = o.optString("cfi", "");
            r.fraction = o.optDouble("fraction", 0);
            r.completed = o.optBoolean("completed", false);
            r.at = o.optLong("at", 0);
            r.dirty = o.optBoolean("dirty", false);
            return r;
        }
    }

    private static Store instance;
    private final Context context;
    private final SharedPreferences reading;
    private final SharedPreferences settings;

    private Store(Context context) {
        this.context = context.getApplicationContext();
        reading = this.context.getSharedPreferences("reading", Context.MODE_PRIVATE);
        settings = this.context.getSharedPreferences("settings", Context.MODE_PRIVATE);
    }

    public static synchronized Store get(Context context) {
        if (instance == null) instance = new Store(context);
        return instance;
    }

    // --- books --------------------------------------------------------------

    private File dir(String name) {
        File d = new File(context.getFilesDir(), name);
        if (!d.exists()) d.mkdirs();
        return d;
    }

    public File bookFile(String md5) {
        return new File(dir("books"), md5 + ".epub");
    }

    public File coverFile(String md5) {
        return new File(dir("covers"), md5 + ".jpg");
    }

    /** The account's books, as the last sync left them. */
    public synchronized List<Remote.Book> books() {
        return list("books.json");
    }

    /** Books brought over USB (data/UsbImport.java). */
    public synchronized List<Remote.Book> usbBooks() {
        return list("usb_books.json");
    }

    public synchronized void saveUsbBooks(List<Remote.Book> books) throws IOException {
        saveList("usb_books.json", books);
    }

    /** Both lists, one entry per book (the account's where both have it). */
    public synchronized List<Remote.Book> allBooks() {
        List<Remote.Book> out = new ArrayList<>(books());
        java.util.Set<String> seen = new java.util.HashSet<>();
        for (Remote.Book b : out) seen.add(b.md5);
        for (Remote.Book b : usbBooks()) if (seen.add(b.md5)) out.add(b);
        return out;
    }

    public synchronized boolean fromUsb(String md5) {
        for (Remote.Book b : usbBooks()) if (b.md5.equals(md5)) return true;
        return false;
    }

    private List<Remote.Book> list(String name) {
        List<Remote.Book> out = new ArrayList<>();
        File f = new File(context.getFilesDir(), name);
        if (!f.exists()) return out;
        try {
            JSONArray rows = new JSONArray(read(f));
            for (int i = 0; i < rows.length(); i++) out.add(Remote.Book.fromJson(rows.getJSONObject(i)));
        } catch (IOException | JSONException ignored) {
            // A list that cannot be read is fetched again.
        }
        return out;
    }

    public synchronized void saveBooks(List<Remote.Book> books) throws IOException {
        saveList("books.json", books);
    }

    private void saveList(String name, List<Remote.Book> books) throws IOException {
        JSONArray rows = new JSONArray();
        try {
            for (Remote.Book b : books) rows.put(b.toJson());
        } catch (JSONException e) {
            throw new IOException(e);
        }
        File f = new File(context.getFilesDir(), name);
        File tmp = new File(f.getPath() + ".tmp");
        FileOutputStream out = new FileOutputStream(tmp);
        try {
            out.write(rows.toString().getBytes("UTF-8"));
        } finally {
            out.close();
        }
        if (!tmp.renameTo(f)) throw new IOException("could not save the list");
    }

    private static String read(File f) throws IOException {
        FileInputStream in = new FileInputStream(f);
        try {
            byte[] b = new byte[(int) f.length()];
            int n = 0;
            while (n < b.length) {
                int r = in.read(b, n, b.length - n);
                if (r < 0) break;
                n += r;
            }
            return new String(b, 0, n, "UTF-8");
        } finally {
            in.close();
        }
    }

    // --- reading ------------------------------------------------------------

    public synchronized Reading reading(String md5) {
        String s = reading.getString(md5, null);
        if (s == null) return new Reading();
        try {
            return Reading.fromJson(new JSONObject(s));
        } catch (JSONException e) {
            return new Reading();
        }
    }

    public synchronized void setReading(String md5, Reading r) {
        try {
            reading.edit().putString(md5, r.toJson().toString()).commit();
        } catch (JSONException ignored) {
            // (Plain values: cannot happen.)
        }
    }

    public synchronized List<String> dirty() {
        List<String> out = new ArrayList<>();
        for (String md5 : reading.getAll().keySet()) if (reading(md5).dirty) out.add(md5);
        return out;
    }

    // --- settings -------------------------------------------------------------

    /** Used without an account: books come over USB only. */
    public boolean offline() {
        return settings.getBoolean("offline", false);
    }

    public void setOffline(boolean on) {
        settings.edit().putBoolean("offline", on).commit();
    }

    public int fontSize() {
        return settings.getInt("fontSize", 20);
    }

    public void setFontSize(int sp) {
        settings.edit().putInt("fontSize", Math.max(12, Math.min(40, sp))).apply();
    }

    /** Line height in tenths of the font size (17 = 1.7). */
    public int lineSpacing() {
        return settings.getInt("lineSpacing", 18);
    }

    public void setLineSpacing(int tenths) {
        settings.edit().putInt("lineSpacing", Math.max(13, Math.min(26, tenths))).apply();
    }

    public int margin() {
        return settings.getInt("margin", 24);
    }

    public void setMargin(int dp) {
        settings.edit().putInt("margin", Math.max(8, Math.min(64, dp))).apply();
    }

    public boolean ruby() {
        return settings.getBoolean("ruby", true);
    }

    public void setRuby(boolean on) {
        settings.edit().putBoolean("ruby", on).apply();
    }

    public long lastSync() {
        return settings.getLong("lastSync", 0);
    }

    public void setLastSync(long at) {
        settings.edit().putLong("lastSync", at).apply();
    }
}
