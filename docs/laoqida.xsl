<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:tei="http://www.tei-c.org/ns/1.0"
                xmlns="http://www.w3.org/1999/xhtml"
                exclude-result-prefixes="tei">

  <xsl:output method="html"
              encoding="UTF-8"
              indent="yes"
              doctype-system="about:legacy-compat"/>

  <xsl:variable name="all-cbs" select="//tei:cb"/>

  <xsl:template match="/tei:TEI">
    <html lang="ja">
      <head>
        <meta charset="UTF-8"/>
        <meta name="viewport" content="width=device-width, initial-scale=1"/>
        <title>清語老乞大 卷之一 — TEI/XSLT による満州文字版面の再現</title>
        <meta name="description" content="朝鮮司譯院刊『清語老乞大』巻之一・第一葉表を題材に、TEI/XML 符号化と XSLT による縦書き版面（満州文字＋ハングル音注＋諺解の割書）の再現を行った学術用デモ。影印・TEI XML・HTML 再現の3列並列で対比できます。"/>
        <meta name="author" content="Satoru Nakamura"/>

        <!-- Open Graph -->
        <meta property="og:title" content="清語老乞大 卷之一 — TEI/XSLT による満州文字版面の再現"/>
        <meta property="og:description" content="朝鮮司譯院刊『清語老乞大』巻之一・第一葉表の TEI/XML 符号化と XSLT による縦書き版面の再現。影印・TEI XML・HTML 再現の3列並列。"/>
        <meta property="og:type" content="website"/>
        <meta property="og:url" content="https://manchu.vercel.app/"/>
        <meta property="og:image" content="https://manchu.vercel.app/og.png"/>
        <meta property="og:image:width" content="1200"/>
        <meta property="og:image:height" content="630"/>
        <meta property="og:locale" content="ja_JP"/>
        <meta property="og:site_name" content="清語老乞大 — 縦書き再現"/>

        <!-- Twitter Card -->
        <meta name="twitter:card" content="summary_large_image"/>
        <meta name="twitter:title" content="清語老乞大 卷之一 — TEI/XSLT による満州文字版面の再現"/>
        <meta name="twitter:description" content="朝鮮司譯院刊『清語老乞大』巻之一・第一葉表の TEI/XML 符号化と XSLT による縦書き版面の再現。"/>
        <meta name="twitter:image" content="https://manchu.vercel.app/og.png"/>

        <link rel="preconnect" href="https://fonts.googleapis.com"/>
        <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin="anonymous"/>
        <link href="https://fonts.googleapis.com/css2?family=Noto+Sans+Mongolian&amp;family=Noto+Serif+KR:wght@400;700&amp;display=swap" rel="stylesheet"/>
        <style>
          :root {
            --paper: #efe3c7;
            --paper-edge: #d4c39a;
            --ink: #1a1a1a;
            --rule: #1a1a1a;
            --frame: #1a1a1a;
          }
          * { box-sizing: border-box; }
          body {
            margin: 0;
            background: #2b2018;
            color: var(--ink);
            font-family: "Hiragino Mincho ProN", "Yu Mincho", serif;
          }
          header.bar {
            background: #1a120c;
            color: #efe3c7;
            padding: .8rem 1rem;
            font-size: .85rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
          }
          header.bar a { color: #efe3c7; text-decoration: underline; }
          .stage {
            padding: 1.4rem 1rem 1.4rem;
            overflow-x: auto;
          }
          .compare {
            display: flex;
            flex-direction: row;
            gap: 1.4rem;
            align-items: flex-start;
            flex-wrap: nowrap;
            width: 100%;
            max-width: 1900px;
            margin: 0 auto;
          }
          .panel { display: flex; flex-direction: column; align-items: center; }
          .panel.facsimile, .panel.recon { flex: 0 0 auto; }
          /* XMLパネルは残り幅を使うが、上限を設けて間延びを防ぐ */
          .panel.xml-panel { flex: 1 1 640px; min-width: 420px; max-width: 960px; }
          .panel-label {
            color: #efe3c7;
            font-size: .82rem;
            margin: 0 0 .5rem;
            letter-spacing: .1em;
          }
          .panel-label small {
            display: block;
            opacity: .65;
            font-size: .68rem;
            margin-top: .15rem;
            font-weight: normal;
            letter-spacing: 0;
          }
          .facsimile-frame {
            background: #efe3c7;
            border: 4px double var(--frame);
            box-shadow: 0 4px 14px rgba(0,0,0,.55);
            padding: 8px;
          }
          .facsimile-frame img {
            display: block;
            height: 720px;
            width: auto;
            max-width: 100%;
          }
          .xml-frame {
            background: #1e1e1e;
            border: 4px double var(--frame);
            box-shadow: 0 4px 14px rgba(0,0,0,.55);
            padding: 0;
            width: 100%;
            height: 720px;
            overflow: auto;
          }
          .xml-frame pre {
            margin: 0;
            padding: .9rem 1.1rem;
            font-family: "SF Mono", "Menlo", "Consolas", monospace;
            font-size: .8rem;
            line-height: 1.5;
            color: #d4d4d4;
            background: #1e1e1e;
            white-space: pre-wrap;
            word-wrap: break-word;
            tab-size: 2;
          }
          .xml-frame .xml-tag    { color: #569cd6; }
          .xml-frame .xml-attr   { color: #9cdcfe; }
          .xml-frame .xml-string { color: #ce9178; }
          .xml-frame .xml-comment { color: #6a9955; font-style: italic; }
          .xml-frame .xml-pi     { color: #c586c0; }
          .page {
            background: var(--paper);
            background-image:
              repeating-linear-gradient(0deg,
                rgba(0,0,0,0.012) 0,
                rgba(0,0,0,0.012) 2px,
                transparent 2px,
                transparent 5px);
            border: 4px double var(--frame);
            box-shadow: 0 4px 14px rgba(0,0,0,.55), inset 0 0 0 1px var(--paper-edge);
            padding: 1.4rem 1.2rem;
            display: flex;
            flex-direction: row;
            align-items: stretch;
            gap: 0;
            height: 720px;
          }
          .col {
            border-left: 1px solid var(--rule);
            padding: .4rem .55rem;
            display: flex;
            flex-direction: column;
            justify-content: flex-start;
            min-width: 2.6rem;
          }
          .col.title-col {
            min-width: 3.2rem;
            justify-content: flex-start;
            padding-top: .8rem;
          }
          .title-cn {
            writing-mode: vertical-rl;
            font-family: "Songti SC", "STSong", "SimSun", "Noto Serif TC", serif;
            font-size: 2.1rem;
            font-weight: 700;
            letter-spacing: .25rem;
            color: var(--ink);
          }
          .title-vol {
            writing-mode: vertical-rl;
            font-family: "Songti SC", "STSong", "SimSun", serif;
            font-size: 1.05rem;
            margin-top: 1rem;
            letter-spacing: .15rem;
          }
          .col.manchu-col {
            min-width: 3.6rem;
            padding: .4rem .4rem .4rem .4rem;
            display: flex;
            flex-direction: column;
            align-items: flex-start;
          }
          .word {
            display: flex;
            flex-direction: row;
            align-items: stretch;
            gap: .08rem;
          }
          .m-text {
            writing-mode: vertical-lr;
            -webkit-writing-mode: vertical-lr;
            text-orientation: mixed;
            -webkit-text-orientation: mixed;
            font-family: "Noto Sans Mongolian", "Mongolian Baiti", serif;
            font-size: 22px;
            line-height: 1.05;
            letter-spacing: 0;
            color: var(--ink);
            white-space: nowrap;
            flex: none;
            display: inline-block;
            min-width: 1.6em;
            text-align: start;
          }
          .m-pron {
            writing-mode: vertical-lr;
            -webkit-writing-mode: vertical-lr;
            font-family: "Noto Serif KR", "AppleSDGothicNeo-Regular", "Apple SD Gothic Neo", "Malgun Gothic", serif;
            font-size: .68rem;
            line-height: 1.05;
            letter-spacing: .02em;
            color: var(--ink);
            opacity: .92;
            white-space: nowrap;
            align-self: flex-start;
            padding-top: .15rem;
          }
          .warigaki {
            display: flex;
            flex-direction: row;
            align-items: flex-start;
            margin: .15rem 0;
            gap: .05rem;
          }
          .wari-line {
            writing-mode: vertical-lr;
            -webkit-writing-mode: vertical-lr;
            font-family: "Noto Serif KR", "AppleSDGothicNeo-Regular", "Apple SD Gothic Neo", "Malgun Gothic", serif;
            font-size: .72rem;
            line-height: 1.1;
            letter-spacing: .02em;
            color: var(--ink);
            white-space: nowrap;
            flex: 1;
            text-align: start;
          }
          aside.legend {
            max-width: 1900px;
            margin: 0 auto 1.4rem;
            padding: 1rem 1.2rem;
            background: rgba(239,227,199,0.92);
            border-radius: 4px;
            font-size: .82rem;
            line-height: 1.7;
            color: #2b2018;
          }
          aside.legend h2 {
            margin: 0 0 .4rem;
            font-size: .95rem;
            color: #5a2a1a;
          }
          aside.legend dt {
            display: inline-block;
            min-width: 9rem;
            font-weight: bold;
          }
          aside.legend dd { display: inline; margin: 0; }
          aside.legend dd::after { content: ""; display: block; }
          .font-warn {
            margin-top: .6rem;
            padding: .4rem .6rem;
            background: #fff3d6;
            border-left: 3px solid #c08a3e;
            font-size: .76rem;
          }
          @media (max-width: 1700px) {
            .facsimile-frame img, .page, .xml-frame { height: 620px; }
          }
          @media (max-width: 1300px) {
            .compare { flex-direction: column; align-items: stretch; }
            .panel.facsimile, .panel.recon { align-self: center; }
            .facsimile-frame img, .page, .xml-frame { height: 560px; }
            .panel.xml-panel { width: 100%; }
          }
        </style>
      </head>
      <body>
        <header class="bar">
          <span>清語老乞大 卷之一　縦書き表示の再現（影印・TEI XML・HTML 並列）</span>
          <span>
            <a href="laoqida.xml">XML ソース</a>
          </span>
        </header>

        <div class="stage">
          <div class="compare">
            <!-- 影印画像 -->
            <div class="panel facsimile">
              <div class="panel-label">
                影印画像
                <small>朝鮮司譯院刊『清語老乞大』巻之一・第一葉表</small>
              </div>
              <div class="facsimile-frame">
                <img src="laoqida.jpg" alt="清語老乞大 卷之一 第一葉表"/>
              </div>
            </div>

            <!-- HTML 再現 -->
            <div class="panel recon">
              <div class="panel-label">
                HTML 再現（XSLT 出力）
                <small>満州文字（CSS writing-mode 縦書き）＋ハングル音注＋諺解（割書）</small>
              </div>
              <div class="page">
                <!-- 題簽列：&lt;head&gt; 由来 -->
                <div class="col title-col">
                  <div class="title-cn">清語老乞大</div>
                  <div class="title-vol">卷之一</div>
                </div>
                <!-- 各 &lt;cb/&gt; に対して1列を生成 -->
                <xsl:apply-templates select="$all-cbs" mode="column"/>
              </div>
            </div>

            <!-- TEI/XML ソース（最右・伸縮） -->
            <div class="panel xml-panel">
              <div class="panel-label">
                TEI/XML ソース
                <small>laoqida.xml の &lt;body&gt; 要素のみ抜粋</small>
              </div>
              <div class="xml-frame">
                <pre id="xml-source">読み込み中…</pre>
              </div>
            </div>
          </div>
        </div>

        <aside class="legend">
          <h2>版面の読み方</h2>
          <dl>
            <dt>読む方向</dt><dd>題簽（左端）の右隣から始まり、左→右に列が進む。各列は上→下。</dd>
            <dt>太字の縦列</dt><dd>満州文字（Mongolian script 派生）。CSS の writing-mode で縦書き描画。</dd>
            <dt>満州文字右の小字</dt><dd>ハングルによる満州語の音注。<code>&lt;w&gt;</code>内の<code>&lt;note place="right"&gt;</code>で符号化。</dd>
            <dt>本文下の2行小字</dt><dd>中世韓国語訳の割書。<code>&lt;note type="warigaki"&gt;</code>内の<code>&lt;lb/&gt;</code>で2行に分割。</dd>
            <dt>列の境界</dt><dd>影印の物理的な改列を <code>&lt;cb/&gt;</code> でマークアップ。文の途中で改列されることを構造的に表現。</dd>
            <dt>3列並列表示</dt><dd>左から、影印画像／XSLT による HTML 再現／TEI XML 原文（最右で残り幅を全部使用）。同じ内容が3形態で対比できます。</dd>
          </dl>
          <div class="font-warn">
            ※ 影印画像が原本そのものか写本・翻刻かは確認していません。本ページは TEI 符号化と XSLT による縦書きレイアウトの再現を目的とした学術用デモです。<br/>
            ※ 満州文字の表示には Manchu/Mongolian 対応フォント（Noto Sans Mongolian 等）を Google Fonts から自動読込し、CSS の <code>writing-mode: vertical-lr; text-orientation: mixed</code> で縦書きしています。ネットワーク非接続環境では字形が変わることがあります。iOS Safari は 17.4 以降で Mongolian の上下方向を正しく描画します。
          </div>
        </aside>
        <script>
          // laoqida.xml を fetch して、&lt;body&gt; 要素のみをシンタックスハイライト付きで表示
          (function () {
            var pre = document.getElementById('xml-source');
            if (!pre) return;
            fetch('laoqida.xml', { cache: 'no-store' })
              .then(function (r) { return r.text(); })
              .then(function (raw) {
                // DOMParser で XML を解析し、&lt;body&gt; 要素のみシリアライズ
                var doc = new DOMParser().parseFromString(raw, 'application/xml');
                var bodyEl = doc.getElementsByTagNameNS('http://www.tei-c.org/ns/1.0', 'body')[0]
                          || doc.getElementsByTagName('body')[0];
                var src = bodyEl ? new XMLSerializer().serializeToString(bodyEl) : raw;
                // 元 XML の &lt;, &gt;, &amp; をHTMLエンティティに変換
                var esc = src
                  .replace(/&amp;/g, '&amp;amp;')
                  .replace(/&lt;/g, '&amp;lt;')
                  .replace(/&gt;/g, '&amp;gt;');
                // 以降の正規表現は esc 内のエンティティ文字列 (&amp;lt; / &amp;gt;) にマッチ
                // 置換側は実体の &lt;span&gt; ... &lt;/span&gt; (=実HTMLタグ) を挿入
                // Processing instructions: &amp;lt;?...?&amp;gt;
                esc = esc.replace(/(&amp;lt;\?[\s\S]*?\?&amp;gt;)/g,
                  '&lt;span class="xml-pi"&gt;$1&lt;/span&gt;');
                // Comments: &amp;lt;!--...--&amp;gt;
                esc = esc.replace(/(&amp;lt;!--[\s\S]*?--&amp;gt;)/g,
                  '&lt;span class="xml-comment"&gt;$1&lt;/span&gt;');
                // Tags with attributes: &amp;lt;name attrs ...&amp;gt; / &amp;lt;/name&amp;gt; / &amp;lt;name/&amp;gt;
                esc = esc.replace(/(&amp;lt;\/?)([\w:.-]+)((?:\s+[\w:.-]+\s*=\s*"[^"]*")*)\s*(\/?&amp;gt;)/g,
                  function (_, open, name, attrs, close) {
                    var styled = open + '&lt;span class="xml-tag"&gt;' + name + '&lt;/span&gt;';
                    styled += attrs.replace(/(\s+)([\w:.-]+)(\s*=\s*)("[^"]*")/g,
                      '$1&lt;span class="xml-attr"&gt;$2&lt;/span&gt;$3&lt;span class="xml-string"&gt;$4&lt;/span&gt;');
                    styled += close;
                    return styled;
                  });
                pre.innerHTML = esc;
              })
              .catch(function (e) { pre.textContent = 'XML の読み込みに失敗しました: ' + e; });
          })();
        </script>
      </body>
    </html>
  </xsl:template>

  <!-- 各 <cb/> に対して1列を生成。
       this-cb と next-cb の間にある <w> と <note type='warigaki'> を文書順で出力する。 -->
  <xsl:template match="tei:cb" mode="column">
    <xsl:variable name="this-cb" select="."/>
    <xsl:variable name="cb-pos" select="count(preceding::tei:cb) + 1"/>
    <xsl:variable name="next-cb" select="$all-cbs[position() = $cb-pos + 1]"/>

    <div class="col manchu-col">
      <xsl:choose>
        <xsl:when test="$next-cb">
          <xsl:apply-templates
            select="following::tei:w[count(. | $next-cb/preceding::tei:w) = count($next-cb/preceding::tei:w)]
                  | following::tei:note[@type='warigaki'][count(. | $next-cb/preceding::tei:note) = count($next-cb/preceding::tei:note)]"
            mode="content"/>
        </xsl:when>
        <xsl:otherwise>
          <!-- 最終列: 以降のすべて -->
          <xsl:apply-templates
            select="following::tei:w | following::tei:note[@type='warigaki']"
            mode="content"/>
        </xsl:otherwise>
      </xsl:choose>
    </div>
  </xsl:template>

  <!-- <w>: 満州文字 (HTML/CSS writing-mode 縦書き) + 音注ハングル -->
  <xsl:template match="tei:w" mode="content">
    <xsl:variable name="m-text" select="normalize-space(text()[normalize-space()][1])"/>
    <xsl:variable name="phon" select="tei:note[@type='phon']"/>
    <span class="word">
      <span class="m-text" lang="mnc-Mong"><xsl:value-of select="$m-text"/></span>
      <span class="m-pron"><xsl:value-of select="normalize-space($phon)"/></span>
    </span>
  </xsl:template>

  <!-- <note type='warigaki'>: 2行の細い縦書き -->
  <xsl:template match="tei:note[@type='warigaki']" mode="content">
    <xsl:variable name="lines" select="text()[normalize-space()]"/>
    <span class="warigaki">
      <span class="wari-line"><xsl:value-of select="normalize-space($lines[1])"/></span>
      <span class="wari-line"><xsl:value-of select="normalize-space($lines[2])"/></span>
    </span>
  </xsl:template>

</xsl:stylesheet>
