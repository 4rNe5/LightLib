package dev.arne5.lightlib.eink.net;

import android.content.Context;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.ArrayList;
import java.util.List;

import okhttp3.HttpUrl;
import okhttp3.Request;
import okhttp3.RequestBody;
import okhttp3.Response;

/**
 * The owner's library on the account, as the phone's sync keeps it
 * (lib/services/sync/supabase_remote.dart): the books table, the
 * progress table and put_reading, the files in the private "books"
 * bucket under the account's id. Read the same way, written the same way:
 * newest wins, a position is "foliate:" and a CFI.
 */
public final class Remote {
    public static final String DEVICE = "eink";
    private final Account account;

    public Remote(Context context) {
        account = Account.get(context);
    }

    public static final class Book {
        public String md5;
        public String fileName;
        public String title;
        public String author;
        public String format;
        public long size;
        public boolean hasCover;
        public long addedAt;
        /** A book over USB in its translated copy: the language, and paragraphs translated (0: the original). */
        public String translatedLang;
        public int translated;

        public JSONObject toJson() throws JSONException {
            JSONObject o = new JSONObject();
            o.put("md5", md5).put("file_name", fileName).put("title", title).put("author", author)
                    .put("format", format).put("size_bytes", size).put("cover", hasCover).put("added", addedAt);
            if (translated > 0) o.put("translated_lang", translatedLang).put("translated", translated);
            return o;
        }

        public static Book fromJson(JSONObject o) {
            Book b = new Book();
            b.md5 = o.optString("md5");
            b.fileName = o.optString("file_name", "");
            b.title = o.optString("title", "");
            b.author = o.isNull("author") ? null : o.optString("author", null);
            b.format = o.optString("format", "epub");
            b.size = o.optLong("size_bytes", 0);
            b.hasCover = o.optBoolean("cover", false);
            b.addedAt = o.optLong("added", 0);
            b.translatedLang = o.optString("translated_lang", null);
            b.translated = o.optInt("translated", 0);
            return b;
        }
    }

    public static final class Progress {
        public String md5;
        public String position;
        public boolean completed;
        public Double fraction;
        public long updatedAt;
    }

    private Response send(Request.Builder builder) throws IOException {
        Request first = builder.header("apikey", Account.KEY)
                .header("Authorization", "Bearer " + account.accessToken(false)).build();
        Response res = Http.client().newCall(first).execute();
        if (res.code() == 401) {
            // A token the project no longer takes: once more with a new one.
            res.close();
            Request again = builder.header("Authorization", "Bearer " + account.accessToken(true)).build();
            res = Http.client().newCall(again).execute();
        }
        return res;
    }

    private String getText(String path) throws IOException {
        Response res = send(new Request.Builder().url(Account.PROJECT + path).get());
        try {
            String text = res.body() == null ? "" : res.body().string();
            if (!res.isSuccessful()) throw new IOException("HTTP " + res.code() + " " + text);
            return text;
        } finally {
            res.close();
        }
    }

    /** The books with a file on the account (deleted ones left out), newest first. */
    public List<Book> books() throws IOException {
        String text = getText("/rest/v1/books?select=md5,file_name,title,author,format,size_bytes,has_file,cover_at,added_at"
                + "&deleted_at=is.null&has_file=is.true&order=added_at.desc");
        List<Book> out = new ArrayList<>();
        try {
            JSONArray rows = new JSONArray(text);
            for (int i = 0; i < rows.length(); i++) {
                JSONObject r = rows.getJSONObject(i);
                Book b = new Book();
                b.md5 = r.getString("md5");
                b.fileName = r.optString("file_name", "");
                b.title = r.optString("title", "");
                b.author = r.isNull("author") ? null : r.optString("author", null);
                b.format = r.isNull("format") ? "epub" : r.optString("format", "epub");
                b.size = r.optLong("size_bytes", 0);
                b.hasCover = !r.isNull("cover_at");
                b.addedAt = Http.parseTime(r.optString("added_at", null));
                out.add(b);
            }
        } catch (JSONException e) {
            throw new IOException(e);
        }
        return out;
    }

