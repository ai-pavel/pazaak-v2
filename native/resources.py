"""Recover the original Delphi sound bank and About labels for the Mac bundle."""
from pathlib import Path
import re
import struct
import sys
import subprocess

out = Path(sys.argv[1])
forms = Path("recovery/forms")
main = (forms/"UnitMain.dfm").read_text().split("object dxwl_Sounds: TDXWaveList",1)[1]
sounds = re.findall(r"^      Name = '([^']+)'[^{}]*Wave\.WAVE = \{([^}]+)",main,re.M)
assert len(sounds) == 11
for name, data in sounds:
    raw = bytes.fromhex(data)
    assert re.fullmatch("[A-Za-z ]+",name)
    assert raw[:4] == b"RIFF" and raw[8:12] == b"WAVE"
    assert struct.unpack_from("<I",raw,4)[0]+8 == len(raw)
    (out/(name.replace(" ","")+".wav")).write_bytes(raw)

track = Path("assets/mus_a_503.mp3").read_bytes()
if track.startswith(b"RIFF"):
    start = struct.unpack_from("<I",track,4)[0]+8
    assert track[start-8:start] == b"data\0\0\0\0" and track[start:start+2] == bytes.fromhex("fffb")
    track = track[start:]
subprocess.run(["ffmpeg","-v","error","-y","-f","mp3","-i","pipe:0","-c:a","pcm_s16le",str(out/"mus_a_503.wav")],input=track,check=True)
(out/"mus_a_503.mp3").unlink(missing_ok=True)

about = (forms/"UnitAbout.dfm").read_text()
def label(i):
    component = about.split(f"object Label{i}: TLabel",1)[1].split("\n  end",1)[0]
    return re.search(r"Caption = '([^']+)'",component)[1]
credits = f"""{label(13)}   •   {label(14)}
{label(1)}
{label(29)}   •   ICQ {label(2)}

Большое спасибо {label(7)} ({label(6)}),
{label(8)}
а также {label(11)} ({label(10)}).

{label(3)}
{label(4)}"""
(out/"About.txt").write_text(credits,encoding="utf-8")
