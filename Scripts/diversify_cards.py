#!/usr/bin/env python3
"""v181: НЕБОЛЬШАЯ РАЗНИЦА В ПАРАМЕТРАХ КАРТ ОДНОГО КЛАССА (GameData/Cards/*.tres).

После v179 карты одного профиля («класса») стали ПОЛНОСТЬЮ одинаковыми:
25 карт — 18/50/50, 14 карт — 13/59/59, 8 — 17/52/52. v181 даёт каждой карте
игрока устойчивую «индивидуальность» внутри её класса, не меняя класс и
суммарную силу:
  • атака ±1 внутри диапазона класса 13–18 (18-я атака может только
    опуститься, 13-я — только подняться);
  • перекос защит между зонами: −6…+6 с шагом 2 (две зоны), сумма защит
    при этом подбирается так, чтобы бюджет остался прежним (атака стоит 3.5);
  • карты с заметным перекосом (например, 15/44/66) и карты с тремя зонами
    сохраняют свою форму — у них меняется только атака (±1).
«Индивидуальность» — хеш database_id: скрипт можно перезапускать, результат
тот же (стартовая точка — КАНОНИЧЕСКИЙ профиль v179, а не текущие значения).
Внутри класса профили раздаются без повторов, пока хватает комбинаций
(атака × перекос); карте с особым перекосом (44/66) и трёхзонной меняется только атака.

Записанные значения — неподвижная точка Global.apply_card_balance (как в
v179): редактор и бой на 1-м уровне у редкой карты без скрытой стороны
показывают одни числа. Это проверяется здесь же (formula() — порт формулы).

Запуск: python3 diversify_cards.py <папка GameData/Cards> [--apply]
Без --apply — только таблица «класс → стало».
Один раз после v179: стартовая точка — КАНОНИЧЕСКИЙ профиль v179 (ровные
защиты), а не текущие значения; если у карт уже есть перекос (скрипт уже
запускался), --apply требует --force (иначе профили просто перетасуются)."""
import glob
import hashlib
import math
import os
import re
import sys

W = 3.5                      # вес пункта атаки в пунктах защиты
B2, B3 = 162.5, 195.0        # бюджет: 2 зоны / 3 зоны
TIER_MIN, TIER_MAX = 13, 18
FLOOR_2, FLOOR_3 = 0.40, 0.35
SKEW_OPTIONS = [-6, -4, -2, 0, 2, 4, 6]   # стартовые предпочтения перекоса (хеш id)
MAX_SKEW = 6                                   # предел перекоса зоны от середины
SKEWED_RATIO = 0.06          # |доля верхней зоны − 0.5| больше — карта «особой» формы, перекос не трогаем


def rha(x):
    """Округление «половина — от нуля», как roundi() в GDScript."""
    return int(math.floor(x + 0.5))


def clamp(v, lo, hi):
    return max(lo, min(hi, v))


def tier_from_shape(atk, front, top, back, zero_ok=False):
    if atk <= 0 and front + top + back <= 0 and zero_ok:
        atk, front, top, back = 15, 55, 55, 0
    zones = 3 if back > 0 else 2
    budget = B3 if zones == 3 else B2
    zsum = front + top + back
    share_ref = W * 15.0 / budget
    share = float(atk) / max(1.0, float(atk) + float(zsum) / W) if zsum > 0 else share_ref
    tier = clamp(rha(15.0 + (share - share_ref) * 50.0), TIER_MIN, TIER_MAX)
    zone_total = budget - W * tier
    raw = [front, top, back][:zones]
    fl = FLOOR_3 if zones == 3 else FLOOR_2
    weights = [max(fl, r / sum(raw)) for r in raw]
    ssum = sum(weights)
    vals = [rha(zone_total * (w / ssum)) for w in weights]
    return {"attack": tier, "def_front": vals[0], "def_top": vals[1], "def_back": vals[2] if zones == 3 else 0}


def normalize(atk, front, top, back):
    """Канонический профиль v179 (неподвижная точка формулы): было → стало → ... пока не устоится."""
    cur = {"attack": atk, "def_front": front, "def_top": top, "def_back": back}
    for _ in range(6):
        nxt = tier_from_shape(cur["attack"], cur["def_front"], cur["def_top"], cur["def_back"], zero_ok=True)
        if nxt == cur:
            break
        cur = nxt
    return cur


