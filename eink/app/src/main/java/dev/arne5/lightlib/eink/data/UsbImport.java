package dev.arne5.lightlib.eink.data;

import android.content.Context;
import android.content.SharedPreferences;
import android.os.Environment;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;
import java.util.zip.ZipEntry;
import java.util.zip.ZipFile;

import dev.arne5.lightlib.eink.net.Http;
import dev.arne5.lightlib.eink.net.Remote;

/**
 * Books brought over USB, for a reader without a network: the zip the
 * web makes (Settings → E-ink reader (USB), lib/services/sync/eink_package.dart),
 * copied to the top of the storage or its Download folder - or the same
 * unpacked, a LightLib folder. Books and covers go into the app's own
 * files, each book's place is taken where it is newer than this device's.
 * One way: nothing is written back.
 */
public final class UsbImport {
    public static final int VERSION = 1;
    private static final String FOLDER = "LightLib";

    public static final class NewerFormat extends IOException {
        NewerFormat() {
            super("newer_format");
        }
    }

    /** What was found: a zip, or an unpacked folder. */
    public static final class Source {
        public final File file;
        public final boolean zip;
        /** When it was made: the time in its name (lightlib-eink-YYYYMMDD-HHMM), else the file's. */
        final String order;

        Source(File file, boolean zip) {
            this.file = file;
            this.zip = zip;
            java.util.regex.Matcher m = java.util.regex.Pattern.compile("lightlib-eink-(\\d{8})-(\\d{4})").matcher(file.getName());
            File stamp = zip ? file : new File(file, "library.json");
            // A copy over USB may keep the computer's time or take the copying's: the name says when it was made.
            order = (m.find() ? m.group(1) + m.group(2) : "000000000000")
                    + String.format(java.util.Locale.ROOT, "%015d", stamp.lastModified());
        }

        String signature() {
            File stamp = zip ? file : new File(file, "library.json");
            return file.getPath() + "|" + stamp.length() + "|" + stamp.lastModified();
        }
    }

    public interface Progress {
        void at(int done, int total);
    }

    private final Store store;
    private final SharedPreferences prefs;

    public UsbImport(Context context) {
        store = Store.get(context);
        prefs = context.getApplicationContext().getSharedPreferences("usb", Context.MODE_PRIVATE);
    }

    /** The places a USB copy lands: the storage the computer sees, an SD card. */
    static List<File> roots() {
        Set<String> paths = new LinkedHashSet<>();
        File main = Environment.getExternalStorageDirectory();
        if (main != null) paths.add(main.getPath());
        for (String env : new String[] {"EXTERNAL_STORAGE", "SECONDARY_STORAGE", "EXTERNAL_SDCARD_STORAGE"}) {
            String v = System.getenv(env);
            if (v == null) continue;
            for (String p : v.split(":")) if (!p.isEmpty()) paths.add(p);
        }
        for (String p : new String[] {"/sdcard", "/mnt/sdcard", "/storage/sdcard0", "/storage/sdcard1", "/storage/extSdCard", "/mnt/extSdCard"}) {
            paths.add(p);
        }
        List<File> out = new ArrayList<>();
        Set<String> seen = new LinkedHashSet<>();
        for (String p : paths) {
            File f = new File(p);
            String key;
            try {
                key = f.getCanonicalPath();
            } catch (IOException e) {
                key = f.getAbsolutePath();
            }
            if (f.isDirectory() && seen.add(key)) out.add(f);
        }
        return out;
    }

    /** Every package on the storage, the oldest first: taken in that order, the newest file of a book stands. */
    public static List<Source> findAll() {
        return findAll(roots());
    }

    static List<Source> findAll(List<File> roots) {
        List<Source> out = new ArrayList<>();
        Set<String> seen = new java.util.HashSet<>();
        for (File root : roots) {
            for (File dir : new File[] {root, new File(root, "Download"), new File(root, "download"), new File(root, FOLDER)}) {
                File[] files = dir.listFiles();
                if (files == null) continue;
                for (File f : files) {
                    String n = f.getName().toLowerCase(java.util.Locale.ROOT);
                    if (f.isFile() && n.startsWith("lightlib-eink") && n.endsWith(".zip") && seen.add(canonical(f))) {
                        out.add(new Source(f, true));
                    }
                }
            }
            File folder = new File(root, FOLDER);
            if (new File(folder, "library.json").isFile() && seen.add(canonical(folder))) out.add(new Source(folder, false));
        }
        java.util.Collections.sort(out, new java.util.Comparator<Source>() {
            @Override
            public int compare(Source a, Source b) {
                return a.order.compareTo(b.order);
            }
        });
        return out;
    }

    /** The newest package, or null. */
    static Source find(List<File> roots) {
        List<Source> all = findAll(roots);
        return all.isEmpty() ? null : all.get(all.size() - 1);
    }

    /** One key per file: the cards are FAT, where Download and download are one folder. */
    private static String canonical(File f) {
        String path;
        try {
            path = f.getCanonicalPath();
        } catch (IOException e) {
            path = f.getAbsolutePath();
        }
        return path.toLowerCase(java.util.Locale.ROOT);
    }

    /** Whether [s] came in already (the same file, unchanged). */
    public boolean seen(Source s) {
        return prefs.getStringSet("taken", java.util.Collections.<String>emptySet()).contains(s.signature());
    }

