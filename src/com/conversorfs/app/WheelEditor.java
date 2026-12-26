package com.conversorfs.app;

import java.util.ArrayList;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Editor das rodas de duplagem (additionalWheel) no XML de um veículo do FS19/FS22.
 *
 * Uso:
 *   List<WheelEditor.Item> itens = WheelEditor.parse(xml);
 *   xml = WheelEditor.flipOffsets(xml, itens, WheelEditor.leftDualsWithPositiveOffset(itens));
 *   String f = WheelEditor.fixXmlDeclaration(xml);
 *   if (f != null) xml = f;
 *
 * Só troca o texto que precisa (o valor do offset e a declaração do XML); o resto do arquivo
 * fica igual, inclusive espaços, comentários e quebras de linha.
 * Sem lambdas nem streams, para compilar também com ferramentas antigas do Android (Java 8 / dx).
 */
public final class WheelEditor {

    private WheelEditor() {
    }

    /** Uma roda de duplagem: um <additionalWheel> dentro de um <wheel>. */
    public static final class Item {
        /** Ordem no XML, começando em 0. */
        public final int index;
        /** name da <wheelConfiguration> onde está (ou "" se não tiver). */
        public final String config;
        /** isLeft da roda: o do próprio additionalWheel, se tiver; senão o do <wheel> pai. */
        public final boolean isLeft;
        /** filename do <wheel> pai. */
        public final String wheelFile;
        /** filename do additionalWheel. */
        public final String filename;
        /** Texto do offset como está no XML (ex.: "0.45"), ou null se não tiver offset. */
        public final String offsetText;
        /** Valor do offset, ou null se não tiver ou não for número. */
        public final Double offset;
        /** Posição da tag <additionalWheel ...> no XML. */
        public final int tagStart, tagEnd;
        /** Posição do valor do offset (dentro das aspas) no XML; -1 se não tiver offset. */
        public final int offsetStart, offsetEnd;

        Item(int index, String config, boolean isLeft, String wheelFile, String filename, String offsetText,
             Double offset, int tagStart, int tagEnd, int offsetStart, int offsetEnd) {
            this.index = index;
            this.config = config;
            this.isLeft = isLeft;
            this.wheelFile = wheelFile;
            this.filename = filename;
            this.offsetText = offsetText;
            this.offset = offset;
            this.tagStart = tagStart;
            this.tagEnd = tagEnd;
            this.offsetStart = offsetStart;
            this.offsetEnd = offsetEnd;
        }

        @Override
        public String toString() {
            return "[" + index + "] " + (config.length() > 0 ? config + " | " : "") + (isLeft ? "esquerda" : "direita")
                    + " | " + filename + " | offset=" + (offsetText == null ? "(sem)" : offsetText);
        }
    }

    // atributos de uma tag, aceitando ">" dentro das aspas (ex.: node="0>0|1")
    private static final String ATT = "(?:\\s+[^\\s=/>]+\\s*=\\s*\"[^\"]*\")*";
    private static final Pattern TAG = Pattern.compile(
            "<(/?)(wheelConfiguration|wheel|additionalWheel)(" + ATT + ")\\s*(/?)>");
    private static final Pattern COMENTARIO = Pattern.compile("<!--[\\s\\S]*?-->");

    /** Lê todas as rodas de duplagem do XML, na ordem em que aparecem. Ignora o que está em comentário. */
    public static List<Item> parse(String xml) {
        List<Item> itens = new ArrayList<Item>();
        if (xml == null) return itens;
        List<int[]> comentarios = new ArrayList<int[]>();
        Matcher c = COMENTARIO.matcher(xml);
        while (c.find()) comentarios.add(new int[] { c.start(), c.end() });

        String config = "";
        List<String[]> pilha = new ArrayList<String[]>(); // rodas abertas: {isLeft, filename}
        Matcher m = TAG.matcher(xml);
        while (m.find()) {
            if (dentro(comentarios, m.start())) continue;
            boolean fecha = m.group(1).length() > 0, sozinha = m.group(4).length() > 0;
            String nome = m.group(2), attrs = m.group(3);
            if (nome.equals("wheelConfiguration")) {
                if (!fecha) config = valor(attrs, "name", "");
                else config = "";
            } else if (nome.equals("wheel")) {
                if (fecha) {
                    if (!pilha.isEmpty()) pilha.remove(pilha.size() - 1);
                } else if (!sozinha) {
                    pilha.add(new String[] { valor(attrs, "isLeft", "false"), valor(attrs, "filename", "") });
                }
            } else if (!fecha) { // additionalWheel
                String[] pai = pilha.isEmpty() ? new String[] { "false", "" } : pilha.get(pilha.size() - 1);
                boolean isLeft = Boolean.parseBoolean(valor(attrs, "isLeft", pai[0]).trim());
                int[] pos = posicaoValor(attrs, "offset");
                String offTxt = null;
                Double off = null;
                int oS = -1, oE = -1;
                if (pos != null) {
                    int base = m.start(3);
                    oS = base + pos[0];
                    oE = base + pos[1];
                    offTxt = xml.substring(oS, oE);
                    try {
                        off = Double.valueOf(offTxt.trim());
                    } catch (NumberFormatException e) {
                        off = null;
                    }
                }
                itens.add(new Item(itens.size(), config, isLeft, pai[1], valor(attrs, "filename", ""), offTxt, off,
                        m.start(), m.end(), oS, oE));
            }
        }
        return itens;
    }

