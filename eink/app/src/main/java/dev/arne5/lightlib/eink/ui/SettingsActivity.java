package dev.arne5.lightlib.eink.ui;

import android.app.Activity;
import android.os.Build;
import android.os.Bundle;
import android.os.StatFs;
import android.text.format.DateFormat;
import android.text.format.Formatter;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.Button;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextView;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import dev.arne5.lightlib.eink.R;
import dev.arne5.lightlib.eink.data.Store;
import dev.arne5.lightlib.eink.net.Account;

/**
 * The settings, from the shelf's "설정": four tabs, each one screen (an
 * e-ink panel does not scroll well) - the account and USB, the shelf, the
 * reading (the reader's own menu has the same), and the device. What
 * needs the shelf - syncing, taking in USB books, signing out - goes back
 * to it as the result ([DO_SYNC] ...), where those already live.
 */
public final class SettingsActivity extends Activity {
    static final int DO_SYNC = RESULT_FIRST_USER + 1;
    static final int DO_USB = RESULT_FIRST_USER + 2;
    static final int DO_SIGN_OUT = RESULT_FIRST_USER + 3;
    static final int DO_LINK = RESULT_FIRST_USER + 4;

    private Store store;
    private boolean linked;
    private FrameLayout panel;
    private final List<TextView> tabs = new ArrayList<>();
    private int tab;
    /** The buttons of the tab on screen, each with its setting (refreshed together). */
    private final List<Button> buttons = new ArrayList<>();
    private final List<ReaderOptions.Option> options = new ArrayList<>();

