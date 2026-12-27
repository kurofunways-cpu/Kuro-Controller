package com.kurofunways.brumal;

import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageInstaller;
import android.os.Build;
import android.webkit.JavascriptInterface;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.security.MessageDigest;

/** Baixa a versão nova do jogo, confere e entrega ao instalador do Android, que sempre pede a confirmação da pessoa. */
public class Atualizador {
    /** Só aceita o APK publicado no repositório do jogo. */
    static final String BASE = "https://raw.githubusercontent.com/kurofunways-cpu/Kuro-Controller/";
    private static volatile String estado = "";
    private static volatile int feito = 0;
    private static volatile boolean ocupado = false;
    private final Context c;
    Atualizador(Context c) { this.c = c.getApplicationContext(); }

    @JavascriptInterface public int codigo() { try { return c.getPackageManager().getPackageInfo(c.getPackageName(), 0).versionCode; } catch (Exception e) { return 0; } }
    /** "baixando", "conferindo", "instalando", "pedido" ou "erro: motivo" */
    @JavascriptInterface public String estado() { return estado; }
    @JavascriptInterface public int progresso() { return feito; }

    @JavascriptInterface public void baixar(final String endereco, final String sha256, final int tamanho) {
        if (ocupado) return;
        if (endereco == null || !endereco.startsWith(BASE) || endereco.contains("..") || !endereco.endsWith(".apk") || sha256 == null || sha256.length() != 64) { estado = "erro: endereço inválido"; return; }
        ocupado = true; feito = 0; estado = "baixando";
        new Thread(new Runnable() { @Override public void run() {
            File f = new File(c.getCacheDir(), "atualizacao.apk"); HttpURLConnection h = null;
            try {
                h = (HttpURLConnection) new URL(endereco).openConnection(); h.setConnectTimeout(15000); h.setReadTimeout(20000);
                if (h.getResponseCode() != 200) throw new Exception("o servidor respondeu " + h.getResponseCode());
                MessageDigest d = MessageDigest.getInstance("SHA-256"); InputStream in = h.getInputStream(); OutputStream out = new FileOutputStream(f); byte[] b = new byte[32768]; int n; long t = 0;
                try { while ((n = in.read(b)) > 0) { out.write(b, 0, n); d.update(b, 0, n); t += n; if (t > 120000000L) throw new Exception("arquivo grande demais"); feito = (int) Math.min(99, t * 100 / Math.max(1, tamanho)); } } finally { out.close(); in.close(); }
                estado = "conferindo"; StringBuilder s = new StringBuilder(); for (byte x : d.digest()) s.append(String.format("%02x", x)); if (!s.toString().equalsIgnoreCase(sha256)) throw new Exception("o arquivo veio incompleto");
                feito = 100; instalar(f);
            } catch (Exception e) { estado = "erro: " + (e.getMessage() == null ? "sem internet" : e instanceof java.net.UnknownHostException ? "sem internet" : e.getMessage()); f.delete(); }
            finally { if (h != null) h.disconnect(); ocupado = false; }
        } }).start();
    }
    private void instalar(File f) throws Exception {
        estado = "instalando"; PackageInstaller pi = c.getPackageManager().getPackageInstaller();
        PackageInstaller.SessionParams p = new PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL); p.setAppPackageName(c.getPackageName()); p.setSize(f.length());
        int id = pi.createSession(p); PackageInstaller.Session s = pi.openSession(id);
        try {
            OutputStream out = s.openWrite("brumal", 0, f.length()); InputStream in = new FileInputStream(f); byte[] b = new byte[32768]; int n; try { while ((n = in.read(b)) > 0) out.write(b, 0, n); s.fsync(out); } finally { in.close(); out.close(); }
            int m = PendingIntent.FLAG_UPDATE_CURRENT | (Build.VERSION.SDK_INT >= 31 ? 0x02000000 : 0); // o sistema completa este aviso com o resultado
            s.commit(PendingIntent.getBroadcast(c, id, new Intent(c, Aviso.class), m).getIntentSender());
        } finally { s.close(); }
    }
    /** Resposta do instalador: abre a tela de confirmação do Android ou guarda o motivo da falha. */
    public static class Aviso extends BroadcastReceiver {
        @Override public void onReceive(Context c, Intent i) {
            int r = i.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE);
            if (r == PackageInstaller.STATUS_PENDING_USER_ACTION) { estado = "pedido"; Intent q = i.getParcelableExtra(Intent.EXTRA_INTENT); if (q != null) { q.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK); c.startActivity(q); } }
            else if (r == PackageInstaller.STATUS_SUCCESS) estado = "pronto";
            else if (r == PackageInstaller.STATUS_FAILURE_ABORTED) estado = "erro: instalação cancelada";
            else estado = "erro: " + i.getStringExtra(PackageInstaller.EXTRA_STATUS_MESSAGE);
        }
    }
}
