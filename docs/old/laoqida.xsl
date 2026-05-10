<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:tei="http://www.tei-c.org/ns/1.0"
                exclude-result-prefixes="tei">

  <xsl:output method="html"
              encoding="UTF-8"
              indent="yes"
              doctype-system="about:legacy-compat"/>

  <!-- ============================================================== -->
  <!-- Document root                                                  -->
  <!-- ============================================================== -->
  <xsl:template match="/tei:TEI">
    <html lang="ja">
      <head>
        <meta charset="UTF-8"/>
        <meta name="viewport" content="width=device-width, initial-scale=1"/>
        <title>
          <xsl:value-of select="tei:teiHeader/tei:fileDesc/tei:titleStmt/tei:title[@xml:lang='ja']"/>
        </title>
        <style>
          :root {
            --bg: #fdfaf3;
            --fg: #2b2b2b;
            --muted: #6b6b6b;
            --accent: #8a3324;
            --rule: #d8cdb4;
            --card: #ffffff;
            --row-alt: #faf4e6;
          }
          * { box-sizing: border-box; }
          body {
            margin: 0;
            font-family: "Hiragino Mincho ProN", "Yu Mincho", "Songti SC", "Noto Serif CJK JP", serif;
            background: var(--bg);
            color: var(--fg);
            line-height: 1.7;
          }
          header.site {
            background: linear-gradient(180deg, #f3eada 0%, #fdfaf3 100%);
            border-bottom: 1px solid var(--rule);
            padding: 2.4rem 1.2rem 1.6rem;
            text-align: center;
          }
          header.site h1 {
            margin: 0 0 .3rem;
            font-size: 2rem;
            color: var(--accent);
            letter-spacing: .04em;
          }
          header.site .subtitle {
            margin: 0;
            color: var(--muted);
            font-size: .95rem;
          }
          header.site .nav {
            margin-top: .8rem;
          }
          header.site .nav a {
            color: var(--accent);
            font-weight: bold;
            text-decoration: none;
            border-bottom: 1px solid var(--accent);
            padding-bottom: 1px;
          }
          main {
            max-width: 1280px;
            margin: 0 auto;
            padding: 1.6rem 1.2rem 4rem;
          }
          section.meta {
            background: var(--card);
            border: 1px solid var(--rule);
            border-radius: 6px;
            padding: 1rem 1.2rem;
            margin-bottom: 2rem;
            font-size: .9rem;
          }
          section.meta dt {
            font-weight: bold;
            color: var(--accent);
            margin-top: .4rem;
          }
          section.meta dd { margin: 0 0 .4rem 0; }
          section.meta .langs {
            display: flex; flex-wrap: wrap; gap: .4rem;
            margin: .3rem 0 0;
            padding: 0;
            list-style: none;
          }
          section.meta .langs li {
            font-size: .78rem;
            background: #f3eada;
            border: 1px solid var(--rule);
            border-radius: 3px;
            padding: .1rem .5rem;
          }
          section.meta .langs code {
            color: var(--accent);
            margin-right: .3rem;
          }
          section.facsimile {
            text-align: center;
            margin: 1.6rem 0 2.4rem;
          }
          section.facsimile img {
            max-width: 100%;
            height: auto;
            border: 1px solid var(--rule);
            box-shadow: 0 2px 8px rgba(0,0,0,.08);
          }
          h2.section-head {
            font-size: 1.4rem;
            color: var(--accent);
            border-bottom: 2px solid var(--rule);
            padding-bottom: .3rem;
            margin: 2rem 0 1rem;
          }
          /* Parallel-corpus table */
          .table-wrap {
            overflow-x: auto;
            border: 1px solid var(--rule);
            border-radius: 6px;
            background: var(--card);
          }
          table.parallel {
            width: 100%;
            border-collapse: collapse;
            font-size: .92rem;
          }
          table.parallel thead th {
            background: #f3eada;
            border-bottom: 2px solid var(--accent);
            padding: .55rem .7rem;
            text-align: left;
            font-size: .85rem;
            color: var(--accent);
            position: sticky;
            top: 0;
            z-index: 1;
          }
          table.parallel thead th small {
            display: block;
            color: var(--muted);
            font-weight: normal;
            font-size: .72rem;
            margin-top: .2rem;
          }
          table.parallel tbody td,
          table.parallel tbody th {
            border-bottom: 1px solid var(--rule);
            padding: .6rem .7rem;
            vertical-align: top;
          }
          table.parallel tbody tr:nth-child(odd) td,
          table.parallel tbody tr:nth-child(odd) th {
            background: var(--row-alt);
          }
          table.parallel .row-id {
            font-family: "SF Mono", Menlo, monospace;
            color: var(--muted);
            font-size: .78rem;
            text-align: center;
            background: transparent !important;
          }
          /* per-language cell styling */
          .lang-mnc-Mong {
            font-family: "Noto Sans Mongolian", "Mongolian Baiti", "Abyssinica SIL", serif;
            font-size: 1.05rem;
            color: var(--accent);
          }
          .lang-mnc-Latn {
            font-family: "Iowan Old Style", "Charter", Georgia, serif;
            font-style: italic;
            color: var(--accent);
            white-space: nowrap;
          }
          .lang-mnc-Kore,
          .lang-ko {
            font-family: "Noto Serif KR", "AppleSDGothicNeo-Regular", "Apple SD Gothic Neo", "Malgun Gothic", sans-serif;
          }
          .lang-mnc-Kore { color: #555; font-size: .9rem; }
          .lang-zh-Hant {
            font-family: "Songti SC", "STSong", "SimSun", "Noto Serif TC", serif;
          }
          .lang-ja { font-size: .92rem; }

          /* Notes */
          section.notes {
            margin-top: 2.4rem;
            padding: 1rem 1.2rem;
            background: #f3eada;
            border-radius: 6px;
            font-size: .92rem;
            color: #444;
          }
          section.notes p { margin: .4rem 0; }
          section.notes .foreign { font-style: italic; color: var(--accent); }

          /* StandOff alignment list */
          section.alignment {
            margin-top: 2rem;
            font-size: .85rem;
          }
          section.alignment summary {
            cursor: pointer;
            color: var(--accent);
            font-weight: bold;
          }
          section.alignment ol {
            font-family: "SF Mono", Menlo, monospace;
            font-size: .78rem;
            background: #fff;
            border: 1px solid var(--rule);
            padding: .8rem 2rem;
            border-radius: 4px;
          }
          section.alignment code { color: var(--accent); }

          .pb {
            display: inline-block;
            font-size: .75rem;
            color: var(--muted);
            border: 1px solid var(--rule);
            padding: 0 .35rem;
            border-radius: 3px;
            margin: .4rem 0;
          }
          footer.site {
            text-align: center;
            color: var(--muted);
            font-size: .8rem;
            padding: 1.4rem 1rem 0;
            border-top: 1px solid var(--rule);
            margin-top: 2.4rem;
          }
          footer.site a { color: var(--accent); text-decoration: none; }
          footer.site a:hover { text-decoration: underline; }

          @media (max-width: 720px) {
            table.parallel { font-size: .8rem; }
          }
        </style>
      </head>
      <body>
        <header class="site">
          <h1>
            <xsl:value-of select="tei:teiHeader/tei:fileDesc/tei:titleStmt/tei:title[@xml:lang='zh-Hant']"/>
          </h1>
          <p class="subtitle">
            <xsl:value-of select="tei:teiHeader/tei:fileDesc/tei:titleStmt/tei:title[@xml:lang='mnc-Latn']"/>
            <xsl:text> / </xsl:text>
            <xsl:value-of select="tei:teiHeader/tei:fileDesc/tei:titleStmt/tei:title[@xml:lang='ko']"/>
          </p>
          <p class="nav">
            <a href="genpon.html">→ 原本レイアウト復元版</a>
          </p>
        </header>

        <main>
          <xsl:call-template name="metadata"/>
          <xsl:call-template name="facsimile"/>
          <xsl:call-template name="parallel"/>
          <xsl:call-template name="notes"/>
          <xsl:call-template name="alignment"/>
        </main>

        <footer class="site">
          <p>
            TEI/XML 翻刻：Nakamura ／
            <a href="laoqida.xml">XML</a> ／
            <a href="laoqida.xsl">XSLT</a> ／
            <a href="https://creativecommons.org/licenses/by/4.0/">CC BY 4.0</a>
          </p>
        </footer>
      </body>
    </html>
  </xsl:template>

  <!-- ============================================================== -->
  <!-- Metadata                                                       -->
  <!-- ============================================================== -->
  <xsl:template name="metadata">
    <section class="meta">
      <dl>
        <dt>底本</dt>
        <dd>
          <xsl:value-of select="tei:teiHeader/tei:fileDesc/tei:sourceDesc/tei:bibl/tei:pubPlace"/>
          <xsl:text>　</xsl:text>
          <xsl:value-of select="tei:teiHeader/tei:fileDesc/tei:sourceDesc/tei:bibl/tei:date"/>
        </dd>
        <dt>解題</dt>
        <dd>
          <xsl:value-of select="tei:teiHeader/tei:fileDesc/tei:sourceDesc/tei:bibl/tei:note"/>
        </dd>
        <dt>符号化方針</dt>
        <dd>
          <xsl:apply-templates select="tei:teiHeader/tei:encodingDesc/tei:projectDesc/tei:p"/>
        </dd>
        <dt>収録言語</dt>
        <dd>
          <ul class="langs">
            <xsl:for-each select="tei:teiHeader/tei:profileDesc/tei:langUsage/tei:language">
              <li>
                <code><xsl:value-of select="@ident"/></code>
                <xsl:value-of select="."/>
              </li>
            </xsl:for-each>
          </ul>
        </dd>
        <dt>ライセンス</dt>
        <dd>
          <xsl:value-of select="tei:teiHeader/tei:fileDesc/tei:publicationStmt/tei:availability/tei:licence"/>
        </dd>
      </dl>
    </section>
  </xsl:template>

  <!-- ============================================================== -->
  <!-- Facsimile                                                      -->
  <!-- ============================================================== -->
  <xsl:template name="facsimile">
    <section class="facsimile">
      <h2 class="section-head">原本画像（巻之一・第一葉表）</h2>
      <img src="{tei:facsimile/tei:surface/tei:graphic/@url}" alt="清語老乞大 卷之一 第一葉表"/>
    </section>
  </xsl:template>

  <!-- ============================================================== -->
  <!-- Parallel corpus table                                          -->
  <!--   row = sentence index (@n on first version's <s>)             -->
  <!--   col = each <text> in <group>                                 -->
  <!-- ============================================================== -->
  <xsl:template name="parallel">
    <section>
      <h2 class="section-head">パラレルコーパス</h2>
      <p>
        <xsl:value-of select="count(tei:text/tei:body/tei:group/tei:text)"/>言語版 ×
        <xsl:value-of select="count(tei:text/tei:body/tei:group/tei:text[1]/tei:body/tei:div/tei:s)"/>文
        のアラインメント。
      </p>
      <div class="table-wrap">
        <table class="parallel">
          <thead>
            <tr>
              <th class="row-id">#</th>
              <xsl:for-each select="tei:text/tei:body/tei:group/tei:text">
                <th lang="{@xml:lang}">
                  <xsl:value-of select="tei:body/tei:head"/>
                  <small><code><xsl:value-of select="@xml:lang"/></code></small>
                </th>
              </xsl:for-each>
            </tr>
          </thead>
          <tbody>
            <xsl:for-each select="tei:text/tei:body/tei:group/tei:text[1]/tei:body/tei:div/tei:s">
              <xsl:variable name="idx" select="@n"/>
              <tr>
                <th class="row-id"><xsl:value-of select="$idx"/></th>
                <xsl:for-each select="/tei:TEI/tei:text/tei:body/tei:group/tei:text">
                  <td lang="{@xml:lang}" class="lang-{@xml:lang}">
                    <xsl:value-of select="tei:body/tei:div/tei:s[@n=$idx]"/>
                  </td>
                </xsl:for-each>
              </tr>
            </xsl:for-each>
          </tbody>
        </table>
      </div>
    </section>
  </xsl:template>

  <!-- ============================================================== -->
  <!-- Notes                                                          -->
  <!-- ============================================================== -->
  <xsl:template name="notes">
    <xsl:for-each select="tei:text/tei:body/tei:div[@type='notes']">
      <section class="notes">
        <h2 class="section-head"><xsl:value-of select="tei:head"/></h2>
        <xsl:apply-templates select="tei:p"/>
      </section>
    </xsl:for-each>
  </xsl:template>

  <!-- ============================================================== -->
  <!-- StandOff alignment summary                                     -->
  <!-- ============================================================== -->
  <xsl:template name="alignment">
    <section class="alignment">
      <h2 class="section-head">アラインメント定義 (standOff)</h2>
      <p>本コーパスでは末尾の <code>&lt;standOff&gt;/&lt;linkGrp&gt;</code> で各文を相互にリンクしている。</p>
      <details>
        <summary>リンク一覧を表示</summary>
        <ol>
          <xsl:for-each select="tei:standOff/tei:linkGrp/tei:link">
            <li><code><xsl:value-of select="@target"/></code></li>
          </xsl:for-each>
        </ol>
      </details>
    </section>
  </xsl:template>

  <!-- ============================================================== -->
  <!-- Inline element handling                                        -->
  <!-- ============================================================== -->
  <xsl:template match="tei:p">
    <p><xsl:apply-templates/></p>
  </xsl:template>
  <xsl:template match="tei:title">
    <em><xsl:apply-templates/></em>
  </xsl:template>
  <xsl:template match="tei:foreign">
    <span class="foreign" lang="{@xml:lang}"><xsl:apply-templates/></span>
  </xsl:template>
  <xsl:template match="tei:term">
    <em><xsl:apply-templates/></em>
  </xsl:template>
  <xsl:template match="tei:gi">
    <code>&lt;<xsl:apply-templates/>&gt;</code>
  </xsl:template>
  <xsl:template match="tei:att">
    <code>@<xsl:apply-templates/></code>
  </xsl:template>
  <xsl:template match="tei:code">
    <code><xsl:apply-templates/></code>
  </xsl:template>
  <xsl:template match="tei:ref">
    <a href="{@target}"><xsl:apply-templates/></a>
  </xsl:template>

</xsl:stylesheet>
