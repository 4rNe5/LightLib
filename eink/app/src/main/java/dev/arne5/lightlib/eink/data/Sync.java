package dev.arne5.lightlib.eink.data;

import android.content.Context;

import java.io.IOException;
import java.util.List;

import dev.arne5.lightlib.eink.net.Http;
import dev.arne5.lightlib.eink.net.Remote;

/**
 * Reading places between this device and the account, by the account's
 * own rule (put_reading keeps the newer): what is newer there is taken,
 * what was read here and is newer goes up. Blocking: call off the main
 * thread.
 */
public final class Sync {
    /** The prefix the phone writes before a foliate CFI (book_reader_page.dart). */
    public static final String PREFIX = "foliate:";

    private final Store store;
    private final Remote remote;

    public Sync(Context context) {
        store = Store.get(context);
        remote = new Remote(context);
    }

    /** The account's book list and every book's place. */
    public List<Remote.Book> all() throws IOException {
        List<Remote.Book> books = remote.books();
        store.saveBooks(books);
        merge(remote.progress(null));
        pushDirty();
        store.setLastSync(System.currentTimeMillis());
        return books;
    }

    /** One book's place, before it opens. True when the account's was newer and is now here. */
    public boolean book(String md5) throws IOException {
        Store.Reading before = store.reading(md5);
        merge(remote.progress(md5));
        Store.Reading after = store.reading(md5);
        boolean moved = after.at != before.at && !after.cfi.equals(before.cfi);
        if (after.dirty) push(md5, after);
        return moved;
    }

    /** What was read here and has not gone up. */
    public void pushDirty() throws IOException {
        for (String md5 : store.dirty()) push(md5, store.reading(md5));
    }

    private void push(String md5, Store.Reading r) throws IOException {
        if (r.cfi.isEmpty()) return;
        remote.putReading(md5, PREFIX + r.cfi, r.completed, r.fraction, r.at);
        Store.Reading now = store.reading(md5);
        // Read on while it went up: still to go.
        if (now.at == r.at) {
            now.dirty = false;
            store.setReading(md5, now);
        }
    }

    static String cfiOf(String position) {
        if (position == null) return "";
        if (position.startsWith(PREFIX)) return position.substring(PREFIX.length());
        // Older positions (the app's first reader) are not CFIs: not taken.
        return position.startsWith("epubcfi(") ? position : "";
    }

    private void merge(List<Remote.Progress> rows) {
        for (Remote.Progress p : rows) {
            Store.Reading local = store.reading(p.md5);
            if (p.updatedAt > local.at) {
                Store.Reading r = new Store.Reading();
                String cfi = cfiOf(p.position);
                r.cfi = cfi.isEmpty() ? local.cfi : cfi;
                r.fraction = p.fraction != null ? p.fraction : local.fraction;
                r.completed = p.completed;
                r.at = p.updatedAt;
                r.dirty = false;
                store.setReading(p.md5, r);
            }
        }
    }

    /** Records a place read here, by the server's clock. */
    public static void read(Store store, String md5, String cfi, double fraction, boolean completed) {
        Store.Reading r = store.reading(md5);
        r.cfi = cfi;
        r.fraction = fraction;
        // A finished book stays finished when it is opened again (the phone's rule).
        r.completed = completed || r.completed;
        r.at = Math.max(Http.now(), r.at + 1);
        r.dirty = true;
        store.setReading(md5, r);
    }
}