def formula(raw_attack, raw_front, raw_top, raw_back):
    """Порт Global.apply_card_balance для карты игрока: 1-й уровень, редкая, без скрытой стороны."""
    statless = raw_attack <= 0 and raw_front <= 0 and raw_top <= 0 and raw_back <= 0
    zone_count = 3 if raw_back > 0 else 2
    budget = B3 if zone_count == 3 else B2
    raw_zone_sum = raw_front + raw_top + raw_back
    share_ref = W * 15.0 / budget
    share = float(raw_attack) / maxf(1.0, float(raw_attack) + float(raw_zone_sum) / W) if raw_zone_sum > 0 else share_ref
    attack_tier = clamp(rha(15.0 + (share - share_ref) * 50.0), TIER_MIN, TIER_MAX)
    zone_total = budget - W * attack_tier
    zone_props = ["def_front", "def_top", "def_back"]
    zone_raws = [raw_front, raw_top, raw_back]
    zone_exists = [raw_front > 0, raw_top > 0, raw_back > 0]
    if statless:
        zone_exists = [True, True, False]
        zone_raws = [1, 1, 0]
        raw_zone_sum = 2
    floor_share = FLOOR_3 if zone_count == 3 else FLOOR_2
    weights = [0.0, 0.0, 0.0]
    for i in range(3):
        if zone_exists[i]:
            weights[i] = max(floor_share, float(zone_raws[i]) / float(raw_zone_sum))
    wsum = sum(weights)
    out = {"attack": attack_tier}
    for i in range(3):
        if not zone_exists[i]:
            out[zone_props[i]] = 0
            continue
        out[zone_props[i]] = clamp(rha(zone_total * (weights[i] / max(0.001, wsum))), 20, 150)
    return out


def maxf(a, b):
    return a if a > b else b


def canonical_ratio(canon):
    """Доля верхней зоны среди защит канонического профиля (2 зоны)."""
    zsum = canon["def_front"] + canon["def_top"]
    return canon["def_top"] / zsum if zsum else 0.5


def attack_with_shift(base_tier, shift_index):
    """Атака ±1..2 внутри диапазона класса: «18» может только опуститься, «13» — только подняться."""
    if base_tier >= TIER_MAX:
        return base_tier - shift_index
    if base_tier <= TIER_MIN:
        return base_tier + shift_index
    return clamp(base_tier + (-1, 0, 1)[shift_index], TIER_MIN, TIER_MAX)


def equal_split(attack, zones):
    """Ровный делёж бюджета (неподвижная точка по построению) — запасной вариант."""
    base = rha(((B3 if zones == 3 else B2) - W * attack) / zones)
    out = tier_from_shape(attack, base, base, base if zones == 3 else 0)
    return {"attack": attack, "def_front": out["def_front"], "def_top": out["def_top"], "def_back": out["def_back"]}


def fixed_points(attack, zones=2):
    """Все дележи бюджета (неподвижные точки формулы) для атаки: 2 зоны — с перекосом
    не шире MAX_SKEW от середины, 3 зоны — только ровные (формула иначе не умеет)."""
    budget = (B3 if zones == 3 else B2) - W * attack
    points = []
    if zones == 3:
        return [equal_split(attack, 3)]
    for total in sorted({int(math.floor(budget)), int(math.ceil(budget))}):
        for front_value in range(1, total):
            top_value = total - front_value
            if abs(front_value - top_value) > 2 * MAX_SKEW:
                continue
            candidate = {"attack": attack, "def_front": front_value, "def_top": top_value, "def_back": 0}
            if formula(attack, front_value, top_value, 0) == candidate:
                points.append(candidate)
    return points


def nearest_point(points, desired_front, desired_top):
    """Ближайшая неподвижная точка к желаемому дележу (по сумме модулей, затем по порядку списка)."""
    return min(points, key=lambda pt: (abs(pt["def_front"] - desired_front) + abs(pt["def_top"] - desired_top), abs(pt["def_front"] - desired_front)))


