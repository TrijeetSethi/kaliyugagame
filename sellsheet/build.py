#!/usr/bin/env python3
"""
KALI YUGA - SELL SHEET BUILDER  (cross-platform: Windows / macOS / Linux)

Rebuilds Kali-Yuga-Sell-Sheet.pdf and .png from Kali-Yuga-Sell-Sheet.html
after you swap art in ./assets or edit the HTML.

It drives a Chromium-based browser (Microsoft Edge, Google Chrome, or
Chromium) in headless mode - whichever it finds. No Python packages needed.

USAGE:   python build.py
Run it from anywhere; it always renders the HTML sitting next to this script.
"""
import os, sys, shutil, subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
HTML = os.path.join(HERE, "Kali-Yuga-Sell-Sheet.html")
PDF  = os.path.join(HERE, "Kali-Yuga-Sell-Sheet.pdf")
PNG  = os.path.join(HERE, "Kali-Yuga-Sell-Sheet.png")

# 300 DPI on an 8.5x11" page = 2550x3300 px.
# The page is 816x1056 CSS px (96 DPI); scale 300/96 = 3.125 to hit 300 DPI.
SCALE = "3.125"
WINDOW = "816,1056"

def find_browser():
    for name in ("msedge", "microsoft-edge", "google-chrome",
                 "google-chrome-stable", "chromium", "chromium-browser", "chrome"):
        p = shutil.which(name)
        if p:
            return p
    for c in (
        r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
        r"C:\Program Files\Microsoft\Edge\Application\msedge.exe",
        r"C:\Program Files\Google\Chrome\Application\chrome.exe",
        r"C:\Program Files (x86)\Google\Chrome\Application\chrome.exe",
        "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge",
        "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
        "/Applications/Chromium.app/Contents/MacOS/Chromium",
    ):
        if os.path.exists(c):
            return c
    return None

def main():
    if not os.path.exists(HTML):
        sys.exit("[X] HTML not found next to this script: " + HTML)
    browser = find_browser()
    if not browser:
        sys.exit("[X] No Edge / Chrome / Chromium found. Install one and retry.")
    print("Using browser:", browser)

    profile = os.path.join(os.environ.get("TEMP") or "/tmp", "kaliyuga_render")
    common = [browser, "--headless", "--disable-gpu", "--no-first-run",
              "--no-default-browser-check", "--disable-background-networking",
              "--disable-sync", "--disable-extensions", "--disable-component-update",
              "--user-data-dir=" + profile, "--virtual-time-budget=5000"]

    print("[1/2] Building print-ready PDF (US Letter 8.5 x 11) ...")
    subprocess.run(common + ["--no-pdf-header-footer",
                             "--print-to-pdf=" + PDF, HTML], check=False)

    print("[2/2] Building high-res PNG (300 DPI, 2550 x 3300) ...")
    subprocess.run(common + ["--hide-scrollbars",
                             "--force-device-scale-factor=" + SCALE,
                             "--window-size=" + WINDOW,
                             "--screenshot=" + PNG, HTML], check=False)

    print("Done:")
    print("   PDF:", "OK" if os.path.exists(PDF) else "FAIL", "->", PDF)
    print("   PNG:", "OK" if os.path.exists(PNG) else "FAIL", "->", PNG)

if __name__ == "__main__":
    main()
