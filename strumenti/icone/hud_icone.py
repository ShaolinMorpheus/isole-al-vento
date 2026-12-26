"""Icone dell'interfaccia in partita (SVG -> PNG 96 px) in godot-3d/art/hud/. Bianche con bordo scuro: si leggono su blu e su oro."""
import os, subprocess
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../godot-3d/art/hud"); os.makedirs(OUT, exist_ok=True)
S = 'fill="none" stroke="#fff" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"'
I = {
 "pausa": '<rect x="26" y="20" width="16" height="56" rx="6" fill="#fff"/><rect x="54" y="20" width="16" height="56" rx="6" fill="#fff"/>',
 "aiuti": '<path d="M38 14h20v8l-3 4v12c14 5 21 15 21 26 0 12-10 20-28 20S20 76 20 64c0-11 7-21 21-26V26l-3-4z" fill="#fff"/><path d="M48 48v26M35 61h26" stroke="#e0455a" stroke-width="9" stroke-linecap="round"/>',
 "centra": f'<circle cx="48" cy="48" r="24" {S}/><path d="M48 12v18M48 66v18M12 48h18M66 48h18" {S}/><circle cx="48" cy="48" r="6" fill="#fff"/>',
 "annulla": f'<path d="M34 22 16 40l18 18" {S}/><path d="M18 40h38c14 0 22 9 22 20s-8 18-20 18H36" {S}/>',
 "suono": f'<path d="M14 38h16l20-16v52L30 58H14z" fill="#fff"/><path d="M62 34c8 8 8 20 0 28M72 24c14 14 14 34 0 48" {S}/>',
 "muto": f'<path d="M14 38h16l20-16v52L30 58H14z" fill="#fff"/><path d="M62 38l20 20M82 38 62 58" {S}/>',
 "fine": f'<path d="M26 14h44M26 82h44" {S}/><path d="M32 16v12c0 10 14 12 14 20S32 58 32 68v12h32V68c0-10-14-12-14-20s14-10 14-20V16z" fill="#fff"/>',
 "recluta": f'<path d="M20 50c0-20 10-32 24-32s24 12 24 32v6H20z" fill="#fff"/><path d="M44 30v26" stroke="#1c4d84" stroke-width="7"/><path d="M14 62h60" {S}/><path d="M72 66v22M61 77h22" stroke="#7dff8a" stroke-width="9" stroke-linecap="round"/>',
 "esci": f'<path d="M48 16H22v64h26M42 48h40M66 32l16 16-16 16" {S}/>',
 "riavvia": f'<path d="M76 30v18H58" {S}/><path d="M74 46A28 28 0 1 0 70 64" {S}/>',
 "play": '<path d="M30 16 78 48 30 80z" fill="#fff" stroke="#fff" stroke-width="6" stroke-linejoin="round"/>',
 "condividi": f'<path d="M66 24 30 46l36 24" {S}/><circle cx="70" cy="22" r="11" fill="#fff"/><circle cx="26" cy="48" r="11" fill="#fff"/><circle cx="70" cy="74" r="11" fill="#fff"/>',
 "ob_stations": f'<path d="M48 42v42M32 84h32" {S}/><path d="M48 42 24 30M48 42l26-10M48 42l4-24" {S}/><circle cx="22" cy="29" r="9" fill="#fff"/><circle cx="76" cy="31" r="9" fill="#fff"/><circle cx="53" cy="16" r="9" fill="#fff"/>',
 "ob_elim": '<path d="M48 12c-20 0-34 14-34 32 0 11 5 18 12 23v13h44V67c7-5 12-12 12-23 0-18-14-32-34-32z" fill="#fff"/><circle cx="35" cy="45" r="9" fill="#1c4d84"/><circle cx="61" cy="45" r="9" fill="#1c4d84"/><path d="M48 54l-5 9h10z" fill="#1c4d84"/><path d="M41 70v10M55 70v10" stroke="#1c4d84" stroke-width="4"/>',
 "ob_survive": '<path d="M48 10 80 22v24c0 20-14 34-32 42C30 80 16 66 16 46V22z" fill="#fff"/><path d="M48 24v50c-10-6-19-16-19-29V31z" fill="#9cc4ee"/>',
 "ob_boss": '<path d="M12 28l18 16 18-28 18 28 18-16-8 48H20z" fill="#fff" stroke="#fff" stroke-width="5" stroke-linejoin="round"/><circle cx="48" cy="58" r="7" fill="#e0455a"/>',
 "ob_reach": f'<path d="M26 12v74" {S}/><path d="M30 16h46L64 32l12 16H30z" fill="#fff" stroke="#fff" stroke-width="4" stroke-linejoin="round"/>',
 "ob_carry": f'<rect x="16" y="28" width="64" height="52" rx="6" fill="#fff"/><path d="M16 46h64M48 28v52" stroke="#1c4d84" stroke-width="6"/>',
 "ok": '<circle cx="48" cy="48" r="40" fill="#41b95c"/><path d="M28 49l14 14 27-30" fill="none" stroke="#fff" stroke-width="11" stroke-linecap="round" stroke-linejoin="round"/>',
 "no": '<circle cx="48" cy="48" r="38" fill="#0b2a4a" fill-opacity=".55" stroke="#8fb2d6" stroke-width="5"/>',
 "abil": '<path d="M54 8 22 54h20l-6 34 38-50H52z" fill="#ffe066" stroke="#fff" stroke-width="5" stroke-linejoin="round"/>',
}
for n, b in I.items():
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><defs><filter id="o" x="-20%" y="-20%" width="140%" height="140%"><feMorphology in="SourceAlpha" operator="dilate" radius="2.6" result="d"/><feFlood flood-color="#0a2440" flood-opacity=".85"/><feComposite in2="d" operator="in" result="e"/><feOffset in="e" dy="1.5" result="f"/><feMerge><feMergeNode in="f"/><feMergeNode in="SourceGraphic"/></feMerge></filter></defs><g filter="url(#o)">{b}</g></svg>'
    subprocess.run(["rsvg-convert", "-w", "96", "-h", "96", "-o", f"{OUT}/{n}.png"], input=svg.encode(), check=True)
print(len(I))
