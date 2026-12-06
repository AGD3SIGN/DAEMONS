"""Copy the Ninja Adventure pack's audio (CC0, by Pixel-boy & AAA) into assets/audio/ under the ids AudioManager uses.

    python3 -I tools/audio/import_pack_audio.py

To swap a sound, change its line here and run it again. Only the files named here go into the game; the pack
itself stays in art_src/packs/ (gdignored). Ids are documented in autoload/audio_manager.gd.
"""
import shutil, sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
PACK = REPO / "art_src/packs/Ninja Adventure - Asset Pack/Audio"
OUT = REPO / "assets/audio"

MUSIC = {  # id -> Musics/<file>.ogg (loops)
    "title": "38 - Intro",
    "town": "4 - Village",
    "route": "23 - Road",
    "dead_zone": "30 - Ruins",
    "help_desk": "27 - Chill",
    "department": "20 - Good Time",
    "battle_wild": "17 - Fight",
    "battle_trainer": "34  - Fight",
    "battle_rival": "28 - Tension",
    "battle_boss": "24 - Final Area",
    "victory": "31 - Sunny",
}
JINGLES = {  # id -> Jingles/<file>.wav (the music pauses while one plays)
    "heal": "Success3",          # Help Desk restores your stack
    "level_up": "LevelUp2",      # a Forgeling reaches a new level
    "captured": "Success4",      # Quarantine Key holds
    "new_forgeling": "Success2", # starter picked, a Forgeling handed to you
    "upgrade": "LevelUp3",       # a Forgeling upgrades into its next stage
    "item_get": "Success1",      # found or given an item
    "cert": "Secret1",           # earned a Certification
    "blackout": "GameOver2",     # whole stack down
    "kudos": "Secret2",          # a Kudos card pops up
    "promoted": "LevelUp1",      # your Kudos rank goes up
}
SFX = {  # id -> Sounds/<group>/<file>.wav
    # menus
    "select": "Menu/Move1",
    "confirm": "Menu/Accept4",
    "cancel": "Menu/Cancel2",
    "click": "Menu/Move2",
    "error": "Alert/Alert3",
    "unlock": "Bonus/PowerUp1",
    "coins": "Bonus/Coin3",
    "phone": "Alert/Alert4",
    # overworld
    "bump": "Jump & Bounce/Bounce",
    "lane": "Whoosh & Slash/Whoosh",
    "trip": "Hit & Impact/Hit2",
    "alarm": "Alert/Alert5",
    # battle
    "send_out": "Magic & Skill/Magic5",
    "recall": "Magic & Skill/Magic2",
    "move_physical": "Whoosh & Slash/Whoosh2",
    "move_special": "Magic & Skill/Magic1",
    "miss": "Whoosh & Slash/Slash4",
    "hit_weak": "Hit & Impact/Impact2",
    "hit": "Hit & Impact/Hit1",
    "hit_super": "Hit & Impact/Hit3",
    "hit_crit": "Elemental/Explosion3",
    "status": "Magic & Skill/Fx",
    "heal_hp": "Magic & Skill/Heal",
    "stat_up": "Bonus/PowerUp2",
    "stat_down": "Jump & Bounce/Jump3",
    "faint": "Hit & Impact/Impact5",
    "throw_key": "Whoosh & Slash/Launch",
    "capture_shake": "Jump & Bounce/Bounce3",
    "break_free": "Hit & Impact/Impact3",
    "upgrade_charge": "Magic & Skill/Magic3",
}


def main() -> int:
    missing = []
    for sub, table, src_dir, ext in (("music", MUSIC, "Musics", ".ogg"), ("jingles", JINGLES, "Jingles", ".wav"),
                                     ("sfx", SFX, "Sounds", ".wav")):
        (OUT / sub).mkdir(parents=True, exist_ok=True)
        for sound_id, name in table.items():
            src = PACK / src_dir / (name + ext)
            if not src.exists():
                missing.append(str(src))
                continue
            shutil.copyfile(src, OUT / sub / (sound_id + ext))
    for m in missing:
        print("missing:", m)
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main())
