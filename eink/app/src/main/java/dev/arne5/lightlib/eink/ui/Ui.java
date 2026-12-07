package dev.arne5.lightlib.eink.ui;

import android.app.Activity;
import android.app.Dialog;
import android.content.Context;
import android.graphics.Typeface;
import android.graphics.drawable.ColorDrawable;
import android.graphics.drawable.Drawable;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.StateListDrawable;
import android.text.TextUtils;
import android.util.TypedValue;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.view.Window;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import android.widget.Toast;

import java.util.List;

import dev.arne5.lightlib.eink.App;

/**
 * Screens built in code, every word in the app's own font (Android 4.4
 * has next to no Hangul: a system dialog or toast in Korean is boxes).
 *
 * The phone app's look, in what an e-ink panel draws well: rounded cards
 * on a light grey, pill buttons (the one that matters filled, the others
 * outlined), pill chips, covers with rounded corners, thin progress bars
 * with the percent beside them. A few greys only (a panel has 16), no
 * shadows, no blur, nothing that moves.
 */
final class Ui {
    private Ui() {}

    static final int INK = 0xFF000000;
    static final int SUB = 0xFF4A4A4A;
    static final int FAINT = 0xFF8C8C8C;
    static final int CARD = 0xFFEDEDED;
    static final int TRACK = 0xFFCFCFCF;
    static final int RULE = 0xFFBDBDBD;
    static final int PAPER = 0xFFFFFFFF;

    static int dp(Context c, float dp) {
        return Math.round(dp * c.getResources().getDisplayMetrics().density);
    }

    static void font(TextView t, boolean bold) {
        Typeface tf = App.serif(t.getContext());
        if (bold) t.setTypeface(tf, Typeface.BOLD);
        else t.setTypeface(tf);
    }

    static TextView text(Context c, String s, float sp, boolean bold) {
        TextView t = new TextView(c);
        t.setText(s);
        t.setTextColor(INK);
        t.setTextSize(TypedValue.COMPLEX_UNIT_SP, sp);
        t.setIncludeFontPadding(false);
        font(t, bold);
        return t;
    }

    /** Grey, smaller words: what is said about a thing, not the thing. */
    static TextView note(Context c, String s, float sp) {
        TextView t = text(c, s, sp, false);
        t.setTextColor(SUB);
        t.setLineSpacing(0, 1.15f);
        return t;
    }

    static TextView oneLine(TextView t) {
        t.setSingleLine(true);
        t.setEllipsize(TextUtils.TruncateAt.END);
        return t;
    }

    /** A rounded shape: [fill], and a [stroke] of [strokeDp] when that is not 0. */
    static GradientDrawable shape(Context c, int fill, int stroke, float strokeDp, float radiusDp) {
        GradientDrawable g = new GradientDrawable();
        g.setColor(fill);
        g.setCornerRadius(dp(c, radiusDp));
        if (strokeDp > 0) g.setStroke(Math.max(1, dp(c, strokeDp)), stroke);
        return g;
    }

    /** A card: the light grey of the phone app's tiles, its round corners. */
    static LinearLayout card(Context c, boolean vertical) {
        LinearLayout box = new LinearLayout(c);
        box.setOrientation(vertical ? LinearLayout.VERTICAL : LinearLayout.HORIZONTAL);
        box.setBackgroundDrawable(shape(c, CARD, 0, 0, 18));
        int pad = dp(c, 14);
        box.setPadding(pad, pad, pad, pad);
        return box;
    }

    private static Drawable pillBackground(Context c, boolean primary) {
        StateListDrawable s = new StateListDrawable();
        // Pressed: the other way round, at once (no ripple to draw).
        s.addState(new int[] {android.R.attr.state_pressed},
                primary ? shape(c, PAPER, INK, 2, 100) : shape(c, INK, INK, 2, 100));
        s.addState(new int[] {-android.R.attr.state_enabled}, shape(c, PAPER, RULE, 2, 100));
        s.addState(new int[] {}, primary ? shape(c, INK, INK, 2, 100) : shape(c, PAPER, INK, 1.5f, 100));
        return s;
    }

