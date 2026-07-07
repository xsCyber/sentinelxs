#!/usr/bin/env bash
# report.sh — Report generators (HTML / JSON / TXT) - Cyberpunk theme, EN

_html_escape() {
    sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'
}

# ============================================================
# HTML report (Cyberpunk theme, English, LTR)
# ============================================================
generate_html_report() {
    local out="$OUTPUT_DIR/report.html"
    compute_security_score

    # Score color (green -> yellow -> red)
    local score_color="#00ff88"
    [ $SECURITY_SCORE -lt 80 ] && score_color="#ffcc00"
    [ $SECURITY_SCORE -lt 60 ] && score_color="#ff3860"

    {
    cat <<HEAD
<!DOCTYPE html>
<html lang="en" dir="ltr">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>SentinelXS — $(hostname)</title>
<style>
  :root {
    --bg: #0a0a0f;
    --surface: #12121a;
    --surface-2: #1a1a24;
    --border: #1f3a2f;
    --primary: #00ff88;
    --accent: #00ffcc;
    --text: #c8ffd8;
    --muted: #5a8f7a;
    --sev-crit: #ff3860;
    --sev-warn: #ffcc00;
    --sev-ok: #00ff88;
    --sev-info: #00d4ff;
    --glow: 0 0 12px rgba(0,255,136,.35);
    --glow-strong: 0 0 24px rgba(0,255,136,.5);
  }
  * { box-sizing: border-box; }
  body {
    margin: 0;
    font-family: -apple-system, "Segoe UI", "Consolas", monospace, sans-serif;
    background:
      radial-gradient(ellipse at top, rgba(0,255,136,.06), transparent 60%),
      radial-gradient(ellipse at bottom, rgba(0,212,255,.04), transparent 60%),
      var(--bg);
    color: var(--text);
    line-height: 1.65;
    min-height: 100vh;
  }
  header {
    background: linear-gradient(135deg, #001a0d 0%, #002418 50%, #001a0d 100%);
    padding: 32px 24px;
    border-bottom: 2px solid var(--primary);
    box-shadow: 0 0 30px rgba(0,255,136,.15);
    position: relative;
    overflow: hidden;
  }
  header::before {
    content: '';
    position: absolute; inset: 0;
    background: repeating-linear-gradient(
      0deg,
      transparent,
      transparent 2px,
      rgba(0,255,136,.02) 2px,
      rgba(0,255,136,.02) 4px
    );
    pointer-events: none;
  }
  .header-inner {
    max-width: 1200px; margin: 0 auto;
    display: flex; align-items: center; justify-content: space-between;
    gap: 24px; flex-wrap: wrap; position: relative;
  }
  .brand h1 {
    margin: 0 0 6px; font-size: 1.9rem; letter-spacing: 2px;
    color: var(--primary);
    text-shadow: 0 0 10px rgba(0,255,136,.6), 0 0 20px rgba(0,255,136,.3);
  }
  .brand .subtitle { color: var(--accent); font-size: .95rem; letter-spacing: 1px; }
  .brand .meta { color: var(--muted); font-size: .85rem; margin-top: 10px; font-family: "Consolas", monospace; }
  .brand .meta b { color: var(--text); }

  .score-circle {
    width: 130px; height: 130px; border-radius: 50%;
    display: flex; align-items: center; justify-content: center;
    flex-direction: column;
    background: radial-gradient(circle, rgba(0,0,0,.6) 60%, transparent 100%);
    border: 3px solid $score_color;
    box-shadow: 0 0 30px ${score_color}66, inset 0 0 20px ${score_color}22;
    position: relative;
  }
  .score-circle .num {
    font-size: 2.2rem; font-weight: bold; color: $score_color;
    text-shadow: 0 0 12px ${score_color}aa;
  }
  .score-circle .label {
    font-size: .7rem; color: var(--muted);
    text-transform: uppercase; letter-spacing: 2px;
  }

  .stats {
    max-width: 1200px; margin: 0 auto; padding: 24px;
    display: grid; grid-template-columns: repeat(auto-fit,minmax(200px,1fr));
    gap: 16px;
  }
  .stat {
    background: var(--surface); border: 1px solid var(--border);
    border-radius: 12px; padding: 18px; position: relative;
    transition: transform .2s, box-shadow .2s;
  }
  .stat:hover { transform: translateY(-2px); box-shadow: var(--glow); }
  .stat .n {
    font-size: 2rem; font-weight: bold; font-family: "Consolas", monospace;
  }
  .stat .lbl {
    color: var(--muted); font-size: .8rem;
    text-transform: uppercase; letter-spacing: 1.5px;
  }
  .stat.crit .n { color: var(--sev-crit); text-shadow: 0 0 10px rgba(255,56,96,.5); }
  .stat.warn .n { color: var(--sev-warn); text-shadow: 0 0 10px rgba(255,204,0,.5); }
  .stat.ok .n   { color: var(--sev-ok);   text-shadow: 0 0 10px rgba(0,255,136,.5); }
  .stat.info .n { color: var(--sev-info); text-shadow: 0 0 10px rgba(0,212,255,.5); }

  nav.tabs {
    position: sticky; top: 0;
    background: rgba(18,18,26,.95); backdrop-filter: blur(10px);
    border-bottom: 1px solid var(--primary);
    padding: 12px 24px;
    display: flex; gap: 8px; flex-wrap: wrap; z-index: 10;
    box-shadow: 0 2px 20px rgba(0,255,136,.1);
  }
  nav.tabs a {
    color: var(--accent); text-decoration: none; padding: 6px 12px;
    border-radius: 6px; font-size: .82rem; letter-spacing: .5px;
    border: 1px solid transparent; transition: all .2s;
  }
  nav.tabs a:hover {
    background: rgba(0,255,136,.1);
    border-color: var(--primary);
    text-shadow: 0 0 6px var(--primary);
  }

  .wrap { max-width: 1200px; margin: 0 auto; padding: 24px; }
  .toolbar { margin-bottom: 20px; display: flex; gap: 12px; flex-wrap: wrap; }
  .toolbar input {
    flex: 1; min-width: 240px;
    padding: 12px 16px; border-radius: 10px;
    border: 1px solid var(--border); background: var(--surface);
    color: var(--text); font-size: 1rem;
    font-family: inherit;
  }
  .toolbar input:focus {
    outline: none; border-color: var(--primary);
    box-shadow: var(--glow);
  }
  .toolbar button {
    padding: 12px 20px; border-radius: 10px;
    border: 1px solid var(--primary); background: transparent;
    color: var(--primary); cursor: pointer;
    font-size: .9rem; letter-spacing: 1px;
    transition: all .2s;
  }
  .toolbar button:hover {
    background: var(--primary); color: #000;
    box-shadow: var(--glow-strong);
  }

  section.card {
    background: var(--surface); border: 1px solid var(--border);
    border-radius: 14px; padding: 22px; margin-bottom: 20px;
    transition: border-color .2s;
  }
  section.card:hover { border-color: rgba(0,255,136,.3); }
  section.card h2 {
    margin: 0 0 16px; font-size: 1.2rem;
    border-bottom: 1px solid var(--border); padding-bottom: 12px;
    color: var(--primary); letter-spacing: 1px;
  }

  ul.findings { list-style: none; padding: 0; margin: 0; }
  ul.findings li {
    padding: 14px 16px; margin-bottom: 10px;
    border-radius: 10px; background: var(--surface-2);
    border-left: 4px solid var(--muted);
    display: flex; gap: 12px; align-items: flex-start;
    transition: transform .15s;
  }
  ul.findings li:hover { transform: translateX(4px); }
  ul.findings li.sev-critical { border-color: var(--sev-crit); box-shadow: inset 4px 0 12px -8px var(--sev-crit); }
  ul.findings li.sev-warning  { border-color: var(--sev-warn); box-shadow: inset 4px 0 12px -8px var(--sev-warn); }
  ul.findings li.sev-ok       { border-color: var(--sev-ok);   box-shadow: inset 4px 0 12px -8px var(--sev-ok); }
  ul.findings li.sev-info     { border-color: var(--sev-info); box-shadow: inset 4px 0 12px -8px var(--sev-info); }

  .badge {
    padding: 4px 12px; border-radius: 12px; font-size: .72rem;
    font-weight: bold; white-space: nowrap;
    text-transform: uppercase; letter-spacing: 1.2px;
  }
  .badge.critical { background: rgba(255,56,96,.15); color: var(--sev-crit); border: 1px solid var(--sev-crit); }
  .badge.warning  { background: rgba(255,204,0,.15); color: var(--sev-warn); border: 1px solid var(--sev-warn); }
  .badge.ok       { background: rgba(0,255,136,.15); color: var(--sev-ok);   border: 1px solid var(--sev-ok); }
  .badge.info     { background: rgba(0,212,255,.15); color: var(--sev-info); border: 1px solid var(--sev-info); }

  .f-body { flex: 1; }
  .f-title { font-weight: bold; margin-bottom: 4px; color: var(--text); }
  .f-detail { color: var(--muted); font-size: .9rem; }

  details.raw { margin-top: 14px; }
  details.raw summary {
    cursor: pointer; color: var(--accent); font-size: .85rem;
    padding: 8px 12px; border-radius: 6px;
    background: rgba(0,255,204,.05);
    border: 1px solid var(--border);
    letter-spacing: .5px;
  }
  details.raw summary:hover { background: rgba(0,255,204,.1); }
  details.raw pre {
    background: #000; border: 1px solid var(--border);
    padding: 14px; border-radius: 8px; max-height: 400px;
    overflow: auto; font-size: .78rem; color: #7fffb2;
    white-space: pre-wrap; word-break: break-word;
    font-family: "Consolas", "Cascadia Code", ui-monospace, monospace;
    margin-top: 10px;
  }

  footer {
    text-align: center; color: var(--muted);
    padding: 32px 20px; font-size: .85rem;
    border-top: 1px solid var(--border); margin-top: 32px;
    letter-spacing: 1px;
  }
  footer b { color: var(--primary); }
  .hidden { display: none !important; }

  @media print {
    nav.tabs, .toolbar { display: none; }
    details.raw[open] pre { max-height: none; }
    body { background: #fff; color: #000; }
  }
</style>
</head>
<body>
<header>
  <div class="header-inner">
    <div class="brand">
      <h1>🛡️ SentinelXS</h1>
      <div class="subtitle">$(t report_title)</div>
      <div class="meta">
        $(t label_hostname): <b>$(hostname)</b> &nbsp;·&nbsp;
        $(t label_kernel): $(uname -r) &nbsp;·&nbsp;
        $(t label_user): $(whoami) &nbsp;·&nbsp;
        $(t label_date): $(date '+%Y-%m-%d %H:%M:%S')
      </div>
    </div>
    <div class="score-circle">
      <div class="num">${SECURITY_SCORE}</div>
      <div class="label">$(t security_score)</div>
    </div>
  </div>
</header>

<div class="stats">
  <div class="stat crit"><div class="n">${COUNT_CRITICAL}</div><div class="lbl">🔴 $(t sev_critical)</div></div>
  <div class="stat warn"><div class="n">${COUNT_WARNING}</div><div class="lbl">🟡 $(t sev_warning)</div></div>
  <div class="stat ok"><div class="n">${COUNT_OK}</div><div class="lbl">🟢 $(t sev_ok)</div></div>
  <div class="stat info"><div class="n">${COUNT_INFO}</div><div class="lbl">🔵 $(t sev_info)</div></div>
</div>

<nav class="tabs">
HEAD

    for section in "${SECTION_ORDER[@]}"; do
        local title="${SECTION_META[$section|title]}"
        printf '<a href="#sec-%s">%s</a>' "$section" "$title"
    done

    cat <<TOOLBAR
</nav>

<div class="wrap">
  <div class="toolbar">
    <input type="text" id="search" placeholder="🔍 $(t search_placeholder)">
    <button onclick="window.print()">🖨️ $(t export_pdf)</button>
  </div>
TOOLBAR

    for section in "${SECTION_ORDER[@]}"; do
        local title="${SECTION_META[$section|title]}"
        echo "<section class=\"card\" id=\"sec-$section\">"
        echo "<h2>$title</h2>"

        local has_findings=0
        echo "<ul class=\"findings\">"
        for id in "${FINDING_IDS[@]}"; do
            if [ "${FINDINGS_SECTION[$id]}" = "$section" ]; then
                has_findings=1
                local sev="${FINDINGS_SEV[$id]}"
                local title_txt="${FINDINGS_TITLE[$id]}"
                local detail="${FINDINGS_DETAIL[$id]}"
                cat <<EOF
<li class="sev-$sev">
  <span class="badge $sev">$(t sev_$sev)</span>
  <div class="f-body">
    <div class="f-title">$title_txt</div>
    <div class="f-detail">$detail</div>
  </div>
</li>
EOF
            fi
        done
        [ $has_findings -eq 0 ] && echo "<li><div class=\"f-body\"><div class=\"f-detail\">—</div></div></li>"
        echo "</ul>"

        if [ -n "${SECTION_RAW[$section]}" ]; then
            echo "<details class=\"raw\">"
            echo "<summary>📄 $(t show_raw)</summary>"
            echo "<pre>"
            echo "${SECTION_RAW[$section]}" | _html_escape
            echo "</pre>"
            echo "</details>"
        fi

        echo "</section>"
    done

    cat <<FOOT
</div>

<footer>
  🛡️ <b>SentinelXS</b> v1.0.0 — $(t footer_note)
</footer>

<script>
  document.getElementById('search').addEventListener('input', function() {
    var q = this.value.trim().toLowerCase();
    document.querySelectorAll('section.card').forEach(function(s) {
      var match = !q || s.textContent.toLowerCase().includes(q);
      s.classList.toggle('hidden', !match);
    });
  });
</script>
</body>
</html>
FOOT
    } > "$out"

    echo -e "${C_GREEN}[✓] HTML: $out${C_RESET}"
}

# ============================================================
# JSON report
# ============================================================
generate_json_report() {
    local out="$OUTPUT_DIR/report.json"
    compute_security_score

    {
        echo "{"
        echo "  \"tool\": \"SentinelXS\","
        echo "  \"version\": \"1.0.0\","
        echo "  \"hostname\": \"$(hostname)\","
        echo "  \"kernel\": \"$(uname -r)\","
        echo "  \"user\": \"$(whoami)\","
        echo "  \"date\": \"$(date -Iseconds)\","
        echo "  \"security_score\": $SECURITY_SCORE,"
        echo "  \"counts\": {"
        echo "    \"critical\": $COUNT_CRITICAL,"
        echo "    \"warning\": $COUNT_WARNING,"
        echo "    \"ok\": $COUNT_OK,"
        echo "    \"info\": $COUNT_INFO"
        echo "  },"
        echo "  \"findings\": ["
        local first=1
        for id in "${FINDING_IDS[@]}"; do
            [ $first -eq 0 ] && echo ","
            first=0
            local title="${FINDINGS_TITLE[$id]//\"/\\\"}"
            local detail="${FINDINGS_DETAIL[$id]//\"/\\\"}"
            printf '    {"id":"%s","section":"%s","severity":"%s","title":"%s","detail":"%s"}' \
                "$id" "${FINDINGS_SECTION[$id]}" "${FINDINGS_SEV[$id]}" "$title" "$detail"
        done
        echo ""
        echo "  ]"
        echo "}"
    } > "$out"

    echo -e "${C_GREEN}[✓] JSON: $out${C_RESET}"
}

# ============================================================
# TXT report
# ============================================================
generate_txt_report() {
    local out="$OUTPUT_DIR/report.txt"
    compute_security_score

    {
        echo "==============================================="
        echo "SentinelXS - Linux Security Audit Report"
        echo "==============================================="
        echo "Host   : $(hostname)"
        echo "Kernel : $(uname -r)"
        echo "User   : $(whoami)"
        echo "Date   : $(date '+%Y-%m-%d %H:%M:%S')"
        echo "Score  : $SECURITY_SCORE/100"
        echo "-----------------------------------------------"
        echo "Critical: $COUNT_CRITICAL  |  Warning: $COUNT_WARNING  |  OK: $COUNT_OK  |  Info: $COUNT_INFO"
        echo ""

        for section in "${SECTION_ORDER[@]}"; do
            local title="${SECTION_META[$section|title]}"
            echo ""
            echo "### $title ###"
            echo ""
            for id in "${FINDING_IDS[@]}"; do
                if [ "${FINDINGS_SECTION[$id]}" = "$section" ]; then
                    local sev="${FINDINGS_SEV[$id]}"
                    local marker="[?]"
                    case "$sev" in
                        critical) marker="[!!]" ;;
                        warning)  marker="[!]"  ;;
                        ok)       marker="[+]"  ;;
                        info)     marker="[i]"  ;;
                    esac
                    echo "$marker ${FINDINGS_TITLE[$id]}"
                    echo "    ${FINDINGS_DETAIL[$id]}"
                fi
            done
        done
    } > "$out"

    echo -e "${C_GREEN}[✓] TXT: $out${C_RESET}"
}
