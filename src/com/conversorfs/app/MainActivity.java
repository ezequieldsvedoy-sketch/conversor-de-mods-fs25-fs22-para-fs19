package com.conversorfs.app;

import android.app.Activity;
import android.Manifest;
import android.content.ClipData;
import android.content.ContentValues;
import android.content.pm.PackageManager;
import android.media.MediaScannerConnection;
import android.os.Build;
import android.os.Environment;
import android.content.Intent;
import android.content.SharedPreferences;
import android.database.Cursor;
import android.provider.DocumentsContract;
import android.provider.DocumentsContract.Document;
import java.util.HashMap;
import java.util.Locale;
import android.net.Uri;
import android.os.Bundle;
import android.util.Base64;
import android.webkit.JavascriptInterface;
import android.webkit.ValueCallback;
import android.webkit.WebChromeClient;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import org.json.JSONObject;

/** Abre o conversor (assets/index.html) num WebView, com escolha de arquivos e "salvar como" do Android. */
public class MainActivity extends Activity {
    private static final int REQ_ABRIR = 1, REQ_SALVAR = 2, REQ_PASTA = 3, REQ_PERM = 4;
    static final String PASTA_APP = "Conversor de Mods";   // Download/Conversor de Mods: onde o app grava sozinho
    private String ondeSalvou = "";
    private Uri novo = null;               // arquivo criado agora em Download/Conversor de Mods (apagado se falhar)
    private static final String DIR = Document.MIME_TYPE_DIR;
    private SharedPreferences prefs;
    private String pastaPedida;
    private final HashMap<String, HashMap<String, String[]>> filhos = new HashMap<String, HashMap<String, String[]>>();
    private WebView web;
    private ValueCallback<Uri[]> escolha;
    private File temp;
    private OutputStream tempOut;
    private String nomeSalvar;
    private long gravados;

