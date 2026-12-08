# Giquira Group — site

Site estático (HTML, CSS e JavaScript sem dependências), alojado no GitHub Pages.

- Páginas: `index.html`, `procurement.html`, `produtos.html`, `sobre.html`, `contactos.html`, `404.html`
- Estilos e animações: `assets/site.css` · comportamento: `assets/site.js`
- Tipos de letra (no próprio site): Schibsted Grotesk (títulos) e Instrument Sans (texto) — licença SIL OFL em `assets/fonts/`
- Fotografias e vídeos: `media/`

## Como editar

As páginas são geradas por `tools/build_site.py`. Editar o texto lá e correr:

    python3 tools/build_site.py

No topo desse ficheiro está a **CONFIGURAÇÃO**: domínio, logótipo, parceiros e produtos.

## Ligar o domínio

1. Em `tools/build_site.py`: `SITE_URL = "https://www.o-dominio"` e `BASE_PATH = "/"`.
2. Correr `python3 tools/build_site.py` (cria `CNAME`, `sitemap.xml` e os links canónicos) e publicar.
3. GitHub → Settings → Pages → Custom domain: o mesmo domínio; depois ativar **Enforce HTTPS**.
4. No DNS do domínio (sem mexer nos registos MX/SPF/DKIM do email):
   - `www` → CNAME → `alcapone69-al.github.io`
   - domínio raiz → registos A → 185.199.108.153, 185.199.109.153, 185.199.110.153, 185.199.111.153

## Logótipo oficial

Ficheiros em `media/brand/` (gerados a partir do logótipo oficial):
- `giquira-logo-horizontal.webp/.png` — símbolo + nome, para fundo claro (cabeçalho)
- `giquira-logo-horizontal-branco.webp/.png` — para fundo escuro (rodapé e transição entre páginas)
- `giquira-simbolo.webp/.png` — só o símbolo · `giquira-nome-escuro.png` / `giquira-nome-branco.png` — só o nome
- `favicon.png`, `apple-touch-icon.png`, `media/brand/icon-192.png` — ícones · `media/og-giquira.jpg` — pré-visualização nas redes
Configuração em `BRAND` (tools/build_site.py). Se chegar uma versão vetorial (SVG), basta substituir os caminhos.

## Parceiros

Logótipos em `media/logos/`, configurados em `PARTNERS`.

## Produtos da loja (carrossel)

O carrossel da página Produtos mostra as 7 categorias (`PLINES`). Ao clicar numa, abre por baixo a lista dessa categoria
e a página desce até ela (também abre por link direto, ex.: `produtos.html#telemoveis`).
Acrescentar itens a `PRODUCTS` com nome, fotografia, preço opcional e `category` igual ao nome da categoria
(ex.: "Telemóveis"). Categoria sem produtos mostra um botão para perguntar pelo WhatsApp.

## Faturação (`/faturacao/`)

Sistema interno de cotações, faturas proforma e pagamentos das empresas do grupo.
Não emite faturas fiscais: essas saem do programa certificado pela AT.

- Página: `faturacao/index.html` · ligação à base de dados: `faturacao/config.js`
- Base de dados (Supabase): `faturacao/supabase.sql` (tabelas e regras de acesso) e `faturacao/catalogo.sql` (produtos iniciais)
- Sem `config.js` preenchido, funciona em modo de demonstração (dados só no aparelho)
- Bibliotecas em `faturacao/vendor/`: supabase-js 2.120.0, jsPDF 2.5.1 + jspdf-autotable 3.8.4 (PDF com texto vetorial), SheetJS xlsx 0.18.5 (importar Excel/CSV) — licenças MIT/Apache-2.0
- O catálogo aprende com cada cotação e proforma: produtos novos entram em "Das cotações" e cada produto guarda os últimos 12 preços cotados