    public List<Progress> progress(String md5) throws IOException {
        String text = getText("/rest/v1/progress?select=md5,position,completed,updated_at,fraction"
                + (md5 == null ? "" : "&md5=eq." + md5));
        List<Progress> out = new ArrayList<>();
        try {
            JSONArray rows = new JSONArray(text);
            for (int i = 0; i < rows.length(); i++) {
                JSONObject r = rows.getJSONObject(i);
                Progress p = new Progress();
                p.md5 = r.getString("md5");
                p.position = r.isNull("position") ? "" : r.optString("position", "");
                p.completed = r.optBoolean("completed", false);
                p.fraction = r.isNull("fraction") ? null : r.optDouble("fraction");
                p.updatedAt = Http.parseTime(r.optString("updated_at", null));
                out.add(p);
            }
        } catch (JSONException e) {
            throw new IOException(e);
        }
        return out;
    }

    /** put_reading: kept on the account only if newer than what it has. */
    public void putReading(String md5, String position, boolean completed, double fraction, long at) throws IOException {
        JSONObject body = new JSONObject();
        try {
            body.put("p_md5", md5).put("p_position", position).put("p_completed", completed)
                    .put("p_fraction", fraction).put("p_device", DEVICE).put("p_updated_at", Http.formatTime(at));
        } catch (JSONException e) {
            throw new IOException(e);
        }
        Response res = send(new Request.Builder().url(Account.PROJECT + "/rest/v1/rpc/put_reading")
                .post(RequestBody.create(Account.JSON, body.toString())));
        try {
            if (!res.isSuccessful()) {
                String text = res.body() == null ? "" : res.body().string();
                throw new IOException("HTTP " + res.code() + " " + text);
            }
        } finally {
            res.close();
        }
    }

    /** [name] in the project's storage (the small covers). */
    private String object(String name) throws IOException {
        return Account.PROJECT + "/storage/v1/object/books/" + own(name);
    }

    /** A book's file, in R2 (the Worker brings over one the project still holds). */
    private String file(String name) throws IOException {
        return Account.FILES + "/" + own(name);
    }

    private String own(String name) throws IOException {
        String uid = account.userId();
        if (uid == null) throw new Account.SignedOut();
        return uid + "/" + name;
    }

    public interface Progressed {
        void at(long received, long total);
    }

    /** A book's file, into [dest] (by a file beside it, so a cut download leaves nothing half). */
    public void download(Book b, File dest, Progressed progress) throws IOException {
        HttpUrl url = HttpUrl.parse(file(b.md5 + "." + (b.format == null ? "epub" : b.format)));
        Response res = send(new Request.Builder().url(url).get());
        File part = new File(dest.getPath() + ".part");
        try {
            if (!res.isSuccessful()) throw new IOException("HTTP " + res.code());
            long total = res.body().contentLength();
            InputStream in = res.body().byteStream();
            OutputStream out = new FileOutputStream(part);
            try {
                byte[] buf = new byte[32768];
                long got = 0;
                long told = 0;
                for (int n; (n = in.read(buf)) > 0; ) {
                    out.write(buf, 0, n);
                    got += n;
                    if (progress != null && got - told > 128 * 1024) {
                        told = got;
                        progress.at(got, total);
                    }
                }
            } finally {
                out.close();
            }
            if (!part.renameTo(dest)) throw new IOException("could not keep the file");
        } finally {
            res.close();
            if (part.exists()) part.delete();
        }
    }

    /** The small cover the phone put up, or null when there is none. */
    public byte[] cover(String md5) throws IOException {
        Response res = send(new Request.Builder().url(object(md5 + ".cover.jpg")).get());
        try {
            if (res.code() == 400 || res.code() == 404) return null;
            if (!res.isSuccessful()) throw new IOException("HTTP " + res.code());
            return res.body().bytes();
        } finally {
            res.close();
        }
    }
}
