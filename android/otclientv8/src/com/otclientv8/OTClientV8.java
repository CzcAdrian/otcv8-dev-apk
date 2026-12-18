package com.otclientv8;

import android.app.Activity;
import android.app.AlertDialog;
import android.view.View;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.ViewGroup;
import android.view.ViewManager;
import android.widget.EditText;
import android.content.Context;
import android.content.DialogInterface;
import android.text.InputType;
import com.otclientv8.R;
import android.view.inputmethod.InputMethodManager;
import java.util.concurrent.Semaphore;
import android.content.Intent;
import android.net.Uri;
import android.view.WindowManager.LayoutParams;
import android.view.WindowManager;
import android.os.Bundle;

public class OTClientV8 extends android.app.NativeActivity
{
    static {
        System.loadLibrary("otclientv8");
    }

    @Override
    protected void onCreate (Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        if (android.os.Build.VERSION.SDK_INT >= 28) {
            View content = findViewById(android.R.id.content);
            content.setOnApplyWindowInsetsListener((v, insets) -> {
                android.view.DisplayCutout cutout = insets.getDisplayCutout();
                v.setPadding(cutout == null ? 0 : cutout.getSafeInsetLeft(),
                        cutout == null ? 0 : cutout.getSafeInsetTop(),
                        cutout == null ? 0 : cutout.getSafeInsetRight(),
                        cutout == null ? 0 : cutout.getSafeInsetBottom());
                return v.onApplyWindowInsets(insets);
            });
            content.requestApplyInsets();
        }
    	getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
    }

    @Override
    public void onWindowFocusChanged(boolean hasFocus) {
        super.onWindowFocusChanged(hasFocus);
        if (hasFocus) {
            hideSystemUI();
        }
    }

    private void hideSystemUI() {
        // Enables regular immersive mode.
        // For "lean back" mode, remove SYSTEM_UI_FLAG_IMMERSIVE.
        // Or for "sticky immersive," replace it with SYSTEM_UI_FLAG_IMMERSIVE_STICKY
        View decorView = getWindow().getDecorView();
        decorView.setSystemUiVisibility(
                View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY
                // Set the content to appear under the system bars so that the
                // content doesn't resize when the system bars hide and show.
                | View.SYSTEM_UI_FLAG_LAYOUT_STABLE
                | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
                | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN
                // Hide the nav bar and status bar
                | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION
                | View.SYSTEM_UI_FLAG_FULLSCREEN);
    }

    private void showSystemUI() {
        View decorView = getWindow().getDecorView();
        decorView.setSystemUiVisibility(
                View.SYSTEM_UI_FLAG_LAYOUT_STABLE
                | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
                | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN);
    }

    public void showKeyboard()
    {
        InputMethodManager imm = ( InputMethodManager )getSystemService( Context.INPUT_METHOD_SERVICE );
        imm.showSoftInput( this.getWindow().getDecorView(), InputMethodManager.SHOW_FORCED );
    }

    public void hideKeyboard()
    {
        InputMethodManager imm = ( InputMethodManager )getSystemService( Context.INPUT_METHOD_SERVICE );
        imm.hideSoftInputFromWindow( this.getWindow().getDecorView().getWindowToken(), 0 );
    }

    private final Semaphore semaphore = new Semaphore(0, true);
    public void displayFatalError(final String message)
    {
        final OTClientV8 activity = this;
        this.runOnUiThread(new Runnable() {
           public void run() {
               AlertDialog.Builder builder = new AlertDialog.Builder(activity, AlertDialog.THEME_HOLO_DARK);
               builder.setTitle("OTClientV8 Fatal Error");
               builder.setMessage(message);
               builder.setPositiveButton("Close", new DialogInterface.OnClickListener() {
                   public void onClick(DialogInterface dialog, int id) {
                        semaphore.release();
                   }
               });
               builder.setCancelable(false);
               AlertDialog dialog = builder.create();
               dialog.show();
           }
        });
        try {
            semaphore.acquire();
        }
        catch (InterruptedException e) { }
    }

    private static native void chatState(int covered, int height, String draft);
    private android.app.Dialog composer;

