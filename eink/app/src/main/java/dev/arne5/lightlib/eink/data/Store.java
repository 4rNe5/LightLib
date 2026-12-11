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

    /** A page the reader marked: its place, and what to call it in the list. */
    public static final class Bookmark {
        public String cfi = "";
        public double fraction;
        /** The chapter it is in ("" for none). */
        public String label = "";
        public long at;

        JSONObject toJson() throws JSONException {
            return new JSONObject().put("cfi", cfi).put("fraction", fraction).put("label", label).put("at", at);
        }

        static Bookmark fromJson(JSONObject o) {
            Bookmark b = new Bookmark();
            b.cfi = o.optString("cfi", "");
            b.fraction = o.optDouble("fraction", 0);
            b.label = o.optString("label", "");
            b.at = o.optLong("at", 0);
            return b;
        }
    }

    /** What a tap on the page's sides does. */
    public static final int TAPS_EDGES = 0;
    /** Either side turns on (one hand). */
    public static final int TAPS_FORWARD = 1;
    /** Taps only open the menu; the buttons turn. */
    public static final int TAPS_OFF = 2;

    private static Store instance;
    private final Context context;
    private final SharedPreferences reading;
    private final SharedPreferences settings;
    private final SharedPreferences bookmarks;

    private Store(Context context) {
        this.context = context.getApplicationContext();
        reading = this.context.getSharedPreferences("reading", Context.MODE_PRIVATE);
        settings = this.context.getSharedPreferences("settings", Context.MODE_PRIVATE);
        bookmarks = this.context.getSharedPreferences("bookmarks", Context.MODE_PRIVATE);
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

    /** Text drawn heavier: a thin serif is faint on a panel. */
    public boolean bold() {
        return settings.getBoolean("bold", false);
    }

    public void setBold(boolean on) {
        settings.edit().putBoolean("bold", on).apply();
    }

    /** Space after a paragraph, in tenths of a line (0: as the book has it). */
    public int paragraphGap() {
        return settings.getInt("paragraphGap", 0);
    }

    public void setParagraphGap(int tenths) {
        settings.edit().putInt("paragraphGap", Math.max(0, Math.min(10, tenths))).apply();
    }

    /** Every how many turns the whole panel is cleared of ghosts (0: never; the device's own). */
    public int refreshEvery() {
        return settings.getInt("refreshEvery", 0);
    }

    public void setRefreshEvery(int pages) {
        settings.edit().putInt("refreshEvery", Math.max(0, Math.min(50, pages))).apply();
    }

    /** {@link #TAPS_EDGES}, {@link #TAPS_FORWARD} or {@link #TAPS_OFF}. */
    public int taps() {
        int t = settings.getInt("taps", TAPS_EDGES);
        return t < TAPS_EDGES || t > TAPS_OFF ? TAPS_EDGES : t;
    }

    public void setTaps(int taps) {
        settings.edit().putInt("taps", taps).apply();
    }

    /** The page buttons turn the other way. */
    public boolean keysSwapped() {
        return settings.getBoolean("keysSwapped", false);
    }

    public void setKeysSwapped(boolean on) {
        settings.edit().putBoolean("keysSwapped", on).apply();
    }

    /** The time and the battery over the page. */
    public boolean statusLine() {
        return settings.getBoolean("statusLine", true);
    }

    public void setStatusLine(boolean on) {
        settings.edit().putBoolean("statusLine", on).apply();
    }

    // --- the shelf ------------------------------------------------------------

    /** Covers three to a row with their titles. */
    public static final int SHELF_LARGE = 0;
    /** Four to a row, covers alone (the cover carries the title). */
    public static final int SHELF_NORMAL = 1;
    /** Five to a row, covers alone. */
    public static final int SHELF_DENSE = 2;
    /** One book to a line: a small cover, the title, the author, how far. */
    public static final int SHELF_LIST = 3;

    /** Five to a row unless the reader chose otherwise: the most books on one screen of a 6" panel. */
    public int shelfView() {
        int v = settings.getInt("shelfView", SHELF_DENSE);
        return v < SHELF_LARGE || v > SHELF_LIST ? SHELF_DENSE : v;
    }

    public void setShelfView(int view) {
        settings.edit().putInt("shelfView", view).apply();
    }

    /** Read last first. */
    public static final int SORT_RECENT = 0;
    public static final int SORT_TITLE = 1;
    /** Added last first. */
    public static final int SORT_ADDED = 2;

    public int shelfSort() {
        int v = settings.getInt("shelfSort", SORT_RECENT);
        return v < SORT_RECENT || v > SORT_ADDED ? SORT_RECENT : v;
    }

    public void setShelfSort(int sort) {
        settings.edit().putInt("shelfSort", sort).apply();
    }

    /** The book to go on with, as a card over the first screen. */
    public boolean continueCard() {
        return settings.getBoolean("continueCard", true);
    }

    public void setContinueCard(boolean on) {
        settings.edit().putBoolean("continueCard", on).apply();
    }

    /** The books' files on this device: how many, how many bytes. */
    public long[] booksOnDevice() {
        long n = 0, bytes = 0;
        File[] files = dir("books").listFiles();
        if (files != null) {
            for (File f : files) {
                if (!f.isFile()) continue;
                n++;
                bytes += f.length();
            }
        }
        return new long[] {n, bytes};
    }

    // --- bookmarks ------------------------------------------------------------

    /** A book's bookmarks, in the order of the book. */
    public synchronized List<Bookmark> bookmarks(String md5) {
        List<Bookmark> out = new ArrayList<>();
        try {
            JSONArray a = new JSONArray(bookmarks.getString(md5, "[]"));
            for (int i = 0; i < a.length(); i++) {
                JSONObject o = a.optJSONObject(i);
                if (o != null) out.add(Bookmark.fromJson(o));
            }
        } catch (JSONException ignored) {
            // Unreadable: none.
        }
        java.util.Collections.sort(out, new java.util.Comparator<Bookmark>() {
            @Override
            public int compare(Bookmark a, Bookmark b) {
                return Double.compare(a.fraction, b.fraction);
            }
        });
        return out;
    }

    public synchronized void setBookmarks(String md5, List<Bookmark> list) {
        JSONArray a = new JSONArray();
        try {
            for (Bookmark b : list) a.put(b.toJson());
        } catch (JSONException ignored) {
            return;
        }
        bookmarks.edit().putString(md5, a.toString()).apply();
    }

    public long lastSync() {
        return settings.getLong("lastSync", 0);
    }

    public void setLastSync(long at) {
        settings.edit().putLong("lastSync", at).apply();
    }
}
