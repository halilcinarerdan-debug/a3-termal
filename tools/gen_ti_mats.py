#!/usr/bin/env python3
"""
addons/main/data/rti_ti_cloth_<1..9>.rvmat dosyalarini uretir: giysi termal malzemeleri.

Her biri yalnizca StageTI iceren, prosedurel termal dokulu bir malzemedir:
    R = gunes isinmasi (sabit 0.25), A = metabolizma (seviye / 10)
Termal goruntude giysi bu malzemeyle cizilir; kafa / yuz ayri model oldugu icin oyunun kendi (sicak) degeri kalir.

    python3 tools/gen_ti_mats.py
"""
import os

SUN = 0.25
TEMPLATE = """// OTOMATIK URETILDI: tools/gen_ti_mats.py
// RTI giysi termal malzemesi, seviye {lvl} (metabolizma {a}). Yalnizca termaldeyken yerel uygulanir (RTI_fnc_matTick).
// StageTI: R = gunes isinmasi, G = motor, B = hareketli parca, A = metabolizma (BI wiki: Thermal Imaging Maps).
ambient[] = {{1,1,1,1}};
diffuse[] = {{1,1,1,1}};
forcedDiffuse[] = {{0,0,0,0}};
emmisive[] = {{0,0,0,1}};
specular[] = {{0,0,0,1}};
specularPower = 1;
PixelShaderID = "Normal";
VertexShaderID = "Basic";
class StageTI
{{
    texture = "#(argb,8,8,3)color({sun},0,0,{a})";
}};
"""

out_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "addons", "main", "data")
for lvl in range(1, 10):
    a = f"{lvl / 10:.1f}"
    with open(os.path.join(out_dir, f"rti_ti_cloth_{lvl}.rvmat"), "w", newline="\n") as f:
        f.write(TEMPLATE.format(lvl=lvl, a=a, sun=SUN))
print("yazildi: 9 malzeme")