    /** Takes [s] in. Returns how many books it brought. Off the main thread. */
    public int take(Source s, Progress progress) throws IOException {
        int n;
        if (s.zip) {
            ZipFile zip = new ZipFile(s.file);
            try {
                n = take(new Reader() {
                    @Override
                    public InputStream open(String path) throws IOException {
                        ZipEntry e = zip.getEntry(FOLDER + "/" + path);
                        return e == null ? null : zip.getInputStream(e);
                    }

                    @Override
                    public long size(String path) {
                        ZipEntry e = zip.getEntry(FOLDER + "/" + path);
                        return e == null ? -1 : e.getSize();
                    }
                }, progress);
            } finally {
                zip.close();
            }
        } else {
            final File dir = s.file;
            n = take(new Reader() {
                @Override
                public InputStream open(String path) throws IOException {
                    File f = new File(dir, path);
                    return f.isFile() ? new FileInputStream(f) : null;
                }

                @Override
                public long size(String path) {
                    File f = new File(dir, path);
                    return f.isFile() ? f.length() : -1;
                }
            }, progress);
        }
        Set<String> taken = new java.util.HashSet<>(prefs.getStringSet("taken", java.util.Collections.<String>emptySet()));
        taken.add(s.signature());
        prefs.edit().putStringSet("taken", taken).commit();
        return n;
    }

    interface Reader {
        InputStream open(String path) throws IOException;

        long size(String path);
    }

    int take(Reader r, Progress progress) throws IOException {
        JSONObject json;
        InputStream in = r.open("library.json");
        if (in == null) throw new IOException("library.json missing");
        try {
            json = new JSONObject(readAll(in));
        } catch (JSONException e) {
            throw new IOException("library.json: " + e.getMessage());
        } finally {
            in.close();
        }
        if (!"lightlib-eink".equals(json.optString("format"))) throw new IOException("not a LightLib package");
        if (json.optInt("version", 0) > VERSION) throw new NewerFormat();
        JSONArray rows = json.optJSONArray("books");
        if (rows == null) rows = new JSONArray();
        List<Remote.Book> books = new ArrayList<>(store.usbBooks());
        int brought = 0;
        for (int i = 0; i < rows.length(); i++) {
            if (progress != null) progress.at(i, rows.length());
            JSONObject b = rows.optJSONObject(i);
            if (b == null) continue;
            String md5 = b.optString("md5", "");
            if (!md5.matches("[0-9a-f]{32}")) continue;
            String file = b.optString("file", "books/" + md5 + ".epub");
            File dest = store.bookFile(md5);
            long size = r.size(file);
            if (size < 0) continue;
            // A translated copy: more translated is another file, even at the same length.
            JSONObject tr = b.optJSONObject("translated");
            int translated = tr == null ? 0 : tr.optInt("paragraphs", 0);
            String lang = tr == null ? null : tr.optString("lang", null);
            Remote.Book before = null;
            for (Remote.Book u : books) if (u.md5.equals(md5)) before = u;
            boolean same = dest.exists() && dest.length() == size
                    && (before == null ? translated == 0 : before.translated == translated);
            if (!same) copy(r.open(file), dest);
            String cover = b.isNull("cover") ? null : b.optString("cover", null);
            if (cover != null && r.size(cover) > 0) copy(r.open(cover), store.coverFile(md5));

            Remote.Book book = new Remote.Book();
            book.md5 = md5;
            book.title = b.optString("title", "");
            book.author = b.isNull("author") ? null : b.optString("author", null);
            book.fileName = md5 + ".epub";
            book.format = "epub";
            book.size = size;
            book.hasCover = cover != null;
            book.addedAt = Http.parseTime(b.isNull("added_at") ? null : b.optString("added_at", null));
            book.translated = translated;
            book.translatedLang = translated > 0 ? lang : null;
            for (int k = books.size() - 1; k >= 0; k--) if (books.get(k).md5.equals(md5)) books.remove(k);
            books.add(book);
            brought++;

            String position = b.isNull("position") ? null : b.optString("position", null);
            long at = Http.parseTime(b.isNull("read_at") ? null : b.optString("read_at", null));
            Store.Reading local = store.reading(md5);
            if (position != null && at > local.at) {
                Store.Reading taken = new Store.Reading();
                String cfi = Sync.cfiOf(position);
                taken.cfi = cfi.isEmpty() ? local.cfi : cfi;
                taken.fraction = b.optDouble("fraction", local.fraction);
                if (Double.isNaN(taken.fraction)) taken.fraction = local.fraction;
                taken.completed = b.optBoolean("completed", false);
                taken.at = at;
                taken.dirty = false;
                store.setReading(md5, taken);
            }
        }
        if (progress != null) progress.at(rows.length(), rows.length());
        store.saveUsbBooks(books);
        return brought;
    }

    private static void copy(InputStream in, File dest) throws IOException {
        if (in == null) throw new IOException("missing file for " + dest.getName());
        File part = new File(dest.getPath() + ".part");
        OutputStream out = new FileOutputStream(part);
        try {
            byte[] buf = new byte[65536];
            for (int n; (n = in.read(buf)) > 0; ) out.write(buf, 0, n);
        } finally {
            out.close();
            in.close();
        }
        if (!part.renameTo(dest)) {
            part.delete();
            throw new IOException("could not keep " + dest.getName());
        }
    }

    private static String readAll(InputStream in) throws IOException {
        java.io.ByteArrayOutputStream out = new java.io.ByteArrayOutputStream();
        byte[] buf = new byte[16384];
        for (int n; (n = in.read(buf)) > 0; ) out.write(buf, 0, n);
        return new String(out.toByteArray(), "UTF-8");
    }
}
