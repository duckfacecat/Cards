#!/usr/bin/env python3
"""v179: ПЕРЕБАЛАНС АТАК И ЗАЩИТ ВСЕХ КАРТ (GameData/Cards/*.tres).

Игрок: сырые статы уровня 1 приводятся к «бюджету» (в пунктах защиты, атака
стоит 3.5 пункта): 2 зоны — 162.5 (базовая карта 15/55/55), 3 зоны — 195
(+20% за заднюю защиту — она даёт третью линию блокирования). Доля атаки
берётся из СЫРОЙ формы карты (атака против защит) и сжимается в тиры 13–18;
защиты делят бюджет между существующими зонами (перекос не сильнее 60/40).
Форма карты сохраняется: «атакующая» остаётся атакующей, «защитная» — защитной.
Редкость (×0.93/1.0/1.07), уровень (×1.2 за уровень) и скрытая сторона
(±17%) по-прежнему применяет формула Global.apply_card_balance — в данные
не вшиваются. Записанные значения — неподвижная точка формулы: то, что видно
в редакторе (ур. 1, редкая карта без скрытой стороны), то и будет в бою.

Враг: в бой идут сырые значения (формула врагов не применяет), поэтому им —
проектная шкала по ролям под новую силу карт игрока (атака 13–18, зоны 50–59).

Запуск: python3 rebalance_cards.py <папка GameData/Cards> [--apply]
Без --apply — только таблица «было → стало»."""
import glob, os, re, sys, math

def rha(x):
    """Округление «половина — от нуля», как roundi() в GDScript (round() в Python — к чётному)."""
    return int(math.floor(x + 0.5))

W = 3.5            # вес пункта атаки в пунктах защиты
B2, B3 = 162.5, 195.0
TIER_MIN, TIER_MAX, TIER_SPREAD = 13, 18, 50.0
FLOOR_2, FLOOR_3 = 0.40, 0.35   # минимальная доля зоны при дележе бюджета

def tier_from_shape(atk, front, top, back, zero_ok=False):
    """Тир атаки (13–18) и базовые зоны уровня 1 из сырой формы."""
    if atk <= 0 and front + top + back <= 0 and zero_ok:
        atk, front, top, back = 15, 55, 55, 0   # карта без статов — сбалансированная форма
    zones = 3 if back > 0 else 2
    budget = B3 if zones == 3 else B2
    zsum = front + top + back
    share_ref = W * 15.0 / budget
    share = float(atk) / max(1.0, float(atk) + float(zsum) / W) if zsum > 0 else share_ref
    tier = max(TIER_MIN, min(TIER_MAX, rha(15.0 + (share - share_ref) * TIER_SPREAD)))
    zone_total = budget - W * tier          # бюджет защит (пункты) — делится между зонами
    raw = [front, top, back][:zones]
    props = [r / sum(raw) for r in raw]
    fl = FLOOR_3 if zones == 3 else FLOOR_2
    props = [max(p, fl) for p in props]
    s = sum(props)
    props = [p / s for p in props]
    vals = [rha(zone_total * p) for p in props]
    out = {"attack": tier, "def_front": vals[0], "def_top": vals[1], "def_back": vals[2] if zones == 3 else 0}
    return out

def normalize(atk, front, top, back):
    """Неподвижная точка: применяем форму к форме, пока числа не устоятся."""
    cur = dict(attack=atk, def_front=front, def_top=top, def_back=back)
    for _ in range(6):
        nxt = tier_from_shape(cur["attack"], cur["def_front"], cur["def_top"], cur["def_back"], zero_ok=True)
        if nxt == cur:
            break
        cur = nxt
    return cur

