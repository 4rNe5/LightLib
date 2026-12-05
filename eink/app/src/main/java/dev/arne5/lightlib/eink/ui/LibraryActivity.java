package dev.arne5.lightlib.eink.ui;

import android.app.Activity;
import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.os.Bundle;
import android.text.TextUtils;
import android.text.format.DateFormat;
import android.view.Gravity;
import android.view.KeyEvent;
import android.view.View;
import android.view.ViewGroup;
import android.widget.AdapterView;
import android.widget.BaseAdapter;
import android.widget.Button;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ListView;
import android.widget.TextView;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import dev.arne5.lightlib.eink.App;
import dev.arne5.lightlib.eink.R;
import dev.arne5.lightlib.eink.data.Store;
import dev.arne5.lightlib.eink.data.Sync;
import dev.arne5.lightlib.eink.data.UsbImport;
import dev.arne5.lightlib.eink.net.Account;
import dev.arne5.lightlib.eink.net.Remote;

/**
 * The account's books and those brought over USB (UsbImport): covers,
 * titles, how far each is read, which are on this device. Without an
 * account (Store.offline) the list is the USB books alone. A tap opens a
 * book (fetching it first when it is the account's); the buttons and
 * the volume keys turn the list a screen at a time (an e-ink screen does
 * not scroll well).
 */
public final class LibraryActivity extends Activity {
    private Store store;
    private ListView list;
    private TextView status;
    private TextView pageLabel;
    private Button syncButton;
    private final List<Remote.Book> books = new ArrayList<>();
    private final Map<String, String> downloading = new HashMap<>();
    private final Map<String, Bitmap> covers = new HashMap<>();
    private final java.util.Set<String> inAccount = new java.util.HashSet<>();
    /** Books whose file here is a translated copy brought over USB. */
    private final java.util.Set<String> translated = new java.util.HashSet<>();
    private final Adapter adapter = new Adapter();
    private boolean syncing;
    private boolean importing;
    private boolean linked;

    @Override
    protected void onCreate(Bundle saved) {
        super.onCreate(saved);
        store = Store.get(this);
        linked = Account.get(this).linked();
        if (!linked && !store.offline()) {
            startActivity(new Intent(this, LinkActivity.class));
            finish();
            return;
        }
        int pad = Ui.dp(this, 12);
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);