def candidates_for(canon):
    """Профили-кандидаты карты в порядке «предпочтения»: сначала комбинации от хеша id
    (атака × перекос), затем остальные неподвижные точки того же класса (редкие случаи,
    когда в классе больше карт, чем комбинаций)."""
    shifted_attacks = [attack_with_shift(canon["attack"], i) for i in range(3)]
    points = {a: fixed_points(a, 3 if canon["def_back"] > 0 else 2) for a in shifted_attacks}
    h = int(hashlib.sha1(canon["id"].encode("utf-8")).hexdigest(), 16)
    idx0, sk0 = h % 3, (h // 3) % len(SKEW_OPTIONS)
    top_ratio = canonical_ratio(canon)
    shaped = canon["def_back"] <= 0 and abs(top_ratio - 0.5) > SKEWED_RATIO
    ordered = []
    for a in range(len(SKEW_OPTIONS)):
        for b in range(3):
            idx = (idx0 + b) % 3
            skew = SKEW_OPTIONS[(sk0 + a) % len(SKEW_OPTIONS)]
            attack = shifted_attacks[idx]
            if canon["def_back"] > 0:
                ordered.append((points[attack][0], skew))
                continue
            base = rha((B2 - W * attack) / 2.0)
            if shaped:
                desired_top = rha(2 * base * top_ratio)
                desired_front = 2 * base - desired_top
            else:
                desired_front, desired_top = base + skew, base - skew
            ordered.append((nearest_point(points[attack], desired_front, desired_top), skew))
            if shaped:
                break   # форма особая: перекос не участвует, достаточно трёх атак
    seen = set()
    result = []
    for profile, skew in ordered:
        key = profile_tuple(profile)
        if key in seen:
            continue
        seen.add(key)
        result.append((profile, skew))
    # хвост: оставшиеся неподвижные точки класса (по возрастанию отклонения от preferences)
    for attack in shifted_attacks:
        for pt in points[attack]:
            key = profile_tuple(pt)
            if key not in seen:
                seen.add(key)
                result.append((pt, 0))
    return result


def profile_tuple(profile):
    return tuple(profile[k] for k in ("attack", "def_front", "def_top", "def_back"))


def assign_profiles(group):
    """Внутри класса раздаёт карты по профилям без повторов, пока хватает кандидатов."""
    used = {}
    for card in group:
        candidates = candidates_for(card["canon"])
        chosen = None
        fallback = None
        for profile, _skew in candidates:
            pt = profile_tuple(profile)
            if pt not in used:
                chosen = (profile, pt)
                break
            if fallback is None or used[pt] < used[fallback[1]]:
                fallback = (profile, pt)
        if chosen is None:
            chosen = fallback
        used[chosen[1]] = used.get(chosen[1], 0) + 1
        card["new"] = chosen[0]
        card["fixed"] = True


def get(s, key):
    m = re.search(r"^" + re.escape(key) + r" = (-?\d+)", s, re.M)
    return int(m.group(1)) if m else None


def set_line(s, key, value, insert_after):
    """Заменяет строку свойства; значения по умолчанию (0/-1) в .tres не пишутся (как у Godot)."""
    pattern = re.compile(r"^" + re.escape(key) + r" = -?\d+$", re.M)
    if pattern.search(s):
        if value in (0, -1):
            return pattern.sub("", s, count=1)
        return pattern.sub("%s = %d" % (key, value), s, count=1)
    if value in (0, -1):
        return s
    anchor = re.search(r"^" + re.escape(insert_after) + r" = [^\n]*$", s, re.M)
    if not anchor:
        raise SystemExit("нет якоря %s для вставки %s" % (insert_after, key))
    return s[:anchor.end()] + "\n%s = %d" % (key, value) + s[anchor.end():]


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    apply = "--apply" in sys.argv
    force = "--force" in sys.argv
    if not args:
        raise SystemExit("Запуск: diversify_cards.py <папка GameData/Cards> [--apply]")
    changed = 0
    cards = []
    diversified = []
    for path in sorted(glob.glob(os.path.join(args[0], "*.tres"))):
        with open(path, encoding="utf-8", newline="") as h:
            s = h.read()
        if (get(s, "defense") or 0) > 0:
            continue   # карта врага: в бой идут сырые значения, шкала врагов отдельная
        database_id = re.search(r'^database_id = "([^"]*)"', s, re.M)
        database_id = database_id.group(1) if database_id else os.path.basename(path)[:-5]
        raw = [get(s, k) or 0 for k in ("attack", "def_front", "def_top", "def_back")]
        canon = normalize(*raw)
        canon["id"] = database_id
        if canon["def_back"] <= 0 and 0 < abs(canon["def_front"] - canon["def_top"]) <= 2 * MAX_SKEW:
            diversified.append(database_id)   # уже с перекосом — карты обработаны раньше
        key = "%d-зон.%d" % (3 if canon["def_back"] > 0 else 2, canon["attack"])   # класс v179: зон и тир атаки
        cards.append({"path": path, "text": s, "id": database_id, "raw": raw, "canon": canon, "key": key})
    by_class = {}
    for card in cards:
        by_class.setdefault(card["key"], []).append(card)
    if apply and diversified and not force:
        raise SystemExit("ВНИМАНИЕ: %d карт уже с перекосом (скрипт уже запускался: %s). Для перетасовки добавьте --force." % (len(diversified), ", ".join(diversified[:5])))
    for group in by_class.values():
        group.sort(key=lambda c: c["id"])
        assign_profiles(group)
    classes = {}
    for card in cards:
        s, raw, new = card["text"], card["raw"], card["new"]
        # уровень 3 с задней защитой — полноценный переход на бюджет трёх зон
        level3_back = get(s, "level_3_def_back")
        new3 = None
        if level3_back is not None and level3_back >= 0:
            new3 = equal_split(new["attack"], 3)
            if formula(new3["attack"], new3["def_front"], new3["def_top"], new3["def_back"]) != new3:
                raise SystemExit("L3 не неподвижная точка: %s" % new3)
        same = [new[k] for k in ("attack", "def_front", "def_top", "def_back")] == raw
        if new3 is not None:
            same = same and all((get(s, "level_3_" + k) or 0) == new3[k] for k in ("attack", "def_front", "def_top", "def_back"))
        classes.setdefault(card["key"], []).append("%s %d/%d/%d%s" % (card["id"].replace("custom_", ""), new["attack"], new["def_front"], new["def_top"], ("/%d" % new["def_back"]) if new["def_back"] else ""))
        if same:
            continue
        if apply:
            s = set_line(s, "attack", new["attack"], "flag")
            s = set_line(s, "def_front", new["def_front"], "attack")
            s = set_line(s, "def_top", new["def_top"], "def_front")
            s = set_line(s, "def_back", new["def_back"], "def_top")
            if new3 is not None:
                s = set_line(s, "level_3_attack", new3["attack"], "xp_to_level_3")
                s = set_line(s, "level_3_def_front", new3["def_front"], "level_3_attack")
                s = set_line(s, "level_3_def_top", new3["def_top"], "level_3_def_front")
                s = set_line(s, "level_3_def_back", new3["def_back"], "level_3_def_top")
            with open(card["path"], "w", encoding="utf-8", newline="") as h:
                h.write(s)
            changed += 1
        else:
            print("%-28s %s -> %d/%d/%d%s" % (card["id"].replace("custom_", ""), "/".join(str(v) for v in raw), new["attack"], new["def_front"], new["def_top"], ("/%d" % new["def_back"]) if new["def_back"] else ""))
    print("\nКЛАССЫ (класс: карты с новыми значениями):")
    for key in sorted(classes):
        values = classes[key]
        unique = {}
        for v in values:
            unique[v.split(" ", 1)[1]] = unique.get(v.split(" ", 1)[1], 0) + 1
        print("  %-9s карт %2d, разных профилей %2d   повторы: %s" % (key, len(values), len(unique), ", ".join("%s×%d" % (k, n) for k, n in sorted(unique.items()) if n > 1)))
    if apply:
        print("Записано файлов: %d" % changed)
    else:
        print("\n(режим просмотра; добавьте --apply для записи)")


if __name__ == "__main__":
    main()
