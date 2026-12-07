package dev.arne5.lightlib.eink.ui;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.os.Bundle;
import android.text.format.DateFormat;
import android.util.LruCache;
import android.view.Gravity;
import android.view.KeyEvent;
import android.view.View;
import android.view.ViewGroup;
import android.widget.Button;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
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
 * 내 서재, as the phone app has it: a big title with the count, the book
 * read last as a card to go on with beside the numbers, chips to narrow
 * the shelf, and the covers in a grid. The account's books and those
 * brought over USB (UsbImport); without an account (Store.offline) the
 * USB books alone. A tap opens a book (fetching it first when it is the
 * account's), a long press takes it off the device. The shelf turns a
 * screen at a time - buttons, volume keys - since an e-ink panel does not
 * scroll well; only the first screen has the card.
 */
public final class LibraryActivity extends Activity {
    private enum Filter { ALL, READING, UNREAD, DONE }

    private Store store;
    private TextView count;
    private TextView status;
    private TextView pageLabel;
    private Button prev;
    private Button next;
    private Button syncButton;
    private PageFrame frame;
    private final List<TextView> chips = new ArrayList<>();
    private final List<Remote.Book> books = new ArrayList<>();
    private final List<Remote.Book> shown = new ArrayList<>();
    private final Map<String, String> downloading = new HashMap<>();
    /** Covers decoded at the size drawn, a few screens' worth. */
    private final LruCache<String, Bitmap> covers = new LruCache<String, Bitmap>(8 * 1024 * 1024) {
        @Override
        protected int sizeOf(String key, Bitmap value) {
            return value.getRowBytes() * value.getHeight();
        }
    };
    private final Map<String, Meta> metas = new HashMap<>();
    private final java.util.Set<String> inAccount = new java.util.HashSet<>();
    /** Books whose file here is a translated copy brought over USB. */
    private final java.util.Set<String> translated = new java.util.HashSet<>();
    private Filter filter = Filter.ALL;
    /** Where each screen starts in [shown]; the first may have the card. */
    private final List<Integer> pageStarts = new ArrayList<>();
    private int page;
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
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        int side = Ui.dp(this, 18);
        root.setPadding(side, Ui.dp(this, 20), side, Ui.dp(this, 12));

        // 내 서재 / 12권 · 3권 읽는 중                         [동기화] [메뉴]
        LinearLayout bar = new LinearLayout(this);
        bar.setGravity(Gravity.CENTER_VERTICAL);
        LinearLayout names = new LinearLayout(this);
        names.setOrientation(LinearLayout.VERTICAL);
        names.addView(Ui.text(this, getString(R.string.library_title), 30, true));
        count = Ui.oneLine(Ui.note(this, "", 15));
        names.addView(count, Ui.margins(Ui.wrap(), this, 0, 6, 0, 0));
        bar.addView(names, Ui.weight(1));
        if (linked) {
            syncButton = Ui.pill(this, getString(R.string.library_sync), false, new Runnable() {
                @Override
                public void run() {
                    sync();
                }
            });
            bar.addView(syncButton, Ui.margins(Ui.wrap(), this, 8, 0, 0, 0));
        } else {
            bar.addView(Ui.pill(this, getString(R.string.library_usb), false, new Runnable() {
                @Override
                public void run() {
                    takeUsb(true);
                }
            }), Ui.margins(Ui.wrap(), this, 8, 0, 0, 0));
        }
        bar.addView(Ui.pill(this, getString(R.string.library_more), false, new Runnable() {
            @Override
            public void run() {
                more();
            }
        }), Ui.margins(Ui.wrap(), this, 8, 0, 0, 0));
        root.addView(bar);

        status = Ui.note(this, "", 14);
        status.setVisibility(View.GONE);
        root.addView(status, Ui.margins(Ui.fill(), this, 0, 10, 0, 0));

        // 전체 · 읽는 중 · 안 읽음 · 완독
        LinearLayout chipRow = new LinearLayout(this);
        int[] labels = {R.string.library_filter_all, R.string.library_filter_reading, R.string.library_filter_unread, R.string.library_filter_done};
        for (int i = 0; i < labels.length; i++) {
            final Filter f = Filter.values()[i];
            TextView chip = Ui.chip(this, getString(labels[i]), f == filter);
            chip.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    if (filter == f) return;
                    filter = f;
                    for (int k = 0; k < chips.size(); k++) restyleChip(chips.get(k), k == f.ordinal());
                    page = 0;
                    showBooks();
                }
            });
            chips.add(chip);
            chipRow.addView(chip, Ui.margins(Ui.wrap(), this, 0, 0, 8, 0));
        }
        root.addView(chipRow, Ui.margins(Ui.fill(), this, 0, 16, 0, 16));

        frame = new PageFrame(this);
        root.addView(frame, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1));

        LinearLayout foot = new LinearLayout(this);
        foot.setGravity(Gravity.CENTER_VERTICAL);
        prev = Ui.pill(this, "‹  " + getString(R.string.library_prev), false, new Runnable() {
            @Override
            public void run() {
                turn(-1);
            }
        });
        foot.addView(prev);
        pageLabel = Ui.note(this, "", 15);
        pageLabel.setGravity(Gravity.CENTER);
        foot.addView(pageLabel, Ui.weight(1));
        next = Ui.pill(this, getString(R.string.library_next) + "  ›", false, new Runnable() {
            @Override
            public void run() {
                turn(1);
            }
        });
        foot.addView(next);
        root.addView(foot, Ui.margins(Ui.fill(), this, 0, 12, 0, 0));
        setContentView(root);
    }

    private void restyleChip(TextView chip, boolean on) {
        chip.setTextColor(on ? Ui.PAPER : Ui.INK);
        Ui.font(chip, on);
        chip.setBackgroundDrawable(on ? Ui.shape(this, Ui.INK, Ui.INK, 1.5f, 100) : Ui.shape(this, Ui.PAPER, Ui.INK, 1.2f, 100));
        int h = Ui.dp(this, 14), v = Ui.dp(this, 8);
        chip.setPadding(h, v, h, v);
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

    /** A line under the title; empty hides it. */
    private void say(String s) {
        status.setText(s == null ? "" : s);
        status.setVisibility(s == null || s.isEmpty() ? View.GONE : View.VISIBLE);
    }

    private void showSynced() {
        if (!linked) {
            say("");
            return;
        }
        long last = store.lastSync();
        say(last > 0 ? getString(R.string.library_synced, DateFormat.getTimeFormat(this).format(new Date(last))) : "");
    }

    private void more() {
        List<String> labels = new ArrayList<>();
        List<Runnable> actions = new ArrayList<>();
        if (linked) {
            labels.add(getString(R.string.library_usb));
            actions.add(new Runnable() {
                @Override
                public void run() {
                    takeUsb(true);
                }
            });
            labels.add(getString(R.string.library_sign_out));
            actions.add(new Runnable() {
                @Override
                public void run() {
                    signOut();
                }
            });
        } else {
            labels.add(getString(R.string.library_link));
            actions.add(new Runnable() {
                @Override
                public void run() {
                    startActivity(new Intent(LibraryActivity.this, LinkActivity.class));
                }
            });
        }
        labels.add(getString(R.string.cancel));
        actions.add(null);
        Ui.menu(this, getString(R.string.library_more), labels, actions);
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
        int reading = 0, done = 0;
        shown.clear();
        for (Remote.Book b : books) {
            Store.Reading r = store.reading(b.md5);
            boolean isDone = r.completed;
            boolean isReading = !isDone && r.fraction > 0;
            if (isDone) done++;
            if (isReading) reading++;
            if (filter == Filter.ALL || (filter == Filter.READING && isReading)
                    || (filter == Filter.DONE && isDone) || (filter == Filter.UNREAD && !isDone && !isReading)) {
                shown.add(b);
            }
        }
        StringBuilder c = new StringBuilder(getString(R.string.library_count, books.size()));
        if (reading > 0) c.append("  ·  ").append(getString(R.string.library_count_reading, reading));
        if (done > 0) c.append("  ·  ").append(getString(R.string.library_count_done, done));
        count.setText(c);
        paginate();
        render();
    }

    // --- screens of the shelf --------------------------------------------------

    /** The book to go on with: read last, begun, not finished, here. */
    private Remote.Book current() {
        if (filter != Filter.ALL) return null;
        Remote.Book best = null;
        long at = -1;
        for (Remote.Book b : books) {
            Store.Reading r = store.reading(b.md5);
            if (r.completed || r.fraction <= 0 || !store.bookFile(b.md5).exists()) continue;
            if (r.at > at) {
                best = b;
                at = r.at;
            }
        }
        return best;
    }

    /** Sizes, from the frame's: columns, a tile's height, the card's. */
    private final class Metrics {
        int cols;
        int tileW;
        int coverH;
        int tileH;
        int gapX;
        int gapY;
        int heroH;
        int rows(int height) {
            return Math.max(0, (height + gapY) / (tileH + gapY));
        }
    }

    private Metrics metrics;

    private Metrics measureShelf() {
        int w = frame.getWidth(), h = frame.getHeight();
        if (w == 0 || h == 0) return null;
        Metrics m = new Metrics();
        m.cols = w >= Ui.dp(this, 560) ? 4 : 3;
        m.gapX = Ui.dp(this, 14);
        m.gapY = Ui.dp(this, 18);
        m.tileW = (w - m.gapX * (m.cols - 1)) / m.cols;
        m.coverH = Math.round(m.tileW * 1.42f);
        View probe = tile(null, m);
        probe.measure(View.MeasureSpec.makeMeasureSpec(m.tileW, View.MeasureSpec.EXACTLY), View.MeasureSpec.UNSPECIFIED);
        m.tileH = probe.getMeasuredHeight();
        View hero = hero(null, w);
        hero.measure(View.MeasureSpec.makeMeasureSpec(w, View.MeasureSpec.EXACTLY), View.MeasureSpec.UNSPECIFIED);
        m.heroH = hero.getMeasuredHeight() + Ui.dp(this, 20);
        metas.clear();
        return m;
    }

    private void paginate() {
        pageStarts.clear();
        if (metrics == null) return;
        int perScreen = Math.max(1, metrics.rows(frame.getHeight())) * metrics.cols;
        int first = current() != null
                ? metrics.rows(frame.getHeight() - metrics.heroH) * metrics.cols
                : perScreen;
        pageStarts.add(0);
        int at = first;
        if (first == 0 && !shown.isEmpty()) {
            // The card alone fills the first screen.
            pageStarts.add(0);
            at = perScreen;
        }
        while (at < shown.size()) {
            pageStarts.add(at);
            at += perScreen;
        }
        page = Math.min(page, pageStarts.size() - 1);
    }

    private void render() {
        if (metrics == null) return;
        frame.removeAllViews();
        metas.clear();
        LinearLayout col = new LinearLayout(this);
        col.setOrientation(LinearLayout.VERTICAL);
        frame.addView(col, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));
        if (books.isEmpty() || shown.isEmpty()) {
            col.addView(emptyCard());
            updateFoot();
            return;
        }
        int from = pageStarts.get(page);
        int to = page + 1 < pageStarts.size() ? pageStarts.get(page + 1) : shown.size();
        Remote.Book cur = page == 0 ? current() : null;
        if (cur != null) {
            col.addView(hero(cur, frame.getWidth()), Ui.margins(Ui.fill(), this, 0, 0, 0, 20));
            if (pageStarts.size() > 1 && pageStarts.get(1) == 0) to = from; // the card alone
        }
        LinearLayout row = null;
        for (int i = from; i < to; i++) {
            if ((i - from) % metrics.cols == 0) {
                row = new LinearLayout(this);
                col.addView(row, Ui.margins(Ui.fill(), this, 0, i == from ? 0 : 0, 0, 0));
                if (i != from) ((LinearLayout.LayoutParams) row.getLayoutParams()).topMargin = metrics.gapY;
            }
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(metrics.tileW, ViewGroup.LayoutParams.WRAP_CONTENT);
            if ((i - from) % metrics.cols != 0) lp.leftMargin = metrics.gapX;
            row.addView(tile(shown.get(i), metrics), lp);
        }
        updateFoot();
    }

    private View emptyCard() {
        LinearLayout card = Ui.card(this, true);
        int pad = Ui.dp(this, 20);
        card.setPadding(pad, pad, pad, pad);
        String what;
        if (books.isEmpty()) what = getString(linked ? R.string.library_empty : R.string.library_usb_empty);
        else what = getString(R.string.library_filter_none);
        TextView t = Ui.note(this, what, 16);
        t.setTextColor(Ui.INK);
        card.addView(t);
        if (books.isEmpty() && !linked) {
            card.addView(Ui.pill(this, getString(R.string.library_usb), true, new Runnable() {
                @Override
                public void run() {
                    takeUsb(true);
                }
            }), Ui.margins(Ui.wrap(), this, 0, 16, 0, 0));
        }
        return card;
    }

    private void updateFoot() {
        int pages = Math.max(1, pageStarts.size());
        pageLabel.setText(getString(R.string.library_page, Math.min(page + 1, pages), pages));
        prev.setEnabled(page > 0);
        next.setEnabled(page + 1 < pages);
    }

    private void turn(int dir) {
        int to = Math.max(0, Math.min(pageStarts.size() - 1, page + dir));
        if (to == page) return;
        page = to;
        render();
    }

    /** The card of the book to go on with, and the numbers beside it. */
    private View hero(final Remote.Book b, int width) {
        LinearLayout line = new LinearLayout(this);
        LinearLayout card = Ui.card(this, false);
        int coverW = Ui.dp(this, 96);
        CoverView cover = new CoverView(this, 8);
        cover.set(b == null ? null : cover(b.md5, coverW, Math.round(coverW * 1.42f)), b == null ? "" : title(b));
        card.addView(cover, new LinearLayout.LayoutParams(coverW, Math.round(coverW * 1.42f)));
        LinearLayout text = new LinearLayout(this);
        text.setOrientation(LinearLayout.VERTICAL);
        text.setPadding(Ui.dp(this, 14), 0, 0, 0);
        text.addView(Ui.tag(this, "▶ " + getString(R.string.library_continue)), Ui.wrap());
        TextView t = Ui.text(this, b == null ? "" : title(b), 19, true);
        t.setMaxLines(2);
        t.setEllipsize(android.text.TextUtils.TruncateAt.END);
        t.setLineSpacing(0, 1.12f);
        text.addView(t, Ui.margins(Ui.fill(), this, 0, 10, 0, 0));
        TextView a = Ui.oneLine(Ui.note(this, b == null || b.author == null ? "" : b.author, 14));
        text.addView(a, Ui.margins(Ui.fill(), this, 0, 6, 0, 0));
        double f = b == null ? 0 : store.reading(b.md5).fraction;
        LinearLayout prog = new LinearLayout(this);
        prog.setGravity(Gravity.CENTER_VERTICAL);
        BarView bar = new BarView(this);
        bar.set(f);
        prog.addView(bar, new LinearLayout.LayoutParams(0, Ui.dp(this, 6), 1));
        TextView pct = Ui.text(this, Math.round(f * 100) + "%", 15, true);
        prog.addView(pct, Ui.margins(Ui.wrap(), this, 10, 0, 0, 0));
        text.addView(prog, Ui.margins(Ui.fill(), this, 0, 10, 0, 0));
        // As tall as it needs: a title on two lines would push the bar out of a card held to the cover's height.
        card.addView(text, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1));
        if (b != null) {
            card.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    open(b);
                }
            });
        }
        boolean numbers = width >= Ui.dp(this, 440);
        line.addView(card, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, numbers ? 2.2f : 1));
        if (numbers) {
            // 12 / 권 · 1권 완독 - the phone's tile of numbers.
            LinearLayout stats = Ui.card(this, true);
            stats.setGravity(Gravity.BOTTOM);
            int done = 0, reading = 0;
            for (Remote.Book x : books) {
                Store.Reading r = store.reading(x.md5);
                if (r.completed) done++;
                else if (r.fraction > 0) reading++;
            }
            stats.addView(Ui.text(this, String.valueOf(books.size()), 34, true));
            stats.addView(Ui.note(this, getString(R.string.library_stat_books), 14), Ui.margins(Ui.wrap(), this, 0, 4, 0, 0));
            // "0권 완독" says nothing: what is being read, until something is finished.
            String said = done > 0 ? getString(R.string.library_count_done, done) : getString(R.string.library_count_reading, reading);
            stats.addView(Ui.text(this, said, 14, true), Ui.margins(Ui.wrap(), this, 0, 10, 0, 0));
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.MATCH_PARENT, 1);
            lp.leftMargin = Ui.dp(this, 12);
            line.addView(stats, lp);
        }
        return line;
    }

    /** What a tile says under its title: how far, or where the file is. */
    private static final class Meta {
        BarView bar;
        TextView words;
    }

    private View tile(final Remote.Book b, Metrics m) {
        LinearLayout box = new LinearLayout(this);
        box.setOrientation(LinearLayout.VERTICAL);
        FrameLayout coverBox = new FrameLayout(this);
        CoverView cover = new CoverView(this, 8);
        cover.set(b == null ? null : cover(b.md5, m.tileW, m.coverH), b == null ? "" : title(b));
        coverBox.addView(cover, new FrameLayout.LayoutParams(m.tileW, m.coverH));
        if (b != null && translated.contains(b.md5) && store.bookFile(b.md5).exists()) {
            FrameLayout.LayoutParams lp = new FrameLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT,
                    Gravity.BOTTOM | Gravity.LEFT);
            lp.setMargins(Ui.dp(this, 6), 0, 0, Ui.dp(this, 6));
            coverBox.addView(Ui.tag(this, getString(R.string.library_translated)), lp);
        }
        box.addView(coverBox);
        TextView t = Ui.text(this, b == null ? "가\n가" : title(b), 14, true);
        t.setLines(2);
        t.setEllipsize(android.text.TextUtils.TruncateAt.END);
        t.setLineSpacing(0, 1.1f);
        box.addView(t, Ui.margins(Ui.fill(), this, 0, 8, 0, 0));
        LinearLayout line = new LinearLayout(this);
        line.setGravity(Gravity.CENTER_VERTICAL);
        line.setMinimumHeight(Ui.dp(this, 18));
        Meta meta = new Meta();
        meta.bar = new BarView(this);
        line.addView(meta.bar, Ui.margins(new LinearLayout.LayoutParams(0, Ui.dp(this, 4), 1), this, 0, 0, 8, 0));
        meta.words = Ui.oneLine(Ui.note(this, "", 12));
        line.addView(meta.words, Ui.wrap());
        box.addView(line, Ui.margins(Ui.fill(), this, 0, 6, 0, 0));
        if (b == null) return box;
        metas.put(b.md5, meta);
        bindMeta(b.md5, meta);
        box.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                open(b);
            }
        });
        box.setOnLongClickListener(new View.OnLongClickListener() {
            @Override
            public boolean onLongClick(View v) {
                removeLocal(b);
                return true;
            }
        });
        return box;
    }

    private void bindMeta(String md5, Meta meta) {
        Store.Reading r = store.reading(md5);
        String dl = downloading.get(md5);
        boolean here = store.bookFile(md5).exists();
        boolean barShown = dl == null && !r.completed && r.fraction > 0;
        meta.bar.setVisibility(barShown ? View.VISIBLE : View.GONE);
        if (dl != null) meta.words.setText(dl);
        else if (r.completed) meta.words.setText(R.string.library_finished);
        else if (r.fraction > 0) {
            meta.bar.set(r.fraction);
            meta.words.setText(getString(R.string.library_progress, Math.round(r.fraction * 100)));
        } else meta.words.setText(here ? R.string.library_new : R.string.library_not_downloaded);
    }

    private void showMeta(String md5) {
        Meta m = metas.get(md5);
        if (m != null) bindMeta(md5, m);
    }

    private static String title(Remote.Book b) {
        return b.title == null || b.title.isEmpty() ? b.fileName : b.title;
    }

    /** The shelf's frame: its size decides the columns and what one screen holds. */
    private final class PageFrame extends FrameLayout {
        PageFrame(Context c) {
            super(c);
        }

        @Override
        protected void onSizeChanged(int w, int h, int oldw, int oldh) {
            super.onSizeChanged(w, h, oldw, oldh);
            post(new Runnable() {
                @Override
                public void run() {
                    metrics = measureShelf();
                    paginate();
                    render();
                }
            });
        }
    }

    private void sync() {
        if (syncing) return;
        syncing = true;
        if (syncButton != null) syncButton.setEnabled(false);
        say(getString(R.string.library_syncing));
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
                        if (syncButton != null) syncButton.setEnabled(true);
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
                            say(getString(R.string.library_offline, err));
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
                        covers.evictAll();
                        render();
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
            say(getString(R.string.library_usb_missing));
            return;
        }
        downloading.put(b.md5, getString(R.string.library_downloading, 0));
        showMeta(b.md5);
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
                                    String now = getString(R.string.library_downloading, pct);
                                    // Ten steps, not a hundred: each is a refresh of the panel.
                                    if (!now.equals(downloading.get(b.md5)) && pct % 10 == 0) {
                                        downloading.put(b.md5, now);
                                        showMeta(b.md5);
                                    }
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
                        render();
                        if (err != null) say(getString(R.string.library_download_failed, err));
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
                            if (asked) say(getString(R.string.library_usb_none));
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
                                        say(getString(R.string.library_usb_taking, done, total));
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
                        covers.evictAll();
                        showBooks();
                        say(err != null ? err : getString(R.string.library_usb_done, brought));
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
        String key = md5 + "@" + w;
        Bitmap bm = covers.get(key);
        if (bm != null) return bm;
        File f = store.coverFile(md5);
        if (!f.exists()) return null;
        BitmapFactory.Options o = new BitmapFactory.Options();
        o.inJustDecodeBounds = true;
        BitmapFactory.decodeFile(f.getPath(), o);
        int sample = 1;
        while (o.outWidth / (sample * 2) >= w && o.outHeight / (sample * 2) >= h) sample *= 2;
        BitmapFactory.Options d = new BitmapFactory.Options();
        d.inSampleSize = sample;
        // Half the memory, and a grey panel shows no difference.
        d.inPreferredConfig = Bitmap.Config.RGB_565;
        d.inDither = true;
        bm = BitmapFactory.decodeFile(f.getPath(), d);
        if (bm != null) covers.put(key, bm);
        return bm;
    }
}
