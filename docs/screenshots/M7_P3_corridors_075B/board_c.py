"""#075B Phase C boards from raw/: unedited Play captures, labels only. Run: python <this file>."""
import os
from PIL import Image, ImageDraw, ImageFont
H = os.path.dirname(os.path.abspath(__file__)); W = 900; h = W * 764 // 1475
F = ImageFont.truetype("arial.ttf", 18)
def board(out, title, rows, left, right):
    s = Image.new("RGB", (W * 2 + 6, 34 + len(rows) * (h + 28)), (18, 18, 18)); d = ImageDraw.Draw(s)
    d.text((8, 7), title, font=F, fill=(235, 235, 235))
    for i, (name, view, mode) in enumerate(rows):
        y = 34 + i * (h + 28)
        for k, (suffix, lab) in enumerate((left, right)):
            im = Image.open(f"{H}/raw/{view}_{mode}_{suffix}.png").convert("RGB").resize((W, h), Image.LANCZOS)
            s.paste(im, (k * (W + 6), y + 26)); d.text((k * (W + 6) + 8, y + 3), f"{name}: {lab}", font=F, fill=(200, 200, 200))
    s.save(os.path.join(H, out), quality=88)
B, N = ("base", "before (#075A)"), ("cand", "candidate")
D, L, E = "Level 21, flashlight off", "Level 21, flashlight on", "Level 8, flashlight off"
board("BOARD_C_MainCorridor.jpg", "#075B MainCorridor, real Roblox Play captures, same cameras", [
    (f"From the lift, {D}", "MC_01", "21_dark"), (f"Junction, {D}", "MC_junction", "21_dark"), (f"Towards the PowerRoom, {D}", "MC_hub", "21_dark"),
    (f"Cabinets, {L}", "MC_bay3", "21_fl"), (f"From the lift, {E}", "MC_01", "08_dark"), (f"Junction, {E}", "MC_junction", "08_dark")], B, N)
board("BOARD_C_ServiceTunnel.jpg", "#075B ServiceTunnel, real Roblox Play captures, same cameras", [
    (f"First leg, {D}", "ST_bend", "21_dark"), (f"Bend station, {D}", "ST_station", "21_dark"), (f"Second leg, {D}", "ST_B", "21_dark"),
    (f"First leg, {L}", "ST_bend", "21_fl"), (f"First leg, {E}", "ST_bend", "08_dark"), (f"Bend station, {E}", "ST_station", "08_dark")], B, N)
board("BOARD_C_corrections.jpg", "#075B corrections in this session (existing assets only)", [
    ("Wet streaks, Level 21", "ST_station", "21_dark"), ("Corridor signs, Level 21", "X_sign", "21_dark"), ("Tunnel sign, Level 21", "X_stsign", "21_dark"),
    ("Floor wear, Level 21", "MC_01", "21_dark"), ("Door leaf, Level 8", "MC_junction", "08_dark")], ("cand0", "first candidate"), ("cand", "corrected"))
C = 620; s = Image.new("RGB", (C * 3 + 12, 34 + 6 * 368), (18, 18, 18)); d = ImageDraw.Draw(s)  # junction column signs, enlarged crops
d.text((8, 7), "#075B junction column signs, real Roblox Play captures, same camera, cropped and enlarged", font=F, fill=(235, 235, 235))
for i, (mode, lab) in enumerate((("21_dark", D), ("21_fl", L), ("08_dark", E))):
    for j, box in enumerate(((430, 300, 630, 410), (1120, 320, 1320, 430))):
        y = 34 + (i * 2 + j) * 368
        for k, (suffix, what) in enumerate((("base", "graybox text"), ("cand0", "first candidate"), ("cand", "final"))):
            im = Image.open(f"{H}/raw/X_columns_{mode}_{suffix}.png").convert("RGB").crop(box).resize((C, 340), Image.LANCZOS)
            s.paste(im, (k * (C + 6), y + 26)); d.text((k * (C + 6) + 8, y + 3), f"{lab}: {what}", font=F, fill=(200, 200, 200))
s.save(os.path.join(H, "BOARD_C_signs.jpg"), quality=90)
