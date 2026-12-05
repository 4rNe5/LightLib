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
        int pad = Ui.dp(this, 24);
        LinearLayout box = new LinearLayout(this);
        box.setOrientation(LinearLayout.VERTICAL);
        box.setPadding(pad, pad, pad, pad);

        TextView title = Ui.text(this, getString(R.string.link_title), 26, true);
        box.addView(title);
        TextView body = Ui.text(this, getString(R.string.link_body), 18, false);
        body.setPadding(0, Ui.dp(this, 12), 0, Ui.dp(this, 18));
        box.addView(body);

        code = new EditText(this);
        code.setHint(R.string.link_hint);
        code.setTextSize(TypedValue.COMPLEX_UNIT_SP, 30);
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
        box.addView(code, new LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT));

        go = Ui.button(this, getString(R.string.link_button), new Runnable() {
            @Override
            public void run() {
                link();
            }
        });
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        lp.topMargin = Ui.dp(this, 16);
        box.addView(go, lp);

        status = Ui.text(this, "", 17, false);
        status.setPadding(0, Ui.dp(this, 16), 0, 0);
        box.addView(status);

        TextView offlineBody = Ui.text(this, getString(R.string.link_offline_body), 16, false);
        offlineBody.setPadding(0, Ui.dp(this, 28), 0, Ui.dp(this, 10));
        box.addView(offlineBody);
        Button offline = Ui.button(this, getString(R.string.link_offline), new Runnable() {
            @Override
            public void run() {
                Store.get(LinkActivity.this).setOffline(true);
                startActivity(new Intent(LinkActivity.this, LibraryActivity.class)
                        .addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP));
                finish();
            }
        });
        box.addView(offline, new LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT));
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
