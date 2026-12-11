package dev.arne5.lightlib.eink.ui;

import android.content.Context;

import java.util.ArrayList;
import java.util.List;

import dev.arne5.lightlib.eink.R;
import dev.arne5.lightlib.eink.data.Store;

/**
 * How the page is set and how the reader turns, as buttons that step
 * through their values: the reader's menu and the settings page show the
 * same ones.
 */
final class ReaderOptions {
    private ReaderOptions() {}

    /** One setting: its name, what it is at, the next value. */
    abstract static class Option {
        final String name;

        Option(String name) {
            this.name = name;
        }

        /** What it is at now, in a word or two. */
        abstract String value();

        abstract void next();

        /** The pages are laid out again after it changes. */
        boolean relays() {
            return true;
        }

        /** The button's words: the name and the value. */
        String label() {
            return name + " " + value();
        }
    }

    static String onOff(Context c, boolean on) {
        return c.getString(on ? R.string.reader_on : R.string.reader_off);
    }

    /** The type size, in steps of two. */
    static Option size(final Context c, final Store store) {
        return new Option(c.getString(R.string.reader_size)) {
            String value() {
                return String.valueOf(store.fontSize());
            }

            void next() {
                int s = store.fontSize();
                store.setFontSize(s >= 32 ? 14 : s + 2);
            }
        };
    }

    /** Everything but the type size (the reader has buttons of its own for that). */
    static List<Option> all(final Context c, final Store store) {
        List<Option> out = new ArrayList<>();
        out.add(new Option(c.getString(R.string.reader_spacing)) {
            String value() {
                return (store.lineSpacing() / 10) + "." + (store.lineSpacing() % 10);
            }

            void next() {
                int s = store.lineSpacing();
                store.setLineSpacing(s >= 22 ? 15 : s + 2);
            }
        });
        out.add(new Option(c.getString(R.string.reader_margins)) {
            String value() {
                return String.valueOf(store.margin());
            }

            void next() {
                int m = store.margin();
                store.setMargin(m >= 48 ? 12 : m + 12);
            }
        });
        out.add(new Option(c.getString(R.string.reader_ruby)) {
            String value() {
                return onOff(c, store.ruby());
            }

            void next() {
                store.setRuby(!store.ruby());
            }
        });
        out.add(new Option(c.getString(R.string.reader_bold)) {
            String value() {
                return onOff(c, store.bold());
            }

            void next() {
                store.setBold(!store.bold());
            }
        });
        out.add(new Option(c.getString(R.string.reader_paragraph_gap)) {
            String value() {
                int g = store.paragraphGap();
                return g == 0 ? c.getString(R.string.reader_as_book) : g == 10 ? "1" : "0." + g;
            }

            void next() {
                int g = store.paragraphGap();
                store.setParagraphGap(g == 0 ? 5 : g == 5 ? 10 : 0);
            }
        });
        out.add(new Option(c.getString(R.string.reader_clock)) {
            String value() {
                return onOff(c, store.statusLine());
            }

            void next() {
                store.setStatusLine(!store.statusLine());
            }
        });
        out.add(new Option(c.getString(R.string.reader_taps)) {
            String value() {
                int t = store.taps();
                return c.getString(t == Store.TAPS_FORWARD ? R.string.reader_taps_forward
                        : t == Store.TAPS_OFF ? R.string.reader_off : R.string.reader_taps_edges);
            }

            void next() {
                store.setTaps((store.taps() + 1) % 3);
            }

            boolean relays() {
                return false;
            }
        });
        out.add(new Option(c.getString(R.string.reader_keys)) {
            String value() {
                return c.getString(store.keysSwapped() ? R.string.reader_keys_swapped : R.string.reader_keys_normal);
            }

            void next() {
                store.setKeysSwapped(!store.keysSwapped());
            }

            boolean relays() {
                return false;
            }
        });
        out.add(new Option(c.getString(R.string.reader_refresh)) {
            String value() {
                int r = store.refreshEvery();
                return r == 0 ? c.getString(R.string.reader_off) : c.getString(R.string.reader_refresh_every, r);
            }

            void next() {
                int r = store.refreshEvery();
                store.setRefreshEvery(r == 0 ? 6 : r == 6 ? 12 : r == 12 ? 24 : 0);
            }

            boolean relays() {
                return false;
            }
        });
        return out;
    }
}
