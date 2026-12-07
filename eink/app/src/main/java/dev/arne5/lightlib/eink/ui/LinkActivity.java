package dev.arne5.lightlib.eink.ui;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.text.InputFilter;
import android.text.InputType;
import android.util.TypedValue;
import android.view.Gravity;
import android.view.KeyEvent;
import android.view.View;
import android.view.inputmethod.EditorInfo;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.TextView;

import java.io.IOException;

import javax.net.ssl.SSLException;

import dev.arne5.lightlib.eink.App;
import dev.arne5.lightlib.eink.R;
import dev.arne5.lightlib.eink.data.Store;
import dev.arne5.lightlib.eink.net.Account;

/** Links this device to the owner's account with a code from the phone or the web. */
public final class LinkActivity extends Activity {
    private EditText code;
    private Button go;
    private TextView status;

    @Override
    protected void onCreate(Bundle saved) {
        super.onCreate(saved);
        int pad = Ui.dp(this, 22);
        LinearLayout box = new LinearLayout(this);
        box.setOrientation(LinearLayout.VERTICAL);
        box.setPadding(pad, Ui.dp(this, 28), pad, pad);

        // LightLib / 전자잉크 리더 - then a card for each way in.
        box.addView(Ui.text(this, "LightLib", 34, true));
        box.addView(Ui.note(this, getString(R.string.link_subtitle), 16), Ui.margins(Ui.wrap(), this, 0, 6, 0, 22));

        LinearLayout card = Ui.card(this, true);
        int cp = Ui.dp(this, 18);
        card.setPadding(cp, cp, cp, cp);
        card.addView(Ui.text(this, getString(R.string.link_title), 21, true));
        TextView body = Ui.note(this, getString(R.string.link_body), 16);
        body.setTextColor(Ui.INK);
        card.addView(body, Ui.margins(Ui.fill(), this, 0, 8, 0, 14));
        box.addView(card);

        code = new EditText(this);
        code.setHint(R.string.link_hint);
        code.setTextSize(TypedValue.COMPLEX_UNIT_SP, 28);
        code.setTextColor(Ui.INK);
        code.setHintTextColor(Ui.FAINT);
        code.setBackgroundDrawable(Ui.shape(this, Ui.PAPER, Ui.INK, 1.5f, 14));
        code.setPadding(Ui.dp(this, 12), Ui.dp(this, 12), Ui.dp(this, 12), Ui.dp(this, 12));
        code.setGravity(Gravity.CENTER);
        code.setSingleLine(true);
        code.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_FLAG_CAP_CHARACTERS
                | InputType.TYPE_TEXT_FLAG_NO_SUGGESTIONS | InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD);
        // After the input type: a password type sets a monospace face of its own (no Hangul on 4.4).
        Ui.font(code, false);
        code.setFilters(new InputFilter[] {new InputFilter.AllCaps(), new InputFilter.LengthFilter(12)});
        code.setImeOptions(EditorInfo.IME_ACTION_GO);
        code.setOnEditorActionListener(new TextView.OnEditorActionListener() {
            @Override
            public boolean onEditorAction(TextView v, int actionId, KeyEvent event) {
                link();
                return true;
            }
        });
        card.addView(code, Ui.fill());

        go = Ui.pill(this, getString(R.string.link_button), true, new Runnable() {
            @Override
            public void run() {
                link();
            }
        });
        card.addView(go, Ui.margins(Ui.fill(), this, 0, 12, 0, 0));

        status = new TextView(this) {
            @Override
            public void setText(CharSequence text, BufferType type) {
                super.setText(text, type);
                // Nothing said, no room taken.
                setVisibility(text == null || text.length() == 0 ? GONE : VISIBLE);
            }
        };
        status.setTextColor(Ui.INK);
        status.setTextSize(TypedValue.COMPLEX_UNIT_SP, 16);
        Ui.font(status, false);
        status.setPadding(0, Ui.dp(this, 12), 0, 0);
        status.setText("");
        card.addView(status);

        LinearLayout usb = Ui.card(this, true);
        usb.setPadding(cp, cp, cp, cp);
        usb.addView(Ui.text(this, getString(R.string.link_offline_title), 21, true));
        TextView offlineBody = Ui.note(this, getString(R.string.link_offline_body), 16);
        offlineBody.setTextColor(Ui.INK);
        usb.addView(offlineBody, Ui.margins(Ui.fill(), this, 0, 8, 0, 14));
        box.addView(usb, Ui.margins(Ui.fill(), this, 0, 14, 0, 0));
        Button offline = Ui.pill(this, getString(R.string.link_offline), false, new Runnable() {
            @Override
            public void run() {
                Store.get(LinkActivity.this).setOffline(true);
                startActivity(new Intent(LinkActivity.this, LibraryActivity.class)
                        .addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP));
                finish();
            }
        });
        usb.addView(offline, Ui.fill());
        android.widget.ScrollView scroll = new android.widget.ScrollView(this);
        scroll.addView(box);
        setContentView(scroll);
    }

    private void link() {
        final String c = code.getText().toString().trim();
        if (c.replaceAll("[^A-Za-z0-9]", "").length() != 8) {
            status.setText(R.string.link_bad_code);
            return;
        }
        go.setEnabled(false);
        status.setText(R.string.link_working);
        App.IO.execute(new Runnable() {
            @Override
            public void run() {
                String message = null;
                try {
                    Account.get(LinkActivity.this).link(c);
                } catch (Account.BadCode e) {
                    message = getString(R.string.link_bad_code);
                } catch (Account.TooMany e) {
                    message = getString(R.string.link_too_many);
                } catch (SSLException e) {
                    message = getString(R.string.link_failed, e.getMessage()) + "\n" + getString(R.string.link_clock);
                } catch (IOException | RuntimeException e) {
                    message = getString(R.string.link_failed, String.valueOf(e.getMessage()));
                }
                final String m = message;
                runOnUiThread(new Runnable() {
                    @Override
                    public void run() {
                        if (m == null) {
                            Store.get(LinkActivity.this).setOffline(false);
                            startActivity(new Intent(LinkActivity.this, LibraryActivity.class)
                                    .addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP));
                            finish();
                        } else {
                            go.setEnabled(true);
                            status.setText(m);
                        }
                    }
                });
            }
        });
    }
}
