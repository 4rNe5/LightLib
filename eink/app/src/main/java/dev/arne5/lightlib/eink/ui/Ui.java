package dev.arne5.lightlib.eink.ui;

import android.app.Activity;
import android.app.Dialog;
import android.content.Context;
import android.graphics.Typeface;
import android.graphics.drawable.ColorDrawable;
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
 * Black on white, no animations.
 */
final class Ui {
    private Ui() {}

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
        t.setTextColor(0xFF000000);
        t.setTextSize(TypedValue.COMPLEX_UNIT_SP, sp);
        font(t, bold);
        return t;
    }

    static Button button(Context c, String s, final Runnable action) {
        Button b = new Button(c);
        b.setText(s);
        b.setAllCaps(false);
        font(b, false);
        b.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                action.run();
            }
        });
        return b;
    }

    /** A short message at the foot of the screen. */
    static void toast(Context c, String s) {
        TextView t = text(c, s, 17, false);
        int pad = dp(c, 14);
        t.setPadding(pad, pad, pad, pad);
        t.setBackgroundResource(android.R.drawable.dialog_holo_light_frame);
        Toast toast = new Toast(c);
        toast.setView(t);
        toast.setDuration(Toast.LENGTH_LONG);
        toast.setGravity(Gravity.BOTTOM | Gravity.CENTER_HORIZONTAL, 0, dp(c, 48));
        toast.show();
    }

    /** A plain dialog: [title], [message], and buttons (label, action); any of them may be null. */
    static Dialog dialog(Activity a, String title, String message, List<String> labels, final List<Runnable> actions) {
        final Dialog d = new Dialog(a);
        d.requestWindowFeature(Window.FEATURE_NO_TITLE);
        d.getWindow().setBackgroundDrawable(new ColorDrawable(0xFFFFFFFF));
        // No grey veil on an e-ink screen: it only smears.
        d.getWindow().clearFlags(android.view.WindowManager.LayoutParams.FLAG_DIM_BEHIND);
        LinearLayout box = new LinearLayout(a);
        box.setOrientation(LinearLayout.VERTICAL);
        int pad = dp(a, 20);
        box.setPadding(pad, pad, pad, pad);
        box.setBackgroundResource(android.R.drawable.dialog_holo_light_frame);
        if (title != null) box.addView(text(a, title, 20, true));
        if (message != null) {
            TextView m = text(a, message, 17, false);
            m.setPadding(0, dp(a, 10), 0, dp(a, 6));
            box.addView(m);
        }
        for (int i = 0; i < labels.size(); i++) {
            final Runnable action = actions.get(i);
            Button b = button(a, labels.get(i), new Runnable() {
                @Override
                public void run() {
                    d.dismiss();
                    if (action != null) action.run();
                }
            });
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
            lp.topMargin = dp(a, 10);
            box.addView(b, lp);
        }
        d.setContentView(box);
        d.show();
        return d;
    }

    /** A list to choose from (a table of contents): [labels], indented by [depths]. */
    static Dialog choose(Activity a, String title, List<String> labels, List<Integer> depths, final ChooseListener listener) {
        final Dialog d = new Dialog(a);
        d.requestWindowFeature(Window.FEATURE_NO_TITLE);
        d.getWindow().setBackgroundDrawable(new ColorDrawable(0xFFFFFFFF));
        d.getWindow().clearFlags(android.view.WindowManager.LayoutParams.FLAG_DIM_BEHIND);
        LinearLayout outer = new LinearLayout(a);
        outer.setOrientation(LinearLayout.VERTICAL);
        int pad = dp(a, 16);
        outer.setPadding(pad, pad, pad, pad);
        outer.addView(text(a, title, 20, true));
        ScrollView scroll = new ScrollView(a);
        scroll.setOverScrollMode(View.OVER_SCROLL_NEVER);
        scroll.setVerticalFadingEdgeEnabled(false);
        LinearLayout items = new LinearLayout(a);
        items.setOrientation(LinearLayout.VERTICAL);
        for (int i = 0; i < labels.size(); i++) {
            final int which = i;
            TextView t = text(a, labels.get(i), 18, false);
            t.setPadding(dp(a, 6 + 18 * depths.get(i)), dp(a, 12), dp(a, 6), dp(a, 12));
            t.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    d.dismiss();
                    listener.chose(which);
                }
            });
            items.addView(t);
            View rule = new View(a);
            rule.setBackgroundColor(0xFFBBBBBB);
            items.addView(rule, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 1));
        }
        scroll.addView(items);
        outer.addView(scroll, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1));
        d.setContentView(outer, new ViewGroup.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT,
                Math.round(a.getResources().getDisplayMetrics().heightPixels * 0.85f)));
        d.show();
        return d;
    }

    interface ChooseListener {
        void chose(int which);
    }
}