    /** A pill button; [primary] is filled black, the one to press. */
    static Button pill(Context c, String s, boolean primary, final Runnable action) {
        Button b = new Button(c);
        b.setText(s);
        b.setAllCaps(false);
        b.setTextSize(TypedValue.COMPLEX_UNIT_SP, 16);
        font(b, primary);
        b.setBackgroundDrawable(pillBackground(c, primary));
        int on = primary ? PAPER : INK;
        b.setTextColor(new android.content.res.ColorStateList(
                new int[][] {{android.R.attr.state_pressed}, {-android.R.attr.state_enabled}, {}},
                new int[] {primary ? INK : PAPER, FAINT, on}));
        b.setMinHeight(dp(c, 48));
        b.setMinimumHeight(dp(c, 48));
        b.setPadding(dp(c, 18), 0, dp(c, 18), 0);
        b.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                action.run();
            }
        });
        return b;
    }

    static Button button(Context c, String s, Runnable action) {
        return pill(c, s, false, action);
    }

    /** A small pill of words: [filled] black for what is chosen or said loudly. */
    static TextView chip(Context c, String s, boolean filled) {
        TextView t = text(c, s, 14, filled);
        t.setTextColor(filled ? PAPER : INK);
        t.setGravity(Gravity.CENTER);
        t.setBackgroundDrawable(filled ? shape(c, INK, INK, 1.5f, 100) : shape(c, PAPER, INK, 1.2f, 100));
        t.setPadding(dp(c, 14), dp(c, 8), dp(c, 14), dp(c, 8));
        return t;
    }

    /** A tag on a card: small, black, for "이어 읽기", "번역본". */
    static TextView tag(Context c, String s) {
        TextView t = text(c, s, 12, true);
        t.setTextColor(PAPER);
        t.setBackgroundDrawable(shape(c, INK, INK, 0, 100));
        t.setPadding(dp(c, 9), dp(c, 3), dp(c, 9), dp(c, 4));
        return t;
    }

    static View gap(Context c, int dp) {
        View v = new View(c);
        v.setLayoutParams(new LinearLayout.LayoutParams(dp(c, dp), dp(c, dp)));
        return v;
    }

    static LinearLayout.LayoutParams wrap() {
        return new LinearLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
    }

    static LinearLayout.LayoutParams fill() {
        return new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
    }

    static LinearLayout.LayoutParams weight(float w) {
        return new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, w);
    }

    static LinearLayout.LayoutParams margins(LinearLayout.LayoutParams lp, Context c, int l, int t, int r, int b) {
        lp.setMargins(dp(c, l), dp(c, t), dp(c, r), dp(c, b));
        return lp;
    }

    /** A short message at the foot of the screen: a black pill. */
    static void toast(Context c, String s) {
        TextView t = text(c, s, 16, false);
        t.setTextColor(PAPER);
        t.setBackgroundDrawable(shape(c, INK, INK, 0, 100));
        t.setPadding(dp(c, 20), dp(c, 12), dp(c, 20), dp(c, 12));
        Toast toast = new Toast(c);
        toast.setView(t);
        toast.setDuration(Toast.LENGTH_LONG);
        toast.setGravity(Gravity.BOTTOM | Gravity.CENTER_HORIZONTAL, 0, dp(c, 56));
        toast.show();
    }

    private static Dialog sheet(Activity a) {
        Dialog d = new Dialog(a);
        d.requestWindowFeature(Window.FEATURE_NO_TITLE);
        d.getWindow().setBackgroundDrawable(new ColorDrawable(0));
        // No grey veil on an e-ink screen: it only smears.
        d.getWindow().clearFlags(android.view.WindowManager.LayoutParams.FLAG_DIM_BEHIND);
        return d;
    }

    /**
     * A dialog: [title], [message], and buttons (label, action); any of them
     * may be null. The first button is the one to press, filled.
     */
    static Dialog dialog(Activity a, String title, String message, List<String> labels, final List<Runnable> actions) {
        return dialog(a, title, message, labels, actions, true);
    }

    /** Choices of equal weight: every button outlined. */
    static Dialog menu(Activity a, String title, List<String> labels, final List<Runnable> actions) {
        return dialog(a, title, null, labels, actions, false);
    }

    private static Dialog dialog(Activity a, String title, String message, List<String> labels, final List<Runnable> actions,
            boolean firstIsPrimary) {
        final Dialog d = sheet(a);
        LinearLayout box = new LinearLayout(a);
        box.setOrientation(LinearLayout.VERTICAL);
        int pad = dp(a, 22);
        box.setPadding(pad, pad, pad, dp(a, 16));
        box.setBackgroundDrawable(shape(a, PAPER, INK, 2, 22));
        if (title != null) {
            TextView t = text(a, title, 20, true);
            t.setLineSpacing(0, 1.1f);
            box.addView(t);
        }
        if (message != null) {
            TextView m = note(a, message, 16);
            m.setTextColor(INK);
            m.setPadding(0, title != null ? dp(a, 10) : 0, 0, dp(a, 6));
            box.addView(m);
        }
        for (int i = 0; i < labels.size(); i++) {
            final Runnable action = actions.get(i);
            Button b = pill(a, labels.get(i), firstIsPrimary && i == 0, new Runnable() {
                @Override
                public void run() {
                    d.dismiss();
                    if (action != null) action.run();
                }
            });
            box.addView(b, margins(fill(), a, 0, i == 0 ? 14 : 8, 0, 0));
        }
        d.setContentView(box);
        d.show();
        return d;
    }

    /**
     * A list to choose from (a table of contents): [labels], indented by
     * [depths]; [current] (or -1) is marked as where one is.
     */
    static Dialog choose(Activity a, String title, List<String> labels, List<Integer> depths, int current, final ChooseListener listener) {
        final Dialog d = sheet(a);
        LinearLayout outer = new LinearLayout(a);
        outer.setOrientation(LinearLayout.VERTICAL);
        int pad = dp(a, 18);
        outer.setPadding(pad, pad, pad, pad);
        outer.setBackgroundDrawable(shape(a, PAPER, INK, 2, 22));
        TextView head = text(a, title, 22, true);
        head.setPadding(dp(a, 4), 0, 0, dp(a, 10));
        outer.addView(head);
        ScrollView scroll = new ScrollView(a);
        scroll.setOverScrollMode(View.OVER_SCROLL_NEVER);
        scroll.setVerticalFadingEdgeEnabled(false);
        LinearLayout items = new LinearLayout(a);
        items.setOrientation(LinearLayout.VERTICAL);
        for (int i = 0; i < labels.size(); i++) {
            final int which = i;
            boolean here = i == current;
            TextView t = text(a, labels.get(i), depths.get(i) == 0 ? 18 : 16, here);
            t.setLineSpacing(0, 1.1f);
            int left = dp(a, 12 + 18 * depths.get(i));
            t.setPadding(left, dp(a, 13), dp(a, 12), dp(a, 13));
            if (here) t.setBackgroundDrawable(shape(a, CARD, 0, 0, 12));
            t.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    d.dismiss();
                    listener.chose(which);
                }
            });
            items.addView(t);
            View rule = new View(a);
            rule.setBackgroundColor(RULE);
            items.addView(rule, margins(new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 1), a, 8, 0, 8, 0));
        }
        scroll.addView(items);
        outer.addView(scroll, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1));
        d.setContentView(outer, new ViewGroup.LayoutParams(
                Math.round(a.getResources().getDisplayMetrics().widthPixels * 0.92f),
                Math.round(a.getResources().getDisplayMetrics().heightPixels * 0.85f)));
        if (current > 0) {
            // Opens at where one is, a few entries above it.
            final int at = current;
            scroll.post(new Runnable() {
                @Override
                public void run() {
                    View v = items.getChildAt(Math.max(0, at - 2) * 2);
                    if (v != null) scroll.scrollTo(0, v.getTop());
                }
            });
        }
        d.show();
        return d;
    }

    interface ChooseListener {
        void chose(int which);
    }
}