        LinearLayout bar = new LinearLayout(this);
        bar.setGravity(Gravity.CENTER_VERTICAL);
        bar.setPadding(pad, pad, pad, pad / 2);
        TextView title = Ui.text(this, "LightLib", 24, true);
        bar.addView(title, new LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1));
        if (linked) {
            syncButton = Ui.button(this, getString(R.string.library_sync), new Runnable() {
                @Override
                public void run() {
                    sync();
                }
            });
            bar.addView(syncButton);
        }
        Button usb = Ui.button(this, getString(R.string.library_usb), new Runnable() {
            @Override
            public void run() {
                takeUsb(true);
            }
        });
        LinearLayout.LayoutParams usbLp = new LinearLayout.LayoutParams(LinearLayout.LayoutParams.WRAP_CONTENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        usbLp.leftMargin = linked ? pad : 0;
        bar.addView(usb, usbLp);
        Button out = Ui.button(this, getString(linked ? R.string.library_sign_out : R.string.library_link), new Runnable() {
            @Override
            public void run() {
                if (linked) {
                    signOut();
                } else {
                    startActivity(new Intent(LibraryActivity.this, LinkActivity.class));
                }
            }
        });
        LinearLayout.LayoutParams outLp = new LinearLayout.LayoutParams(LinearLayout.LayoutParams.WRAP_CONTENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        outLp.leftMargin = pad;
        bar.addView(out, outLp);
        root.addView(bar);

        status = Ui.text(this, "", 14, false);
        status.setPadding(pad, 0, pad, pad / 2);
        root.addView(status);

        list = new ListView(this);
        list.setAdapter(adapter);
        list.setOnItemClickListener(new AdapterView.OnItemClickListener() {
            @Override
            public void onItemClick(AdapterView<?> parent, View view, int position, long id) {
                open(books.get(position));
            }
        });
        list.setOnItemLongClickListener(new AdapterView.OnItemLongClickListener() {
            @Override
            public boolean onItemLongClick(AdapterView<?> parent, View view, int position, long id) {
                removeLocal(books.get(position));
                return true;
            }
        });
        list.setOnScrollListener(new android.widget.AbsListView.OnScrollListener() {
            @Override
            public void onScrollStateChanged(android.widget.AbsListView view, int scrollState) {}

            @Override
            public void onScroll(android.widget.AbsListView view, int first, int visible, int total) {
                updatePageLabel();
            }
        });
        root.addView(list, new LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, 0, 1));

        LinearLayout foot = new LinearLayout(this);
        foot.setGravity(Gravity.CENTER_VERTICAL);
        foot.setPadding(pad, pad / 2, pad, pad);
        Button prev = Ui.button(this, getString(R.string.library_prev), new Runnable() {
            @Override
            public void run() {
                turn(-1);
            }
        });
        foot.addView(prev);
        pageLabel = Ui.text(this, "", 16, false);
        pageLabel.setGravity(Gravity.CENTER);
        foot.addView(pageLabel, new LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1));
        Button next = Ui.button(this, getString(R.string.library_next), new Runnable() {
            @Override
            public void run() {
                turn(1);
            }
        });
        foot.addView(next);
        root.addView(foot);
        setContentView(root);
    }

    @Override
    protected void onResume() {
        super.onResume();
        if (store == null) return;
        if (Account.get(this).linked() != linked) {
            // Linked or signed out elsewhere: the bar is another one.
            recreate();
            return;
        }
        showBooks();
        if (linked) {
            long since = System.currentTimeMillis() - store.lastSync();
            if (books.isEmpty() || since > 60_000) sync();
            else showSynced();
        } else {
            showSynced();
        }
        takeUsb(false);
    }

    private void showSynced() {
        if (!linked) {
            status.setText(books.isEmpty() ? getString(R.string.library_usb_empty) : "");
            return;
        }
        long last = store.lastSync();
        String when = last > 0 ? getString(R.string.library_synced,
                DateFormat.getTimeFormat(this).format(new Date(last))) : "";
        // An empty account says so under the time.
        status.setText(books.isEmpty() ? (when.isEmpty() ? "" : when + "\n") + getString(R.string.library_empty) : when);
    }

    private void showBooks() {
        books.clear();
        inAccount.clear();
        translated.clear();
        for (Remote.Book b : store.usbBooks()) if (b.translated > 0) translated.add(b.md5);
        if (linked) for (Remote.Book b : store.books()) inAccount.add(b.md5);
        for (Remote.Book b : linked ? store.allBooks() : store.usbBooks()) {
            if (b.format == null || b.format.equalsIgnoreCase("epub")) books.add(b);
        }
        // What was read last first, then what came last.
        final Map<String, Long> when = new HashMap<>();
        for (Remote.Book b : books) when.put(b.md5, Math.max(store.reading(b.md5).at, b.addedAt));
        Collections.sort(books, new Comparator<Remote.Book>() {
            @Override
            public int compare(Remote.Book a, Remote.Book b) {
                return Long.compare(when.get(b.md5), when.get(a.md5));
            }
        });
        adapter.notifyDataSetChanged();
        if (books.isEmpty()) status.setText(linked ? R.string.library_empty : R.string.library_usb_empty);
        updatePageLabel();
    }

    private void sync() {
        if (syncing) return;
        syncing = true;
        syncButton.setEnabled(false);
        status.setText(R.string.library_syncing);
        App.IO.execute(new Runnable() {
            @Override
            public void run() {
                List<Remote.Book> fresh = null;
                String error = null;
                boolean signedOut = false;
                try {
                    fresh = new Sync(LibraryActivity.this).all();
                } catch (Account.SignedOut e) {
                    signedOut = true;
                } catch (IOException | RuntimeException e) {
                    error = String.valueOf(e.getMessage());
                }
                final List<Remote.Book> got = fresh;
                final String err = error;
                final boolean out = signedOut;
                runOnUiThread(new Runnable() {
                    @Override
                    public void run() {
                        syncing = false;
                        syncButton.setEnabled(true);
                        if (out) {
                            startActivity(new Intent(LibraryActivity.this, LinkActivity.class));
                            finish();
                            return;
                        }
                        if (got != null) {
                            showBooks();
                            showSynced();
                            fetchCovers();
                        } else {
                            status.setText(getString(R.string.library_offline, err));
                        }
                    }
                });
            }
        });
    }

    private void fetchCovers() {
        final List<Remote.Book> wanted = new ArrayList<>();
        for (Remote.Book b : books) {
            if (inAccount.contains(b.md5) && b.hasCover && !store.coverFile(b.md5).exists()) wanted.add(b);
        }
        if (wanted.isEmpty()) return;
        App.IO.execute(new Runnable() {
            @Override
            public void run() {
                Remote remote = new Remote(LibraryActivity.this);
                for (Remote.Book b : wanted) {
                    try {
                        byte[] jpeg = remote.cover(b.md5);
                        if (jpeg == null) continue;
                        FileOutputStream out = new FileOutputStream(store.coverFile(b.md5));
                        try {
                            out.write(jpeg);
                        } finally {
                            out.close();
                        }
                    } catch (IOException ignored) {
                        // Without a cover: the title stands.
                    }
                }
                runOnUiThread(new Runnable() {
                    @Override
                    public void run() {
                        adapter.notifyDataSetChanged();
                    }
                });
            }
        });
    }

    private void open(final Remote.Book b) {
        if (downloading.containsKey(b.md5)) return;
        final File file = store.bookFile(b.md5);
        if (file.exists()) {
            startActivity(new Intent(this, ReaderActivity.class)
                    .putExtra(ReaderActivity.MD5, b.md5)
                    .putExtra(ReaderActivity.TITLE, b.title));
            return;
        }
        if (!inAccount.contains(b.md5)) {
            status.setText(R.string.library_usb_missing);
            return;
        }
        downloading.put(b.md5, getString(R.string.library_downloading, 0));
        adapter.notifyDataSetChanged();
        App.IO.execute(new Runnable() {
            @Override
            public void run() {
                String error = null;
                try {
                    new Remote(LibraryActivity.this).download(b, file, new Remote.Progressed() {
                        @Override
                        public void at(long received, long total) {
                            long size = total > 0 ? total : b.size;
                            final int pct = size > 0 ? (int) (100 * received / size) : 0;
                            runOnUiThread(new Runnable() {
                                @Override
                                public void run() {
                                    downloading.put(b.md5, getString(R.string.library_downloading, pct));
                                    adapter.notifyDataSetChanged();
                                }
                            });
                        }
                    });
                } catch (IOException | RuntimeException e) {
                    error = String.valueOf(e.getMessage());
                }
                final String err = error;
                runOnUiThread(new Runnable() {
                    @Override
                    public void run() {
                        downloading.remove(b.md5);
                        adapter.notifyDataSetChanged();
                        if (err != null) status.setText(getString(R.string.library_download_failed, err));
                        else open(b);
                    }
                });
            }
        });
    }

    private void removeLocal(final Remote.Book b) {
        final File file = store.bookFile(b.md5);
        if (!file.exists()) return;
        Ui.dialog(this, b.title, null,
                java.util.Arrays.asList(getString(R.string.library_remove_local), getString(R.string.cancel)),
                java.util.Arrays.<Runnable>asList(new Runnable() {
                    @Override
                    public void run() {
                        file.delete();
                        // What came over USB goes with the file: a book only brought
                        // that way leaves the list (nothing to fetch it back from), one
                        // also on the account is fetched again as the account has it.
                        if (!inAccount.contains(b.md5)) store.coverFile(b.md5).delete();
                        List<Remote.Book> left = new ArrayList<>();
                        for (Remote.Book u : store.usbBooks()) if (!u.md5.equals(b.md5)) left.add(u);
                        try {
                            store.saveUsbBooks(left);
                        } catch (IOException ignored) {
                            // The list stays; the book shows as missing.
                        }
                        showBooks();
                    }
                }, null));
    }

    private void signOut() {
        Ui.dialog(this, null, getString(R.string.library_sign_out_confirm),
                java.util.Arrays.asList(getString(R.string.library_sign_out), getString(R.string.cancel)),
                java.util.Arrays.<Runnable>asList(new Runnable() {
                    @Override
                    public void run() {
                        App.IO.execute(new Runnable() {
                            @Override
                            public void run() {
                                try {
                                    new Sync(LibraryActivity.this).pushDirty();
                                } catch (IOException | RuntimeException ignored) {
                                    // What could not go up stays here.
                                }
                                Account.get(LibraryActivity.this).signOut();
                                runOnUiThread(new Runnable() {
                                    @Override
                                    public void run() {
                                        startActivity(new Intent(LibraryActivity.this, LinkActivity.class));
                                        finish();
                                    }
                                });
                            }
                        });
                    }
                }, null));
    }

    // --- USB -------------------------------------------------------------------

    /** Takes in the packages copied over USB: the new ones by themselves, all there are when asked ([asked]). */
    private void takeUsb(final boolean asked) {
        if (importing) return;
        importing = true;
        App.IO.execute(new Runnable() {
            @Override
            public void run() {
                final UsbImport usb = new UsbImport(LibraryActivity.this);
                final List<UsbImport.Source> todo = new ArrayList<>();
                for (UsbImport.Source s : UsbImport.findAll()) if (asked || !usb.seen(s)) todo.add(s);
                if (todo.isEmpty()) {
                    runOnUiThread(new Runnable() {
                        @Override
                        public void run() {
                            importing = false;
                            if (asked) status.setText(R.string.library_usb_none);
                        }
                    });
                    return;
                }
                String error = null;
                int n = 0;
                final List<File> zips = new ArrayList<>();
                // The oldest first: a book in two packages keeps the newer file.
                for (UsbImport.Source source : todo) {
                    try {
                        n += usb.take(source, new UsbImport.Progress() {
                            @Override
                            public void at(final int done, final int total) {
                                runOnUiThread(new Runnable() {
                                    @Override
                                    public void run() {
                                        status.setText(getString(R.string.library_usb_taking, done, total));
                                    }
                                });
                            }
                        });
                        if (source.zip) zips.add(source.file);
                    } catch (UsbImport.NewerFormat e) {
                        error = getString(R.string.library_usb_newer);
                    } catch (IOException | RuntimeException e) {
                        error = getString(R.string.library_usb_failed, String.valueOf(e.getMessage()));
                    }
                }
                final String err = error;
                final int brought = n;
                runOnUiThread(new Runnable() {
                    @Override
                    public void run() {
                        importing = false;
                        covers.clear();
                        showBooks();
                        status.setText(err != null ? err : getString(R.string.library_usb_done, brought));
                        if (!zips.isEmpty()) offerToDelete(zips);
                    }
                });
            }
        });
    }

    private void offerToDelete(final List<File> zips) {
        String names = zips.size() == 1 ? zips.get(0).getName() : getString(R.string.library_usb_zips, zips.size());
        Ui.dialog(this, null, getString(R.string.library_usb_delete_zip, names),
                java.util.Arrays.asList(getString(R.string.library_usb_delete), getString(R.string.library_usb_keep)),
                java.util.Arrays.<Runnable>asList(new Runnable() {
                    @Override
                    public void run() {
                        // A card the system will not let this app write to keeps them.
                        for (File zip : zips) zip.delete();
                    }
                }, null));
    }

    // --- a screen at a time ---------------------------------------------------

    /** Rows wholly on the screen (a row cut off at the foot is the next screen's). */
    private int perScreen() {
        int n = list.getLastVisiblePosition() - list.getFirstVisiblePosition() + 1;
        View last = list.getChildAt(list.getChildCount() - 1);
        if (last != null && last.getBottom() > list.getHeight()) n--;
        return Math.max(1, n);
    }

    private void turn(int dir) {
        int first = list.getFirstVisiblePosition();
        int to = Math.max(0, Math.min(books.size() - 1, first + dir * perScreen()));
        list.setSelectionFromTop(to, 0);
        updatePageLabel();
    }

    private void updatePageLabel() {
        if (pageLabel == null || books.isEmpty()) {
            if (pageLabel != null) pageLabel.setText("");
            return;
        }
        int per = perScreen();
        int pages = Math.max(1, (books.size() + per - 1) / per);
        int page = Math.min(pages, list.getFirstVisiblePosition() / per + 1);
        pageLabel.setText(getString(R.string.library_page, page, pages));
    }

    @Override
    public boolean onKeyDown(int keyCode, KeyEvent event) {
        switch (keyCode) {
            case KeyEvent.KEYCODE_VOLUME_DOWN:
            case KeyEvent.KEYCODE_PAGE_DOWN:
                turn(1);
                return true;
            case KeyEvent.KEYCODE_VOLUME_UP:
            case KeyEvent.KEYCODE_PAGE_UP:
                turn(-1);
                return true;
            default:
                return super.onKeyDown(keyCode, event);
        }
    }

    private Bitmap cover(String md5, int w, int h) {
        if (covers.containsKey(md5)) return covers.get(md5);
        File f = store.coverFile(md5);
        Bitmap bm = null;
        if (f.exists()) {
            BitmapFactory.Options o = new BitmapFactory.Options();
            o.inJustDecodeBounds = true;
            BitmapFactory.decodeFile(f.getPath(), o);
            int sample = 1;
            while (o.outWidth / (sample * 2) >= w && o.outHeight / (sample * 2) >= h) sample *= 2;
            BitmapFactory.Options d = new BitmapFactory.Options();
            d.inSampleSize = sample;
            bm = BitmapFactory.decodeFile(f.getPath(), d);
            covers.put(md5, bm);
        }
        return bm;
    }

    private final class Adapter extends BaseAdapter {
        @Override
        public int getCount() {
            return books.size();
        }

        @Override
        public Object getItem(int position) {
            return books.get(position);
        }

        @Override
        public long getItemId(int position) {
            return position;
        }

        @Override
        public View getView(int position, View convert, ViewGroup parent) {
            Row row = convert instanceof Row ? (Row) convert : new Row();
            row.bind(books.get(position));
            return row;
        }
    }

    private final class Row extends LinearLayout {
        final ImageView cover;
        final TextView title;
        final TextView author;
        final TextView state;
        final int coverW;
        final int coverH;

        Row() {
            super(LibraryActivity.this);
            int pad = Ui.dp(getContext(), 10);
            setPadding(pad, pad, pad, pad);
            setGravity(Gravity.CENTER_VERTICAL);
            coverW = Ui.dp(getContext(), 58);
            coverH = Ui.dp(getContext(), 82);
            cover = new ImageView(getContext());
            cover.setScaleType(ImageView.ScaleType.CENTER_CROP);
            cover.setBackgroundColor(0xFFDDDDDD);
            addView(cover, new LayoutParams(coverW, coverH));
            LinearLayout texts = new LinearLayout(getContext());
            texts.setOrientation(VERTICAL);
            texts.setPadding(pad, 0, 0, 0);
            title = Ui.text(getContext(), "", 18, true);
            title.setMaxLines(2);
            title.setEllipsize(TextUtils.TruncateAt.END);
            author = Ui.text(getContext(), "", 14, false);
            author.setSingleLine(true);
            author.setEllipsize(TextUtils.TruncateAt.END);
            state = Ui.text(getContext(), "", 14, false);
            texts.addView(title);
            texts.addView(author);
            texts.addView(state);
            addView(texts, new LayoutParams(0, LayoutParams.WRAP_CONTENT, 1));
        }

        void bind(Remote.Book b) {
            Bitmap bm = cover(b.md5, coverW, coverH);
            cover.setImageBitmap(bm);
            title.setText(b.title == null || b.title.isEmpty() ? b.fileName : b.title);
            author.setText(b.author == null ? "" : b.author);
            Store.Reading r = store.reading(b.md5);
            StringBuilder s = new StringBuilder();
            String dl = downloading.get(b.md5);
            if (dl != null) s.append(dl);
            else s.append(getString(store.bookFile(b.md5).exists() ? R.string.library_downloaded : R.string.library_not_downloaded));
            if (translated.contains(b.md5) && store.bookFile(b.md5).exists()) {
                s.append(" · ").append(getString(R.string.library_translated));
            }
            if (r.completed) s.append(" · ").append(getString(R.string.library_finished));
            else if (r.fraction > 0) s.append(" · ").append(getString(R.string.library_progress, Math.round(r.fraction * 100)));
            state.setText(s);
        }
    }
}
