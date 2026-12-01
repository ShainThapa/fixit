"""Draws the seeded store products as flat illustrations (512x512 SVG).

Run from this folder:  python3 draw.py   (writes <slug>.svg next to it)
PNG files are made from these with:  qlmanage -t -s 512 -o . *.svg
"""

BG, RING = "#F2FAF6", "#DFF3EA"
GREEN, DARK = "#1B7F5A", "#12372A"
STEEL, STEEL_D, STEEL_L = "#B8C2BE", "#7E8A85", "#E4EAE7"
WHITE, YELLOW, BLUE, COPPER, RED = "#FFFFFF", "#F2B84B", "#4A90C2", "#C8733A", "#D9534F"


def frame(body: str) -> str:
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">'
        f'<rect width="512" height="512" fill="{BG}"/>'
        f'<circle cx="256" cy="256" r="196" fill="{RING}"/>'
        '<ellipse cx="256" cy="420" rx="130" ry="14" fill="#000" opacity="0.06"/>'
        f"{body}</svg>"
    )


PRODUCTS = {
    # Taps & fittings
    "chrome-bib-tap": f"""
      <rect x="120" y="190" width="60" height="70" rx="10" fill="{STEEL_D}"/>
      <rect x="170" y="200" width="170" height="50" rx="25" fill="{STEEL}"/>
      <path d="M300 225 h40 a40 40 0 0 1 40 40 v70 h-46 v-60 a10 10 0 0 0 -10 -10 h-24z" fill="{STEEL}"/>
      <rect x="334" y="330" width="46" height="18" rx="6" fill="{STEEL_D}"/>
      <rect x="235" y="150" width="30" height="52" rx="6" fill="{STEEL_D}"/>
      <rect x="190" y="132" width="120" height="26" rx="13" fill="{GREEN}"/>
      <path d="M357 360 q0 22 0 34" stroke="{BLUE}" stroke-width="10" stroke-linecap="round" fill="none"/>
      <rect x="182" y="210" width="120" height="10" rx="5" fill="{WHITE}" opacity="0.6"/>""",
    "pvc-pipe-fittings-set": f"""
      <path d="M140 300 v-90 a40 40 0 0 1 40 -40 h70 v56 h-56 a10 10 0 0 0 -10 10 v64z" fill="{WHITE}" stroke="{STEEL_D}" stroke-width="6"/>
      <rect x="260" y="250" width="130" height="56" rx="8" fill="{WHITE}" stroke="{STEEL_D}" stroke-width="6"/>
      <rect x="297" y="200" width="56" height="60" rx="8" fill="{WHITE}" stroke="{STEEL_D}" stroke-width="6"/>
      <rect x="180" y="320" width="120" height="50" rx="10" fill="{WHITE}" stroke="{STEEL_D}" stroke-width="6"/>
      <rect x="226" y="320" width="28" height="50" fill="{RING}"/>
      <rect x="244" y="158" width="20" height="80" rx="4" fill="{GREEN}"/>""",
    "teflon-thread-seal-tape": f"""
      <circle cx="200" cy="270" r="78" fill="{WHITE}" stroke="{STEEL}" stroke-width="6"/>
      <circle cx="200" cy="270" r="32" fill="{RING}" stroke="{STEEL_D}" stroke-width="6"/>
      <circle cx="320" cy="250" r="64" fill="{WHITE}" stroke="{STEEL}" stroke-width="6"/>
      <circle cx="320" cy="250" r="26" fill="{RING}" stroke="{STEEL_D}" stroke-width="6"/>
      <path d="M270 300 q60 40 120 20 l10 26 q-70 26 -134 -18z" fill="{WHITE}" stroke="{STEEL}" stroke-width="4"/>
      <rect x="130" y="180" width="60" height="16" rx="8" fill="{GREEN}"/>""",
    "flexible-connection-pipe-18": f"""
      <path d="M150 170 C 150 330, 360 190, 362 342" stroke="{STEEL_D}" stroke-width="34" fill="none" stroke-linecap="round"/>
      <path d="M150 170 C 150 330, 360 190, 362 342" stroke="{STEEL}" stroke-width="24" fill="none" stroke-dasharray="6 6"/>
      <rect x="122" y="128" width="56" height="50" rx="8" fill="{GREEN}"/>
      <rect x="334" y="336" width="56" height="50" rx="8" fill="{GREEN}"/>
      <rect x="132" y="140" width="36" height="6" fill="{WHITE}" opacity="0.6"/>
      <rect x="344" y="348" width="36" height="6" fill="{WHITE}" opacity="0.6"/>""",
    "angle-valve": f"""
      <rect x="196" y="250" width="120" height="70" rx="14" fill="{STEEL}"/>
      <rect x="226" y="180" width="60" height="80" rx="10" fill="{STEEL}"/>
      <rect x="130" y="264" width="76" height="42" rx="8" fill="{STEEL_D}"/>
      <rect x="234" y="320" width="44" height="70" rx="8" fill="{STEEL_D}"/>
      <rect x="196" y="150" width="120" height="36" rx="18" fill="{RED}"/>
      <rect x="208" y="262" width="96" height="10" rx="5" fill="{WHITE}" opacity="0.6"/>""",
    "waterproof-silicone-sealant-280-ml": f"""
      <rect x="150" y="200" width="200" height="90" rx="12" fill="{WHITE}" stroke="{STEEL_D}" stroke-width="6"/>
      <rect x="150" y="200" width="70" height="90" rx="12" fill="{GREEN}"/>
      <path d="M350 225 l90 15 v12 l-90 15z" fill="{STEEL}"/>
      <rect x="96" y="232" width="56" height="26" rx="6" fill="{STEEL_D}"/>
      <rect x="236" y="222" width="90" height="10" rx="5" fill="{STEEL}"/>
      <rect x="236" y="244" width="70" height="10" rx="5" fill="{STEEL}"/>
      <path d="M150 330 q40 -20 80 0 t80 0 t60 0" stroke="{WHITE}" stroke-width="16" fill="none" stroke-linecap="round"/>""",
    # Wires & switches
    "2-5-mm-copper-wire-10-m": f"""
      <ellipse cx="256" cy="262" rx="120" ry="110" fill="none" stroke="{COPPER}" stroke-width="22"/>
      <ellipse cx="256" cy="262" rx="96" ry="86" fill="none" stroke="#B5612C" stroke-width="18"/>
      <ellipse cx="256" cy="262" rx="74" ry="64" fill="none" stroke="{COPPER}" stroke-width="16"/>
      <rect x="196" y="234" width="120" height="56" rx="10" fill="{GREEN}"/>
      <rect x="212" y="252" width="88" height="10" rx="5" fill="{WHITE}" opacity="0.8"/>
      <path d="M360 300 q40 30 60 80" stroke="{COPPER}" stroke-width="14" fill="none" stroke-linecap="round"/>""",
    "modular-switch-6a": f"""
      <rect x="146" y="150" width="220" height="220" rx="28" fill="{WHITE}" stroke="{STEEL}" stroke-width="6"/>
      <rect x="186" y="190" width="140" height="140" rx="18" fill="{STEEL_L}"/>
      <rect x="216" y="208" width="80" height="104" rx="12" fill="{WHITE}" stroke="{STEEL}" stroke-width="5"/>
      <rect x="230" y="222" width="52" height="40" rx="8" fill="{GREEN}"/>
      <circle cx="256" cy="292" r="6" fill="{STEEL_D}"/>""",
    "5-pin-16a-socket": f"""
      <rect x="146" y="150" width="220" height="220" rx="28" fill="{WHITE}" stroke="{STEEL}" stroke-width="6"/>
      <circle cx="256" cy="262" r="74" fill="{STEEL_L}"/>
      <circle cx="256" cy="226" r="14" fill="{DARK}"/>
      <circle cx="222" cy="280" r="12" fill="{DARK}"/>
      <circle cx="290" cy="280" r="12" fill="{DARK}"/>
      <circle cx="230" cy="246" r="7" fill="{DARK}"/>
      <circle cx="282" cy="246" r="7" fill="{DARK}"/>
      <rect x="316" y="166" width="34" height="20" rx="6" fill="{GREEN}"/>""",
    "led-bulb-12w": f"""
      <circle cx="256" cy="220" r="96" fill="{WHITE}" stroke="{STEEL}" stroke-width="6"/>
      <path d="M200 290 h112 l-14 40 h-84z" fill="{WHITE}" stroke="{STEEL}" stroke-width="6"/>
      <rect x="212" y="330" width="88" height="56" rx="10" fill="{STEEL}"/>
      <rect x="212" y="344" width="88" height="8" fill="{STEEL_D}"/>
      <rect x="212" y="364" width="88" height="8" fill="{STEEL_D}"/>
      <path d="M236 386 h40 l-8 18 h-24z" fill="{DARK}"/>
      <path d="M232 230 l24 -40 l24 40" stroke="{YELLOW}" stroke-width="10" fill="none" stroke-linecap="round"/>
      <g stroke="{YELLOW}" stroke-width="10" stroke-linecap="round"><path d="M256 98 v-22"/><path d="M144 150 l-18 -14"/><path d="M368 150 l18 -14"/></g>""",
    "mcb-32a-double-pole": f"""
      <rect x="156" y="140" width="96" height="240" rx="12" fill="{WHITE}" stroke="{STEEL}" stroke-width="6"/>
      <rect x="260" y="140" width="96" height="240" rx="12" fill="{WHITE}" stroke="{STEEL}" stroke-width="6"/>
      <rect x="180" y="220" width="152" height="60" rx="10" fill="{DARK}"/>
      <rect x="194" y="232" width="124" height="36" rx="8" fill="{GREEN}"/>
      <rect x="176" y="160" width="56" height="14" rx="7" fill="{STEEL}"/>
      <rect x="280" y="160" width="56" height="14" rx="7" fill="{STEEL}"/>
      <rect x="186" y="320" width="36" height="20" rx="4" fill="{RED}"/>
      <rect x="290" y="320" width="36" height="20" rx="4" fill="{RED}"/>""",
    # Cleaning supplies
    "bathroom-cleaner-1-l": f"""
      <path d="M190 210 h130 v170 a20 20 0 0 1 -20 20 h-90 a20 20 0 0 1 -20 -20z" fill="{BLUE}"/>
      <rect x="226" y="160" width="60" height="54" rx="8" fill="{WHITE}" stroke="{STEEL}" stroke-width="5"/>
      <path d="M232 160 h80 l30 -24 h-40 l-14 -16 h-56z" fill="{GREEN}"/>
      <rect x="204" y="256" width="102" height="90" rx="10" fill="{WHITE}"/>
      <path d="M232 300 q24 -36 48 0 q-24 30 -48 0z" fill="{BLUE}" opacity="0.6"/>""",
    "floor-cleaner-concentrate-2-l": f"""
      <path d="M160 200 h170 a20 20 0 0 1 20 20 v160 a20 20 0 0 1 -20 20 h-170 a20 20 0 0 1 -20 -20 v-160 a20 20 0 0 1 20 -20z" fill="{GREEN}"/>
      <path d="M300 200 v-40 a20 20 0 0 1 20 -20 h20 a20 20 0 0 1 20 20 v60" fill="none" stroke="{DARK}" stroke-width="18"/>
      <rect x="180" y="160" width="56" height="44" rx="8" fill="{YELLOW}"/>
      <rect x="170" y="250" width="150" height="100" rx="12" fill="{WHITE}"/>
      <path d="M200 310 h90 M200 286 h60" stroke="{GREEN}" stroke-width="12" stroke-linecap="round"/>""",
    "microfibre-cloths-pack-of-6": f"""
      <rect x="140" y="300" width="232" height="56" rx="14" fill="{BLUE}"/>
      <rect x="150" y="250" width="216" height="56" rx="14" fill="{YELLOW}"/>
      <rect x="160" y="200" width="200" height="56" rx="14" fill="{GREEN}"/>
      <rect x="170" y="150" width="184" height="56" rx="14" fill="#E58FB0"/>
      <path d="M170 178 h184" stroke="{WHITE}" stroke-width="4" stroke-dasharray="8 8" opacity="0.7"/>
      <path d="M160 228 h200" stroke="{WHITE}" stroke-width="4" stroke-dasharray="8 8" opacity="0.7"/>""",
    "drain-cleaner-granules-500-g": f"""
      <path d="M180 190 h152 l-12 200 a16 16 0 0 1 -16 14 h-96 a16 16 0 0 1 -16 -14z" fill="{WHITE}" stroke="{STEEL}" stroke-width="6"/>
      <rect x="168" y="160" width="176" height="40" rx="10" fill="{RED}"/>
      <rect x="196" y="236" width="120" height="96" rx="10" fill="{YELLOW}"/>
      <path d="M226 300 l30 -40 l30 40z" fill="{DARK}"/>
      <circle cx="256" cy="312" r="5" fill="{DARK}"/>""",
    "water-tank-cleaning-kit": f"""
      <path d="M160 230 h192 l-20 150 a16 16 0 0 1 -16 14 h-120 a16 16 0 0 1 -16 -14z" fill="{BLUE}"/>
      <path d="M170 230 q86 -110 172 0" fill="none" stroke="{STEEL_D}" stroke-width="10"/>
      <rect x="150" y="220" width="212" height="22" rx="11" fill="#3B7DAA"/>
      <rect x="300" y="110" width="22" height="170" rx="10" fill="{GREEN}" transform="rotate(20 311 195)"/>
      <rect x="270" y="80" width="80" height="44" rx="10" fill="{YELLOW}" transform="rotate(20 310 102)"/>
      <path d="M200 300 q56 30 112 0" stroke="{WHITE}" stroke-width="10" fill="none" opacity="0.6"/>""",
    # Small tools
    "adjustable-wrench-10": f"""
      <g transform="rotate(-35 256 256)">
        <rect x="236" y="190" width="40" height="230" rx="20" fill="{STEEL}"/>
        <path d="M196 120 h120 v60 a20 20 0 0 1 -20 20 h-80 a20 20 0 0 1 -20 -20z" fill="{STEEL_D}"/>
        <rect x="236" y="96" width="40" height="64" fill="{RING}"/>
        <rect x="244" y="330" width="24" height="80" rx="12" fill="{GREEN}"/>
        <rect x="226" y="206" width="60" height="16" rx="8" fill="{DARK}"/>
      </g>""",
    "screwdriver-set-12-in-1": f"""
      <g transform="rotate(-30 256 256)">
        <rect x="222" y="250" width="68" height="150" rx="30" fill="{GREEN}"/>
        <rect x="236" y="270" width="12" height="110" rx="6" fill="{WHITE}" opacity="0.5"/>
        <rect x="246" y="130" width="20" height="130" rx="6" fill="{STEEL}"/>
        <path d="M246 130 l10 -26 l10 26z" fill="{STEEL_D}"/>
      </g>
      <g fill="{STEEL_D}"><rect x="320" y="300" width="16" height="44" rx="4"/><rect x="346" y="300" width="16" height="44" rx="4"/><rect x="372" y="300" width="16" height="44" rx="4"/></g>
      <rect x="310" y="340" width="90" height="26" rx="8" fill="{DARK}"/>""",
    "voltage-tester-pen": f"""
      <g transform="rotate(-40 256 256)">
        <rect x="228" y="150" width="56" height="200" rx="20" fill="{YELLOW}"/>
        <rect x="236" y="200" width="40" height="70" rx="12" fill="{WHITE}" opacity="0.7"/>
        <circle cx="256" cy="232" r="12" fill="{RED}"/>
        <rect x="248" y="70" width="16" height="86" fill="{STEEL}"/>
        <path d="M248 70 l8 -24 l8 24z" fill="{STEEL_D}"/>
        <rect x="244" y="320" width="24" height="40" rx="6" fill="{DARK}"/>
      </g>""",
    "plunger-with-long-handle": f"""
      <rect x="244" y="96" width="24" height="210" rx="12" fill="#A0703E"/>
      <path d="M150 380 q0 -90 106 -90 q106 0 106 90z" fill="{RED}"/>
      <rect x="140" y="372" width="232" height="22" rx="11" fill="#B8423E"/>
      <rect x="236" y="282" width="40" height="22" rx="6" fill="{DARK}"/>
      <path d="M180 360 q20 -40 60 -54" stroke="{WHITE}" stroke-width="10" fill="none" opacity="0.4" stroke-linecap="round"/>""",
}

if __name__ == "__main__":
    for slug, body in PRODUCTS.items():
        with open(f"{slug}.svg", "w") as f:
            f.write(frame(body))
    print(len(PRODUCTS), "drawings")