# Враги: роль → (атака, HP). Сумма за ход у мультиатакующих = атаки × число ударов.
ENEMY_TABLE = {
    # мелкие — падают с 1–2 ударов
    "Freddy_Gong":    (6, 15),    # без перков
    "Jason_Luv":      (5, 18),    # тройная атака + ярость → 15 за ход
    "Louie_Smalls":   (6, 20),    # автоцель
    # стеклянная пушка — 36 за ход, но 15 HP
    "Hollywood_Cash": (12, 15),
    # средний
    "Damion_Dayski":  (14, 40),
    # тяжёлый удар (МОНСТЕР: по передней ×1.5 → 36)
    "Dredd":          (24, 55),
    # танки — 5–6 ударов, бьют слабее
    "Prince_Yahshua": (10, 80),   # ярость
    "Jason_Brown":    (6, 90),    # тройная атака → 18 за ход
    "Isiah_Maxwell":  (8, 80),    # тройная атака → 24 за ход
    "Jax_Slayher":    (18, 70),   # агрессивный танк
    "Rob_Piper":      (14, 90),   # пассивный танк
}

def get(s, key):
    m = re.search(r'^' + re.escape(key) + r' = (-?\d+)', s, re.M)
    return int(m.group(1)) if m else None

def set_line(s, key, value, insert_after_keys):
    """Заменить/добавить/убрать строку 'key = value', сохраняя формат Godot."""
    pat = re.compile(r'^' + re.escape(key) + r' = -?\d+\n', re.M)
    if value is None or value == 0:
        return pat.sub('', s) if pat.search(s) else s   # Godot не пишет значения по умолчанию
    if pat.search(s):
        return pat.sub(f'{key} = {value}\n', s, count=1)
    # вставить после первой существующей строки из списка (или после flag)
    for anchor in insert_after_keys:
        m = re.search(r'^' + re.escape(anchor) + r' = .*\n', s, re.M)
        if m:
            return s[:m.end()] + f'{key} = {value}\n' + s[m.end():]
    raise RuntimeError(f"не нашлось куда вставить {key}")

def main():
    folder = sys.argv[1]
    apply = "--apply" in sys.argv
    order = ["attack", "def_front", "def_top", "def_back"]
    rows = []
    for path in sorted(glob.glob(os.path.join(folder, "*.tres"))):
        name = os.path.basename(path)[:-5]
        s = open(path, encoding="utf-8").read()
        defense = get(s, "defense") or 0
        atk, fr, tp, bk = (get(s, k) or 0 for k in order)
        if defense > 0:
            if name not in ENEMY_TABLE:
                print(f"!! неизвестная карта врага {name} — оставлена как есть"); continue
            na, nhp = ENEMY_TABLE[name]
            rows.append((name, f"{atk}/{defense}", f"{na}/{nhp}", "враг"))
            if apply:
                s = set_line(s, "attack", na, ["flag"])
                s = set_line(s, "defense", nhp, ["attack", "flag"])
        else:
            new = normalize(atk, fr, tp, bk)
            old = f"{atk}/{fr}/{tp}/{bk}"
            rows.append((name, old, f"{new['attack']}/{new['def_front']}/{new['def_top']}/{new['def_back']}", "игрок"))
            if apply:
                s = set_line(s, "attack", new["attack"], ["flag"])
                s = set_line(s, "def_front", new["def_front"], ["attack", "flag"])
                s = set_line(s, "def_top", new["def_top"], ["def_front", "attack", "flag"])
                s = set_line(s, "def_back", new["def_back"], ["def_top", "def_front", "attack", "flag"])
                # задняя защита, появляющаяся на 3-м уровне: сырой уровень = базовой зоне
                m = re.search(r'^level_3_def_back = (\d+)\n', s, re.M)
                if m and int(m.group(1)) > 0:
                    s = s.replace(m.group(0), f"level_3_def_back = {new['def_front']}\n", 1)
        if apply and s != open(path, encoding="utf-8").read():
            open(path, "w", encoding="utf-8", newline="").write(s)
    for kind in ("игрок", "враг"):
        print(f"\n=== {kind.upper()} ===\n{'карта':22}{'было':>18}{'стало':>14}")
        for r in rows:
            if r[3] == kind:
                flag = "" if r[1] != r[2] else "   (без изменений)"
                print(f"{r[0][:22]:22}{r[1]:>18}{r[2]:>14}{flag}")
    if not apply:
        print("\n(режим просмотра; добавьте --apply для записи)")

if __name__ == "__main__":
    main()