    /** As rodas de duplagem do lado esquerdo com offset maior que zero. */
    public static List<Item> leftDualsWithPositiveOffset(List<Item> itens) {
        List<Item> r = new ArrayList<Item>();
        for (Item i : itens) {
            if (i.isLeft && i.offset != null && i.offset.doubleValue() > 0) r.add(i);
        }
        return r;
    }

    /**
     * Troca o sinal do offset das rodas escolhidas (0.45 vira -0.45 e -0.45 vira 0.45). Offset zero fica igual.
     * "itens" tem que ser o resultado de parse() deste mesmo XML; "escolhidas" é uma parte dele.
     */
    public static String flipOffsets(String xml, List<Item> itens, List<Item> escolhidas) {
        if (xml == null || escolhidas == null || escolhidas.isEmpty()) return xml;
        List<Item> lista = new ArrayList<Item>();
        for (Item e : escolhidas) {
            if (!itens.contains(e)) throw new IllegalArgumentException("item que não veio do parse() deste XML: " + e);
            if (e.offsetStart < 0 || e.offset == null || e.offset.doubleValue() == 0) continue;
            if (e.offsetEnd > xml.length() || !xml.substring(e.offsetStart, e.offsetEnd).equals(e.offsetText))
                throw new IllegalStateException("o XML mudou depois do parse(): chame parse() de novo");
            lista.add(e);
        }
        // de trás para frente, para as posições continuarem valendo
        for (int a = 0; a < lista.size(); a++)
            for (int b = a + 1; b < lista.size(); b++)
                if (lista.get(b).offsetStart > lista.get(a).offsetStart) {
                    Item t = lista.get(a);
                    lista.set(a, lista.get(b));
                    lista.set(b, t);
                }
        StringBuilder sb = new StringBuilder(xml);
        for (Item e : lista) {
            String t = e.offsetText, s = t.trim();
            int ini = t.indexOf(s);
            String novo = s.startsWith("-") ? s.substring(1) : (s.startsWith("+") ? "-" + s.substring(1) : "-" + s);
            sb.replace(e.offsetStart + ini, e.offsetStart + ini + s.length(), novo);
        }
        return sb.toString();
    }

    /**
     * Conserta a declaração <?xml ...?> do começo do arquivo. Devolve o XML consertado, ou null se já estava certo.
     * - versão inválida (ex.: version="0.9") vira version="1.0";
     * - espaço ou linha em branco antes da declaração é tirado (ela tem que ser a primeira coisa do arquivo);
     * - declarações repetidas depois da primeira são tiradas.
     */
    public static String fixXmlDeclaration(String xml) {
        if (xml == null) return null;
        String bom = xml.startsWith("\uFEFF") ? "\uFEFF" : "";
        String resto = xml.substring(bom.length());
        int i = 0;
        while (i < resto.length() && Character.isWhitespace(resto.charAt(i))) i++;
        if (!resto.startsWith("<?xml", i)) return null; // sem declaração: o XML é válido assim
        int fim = resto.indexOf("?>", i);
        if (fim < 0) return null;
        String decl = resto.substring(i, fim + 2), depois = resto.substring(fim + 2);

        Matcher v = Pattern.compile("(\\sversion\\s*=\\s*)([\"'])([^\"']*)\\2").matcher(decl);
        String novaDecl = decl;
        if (v.find()) {
            String ver = v.group(3).trim();
            if (!ver.equals("1.0") && !ver.equals("1.1"))
                novaDecl = decl.substring(0, v.start()) + v.group(1) + v.group(2) + "1.0" + v.group(2) + decl.substring(v.end());
        } else {
            novaDecl = "<?xml version=\"1.0\"" + decl.substring(5); // a versão é obrigatória
        }
        String novoDepois = depois.replaceAll("<\\?xml\\b[^?]*\\?>[ \\t]*\\r?\\n?", "");

        String novo = bom + novaDecl + novoDepois;
        return novo.equals(xml) ? null : novo;
    }

    private static boolean dentro(List<int[]> faixas, int pos) {
        for (int[] f : faixas) if (pos >= f[0] && pos < f[1]) return true;
        return false;
    }

    private static String valor(String attrs, String nome, String padrao) {
        Matcher m = Pattern.compile("\\s" + Pattern.quote(nome) + "\\s*=\\s*\"([^\"]*)\"").matcher(attrs);
        return m.find() ? m.group(1) : padrao;
    }

    /** Posição (início, fim) do valor do atributo dentro de attrs, sem as aspas; null se não tiver. */
    private static int[] posicaoValor(String attrs, String nome) {
        Matcher m = Pattern.compile("\\s" + Pattern.quote(nome) + "\\s*=\\s*\"([^\"]*)\"").matcher(attrs);
        return m.find() ? new int[] { m.start(1), m.end(1) } : null;
    }
}