    @Override
    protected void onCreate(Bundle saved) {
        super.onCreate(saved);
        store = Store.get(this);
        linked = Account.get(this).linked();
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        int side = Ui.dp(this, 18);
        root.setPadding(side, Ui.dp(this, 12), side, Ui.dp(this, 12));

        LinearLayout bar = new LinearLayout(this);
        bar.setGravity(Gravity.CENTER_VERTICAL);
        bar.addView(Ui.pill(this, "‹  " + getString(R.string.settings_back), false, new Runnable() {
            @Override
            public void run() {
                finish();
            }
        }));
        TextView title = Ui.text(this, getString(R.string.settings_title), 26, true);
        title.setPadding(Ui.dp(this, 14), 0, 0, 0);
        bar.addView(title, Ui.weight(1));
        root.addView(bar);

        LinearLayout tabRow = new LinearLayout(this);
        int[] names = {R.string.settings_account, R.string.settings_library, R.string.settings_reading, R.string.settings_about};
        for (int i = 0; i < names.length; i++) {
            final int which = i;
            TextView t = Ui.chip(this, getString(names[i]), i == tab);
            t.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    show(which);
                }
            });
            tabs.add(t);
            tabRow.addView(t, Ui.margins(Ui.wrap(), this, 0, 0, 8, 0));
        }
        root.addView(tabRow, Ui.margins(Ui.fill(), this, 0, 14, 0, 14));

        panel = new FrameLayout(this);
        root.addView(panel, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1));
        setContentView(root);
        show(0);
    }

    private void show(int which) {
        tab = which;
        for (int i = 0; i < tabs.size(); i++) {
            TextView t = tabs.get(i);
            boolean on = i == which;
            t.setTextColor(on ? Ui.PAPER : Ui.INK);
            Ui.font(t, on);
            t.setBackgroundDrawable(on ? Ui.shape(this, Ui.INK, Ui.INK, 1.5f, 100) : Ui.shape(this, Ui.PAPER, Ui.INK, 1.2f, 100));
            t.setPadding(Ui.dp(this, 14), Ui.dp(this, 8), Ui.dp(this, 14), Ui.dp(this, 8));
        }
        buttons.clear();
        options.clear();
        panel.removeAllViews();
        LinearLayout col = new LinearLayout(this);
        col.setOrientation(LinearLayout.VERTICAL);
        panel.addView(col, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));
        switch (which) {
            case 0:
                account(col);
                break;
            case 1:
                library(col);
                break;
            case 2:
                reading(col);
                break;
            default:
                about(col);
                break;
        }
    }

    private void back(int result) {
        setResult(result);
        finish();
    }

    // --- the tabs --------------------------------------------------------------

    private void account(LinearLayout col) {
        LinearLayout card = Ui.card(this, true);
        card.addView(Ui.text(this, getString(R.string.settings_account), 18, true));
        TextView about = Ui.note(this, getString(linked ? R.string.settings_linked : R.string.settings_not_linked), 15);
        card.addView(about, Ui.margins(Ui.fill(), this, 0, 8, 0, 0));
        if (linked) {
            long last = store.lastSync();
            card.addView(Ui.note(this, last > 0
                    ? getString(R.string.settings_last_sync, DateFormat.getDateFormat(this).format(new Date(last)) + " "
                            + DateFormat.getTimeFormat(this).format(new Date(last)))
                    : getString(R.string.settings_never_synced), 15), Ui.margins(Ui.fill(), this, 0, 6, 0, 0));
            LinearLayout buttonsRow = new LinearLayout(this);
            buttonsRow.addView(Ui.pill(this, getString(R.string.settings_sync_now), true, new Runnable() {
                @Override
                public void run() {
                    back(DO_SYNC);
                }
            }), Ui.margins(Ui.weight(1), this, 0, 0, 4, 0));
            buttonsRow.addView(Ui.pill(this, getString(R.string.library_sign_out), false, new Runnable() {
                @Override
                public void run() {
                    back(DO_SIGN_OUT);
                }
            }), Ui.margins(Ui.weight(1), this, 4, 0, 0, 0));
            card.addView(buttonsRow, Ui.margins(Ui.fill(), this, 0, 14, 0, 0));
        } else {
            card.addView(Ui.pill(this, getString(R.string.library_link), true, new Runnable() {
                @Override
                public void run() {
                    back(DO_LINK);
                }
            }), Ui.margins(Ui.fill(), this, 0, 14, 0, 0));
        }
        col.addView(card, Ui.fill());

        LinearLayout usb = Ui.card(this, true);
        usb.addView(Ui.text(this, getString(R.string.library_usb), 18, true));
        usb.addView(Ui.note(this, getString(R.string.settings_usb_hint), 15), Ui.margins(Ui.fill(), this, 0, 8, 0, 0));
        usb.addView(Ui.pill(this, getString(R.string.library_usb), !linked, new Runnable() {
            @Override
            public void run() {
                back(DO_USB);
            }
        }), Ui.margins(Ui.fill(), this, 0, 14, 0, 0));
        col.addView(usb, Ui.margins(Ui.fill(), this, 0, 12, 0, 0));
    }

    private void library(LinearLayout col) {
        LinearLayout card = Ui.card(this, true);
        add(card, new ReaderOptions.Option(getString(R.string.settings_view)) {
            String value() {
                int v = store.shelfView();
                return getString(v == Store.SHELF_LARGE ? R.string.settings_view_large
                        : v == Store.SHELF_DENSE ? R.string.settings_view_dense
                        : v == Store.SHELF_LIST ? R.string.settings_view_list : R.string.settings_view_normal);
            }

            void next() {
                store.setShelfView((store.shelfView() + 1) % 4);
            }
        });
        add(card, new ReaderOptions.Option(getString(R.string.settings_sort)) {
            String value() {
                int s = store.shelfSort();
                return getString(s == Store.SORT_TITLE ? R.string.settings_sort_title
                        : s == Store.SORT_ADDED ? R.string.settings_sort_added : R.string.settings_sort_recent);
            }

            void next() {
                store.setShelfSort((store.shelfSort() + 1) % 3);
            }
        });
        add(card, new ReaderOptions.Option(getString(R.string.settings_continue)) {
            String value() {
                return ReaderOptions.onOff(SettingsActivity.this, store.continueCard());
            }

            void next() {
                store.setContinueCard(!store.continueCard());
            }
        });
        col.addView(card, Ui.fill());
    }

    private void reading(LinearLayout col) {
        LinearLayout card = Ui.card(this, true);
        add(card, ReaderOptions.size(this, store));
        for (ReaderOptions.Option o : ReaderOptions.all(this, store)) add(card, o);
        col.addView(card, Ui.fill());
        col.addView(Ui.note(this, getString(R.string.settings_reading_hint), 13), Ui.margins(Ui.fill(), this, 4, 10, 4, 0));
    }

    private void about(LinearLayout col) {
        LinearLayout card = Ui.card(this, true);
        card.addView(Ui.text(this, getString(R.string.settings_storage), 18, true));
        long[] books = store.booksOnDevice();
        card.addView(Ui.note(this, getString(R.string.settings_storage_books, (int) books[0],
                Formatter.formatFileSize(this, books[1])), 15), Ui.margins(Ui.fill(), this, 0, 8, 0, 0));
        long free;
        try {
            free = new StatFs(getFilesDir().getPath()).getAvailableBytes();
        } catch (RuntimeException e) {
            free = -1;
        }
        if (free >= 0) {
            card.addView(Ui.note(this, getString(R.string.settings_storage_free, Formatter.formatFileSize(this, free)), 15),
                    Ui.margins(Ui.fill(), this, 0, 4, 0, 0));
        }
        col.addView(card, Ui.fill());

        LinearLayout info = Ui.card(this, true);
        info.addView(Ui.text(this, getString(R.string.settings_about), 18, true));
        String version = "";
        try {
            version = getPackageManager().getPackageInfo(getPackageName(), 0).versionName;
        } catch (Exception ignored) {
            // Unknown.
        }
        info.addView(Ui.note(this, getString(R.string.settings_version, version), 15), Ui.margins(Ui.fill(), this, 0, 8, 0, 0));
        info.addView(Ui.note(this, getString(R.string.settings_device, Build.MODEL, Build.VERSION.RELEASE), 15),
                Ui.margins(Ui.fill(), this, 0, 4, 0, 0));
        col.addView(info, Ui.margins(Ui.fill(), this, 0, 12, 0, 0));
    }

    // --- rows ------------------------------------------------------------------

    /** A setting's row: its name, and a button saying its value that steps on when pressed. */
    private void add(LinearLayout card, final ReaderOptions.Option option) {
        LinearLayout row = new LinearLayout(this);
        row.setGravity(Gravity.CENTER_VERTICAL);
        TextView name = Ui.oneLine(Ui.text(this, option.name, 16, false));
        row.addView(name, Ui.weight(1));
        final Button b = Ui.pill(this, option.value(), false, new Runnable() {
            @Override
            public void run() {
                option.next();
                refresh();
            }
        });
        b.setMinWidth(Ui.dp(this, 132));
        b.setMinimumWidth(Ui.dp(this, 132));
        b.setSingleLine(true);
        row.addView(b, Ui.wrap());
        buttons.add(b);
        options.add(option);
        card.addView(row, Ui.margins(Ui.fill(), this, 0, buttons.size() == 1 ? 0 : 6, 0, 0));
    }

    private void refresh() {
        for (int i = 0; i < buttons.size(); i++) buttons.get(i).setText(options.get(i).value());
    }
}
