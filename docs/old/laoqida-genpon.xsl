<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:tei="http://www.tei-c.org/ns/1.0"
                exclude-result-prefixes="tei">

  <xsl:output method="html"
              encoding="UTF-8"
              indent="yes"
              doctype-system="about:legacy-compat"/>

  <!-- 満州文字を SVG で縦書き描画、各語の右脇にハングル音注をHTMLで配置 -->
  <xsl:template name="zip-words">
    <xsl:param name="manchu"/>
    <xsl:param name="phonetic"/>
    <xsl:choose>
      <xsl:when test="contains($manchu, ' ')">
        <xsl:call-template name="render-word">
          <xsl:with-param name="m" select="substring-before($manchu, ' ')"/>
          <xsl:with-param name="p" select="substring-before($phonetic, ' ')"/>
        </xsl:call-template>
        <xsl:call-template name="zip-words">
          <xsl:with-param name="manchu" select="substring-after($manchu, ' ')"/>
          <xsl:with-param name="phonetic" select="substring-after($phonetic, ' ')"/>
        </xsl:call-template>
      </xsl:when>
      <xsl:when test="string-length($manchu) &gt; 0">
        <xsl:call-template name="render-word">
          <xsl:with-param name="m" select="$manchu"/>
          <xsl:with-param name="p" select="$phonetic"/>
        </xsl:call-template>
      </xsl:when>
    </xsl:choose>
  </xsl:template>

  <!-- 諺解（韓訳）を割書形式（2行の細い縦書き）で描画。
       XML側で <lb/> によって割書改行が指定されている場合はそれに従う。
       <lb/> がなければ文字数の中点でメカニカルに2分割する。 -->
  <xsl:template name="render-warigaki-from-s">
    <xsl:param name="s-node"/>
    <xsl:variable name="segs" select="$s-node/text()[normalize-space()]"/>
    <span xmlns="http://www.w3.org/1999/xhtml" class="warigaki">
      <xsl:choose>
        <xsl:when test="count($segs) &gt;= 2">
          <span class="wari-line"><xsl:value-of select="normalize-space($segs[1])"/></span>
          <span class="wari-line"><xsl:value-of select="normalize-space($segs[2])"/></span>
        </xsl:when>
        <xsl:otherwise>
          <xsl:variable name="clean" select="normalize-space($s-node)"/>
          <xsl:variable name="len" select="string-length($clean)"/>
          <xsl:variable name="half" select="ceiling($len div 2)"/>
          <span class="wari-line"><xsl:value-of select="substring($clean, 1, $half)"/></span>
          <span class="wari-line"><xsl:value-of select="substring($clean, $half + 1)"/></span>
        </xsl:otherwise>
      </xsl:choose>
    </span>
  </xsl:template>

  <!-- 後方互換: 旧 warigaki テンプレ (文字列を受け取って中点分割) -->
  <xsl:template name="warigaki">
    <xsl:param name="text"/>
    <xsl:variable name="clean" select="normalize-space($text)"/>
    <xsl:variable name="len" select="string-length($clean)"/>
    <xsl:variable name="half" select="ceiling($len div 2)"/>
    <span xmlns="http://www.w3.org/1999/xhtml" class="warigaki">
      <span class="wari-line"><xsl:value-of select="substring($clean, 1, $half)"/></span>
      <span class="wari-line"><xsl:value-of select="substring($clean, $half + 1)"/></span>
    </span>
  </xsl:template>

  <!-- 1語を「SVG縦書き満州文字 + ハングル音注」のペアで描画 -->
  <xsl:template name="render-word">
    <xsl:param name="m"/>
    <xsl:param name="p"/>
    <xsl:variable name="len" select="string-length($m)"/>
    <xsl:variable name="height" select="$len * 16 + 6"/>
    <span xmlns="http://www.w3.org/1999/xhtml" class="word">
      <svg xmlns="http://www.w3.org/2000/svg"
           class="m-svg"
           width="32" height="{$height}"
           viewBox="0 0 32 {$height}">
        <text x="16" y="20"
              style="writing-mode: vertical-lr; text-anchor: middle; font-family: 'Noto Sans Mongolian', 'Mongolian Baiti', serif; font-size: 22px;">
          <xsl:value-of select="$m"/>
        </text>
      </svg>
      <span class="m-pron"><xsl:value-of select="$p"/></span>
    </span>
  </xsl:template>

  <xsl:template match="/tei:TEI">
    <xsl:variable name="manchu-script" select="tei:text/tei:body/tei:group/tei:text[@n='manchu-script']"/>
    <xsl:variable name="manchu-hangul" select="tei:text/tei:body/tei:group/tei:text[@n='manchu-hangul']"/>
    <xsl:variable name="korean-trans"  select="tei:text/tei:body/tei:group/tei:text[@n='korean-translation']"/>

    <html lang="ja">
      <head>
        <meta charset="UTF-8"/>
        <meta name="viewport" content="width=device-width, initial-scale=1"/>
        <title>清語老乞大 — 原本レイアウト</title>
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
          header.bar .toggles { display: flex; gap: .8rem; align-items: center; }
          header.bar label { cursor: pointer; user-select: none; }
          .stage {
            min-height: calc(100vh - 3rem);
            padding: 2rem 1rem 4rem;
            overflow-x: auto;
          }
          .compare {
            display: flex;
            flex-direction: row;
            gap: 1.4rem;
            justify-content: center;
            align-items: flex-start;
            flex-wrap: nowrap;
            width: max-content;
            margin: 0 auto;
          }
          .panel { display: flex; flex-direction: column; align-items: center; }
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
          body.only-orig .panel.recon { display: none; }
          body.only-recon .panel.facsimile { display: none; }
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
          /* Manchu column: 各語の右にハングル音注をルビ配置 */
          .col.manchu-col {
            min-width: 3.6rem;
            padding: .4rem .4rem .4rem .4rem;
          }
          /* 満州文字をSVGで縦書き、各語の右側に音注をHTMLで配置 */
          .manchu-script {
            display: flex;
            flex-direction: column;
            align-items: flex-start;
            gap: 0;
            color: var(--ink);
          }
          .manchu-script .word {
            display: flex;
            flex-direction: row;
            align-items: stretch;
            gap: .08rem;
            margin: 0;
          }
          .manchu-script .m-svg {
            display: block;
            flex: none;
          }
          .manchu-script .m-pron {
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
          /* 諺解（韓訳）：割書形式 — 2行の細い縦書きで満州本文の下に置く */
          .col.manchu-col {
            display: flex;
            flex-direction: column;
            align-items: stretch;
          }
          .col.manchu-col .manchu-script {
            flex: none;
          }
          .warigaki {
            display: flex;
            flex-direction: row;
            align-items: flex-start;
            margin-top: .15rem;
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
            max-width: 1100px;
            margin: 1.4rem auto 0;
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
            min-width: 7rem;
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
          @media (max-width: 1500px) {
            .facsimile-frame img, .page { height: 620px; }
          }
          @media (max-width: 1100px) {
            .compare { flex-direction: column; align-items: center; }
            .facsimile-frame img, .page { height: 560px; }
          }
        </style>
      </head>
      <body>
        <header class="bar">
          <span>清語老乞大 卷之一　原本レイアウト復元（並列表示）</span>
          <span class="toggles">
            <label><input type="radio" name="view" value="both" checked="checked" onclick="document.body.className=''"/> 並列</label>
            <label><input type="radio" name="view" value="orig" onclick="document.body.className='only-orig'"/> 原本のみ</label>
            <label><input type="radio" name="view" value="recon" onclick="document.body.className='only-recon'"/> 復元のみ</label>
          </span>
          <span>
            <a href="index.html">← パラレルコーパス版</a>
            <xsl:text>　</xsl:text>
            <a href="laoqida.xml">XML</a>
          </span>
        </header>

        <div class="stage">
          <div class="compare">
            <!-- 原本影印 -->
            <div class="panel facsimile">
              <div class="panel-label">
                原本（底本影印）
                <small>朝鮮司譯院刊・巻之一第一葉表</small>
              </div>
              <div class="facsimile-frame">
                <img src="laoqida.jpg" alt="清語老乞大 卷之一 第一葉表"/>
              </div>
            </div>

            <!-- 復元レイアウト -->
            <div class="panel recon">
              <div class="panel-label">
                復元（TEI/XML → XSLT）
                <small>満州文字＋ハングル音注＋諺解</small>
              </div>
              <div class="page">
                <!-- 原本どおり：左端に題簽列、本文は s01→s06 と左から右へ流れる -->
                <div class="col title-col">
                  <div class="title-cn">清語老乞大</div>
                  <div class="title-vol">卷之一</div>
                </div>
                <xsl:for-each select="$manchu-script/tei:body/tei:div/tei:s[not(@rend='carryover-only')]">
                  <xsl:variable name="idx" select="@n"/>
                  <xsl:variable name="this-lb" select="boolean(tei:lb)"/>
                  <xsl:variable name="next" select="following-sibling::tei:s[1]"/>
                  <xsl:variable name="next-lb" select="boolean($next/tei:lb)"/>
                  <xsl:variable name="next-carryover-only" select="$next/@rend='carryover-only'"/>
                  <xsl:variable name="next-idx" select="$next/@n"/>

                  <xsl:variable name="hangul-s" select="$manchu-hangul/tei:body/tei:div/tei:s[@n=$idx]"/>
                  <xsl:variable name="hangul-segs" select="$hangul-s/text()[normalize-space()]"/>
                  <xsl:variable name="korean-tr" select="normalize-space($korean-trans/tei:body/tei:div/tei:s[@n=$idx])"/>
                  <xsl:variable name="manchu-segs" select="text()[normalize-space()]"/>

                  <div class="col manchu-col">
                    <div class="manchu-script">
                      <xsl:choose>
                        <!-- この文に <lb/> がある: 末尾セグメントを描画 (冒頭語は前列の末尾に carryover 済み) -->
                        <xsl:when test="$this-lb">
                          <xsl:call-template name="zip-words">
                            <xsl:with-param name="manchu" select="normalize-space($manchu-segs[last()])"/>
                            <xsl:with-param name="phonetic" select="normalize-space($hangul-segs[last()])"/>
                          </xsl:call-template>
                        </xsl:when>
                        <!-- <lb/> なし: 全文を描画 -->
                        <xsl:otherwise>
                          <xsl:call-template name="zip-words">
                            <xsl:with-param name="manchu" select="normalize-space($manchu-segs[1])"/>
                            <xsl:with-param name="phonetic" select="normalize-space($hangul-segs[1])"/>
                          </xsl:call-template>
                        </xsl:otherwise>
                      </xsl:choose>
                    </div>
                    <xsl:variable name="kor-s" select="$korean-trans/tei:body/tei:div/tei:s[@n=$idx]"/>
                    <xsl:if test="not($kor-s/@rend = 'continues-next-folio')">
                      <xsl:call-template name="render-warigaki-from-s">
                        <xsl:with-param name="s-node" select="$kor-s"/>
                      </xsl:call-template>
                    </xsl:if>
                    <xsl:if test="$next-lb or $next-carryover-only">
                      <!-- 次文に <lb/> または @rend='carryover-only' がある場合、冒頭セグメント
                           (carryover-only なら全文) をこの列の末尾に carryover として置く -->
                      <xsl:variable name="next-hangul-s" select="$manchu-hangul/tei:body/tei:div/tei:s[@n=$next-idx]"/>
                      <xsl:variable name="next-manchu-first">
                        <xsl:choose>
                          <xsl:when test="$next-carryover-only">
                            <xsl:value-of select="normalize-space($next)"/>
                          </xsl:when>
                          <xsl:otherwise>
                            <xsl:value-of select="normalize-space(($next/text()[normalize-space()])[1])"/>
                          </xsl:otherwise>
                        </xsl:choose>
                      </xsl:variable>
                      <xsl:variable name="next-hangul-first">
                        <xsl:choose>
                          <xsl:when test="$next-carryover-only">
                            <xsl:value-of select="normalize-space($next-hangul-s)"/>
                          </xsl:when>
                          <xsl:otherwise>
                            <xsl:value-of select="normalize-space(($next-hangul-s/text()[normalize-space()])[1])"/>
                          </xsl:otherwise>
                        </xsl:choose>
                      </xsl:variable>
                      <div class="manchu-script carryover">
                        <xsl:call-template name="zip-words">
                          <xsl:with-param name="manchu" select="$next-manchu-first"/>
                          <xsl:with-param name="phonetic" select="$next-hangul-first"/>
                        </xsl:call-template>
                      </div>
                    </xsl:if>
                  </div>
                </xsl:for-each>
              </div>
            </div>
          </div>
        </div>

        <aside class="legend">
          <h2>原本レイアウトの読み方</h2>
          <dl>
            <dt>読む方向</dt><dd>右上から左下へ。縦書き、列は右から左へ進みます。</dd>
            <dt>太字の縦列</dt><dd>満州文字（Mongolian script 派生、上→下）。</dd>
            <dt>満州文字右の小字</dt><dd>ハングルによる満州語の音注（諺解の音注）。</dd>
            <dt>その左の列</dt><dd>中世韓国語による訳文（諺解）。</dd>
            <dt>並列表示</dt><dd>左が底本影印、右が TEI/XML から XSLT で復元したレイアウト。<code>@n="sNN"</code> で揃えた6層パラレルコーパスのうち、満州文字・ハングル音注・諺解の3層を版面どおりに配置。</dd>
          </dl>
          <div class="font-warn">
            ※ 満州文字の表示には Manchu/Mongolian 対応フォント（Noto Sans Mongolian 等）が必要です。Google Fonts から自動読込しますが、ネットワーク接続がない環境では文字化けすることがあります。
          </div>
        </aside>
      </body>
    </html>
  </xsl:template>

</xsl:stylesheet>
