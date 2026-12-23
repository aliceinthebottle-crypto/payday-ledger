package com.aliceinthebottle.paydayledger;

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.os.Bundle;
import android.graphics.Color;
import android.net.Uri;
import android.view.Gravity;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.TextView;

public final class MainActivity extends Activity {
    private static final String APP_URL = "https://aliceinthebottle-crypto.github.io/payday-ledger/?release=4";

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        showLauncher();
        if (state == null) openLedger();
    }

    private void showLauncher() {
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setGravity(Gravity.CENTER);
        root.setPadding(40, 40, 40, 40);
        root.setBackgroundColor(Color.rgb(247, 242, 232));
        TextView title = new TextView(this);
        title.setText("월급날 가계부");
        title.setTextColor(Color.rgb(77, 50, 35));
        title.setTextSize(25);
        title.setGravity(Gravity.CENTER);
        root.addView(title);
        Button open = new Button(this);
        open.setText("가계부 열기");
        open.setOnClickListener(v -> openLedger());
        root.addView(open);
        setContentView(root);
    }

    private void openLedger() {
        Intent intent = new Intent(Intent.ACTION_VIEW, Uri.parse(APP_URL));
        // Use the user's actual browser (Custom Tabs when supported), not a
        // WebView, so the existing site's storage and Google OAuth keep working.
        Bundle extras = new Bundle();
        extras.putBinder("android.support.customtabs.extra.SESSION", null);
        extras.putInt("android.support.customtabs.extra.TOOLBAR_COLOR", Color.rgb(247,242,232));
        extras.putBoolean("android.support.customtabs.extra.ENABLE_URLBAR_HIDING", true);
        intent.putExtras(extras);
        try {
            startActivity(intent);
            finish();
        } catch (ActivityNotFoundException e) {
            new android.app.AlertDialog.Builder(this)
                .setTitle("브라우저가 필요해요")
                .setMessage("Chrome 등 HTTPS를 지원하는 브라우저를 설치한 뒤 다시 열어 주세요.")
                .setPositiveButton("확인", null).show();
        }
    }
}
