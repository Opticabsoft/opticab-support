# Scoate brandingul RustDesk din interfata (pastreaza doar nota de licenta AGPL in "Despre").
import re, sys
SITE = "https://clarsoft.ro"

def edit(path, pairs, regex=False):
    s = open(path, encoding="utf-8").read()
    for old, new in pairs:
        if regex:
            s2, n = re.subn(old, new, s, count=1)
        else:
            n = s.count(old); s2 = s.replace(old, new)
        if n == 0:
            sys.exit(f"EROARE: nu gasesc in {path}: {old!r}")
        s = s2
    open(path, "w", encoding="utf-8").write(s)

edit("src/lang.rs", [('s = s.replace("RustDesk", &app_name);', 's = s.replace("RustDesk", "ClarSoft Support");')])
edit("flutter/lib/common.dart", [
    ('if (bind.mainGetBuildinOption(key: "hide-powered-by-me") == \'Y\') {', 'if (true) {'),
])
edit("flutter/lib/desktop/widgets/tabbar_widget.dart", [(r'const Text\(\s*"RustDesk",', 'const Text(\n                              "ClarSoft Support",')], regex=True)
edit("flutter/lib/desktop/pages/desktop_setting_page.dart", [
    ("translate('About RustDesk')", "'Despre ClarSoft Support'"),
    ("https://rustdesk.com/privacy.html", SITE),
    ("launchUrlString('https://rustdesk.com')", f"launchUrlString('{SITE}')"),
    ("'Copyright © ${DateTime.now().toString().substring(0, 4)} Purslane Tech Pte. Ltd.\\n$license'",
     "'ClarSoft Support. Bazat pe RustDesk (AGPL-3.0), Copyright Purslane Tech Pte. Ltd.\\nCod sursa: github.com/rustdesk/rustdesk'"),
])
edit("flutter/lib/desktop/pages/install_page.dart", [("https://rustdesk.com/privacy.html", SITE)])
edit("flutter/windows/runner/Runner.rc", [
    (r'"CompanyName", "[^"]*"', '"CompanyName", "ClarSoft"'),
    (r'"LegalCopyright", "[^"]*"', '"LegalCopyright", "ClarSoft Support, bazat pe RustDesk (AGPL-3.0)"'),
    (r'"InternalName", "rustdesk"', '"InternalName", "ClarSoftSupport"'),
], regex=True)
print("UI ClarSoft aplicat.")
