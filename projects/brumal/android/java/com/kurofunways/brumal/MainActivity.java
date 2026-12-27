package com.kurofunways.brumal;

import android.annotation.SuppressLint;
import android.app.Activity;
import android.content.ClipData;
import android.content.ClipboardManager;
import android.content.Context;
import android.content.SharedPreferences;
import android.os.Bundle;
import android.os.Handler;
import android.os.Vibrator;
import android.view.InputDevice;
import android.view.KeyEvent;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowManager;
import android.webkit.ConsoleMessage;
import android.webkit.JavascriptInterface;
import android.webkit.RenderProcessGoneDetail;
import android.webkit.ValueCallback;
import android.webkit.WebChromeClient;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import java.util.Locale;

/** Abre o jogo em tela cheia e liga o controle, a vibração e o save do aparelho ao código do jogo. */
public class MainActivity extends Activity {
    private WebView web;
    private boolean parado;
    private final Handler h = new Handler();

    @SuppressLint("SetJavaScriptEnabled")
    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        try { // usa também a área do recorte da câmera (Android 9 ou mais novo)
            WindowManager.LayoutParams p = getWindow().getAttributes();
            WindowManager.LayoutParams.class.getField("layoutInDisplayCutoutMode").setInt(p, 1);
            getWindow().setAttributes(p);
        } catch (Throwable t) { /* aparelho antigo */ }
        web = new WebView(this);
        web.setBackgroundColor(0xFF22373C);
        web.setOverScrollMode(View.OVER_SCROLL_NEVER);
        web.setVerticalScrollBarEnabled(false);
        web.setHorizontalScrollBarEnabled(false);
        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setMediaPlaybackRequiresUserGesture(false);
        s.setTextZoom(100);
        s.setSupportZoom(false);
        web.addJavascriptInterface(new Controle(), "AndroidPad");
        web.addJavascriptInterface(new Memoria(), "AndroidSave");
        web.addJavascriptInterface(new Atualizador(this), "AndroidUpdate");
        web.setWebChromeClient(new WebChromeClient() {
            @Override public boolean onConsoleMessage(ConsoleMessage m) {
                android.util.Log.i("Brumal", m.messageLevel() + " " + m.message() + " @" + m.lineNumber());
                return true;
            }
        });
        // Se o Android derrubar a página para liberar memória, o jogo recarrega do último save em vez de fechar.
        web.setWebViewClient(new WebViewClient() {
            // o jogo nunca abre outra página dentro dele
            @SuppressWarnings("deprecation")
            @Override public boolean shouldOverrideUrlLoading(WebView v, String u) { return !u.startsWith("file:///android_asset/"); }
            public boolean onRenderProcessGone(WebView v, RenderProcessGoneDetail d) {
                android.util.Log.w("Brumal", "a pagina caiu, recarregando");
                h.post(new Runnable() { @Override public void run() { if (!isFinishing()) recreate(); } });
                return true;
            }
        });
        setContentView(web);
        web.setFocusableInTouchMode(true);
        web.requestFocus();
        web.loadUrl("file:///android_asset/index.html");
        telaCheia();
    }

    private void telaCheia() {
        getWindow().getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_LAYOUT_STABLE | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
            | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION | View.SYSTEM_UI_FLAG_FULLSCREEN | View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY);
    }
    @Override public void onWindowFocusChanged(boolean f) { super.onWindowFocusChanged(f); if (f) telaCheia(); }

    @Override protected void onPause() {
        super.onPause();
        parado = true;
        zerar();
        web.evaluateJavascript("window.brumalPause&&brumalPause(true)", null); // salva o jogo
        h.postDelayed(new Runnable() { @Override public void run() { if (parado) web.onPause(); } }, 250);
    }
    @Override protected void onResume() {
        super.onResume();
        parado = false;
        web.onResume();
        web.evaluateJavascript("window.brumalPause&&brumalPause(false)", null);
        telaCheia();
    }
    @Override protected void onDestroy() { if (web != null) { ViewGroup g = (ViewGroup) web.getParent(); if (g != null) g.removeView(web); web.destroy(); } super.onDestroy(); }

    @Override public void onBackPressed() {
        web.evaluateJavascript("window.brumalBack?brumalBack():false", new ValueCallback<String>() {
            @Override public void onReceiveValue(String v) { if (!"true".equals(v)) moveTaskToBack(true); }
        });
    }

    /* ---------- controle ---------- */
    private final float[] eixo = new float[4];
    private final boolean[] tecla = new boolean[17];
    private final boolean[] pulso = new boolean[17]; // toque rápido entre dois quadros também conta
    private final float[] ana = new float[17]; // gatilhos e direcional analógico
    private volatile int pad = -1;
    private volatile boolean tem;
    private volatile String nome = "";

    private static int botao(int k) {
        switch (k) {
            case KeyEvent.KEYCODE_BUTTON_A: case KeyEvent.KEYCODE_DPAD_CENTER: return 0;
            case KeyEvent.KEYCODE_BUTTON_B: return 1;
            case KeyEvent.KEYCODE_BUTTON_X: return 2;
            case KeyEvent.KEYCODE_BUTTON_Y: return 3;
            case KeyEvent.KEYCODE_BUTTON_L1: return 4;
            case KeyEvent.KEYCODE_BUTTON_R1: return 5;
            case KeyEvent.KEYCODE_BUTTON_L2: return 6;
            case KeyEvent.KEYCODE_BUTTON_R2: return 7;
            case KeyEvent.KEYCODE_BUTTON_SELECT: case KeyEvent.KEYCODE_BACK: return 8;
            case KeyEvent.KEYCODE_BUTTON_START: case KeyEvent.KEYCODE_MENU: return 9;
            case KeyEvent.KEYCODE_BUTTON_THUMBL: return 10;
            case KeyEvent.KEYCODE_BUTTON_THUMBR: return 11;
            case KeyEvent.KEYCODE_DPAD_UP: return 12;
            case KeyEvent.KEYCODE_DPAD_DOWN: return 13;
            case KeyEvent.KEYCODE_DPAD_LEFT: return 14;
            case KeyEvent.KEYCODE_DPAD_RIGHT: return 15;
            case KeyEvent.KEYCODE_BUTTON_MODE: return 16;
            default: return -1;
        }
    }
    private static boolean ehControle(InputDevice d) {
        if (d == null) return false;
        int s = d.getSources();
        return (s & InputDevice.SOURCE_GAMEPAD) == InputDevice.SOURCE_GAMEPAD || (s & InputDevice.SOURCE_JOYSTICK) == InputDevice.SOURCE_JOYSTICK;
    }
    private void usar(InputDevice d) {
        if (!tem || d.getId() != pad) { pad = d.getId(); nome = String.format(Locale.US, "%s %04x:%04x", d.getName().replace('|', ' '), d.getVendorId(), d.getProductId()); tem = true; }
    }
    private synchronized void zerar() { for (int i = 0; i < 17; i++) { tecla[i] = false; pulso[i] = false; ana[i] = 0; } for (int i = 0; i < 4; i++) eixo[i] = 0; }

    @Override public boolean dispatchKeyEvent(KeyEvent e) {
        InputDevice d = e.getDevice();
        if (KeyEvent.isGamepadButton(e.getKeyCode()) || ehControle(d)) {
            int b = botao(e.getKeyCode());
            if (b >= 0) { if (d != null) usar(d); synchronized (this) { tecla[b] = e.getAction() == KeyEvent.ACTION_DOWN; if (tecla[b]) pulso[b] = true; } return true; }
        }
        return super.dispatchKeyEvent(e);
    }
    private static float ler(MotionEvent e, InputDevice d, int a) { return d.getMotionRange(a, e.getSource()) != null ? e.getAxisValue(a) : 0; }
    @Override public boolean dispatchGenericMotionEvent(MotionEvent e) {
        InputDevice d = e.getDevice();
        if (d != null && (e.getSource() & InputDevice.SOURCE_CLASS_JOYSTICK) != 0 && e.getAction() == MotionEvent.ACTION_MOVE) {
            usar(d);
            boolean z = d.getMotionRange(MotionEvent.AXIS_Z, e.getSource()) != null && d.getMotionRange(MotionEvent.AXIS_RZ, e.getSource()) != null;
            synchronized (this) {
                eixo[0] = ler(e, d, MotionEvent.AXIS_X); eixo[1] = ler(e, d, MotionEvent.AXIS_Y);
                eixo[2] = ler(e, d, z ? MotionEvent.AXIS_Z : MotionEvent.AXIS_RX); eixo[3] = ler(e, d, z ? MotionEvent.AXIS_RZ : MotionEvent.AXIS_RY);
                ana[6] = Math.max(ler(e, d, MotionEvent.AXIS_LTRIGGER), ler(e, d, MotionEvent.AXIS_BRAKE));
                ana[7] = Math.max(ler(e, d, MotionEvent.AXIS_RTRIGGER), ler(e, d, MotionEvent.AXIS_GAS));
                float hx = ler(e, d, MotionEvent.AXIS_HAT_X), hy = ler(e, d, MotionEvent.AXIS_HAT_Y);
                ana[12] = hy < -.5f ? 1 : 0; ana[13] = hy > .5f ? 1 : 0; ana[14] = hx < -.5f ? 1 : 0; ana[15] = hx > .5f ? 1 : 0;
            }
            return true;
        }
        return super.dispatchGenericMotionEvent(e);
    }

    private class Controle {
        private int n = 0;
        private final StringBuilder sb = new StringBuilder(160);
        /** "nome|eixos|botões", na mesma ordem da Gamepad API. Vazio quando não há controle. */
        @JavascriptInterface public String state() {
            if (!tem) return "";
            if (++n % 90 == 0 && InputDevice.getDevice(pad) == null) { tem = false; zerar(); return ""; } // controle desligado
            synchronized (MainActivity.this) {
                sb.setLength(0); sb.append(nome).append('|');
                for (int i = 0; i < 4; i++) { if (i > 0) sb.append(','); sb.append(Math.round(eixo[i] * 1000) / 1000f); }
                sb.append('|');
                for (int i = 0; i < 17; i++) { if (i > 0) sb.append(','); sb.append(tecla[i] || pulso[i] ? 1f : ana[i]); pulso[i] = false; }
                return sb.toString();
            }
        }
        @SuppressWarnings("deprecation")
        @JavascriptInterface public void vibrate(int ms) { try { Vibrator v = (Vibrator) getSystemService(Context.VIBRATOR_SERVICE); if (v != null) v.vibrate(Math.max(1, Math.min(ms, 400))); } catch (Throwable t) { /* sem motor */ } }
        @SuppressWarnings("deprecation")
        @JavascriptInterface public void rumble(int ms, int forca) { try { InputDevice d = InputDevice.getDevice(pad); if (d != null && d.getVibrator().hasVibrator()) d.getVibrator().vibrate(Math.max(1, Math.min(ms, 600))); } catch (Throwable t) { /* controle sem vibração */ } }
    }

    private class Memoria {
        private SharedPreferences p() { return getSharedPreferences("brumal", Context.MODE_PRIVATE); }
        @JavascriptInterface public String get(String k) { return p().getString(k, ""); }
        @JavascriptInterface public void set(String k, String v) { p().edit().putString(k, v).commit(); }
        @JavascriptInterface public void copy(final String t) { runOnUiThread(new Runnable() { @Override public void run() { ((ClipboardManager) getSystemService(Context.CLIPBOARD_SERVICE)).setPrimaryClip(ClipData.newPlainText("Brumal", t)); } }); }
        @JavascriptInterface public String paste() { try { ClipData c = ((ClipboardManager) getSystemService(Context.CLIPBOARD_SERVICE)).getPrimaryClip(); return c == null ? "" : String.valueOf(c.getItemAt(0).coerceToText(MainActivity.this)); } catch (Throwable t) { return ""; } }
    }
}
