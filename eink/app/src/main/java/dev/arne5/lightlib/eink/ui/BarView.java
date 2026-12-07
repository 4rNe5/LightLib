package dev.arne5.lightlib.eink.ui;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.RectF;
import android.view.View;

/** How far a book is read: a thin rounded bar, black on grey, as on the phone. */
final class BarView extends View {
    private final Paint track = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint done = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final RectF r = new RectF();
    private float fraction;

    BarView(Context c) {
        super(c);
        track.setColor(Ui.TRACK);
        done.setColor(Ui.INK);
    }

    void set(double f) {
        float v = (float) Math.max(0, Math.min(1, f));
        if (v == fraction) return;
        fraction = v;
        invalidate();
    }

    @Override
    protected void onDraw(Canvas canvas) {
        float h = getHeight(), w = getWidth();
        r.set(0, 0, w, h);
        canvas.drawRoundRect(r, h / 2, h / 2, track);
        if (fraction > 0) {
            r.set(0, 0, Math.max(h, w * fraction), h);
            canvas.drawRoundRect(r, h / 2, h / 2, done);
        }
    }
}
