import com.conversorfs.app.WheelEditor;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.List;

/** Roda o trecho de uso do WheelEditor nos XML de verdade e confere o resultado. */
public class TesteWheelEditor {
    static int falhas = 0;
    static void ok(String nome, boolean cond) { System.out.println((cond ? "ok      " : "FALHOU  ") + nome); if (!cond) falhas++; }
    static String ler(String p) throws Exception { return new String(Files.readAllBytes(Paths.get(p)), StandardCharsets.UTF_8); }

    public static void main(String[] a) throws Exception {
        String d = a[0];
        for (String arq : new String[] { "JohnDeere7515.xml", "jd_FS19.xml" }) {
            String original = ler(d + "/" + arq), xml = original;
            // ---- o trecho de uso, igual ao que foi pedido ----
            List<WheelEditor.Item> itens = WheelEditor.parse(xml);
            List<WheelEditor.Item> esq = WheelEditor.leftDualsWithPositiveOffset(itens);
            xml = WheelEditor.flipOffsets(xml, itens, esq);
            String f = WheelEditor.fixXmlDeclaration(xml);
            if (f != null) xml = f;
            // ------------------------------------------------
            System.out.println("== " + arq + ": " + itens.size() + " rodas de duplagem, " + esq.size() + " na esquerda com offset positivo");
            for (int i = 0; i < Math.min(4, itens.size()); i++) System.out.println("   " + itens.get(i));
            List<WheelEditor.Item> depois = WheelEditor.parse(xml);
            boolean viraram = depois.size() == itens.size();
            for (int i = 0; viraram && i < itens.size(); i++) {
                WheelEditor.Item x = itens.get(i), y = depois.get(i);
                boolean devia = esq.contains(x);
                viraram = devia ? (y.offset == -x.offset) : (x.offsetText == null ? y.offsetText == null : x.offsetText.equals(y.offsetText));
            }
            ok(arq + ": só as da esquerda com offset positivo trocaram de sinal", viraram);
            ok(arq + ": nenhuma da esquerda ficou positiva", WheelEditor.leftDualsWithPositiveOffset(depois).isEmpty());
            String volta = WheelEditor.flipOffsets(xml, depois, esq.isEmpty() ? esq : pegar(depois, esq));
            ok(arq + ": trocar de novo volta ao original (fora a declaração)", volta.equals(f != null ? WheelEditor.fixXmlDeclaration(original) == null ? original : WheelEditor.fixXmlDeclaration(original) : original));
            ok(arq + ": tamanho muda só pelos sinais", xml.length() - original.length() == esq.size() - 0 || f != null);
        }
        String tras = ler(d + "/wheelsa/Traseira.xml");
        String ft = WheelEditor.fixXmlDeclaration(tras);
        ok("Traseira.xml: version=\"0.9\" vira 1.0", ft != null && ft.contains("<?xml version=\"1.0\" encoding=\"utf-8\" standalone=\"no\" ?>") && ft.length() == tras.length());
        ok("Traseira.xml: consertar de novo não muda nada (null)", WheelEditor.fixXmlDeclaration(ft) == null);
        ok("XML certo devolve null", WheelEditor.fixXmlDeclaration(ler(d + "/wheelsa/Dianteira.xml")) == null);
        ok("espaço antes da declaração é tirado", "<?xml version=\"1.0\"?>\n<a/>".equals(WheelEditor.fixXmlDeclaration("\n  <?xml version=\"1.0\"?>\n<a/>")));
        ok("declaração repetida é tirada", "<?xml version=\"1.0\"?>\n<a/>".equals(WheelEditor.fixXmlDeclaration("<?xml version=\"1.0\"?>\n<?xml version=\"1.0\"?>\n<a/>")));
        ok("BOM é mantido", "﻿<?xml version=\"1.0\"?><a/>".equals(WheelEditor.fixXmlDeclaration("﻿<?xml version=\"0.9\"?><a/>")));
        String c = "<wheels><wheel isLeft=\"true\" filename=\"a.xml\"><!-- <additionalWheel filename=\"x\" offset=\"1\"/> --><additionalWheel filename=\"b.xml\" offset=\" 0.3 \"/></wheel>"
                 + "<wheel isLeft=\"false\"><additionalWheel filename=\"b.xml\" offset=\"0.3\"/></wheel><wheel isLeft=\"true\"><additionalWheel isLeft=\"false\" offset=\"0.2\"/></wheel></wheels>";
        List<WheelEditor.Item> it = WheelEditor.parse(c);
        ok("comentário é ignorado (3 rodas)", it.size() == 3);
        ok("isLeft do próprio additionalWheel vale", !it.get(2).isLeft);
        ok("espaços dentro do offset ficam", WheelEditor.flipOffsets(c, it, WheelEditor.leftDualsWithPositiveOffset(it)).contains("offset=\" -0.3 \""));
        System.out.println(falhas == 0 ? "\nTUDO OK" : "\n" + falhas + " FALHARAM");
        System.exit(falhas);
    }
    static List<WheelEditor.Item> pegar(List<WheelEditor.Item> todos, List<WheelEditor.Item> modelo) {
        List<WheelEditor.Item> r = new java.util.ArrayList<WheelEditor.Item>();
        for (WheelEditor.Item m : modelo) r.add(todos.get(m.index));
        return r;
    }
}
