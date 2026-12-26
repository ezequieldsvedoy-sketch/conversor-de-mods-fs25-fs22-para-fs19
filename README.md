# Conversor de Mods FS25 / FS22 para FS19

Converte mods do Farming Simulator: **FS25 → FS22**, **FS22 → FS19** e **FS25 → FS19**.
O destino FS19 serve também para o FS20 mobile (configuração BH DROID), que lê mods no formato do FS19.

O conversor inteiro é um único arquivo HTML (`Conversor_FS25_FS22_e_FS19.html`): abre em qualquer navegador.
O aplicativo Android ("Conversor de Mods") só mostra esse HTML num WebView e cuida de abrir e salvar os arquivos.
Os mods convertidos ficam em `Download/Conversor de Mods/`.

Detalhes de cada correção estão no [LEIA-ME.txt](LEIA-ME.txt).

## Pastas

| Caminho | O que é |
|---|---|
| `Conversor_FS25_FS22_e_FS19.html` | o conversor (todo o código da conversão) |
| `src/`, `AndroidManifest.xml`, `res/` | o aplicativo Android |
| `lua/` | scripts Lua que o conversor põe no mod (`scripts/`) |
| `ferramentas/` | scripts Python de apoio |
| `testes/` | testes automáticos (`sh testar.sh`) |
| `build.sh` | monta o APK |

## Montar o APK

Precisa de Linux com `aapt`, `javac`, `dalvik-exchange`, `zipalign`, `apksigner` e o `android.jar` da API 23.

```sh
sh build.sh   # gera ConversorFS.apk
```

O APK é assinado com `chave.jks`. A senha vem do arquivo `chave.senha` ou da variável `SENHA_CHAVE`.
A chave e a senha **não ficam no repositório**: guarde as suas. Sem a mesma chave, um APK novo não
instala por cima do antigo.

## Testes

```sh
cd testes && sh testar.sh
```

Alguns testes usam arquivos de mods de terceiros em `testes/dados/`, que **não estão no repositório**
(são só para testes locais). Sem eles, esses testes falham ou são pulados. As saídas geradas vão para `testes/t/`.
