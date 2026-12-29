#!/usr/bin/env python3
"""v179: проверка формулы Global.apply_card_balance (ветка игрока) на новых данных.
Порт GDScript-логики на Python; проверяет: (1) неподвижную точку — для карт базы
formula(сырые) == сырые на 1-м уровне у редкой карты без скрытой стороны;
(2) итоговые статы по уровням/редкости/стороне; (3) врагов против новой силы игрока."""
import glob, os, re, sys, math

W, B2, B3 = 3.5, 162.5, 195.0
TMIN, TMAX, SPREAD = 13, 18, 50.0
FLOOR2, FLOOR3 = 0.40, 0.35
RAR = [0.93, 1.0, 1.07]
ATTACK_SIDE = {18, 20}   # TEEN, PETITE
DEFENSE_SIDE = {17, 19}  # MILF, CURVY

def rha(x): return int(math.floor(x + 0.5))
def rha_signed(x): return int(math.floor(x + 0.5)) if x >= 0 else -int(math.floor(-x + 0.5))

def formula(raw_attack, raw_front, raw_top, raw_back, level=1, rarity=1, traits=()):
    level_mult = 1.2 ** (level - 1); rarity_mult = RAR[rarity]
    a_side = any(t in ATTACK_SIDE for t in traits); d_side = any(t in DEFENSE_SIDE for t in traits)
    if a_side and d_side: d_side = False
    atk_mult = 1.17 if a_side else (0.83 if d_side else 1.0)
    def_mult = 0.83 if a_side else (1.17 if d_side else 1.0)
    raw_front, raw_top, raw_back = int(raw_front), int(raw_top), int(raw_back)
    statless = raw_attack <= 0 and raw_front <= 0 and raw_top <= 0 and raw_back <= 0
    zone_count = 3 if raw_back > 0 else 2
    budget = B3 if zone_count == 3 else B2
    zsum = raw_front + raw_top + raw_back
    share_ref = W * 15.0 / budget
    share = share_ref
    if zsum > 0:
        share = raw_attack / max(1.0, raw_attack + zsum / W)
    tier = max(TMIN, min(TMAX, rha(15.0 + (share - share_ref) * SPREAD)))
    attack = max(4, min(60, rha(tier * level_mult * rarity_mult * atk_mult)))
    zone_total = budget - W * tier
    props = ["front", "top", "back"]; raws = [raw_front, raw_top, raw_back]
    exists = [raw_front > 0, raw_top > 0, raw_back > 0]
    if statless:
        exists = [True, True, False]; raws = [1, 1, 0]; zsum = 2
    floor = FLOOR3 if zone_count == 3 else FLOOR2
    weights = [0.0, 0.0, 0.0]; wsum = 0.0
    for i in range(3):
        if not exists[i]: continue
        weights[i] = max(floor, raws[i] / zsum); wsum += weights[i]
    out = {"attack": attack}
    for i in range(3):
        if not exists[i]:
            out[props[i]] = 0; continue
        v = rha(zone_total * (weights[i] / max(0.001, wsum)) * level_mult * rarity_mult * def_mult)
        out[props[i]] = max(20, min(150, v))
    return out

def get(s, key):
    m = re.search(r'^' + re.escape(key) + r' = (-?\d+)', s, re.M)
    return int(m.group(1)) if m else 0

folder = sys.argv[1]
bad = 0; n = 0; tiers = {}
for path in sorted(glob.glob(os.path.join(folder, "*.tres"))):
    s = open(path, encoding="utf-8").read()
    if get(s, "defense") > 0: continue
    name = os.path.basename(path)[:-5]
    raw = [get(s, k) or 0 for k in ("attack", "def_front", "def_top", "def_back")]
    traits = [int(x) for x in (re.search(r'^card_traits = \[([^\]]*)\]', s, re.M) or [None, ""])[1].split(",") if x.strip()]
    rarity = get(s, "rarity")
    res = formula(*raw, level=1, rarity=1, traits=())
    n += 1
    if [res["attack"], res["front"], res["top"], res["back"]] != raw:
        bad += 1; print("NOT FIXED POINT:", name, raw, res)
    tiers.setdefault(raw[0], []).append(name)
print(f"неподвижная точка: {n - bad}/{n} карт")
print("тиры атаки:", {k: len(v) for k, v in sorted(tiers.items())})

print("\n=== ИТОГОВЫЕ СТАТЫ (уровень / редкость / сторона) ===")
samples = [("базовая 15/55/55", (15, 55, 55, 0), ()), ("атакующая 18/50/50", (18, 50, 50, 0), ()),
           ("защитная 13/59/59", (13, 59, 59, 0), ()), ("3 зоны 14/49/49/49", (14, 49, 49, 49), ()),
           ("Riley 18/44×3 + teen/petite", (18, 44, 44, 44), (18, 20)), ("Angela 13/59 + curvy/milf", (13, 59, 59, 0), (17,)),
           ("Serenity 15/44/66", (15, 44, 66, 0), ())]
for label, raw, tr in samples:
    row = []
    for lvl in (1, 2, 3):
        r = formula(*raw, level=lvl, rarity=1, traits=tr)
        row.append(f"L{lvl}: {r['attack']}/{r['front']}/{r['top']}" + (f"/{r['back']}" if r['back'] else ""))
    r0 = formula(*raw, level=1, rarity=0, traits=tr); r2 = formula(*raw, level=1, rarity=2, traits=tr)
    print(f"{label:32} " + "  ".join(row) + f"   | редкости: обычная {r0['attack']}/{r0['front']}  золотая {r2['attack']}/{r2['front']}")

print("\n=== Задняя защита с 3-го уровня (Elsa 13/59/59, L3 def_back=59) ===")
for lvl, raw in ((2, (13, 59, 59, 0)), (3, (13, 59, 59, 59))):
    r = formula(*raw, level=lvl); print(f"  L{lvl}: {r['attack']}/{r['front']}/{r['top']}/{r['back']}")

print("\n=== ВРАГИ против базовой карты 15 атаки / зона 55 и защитной 13/59 ===")
EN = {"Freddy_Gong": (6, 15, 1), "Jason_Luv": (5, 18, 3), "Louie_Smalls": (6, 20, 1), "Hollywood_Cash": (12, 15, 3),
      "Damion_Dayski": (14, 40, 1), "Dredd": (24, 55, 1), "Prince_Yahshua": (10, 80, 1), "Jason_Brown": (6, 90, 3),
      "Isiah_Maxwell": (8, 80, 3), "Jax_Slayher": (18, 70, 1), "Rob_Piper": (14, 90, 1)}
for k, (a, hp, hits) in EN.items():
    print(f"  {k:16} {a:>2}×{hits}={a*hits:>2}/ход  HP {hp:>2}  → ударов убить (15/18/13 атк): {math.ceil(hp/15)}/{math.ceil(hp/18)}/{math.ceil(hp/13)};"
          f" зона 55 держит {math.ceil(55/(a*hits))} ход(а), зона 59 — {math.ceil(59/(a*hits))}")