    private void openComposer(String text) {
        if (isFinishing() || isDestroyed() || composer != null) return;
        final android.app.Dialog dialog = new android.app.Dialog(this);
        composer = dialog;
        dialog.requestWindowFeature(android.view.Window.FEATURE_NO_TITLE);
        android.widget.LinearLayout bar = new android.widget.LinearLayout(this);
        bar.setBackgroundColor(0xff303030);
        EditText input = new EditText(this);
        input.setSingleLine(true);
        input.setTextColor(0xffffffff);
        input.setFilters(new android.text.InputFilter[]{new android.text.InputFilter.LengthFilter(255)});
        input.setImeOptions(android.view.inputmethod.EditorInfo.IME_ACTION_SEND |
                android.view.inputmethod.EditorInfo.IME_FLAG_NO_EXTRACT_UI |
                android.view.inputmethod.EditorInfo.IME_FLAG_NO_FULLSCREEN);
        input.setText(text);
        input.setSelection(input.length());
        bar.addView(input, new android.widget.LinearLayout.LayoutParams(0, LayoutParams.WRAP_CONTENT, 1));
        android.widget.Button send = new android.widget.Button(this);
        send.setText("Send");
        bar.addView(send);
        dialog.setContentView(bar);
        android.view.Window window = dialog.getWindow();
        window.setGravity(android.view.Gravity.BOTTOM);
        window.clearFlags(LayoutParams.FLAG_DIM_BEHIND);
        window.setBackgroundDrawable(new android.graphics.drawable.ColorDrawable(0xff303030));
        window.setSoftInputMode(LayoutParams.SOFT_INPUT_ADJUST_RESIZE | LayoutParams.SOFT_INPUT_STATE_ALWAYS_VISIBLE);
        final boolean[] sent = {false};
        final boolean[] shown = {false};
        final int[] last = {-1};
        send.setOnClickListener(v -> {
            if (sent[0] || !dialog.isShowing() || input.length() == 0) return;
            sent[0] = true;
            dialog.dismiss();
            commitText(input.getText().toString());
        });
        input.setOnEditorActionListener((v, action, event) -> {
            if (action == android.view.inputmethod.EditorInfo.IME_ACTION_SEND ||
                    (event != null && event.getKeyCode() == android.view.KeyEvent.KEYCODE_ENTER &&
                     event.getAction() == android.view.KeyEvent.ACTION_DOWN)) {
                send.performClick();
                return true;
            }
            return false;
        });
        dialog.setOnDismissListener(d -> {
            composer = null;
            chatState(0, 1, sent[0] ? null : input.getText().toString());
        });
        // Both windows use screen coordinates, including when the activity
        // itself has already been resized by Android.
        bar.getViewTreeObserver().addOnGlobalLayoutListener(() -> {
            if (!dialog.isShowing()) return;
            View game = getWindow().getDecorView();
            int[] base = new int[2], pos = new int[2];
            game.getLocationOnScreen(base);
            bar.getLocationOnScreen(pos);
            int height = game.getHeight();
            int covered = Math.max(0, base[1] + height - pos[1]);
            if (height > 0 && covered != last[0]) {
                last[0] = covered;
                chatState(covered, height, null);
            }
            if (android.os.Build.VERSION.SDK_INT < 30) {
                android.graphics.Rect visible = new android.graphics.Rect();
                bar.getWindowVisibleDisplayFrame(visible);
                int screen = getResources().getDisplayMetrics().heightPixels;
                boolean open = screen - visible.bottom > screen / 5;
                if (open) shown[0] = true;
                else if (shown[0]) bar.post(dialog::dismiss);
            }
        });
        if (android.os.Build.VERSION.SDK_INT >= 30) {
            bar.setOnApplyWindowInsetsListener((v, insets) -> {
                if (insets.isVisible(android.view.WindowInsets.Type.ime())) shown[0] = true;
                else if (shown[0]) v.post(dialog::dismiss);
                return v.onApplyWindowInsets(insets);
            });
        }
        input.requestFocus();
        dialog.show();
        window.setLayout(LayoutParams.MATCH_PARENT, LayoutParams.WRAP_CONTENT);
    }

    @Override
    protected void onPause() {
        if (composer != null) composer.dismiss();
        super.onPause();
    }

    public void showTextEdit(final String title, final String description, final String text, final int flags)
    {
        if ((flags & 2) != 0) {
            runOnUiThread(() -> openComposer(text));
            return;
        }
        if(activeDialog != null) {
            activeDialog.dismiss();
            activeDialog = null;
    	}

        final OTClientV8 activity = this;
        this.runOnUiThread(new Runnable() {
            public void run() {
                AlertDialog.Builder builder = new AlertDialog.Builder(activity);
                builder.setTitle(title);
                int style = R.layout.editor;
                if((flags & 0x01) > 0) {
                    style = R.layout.multiline_editor;
                }
                View viewInflated = LayoutInflater.from(activity).inflate(style, (ViewGroup) findViewById(android.R.id.content), false);
                final EditText input = (EditText) viewInflated.findViewById(R.id.input);
                // Specify the type of input expected; this, for example, sets the input as a password, and will mask the text
                input.setText(text);
                input.setSelection(text.length());
                if(!description.isEmpty())
                    builder.setMessage(description);
                builder.setView(viewInflated);

                // Set up the buttons
                builder.setPositiveButton("OK", new DialogInterface.OnClickListener() { 
                    @Override
                    public void onClick(DialogInterface dialog, int which) {
                        commitText(input.getText().toString());
                        if(dialog == activeDialog)
                            activeDialog = null;
                    }
                });
                builder.setNegativeButton("Cancel", new DialogInterface.OnClickListener() {
                    @Override
                    public void onClick(DialogInterface dialog, int which) {
                        dialog.cancel();
                        if(dialog == activeDialog)
                            activeDialog = null;
                    }
                });
                activeDialog = builder.show();
                /*
                // Keyboard
                final InputMethodManager imm = (InputMethodManager)getSystemService(Context.INPUT_METHOD_SERVICE);

                // Auto show keyboard
                input.setOnFocusChangeListener(new View.OnFocusChangeListener() {
                    @Override
                    public void onFocusChange(View v, boolean isFocused) {

                        if (isFocused) {
                            imm.toggleSoftInput(InputMethodManager.SHOW_FORCED, 0);
                        } 
                    }
                }); */
            }
        });
    }

    public void openUrl(String url) 
    {
        if (!url.contains("://"))
           url = "http://" + url;
        Intent browserIntent = new Intent(Intent.ACTION_VIEW, Uri.parse(url));
        startActivity(browserIntent);
    }

    private AlertDialog activeDialog = null;
    public static native void commitText(String text);
}