    @Override
    protected void onCreate(Bundle estado) {
        super.onCreate(estado);
        getWindow().addFlags(android.view.WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON); // a tela não apaga no meio da conversão
        prefs = getSharedPreferences("pastas", MODE_PRIVATE);
        web = new WebView(this);
        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setAllowFileAccess(true);
        s.setAllowContentAccess(true);
        web.setWebViewClient(new WebViewClient() {
            @Override
            public boolean shouldOverrideUrlLoading(WebView v, String url) {
                return !url.startsWith("file:");
            }
        });
        web.setWebChromeClient(new WebChromeClient() {
            @Override
            public boolean onShowFileChooser(WebView v, ValueCallback<Uri[]> cb, FileChooserParams p) {
                if (escolha != null) escolha.onReceiveValue(null);
                escolha = cb;
                Intent i = new Intent(Intent.ACTION_GET_CONTENT);
                i.addCategory(Intent.CATEGORY_OPENABLE);
                i.setType("*/*");
                if (p.getMode() == FileChooserParams.MODE_OPEN_MULTIPLE) i.putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true);
                try {
                    startActivityForResult(Intent.createChooser(i, "Escolha o arquivo"), REQ_ABRIR);
                } catch (Exception e) {
                    escolha = null;
                    cb.onReceiveValue(null);
                    return false;
                }
                return true;
            }
        });
        web.addJavascriptInterface(new Ponte(), "Android");
        setContentView(web);
        web.loadUrl("file:///android_asset/index.html");
    }

    /** Recebe o ZIP convertido da página em pedaços (base64) e grava num arquivo temporário. */
    class Ponte extends Pastas {   // um só objeto "Android" na página: salvar arquivos + pastas data
        @JavascriptInterface
        public void begin(String nome) throws Exception {
            fecharTemp();
            nomeSalvar = nome;
            temp = new File(getCacheDir(), "saida.tmp");
            tempOut = new FileOutputStream(temp);
        }

        @JavascriptInterface
        public void chunk(String b64) throws Exception {
            tempOut.write(Base64.decode(b64, Base64.DEFAULT));
        }

        @JavascriptInterface
        public void finish() throws Exception {
            tempOut.close();
            tempOut = null;
            runOnUiThread(new Runnable() {
                public void run() {
                    Intent i = new Intent(Intent.ACTION_CREATE_DOCUMENT);
                    i.addCategory(Intent.CATEGORY_OPENABLE);
                    i.setType(nomeSalvar.toLowerCase().endsWith(".txt") ? "text/plain" : "application/zip");
                    i.putExtra(Intent.EXTRA_TITLE, nomeSalvar);
                    try {
                        startActivityForResult(i, REQ_SALVAR);
                    } catch (Exception e) {
                        avisar(false);
                    }
                }
            });
        }

        /** Grava direto em Download/Conversor de Mods (sem perguntar). Arquivo com o mesmo nome é substituído. */
        @JavascriptInterface
        public void finishPasta() throws Exception {
            tempOut.close();
            tempOut = null;
            if (Build.VERSION.SDK_INT < 29 && Build.VERSION.SDK_INT >= 23
                    && checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE) != PackageManager.PERMISSION_GRANTED) {
                runOnUiThread(new Runnable() {
                    public void run() {
                        requestPermissions(new String[] { Manifest.permission.WRITE_EXTERNAL_STORAGE }, REQ_PERM);
                    }
                });
                return;                             // grava quando a permissão voltar (onRequestPermissionsResult)
            }
            gravarNaPasta();
        }
    }

    private void gravarNaPasta() {
        new Thread(new Runnable() {
            public void run() {
                boolean ok = false;
                gravados = 0;
                ondeSalvou = "";
                File arq = null;
                try {
                    String tipo = nomeSalvar.toLowerCase(Locale.ROOT).endsWith(".txt") ? "text/plain" : "application/zip";
                    OutputStream out;
                    Uri uri = null;
                    novo = null;
                    if (Build.VERSION.SDK_INT >= 29) {    // Android 10+: MediaStore, sem permissão
                        Uri dl = Uri.parse("content://media/external/downloads");
                        String rel = Environment.DIRECTORY_DOWNLOADS + "/" + PASTA_APP + "/";
                        Cursor c = getContentResolver().query(dl, new String[] { "_id" }, "relative_path=? AND _display_name=?", new String[] { rel, nomeSalvar }, null);
                        if (c != null && c.moveToFirst()) uri = Uri.withAppendedPath(dl, String.valueOf(c.getLong(0)));
                        if (c != null) c.close();
                        if (uri == null) {
                            ContentValues v = new ContentValues();
                            v.put("_display_name", nomeSalvar);
                            v.put("mime_type", tipo);
                            v.put("relative_path", rel);
                            uri = getContentResolver().insert(dl, v);
                            novo = uri;
                        }
                        out = getContentResolver().openOutputStream(uri, "wt");
                    } else {                              // Android 5 a 9: arquivo direto na pasta Download
                        File dir = new File(Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS), PASTA_APP);
                        dir.mkdirs();
                        arq = new File(dir, nomeSalvar);
                        out = new FileOutputStream(arq, false);
                    }
                    InputStream in = new FileInputStream(temp);
                    byte[] buf = new byte[1 << 16];
                    int n;
                    while ((n = in.read(buf)) > 0) {
                        out.write(buf, 0, n);
                        gravados += n;
                    }
                    out.close();
                    in.close();
                    ok = gravados == temp.length();   // confere que o arquivo inteiro foi gravado
                    String nomeFinal = nomeSalvar;
                    if (uri != null) {                // o Android pode ter renomeado (ex.: "nome (1).zip")
                        Cursor c = getContentResolver().query(uri, new String[] { "_display_name" }, null, null, null);
                        if (c != null && c.moveToFirst()) nomeFinal = c.getString(0);
                        if (c != null) c.close();
                    }
                    if (arq != null) MediaScannerConnection.scanFile(MainActivity.this, new String[] { arq.getAbsolutePath() }, null, null);
                    ondeSalvou = Environment.DIRECTORY_DOWNLOADS + "/" + PASTA_APP + "/" + nomeFinal;
                } catch (Exception e) {
                    ok = false;
                }
                if (!ok && novo != null) {            // não deixa arquivo vazio/pela metade na pasta
                    try { getContentResolver().delete(novo, null, null); } catch (Exception e) { }
                }
                if (!ok && arq != null) arq.delete();
                temp.delete();
                avisar(ok);
            }
        }).start();
    }

    @Override
    public void onRequestPermissionsResult(int req, String[] perms, int[] res) {
        if (req != REQ_PERM) return;
        if (res.length > 0 && res[0] == PackageManager.PERMISSION_GRANTED) gravarNaPasta();
        else {
            temp.delete();
            avisar(false);
        }
    }

    /** Pastas "data" dos jogos (FS25, FS22, FS19), escolhidas uma vez e lembradas. */
    class Pastas {
        @JavascriptInterface
        public void pickData(final String key) {
            pastaPedida = key;
            runOnUiThread(new Runnable() {
                public void run() {
                    Intent i = new Intent(Intent.ACTION_OPEN_DOCUMENT_TREE);
                    i.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION | Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION);
                    try {
                        startActivityForResult(i, REQ_PASTA);
                    } catch (Exception e) {
                    }
                }
            });
        }

        @JavascriptInterface
        public String dataName(String key) {
            Uri t = arvore(key);
            if (t == null) return "";
            String id = DocumentsContract.getTreeDocumentId(t);
            return id.startsWith("primary:") ? "/storage/emulated/0/" + id.substring(8) : id;
        }

        @JavascriptInterface
        public void clearData(String key) {
            Uri t = arvore(key);
            if (t != null) {
                try {
                    getContentResolver().releasePersistableUriPermission(t, Intent.FLAG_GRANT_READ_URI_PERMISSION);
                } catch (Exception e) {
                }
            }
            prefs.edit().remove(key).apply();
            limparCache();
        }

        /** Tamanho do arquivo (caminho dentro da pasta data), -1 se não existe, -2 se for pasta. */
        @JavascriptInterface
        public long dataSize(String key, String caminho) {
            String[] r = achar(key, caminho);
            if (r == null) return -1;
            if (DIR.equals(r[1])) return -2;
            long n = Long.parseLong(r[3]);
            if (n > 0) return n;
            try {                                   // alguns provedores não informam o tamanho
                InputStream in = abrir(key, r[0]);
                byte[] b = new byte[1 << 16];
                long t = 0;
                int k;
                while ((k = in.read(b)) > 0) t += k;
                in.close();
                return t;
            } catch (Exception e) {
                return -1;
            }
        }

        @JavascriptInterface
        public String dataRead(String key, String caminho, long inicio, int tamanho) {
            String[] r = achar(key, caminho);
            if (r == null) return "";
            try {
                InputStream in = abrir(key, r[0]);
                long pulou = 0;
                while (pulou < inicio) {
                    long n = in.skip(inicio - pulou);
                    if (n <= 0) break;
                    pulou += n;
                }
                byte[] b = new byte[tamanho];
                int lidos = 0, n;
                while (lidos < tamanho && (n = in.read(b, lidos, tamanho - lidos)) > 0) lidos += n;
                in.close();
                return Base64.encodeToString(b, 0, lidos, Base64.NO_WRAP);
            } catch (Exception e) {
                return "";
            }
        }

        /** Lista os arquivos de uma pasta (e subpastas), um caminho relativo por linha. */
        @JavascriptInterface
        public String dataList(String key, String pasta) {
            String[] r = achar(key, pasta);
            if (r == null || !DIR.equals(r[1])) return "";
            StringBuilder sb = new StringBuilder();
            listar(arvore(key), r[0], "", sb, 0);
            return sb.toString();
        }
    }

    private Uri arvore(String key) {
        String s = prefs.getString(key, null);
        return s == null ? null : Uri.parse(s);
    }

    private InputStream abrir(String key, String docId) throws Exception {
        return getContentResolver().openInputStream(DocumentsContract.buildDocumentUriUsingTree(arvore(key), docId));
    }

    private synchronized void limparCache() {
        filhos.clear();
    }

    private synchronized HashMap<String, String[]> lista(Uri t, String docId) {
        String ck = t + "|" + docId;
        HashMap<String, String[]> m = filhos.get(ck);
        if (m != null) return m;
        m = new HashMap<String, String[]>();
        Cursor c = null;
        try {
            c = getContentResolver().query(DocumentsContract.buildChildDocumentsUriUsingTree(t, docId),
                    new String[] { Document.COLUMN_DOCUMENT_ID, Document.COLUMN_DISPLAY_NAME, Document.COLUMN_MIME_TYPE, Document.COLUMN_SIZE },
                    null, null, null);
            while (c != null && c.moveToNext()) {
                String nome = c.getString(1);
                m.put(nome.toLowerCase(Locale.ROOT), new String[] { c.getString(0), c.getString(2), nome, String.valueOf(c.isNull(3) ? 0 : c.getLong(3)) });
            }
        } catch (Exception e) {
        } finally {
            if (c != null) c.close();
        }
        filhos.put(ck, m);
        return m;
    }

    private String[] andar(Uri t, String id, String caminho) {
        String[] cur = new String[] { id, DIR, "", "0" };
        for (String s : caminho.replace('\\', '/').split("/")) {
            if (s.length() == 0 || s.equals(".")) continue;
            if (!DIR.equals(cur[1])) return null;
            cur = lista(t, cur[0]).get(s.toLowerCase(Locale.ROOT));
            if (cur == null) return null;
        }
        return cur;
    }

    /** Acha o caminho dentro da pasta escolhida; se escolheram a pasta de cima, procura dentro de "data". */
    private String[] achar(String key, String caminho) {
        Uri t = arvore(key);
        if (t == null) return null;
        try {
            String raiz = DocumentsContract.getTreeDocumentId(t);
            String[] r = andar(t, raiz, caminho);
            if (r == null) {
                String[] d = lista(t, raiz).get("data");
                if (d != null && DIR.equals(d[1])) r = andar(t, d[0], caminho);
            }
            return r;
        } catch (Exception e) {
            return null;
        }
    }

    private void listar(Uri t, String id, String pre, StringBuilder sb, int nivel) {
        if (nivel > 12 || sb.length() > 4000000) return;
        for (String[] f : lista(t, id).values()) {
            if (DIR.equals(f[1])) listar(t, f[0], pre + f[2] + "/", sb, nivel + 1);
            else sb.append(pre).append(f[2]).append('\n');
        }
    }

    @Override
    protected void onActivityResult(int req, int res, Intent data) {
        if (req == REQ_PASTA) {
            if (res == RESULT_OK && data != null && data.getData() != null) {
                Uri u = data.getData();
                try {
                    getContentResolver().takePersistableUriPermission(u, Intent.FLAG_GRANT_READ_URI_PERMISSION);
                } catch (Exception e) {
                }
                prefs.edit().putString(pastaPedida, u.toString()).apply();
                limparCache();
            }
            web.evaluateJavascript("window.androidDataPicked&&androidDataPicked(" + JSONObject.quote(pastaPedida) + ")", null);
            return;
        }
        if (req == REQ_ABRIR) {
            Uri[] r = null;
            if (res == RESULT_OK && data != null) {
                ClipData c = data.getClipData();
                if (c != null) {
                    r = new Uri[c.getItemCount()];
                    for (int k = 0; k < r.length; k++) r[k] = c.getItemAt(k).getUri();
                } else if (data.getData() != null) {
                    r = new Uri[] { data.getData() };
                }
            }
            if (escolha != null) escolha.onReceiveValue(r);
            escolha = null;
        } else if (req == REQ_SALVAR) {
            if (res != RESULT_OK || data == null || data.getData() == null) {
                avisar(false);
                return;
            }
            final Uri destino = data.getData();
            ondeSalvou = "";
            new Thread(new Runnable() {
                public void run() {
                    boolean ok = false;
                    gravados = 0;
                    try {
                        InputStream in = new FileInputStream(temp);
                        OutputStream out = getContentResolver().openOutputStream(destino);
                        byte[] buf = new byte[1 << 16];
                        int n;
                        while ((n = in.read(buf)) > 0) {
                            out.write(buf, 0, n);
                            gravados += n;
                        }
                        out.close();
                        in.close();
                        ok = gravados == temp.length();   // confere que o arquivo inteiro foi gravado
                    } catch (Exception e) {
                        ok = false;
                    }
                    temp.delete();
                    avisar(ok);
                }
            }).start();
        } else {
            super.onActivityResult(req, res, data);
        }
    }

    private void avisar(final boolean ok) {
        runOnUiThread(new Runnable() {
            public void run() {
                web.evaluateJavascript("window.androidSaved&&androidSaved(" + ok + "," + JSONObject.quote(nomeSalvar) + "," + gravados + "," + JSONObject.quote(ondeSalvou) + ")", null);
            }
        });
    }

    private void fecharTemp() {
        try {
            if (tempOut != null) tempOut.close();
        } catch (Exception e) {
        }
        tempOut = null;
    }

    @Override
    public void onBackPressed() {
        if (web.canGoBack()) web.goBack();
        else super.onBackPressed();
    }
}
