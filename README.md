# 清語老乞大 — 縦書き表示の再現

朝鮮司譯院刊『清語老乞大』巻之一・第一葉表を題材に、TEI/XML による符号化と
XSLT による縦書き版面（満州文字＋ハングル音注＋諺解の割書）の再現を行った
学術用デモです。

## 公開ページ

GitHub Pages: <https://nakamura196.github.io/manchu/>

3パネル並列表示：

1. **影印画像**（`laoqida.jpg`）
2. **TEI/XML ソース**（`laoqida.xml`）
3. **HTML 再現**（XSLT 出力、SVG による縦書き満州文字 + ハングル音注 + 割書諺解）

## ファイル構成

```
docs/
├── index.html         XSLT 出力済みの公開ページ
├── laoqida.jpg        底本影印
├── laoqida.xml        TEI/XML ソース（TEI All RelaxNG validation 通過）
├── laoqida.xsl        XSLT スタイルシート
└── old/               旧版（パラレルコーパス版・対照本ページなど）
```

## 符号化の特徴

TEI 標準要素のみを用いて、版面の物理的な構造を以下のように符号化：

| TEI 要素 | 用途 |
|---|---|
| `<cb n="N"/>` | 列の境界（文の途中での改列も表現） |
| `<w xml:lang="mnc-Mong">` | 満州語の各語 |
| `<note type="phon" place="right">` | 各語の右側に添えられたハングル音注 |
| `<note type="warigaki">` | 中世韓国語訳の割書（`<lb/>` で2行分割） |
| `<pb/>`, `<surface>`, `<graphic>` | 影印画像との対応 |

例：

```xml
<cb n="1"/>
<s n="s01">
  <w xml:lang="mnc-Mong">ᠠᠮᠪᠠ<note type="phon" place="right" xml:lang="mnc-Kore">암바</note></w>
  <w xml:lang="mnc-Mong">ᠠᡤᡝ<note type="phon" place="right" xml:lang="mnc-Kore">아거</note></w>
  <!-- ... -->
  <note type="warigaki" xml:lang="ko">큰 형아 네 어<lb/>디로셔 온다</note>
</s>
```

## ローカル動作確認

```bash
xsltproc docs/laoqida.xsl docs/laoqida.xml > docs/index.html
# 任意のローカルサーバで docs/ を配信
python3 -m http.server -d docs 8000
open http://localhost:8000/
```

## TEI 妥当性検証

```bash
xmllint --noout --relaxng tei_all.rng docs/laoqida.xml
# → laoqida-genpon.xml validates
```

スキーマは [TEI All RelaxNG](https://www.tei-c.org/release/xml/tei/custom/schema/relaxng/tei_all.rng)
を参照。

## 注意

* 影印画像が原本そのものか写本・翻刻かは確認していません。本ページは TEI 符号化と XSLT による縦書きレイアウトの再現を目的とした学術用デモです。
* 満州文字の表示には Manchu/Mongolian 対応フォント（Noto Sans Mongolian 等）を Google Fonts から自動読込しています。SVG ベースなので環境差は比較的少ないですが、ネットワーク非接続環境では字形が変わる場合があります。
* 音注（中世韓国語ハングル）と諺解の判読は底本影印からの推定を含みます。原本の版面と異なる箇所をご指摘いただいた場合、`docs/laoqida.xml` の該当 `<w>` または `<note>` を修正します。

## ライセンス

[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)
