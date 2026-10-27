#!/usr/bin/env python3
"""Run the original loop prefix in a private image, then compare Odin."""
import hashlib
import json
from pathlib import Path
import re
import struct
import subprocess
import shutil
import sys
from datetime import datetime, timezone

ROOT = Path(__file__).resolve().parents[2]
TARGET = "0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86"
WINE = "/Applications/CrossOver.app/Contents/SharedSupport/CrossOver/bin/wine"
CC = "/opt/homebrew/bin/i686-w64-mingw32-gcc"
ODIN = "/opt/homebrew/bin/odin"
TRACE_PROFILE = '--trace' in sys.argv
CARRIER_ROUTE = '--carrier-route' in sys.argv
UNCONTESTED_COMPLETE = '--uncontested-complete' in sys.argv or CARRIER_ROUTE
INTERCEPT_COMPLETE = '--intercept-complete' in sys.argv or UNCONTESTED_COMPLETE
INTERCEPT_REJECT = '--intercept-reject' in sys.argv or INTERCEPT_COMPLETE
INTERCEPT_PREFIX = '--intercept-prefix' in sys.argv or INTERCEPT_REJECT
STRONG_COMPLETE = '--strong-complete' in sys.argv or INTERCEPT_PREFIX
STRONG_SKILL = '--strong-skill' in sys.argv or STRONG_COMPLETE
RECEIVE_COMPLETE = '--receive-complete' in sys.argv or STRONG_SKILL
RECEIVE_RETURN = '--receive-return' in sys.argv or RECEIVE_COMPLETE
RECEIVE_MESSAGE = '--receive-message' in sys.argv or RECEIVE_RETURN
RECEIVE_OWNER = '--receive-owner' in sys.argv or RECEIVE_MESSAGE
RECEIVE_DIRECTION = '--receive-direction' in sys.argv or RECEIVE_OWNER
RECEIVE_RISK = '--receive-risk' in sys.argv or RECEIVE_DIRECTION
RECEIVE_SELECTED = '--receive-selected' in sys.argv or RECEIVE_RISK
RECEIVE_ADMISSION = '--receive-admission' in sys.argv or RECEIVE_SELECTED
RECEIVE_EVENT = '--receive-event' in sys.argv or RECEIVE_ADMISSION
RECEIVE_SCORE = '--receive-score' in sys.argv or RECEIVE_EVENT
RECEIVE_CHOICE = '--receive-choice' in sys.argv or RECEIVE_SCORE
RECEIVE_PREFIX = '--receive-prefix' in sys.argv or RECEIVE_CHOICE
ROOT_ARRIVAL = '--root-arrival' in sys.argv or RECEIVE_PREFIX
ROOT_POST = '--root-post' in sys.argv or ROOT_ARRIVAL
DISPATCH_RETURN = '--dispatch-return' in sys.argv or ROOT_POST
ACTION_PARENT = '--action-parent' in sys.argv or DISPATCH_RETURN
ACTION_RETURN = '--action-return' in sys.argv or ACTION_PARENT
ACTION_PENDING = '--action-pending' in sys.argv or ACTION_RETURN
ACTION_SCAN_RETURN = '--action-scan-return' in sys.argv or ACTION_PENDING
ACTION_SCAN = '--action-scan' in sys.argv or ACTION_SCAN_RETURN
ACTION_BALL = '--action-ball' in sys.argv or ACTION_SCAN
ACTION_QUEUE = '--action-queue' in sys.argv or ACTION_BALL
ACTION_MESSAGE = '--action-message' in sys.argv or ACTION_QUEUE
ACTION_CLASSIFY = '--action-classify' in sys.argv or ACTION_MESSAGE
SPECIAL_GATE = '--special-gate' in sys.argv or ACTION_CLASSIFY
ACTION_COST = '--action-cost' in sys.argv or SPECIAL_GATE
ACTION_CORRECTION = '--action-correction' in sys.argv or ACTION_COST
ACTION_EFFECTS = '--action-effects' in sys.argv or ACTION_CORRECTION
RISK_RETURN = '--risk-return' in sys.argv or ACTION_EFFECTS
ACTION_RISK = '--action-risk' in sys.argv or RISK_RETURN
SELECTOR_RETURN = '--selector-return' in sys.argv or ACTION_RISK
SELECTOR_GATE = '--selector-gate' in sys.argv or SELECTOR_RETURN
SELECTOR_FACTOR = '--selector-factor' in sys.argv or SELECTOR_GATE
SELECTOR_INIT = '--selector-init' in sys.argv or SELECTOR_FACTOR
ACCEPT_RANK = '--accept-rank' in sys.argv or SELECTOR_INIT
ACCEPT_SCORE = '--accept-score' in sys.argv or ACCEPT_RANK
ACCEPT_PREFIX = '--accept-prefix' in sys.argv or ACCEPT_SCORE
ACTION_BUSY = '--action-busy' in sys.argv or ACCEPT_PREFIX
ACTION_CALL = '--action-call' in sys.argv or ACTION_BUSY
ACTION_ROUTE = '--action-route' in sys.argv or ACTION_CALL
PICK_STEP = '--pick-step' in sys.argv or ACTION_ROUTE
RANK_STEP = '--rank-step' in sys.argv or PICK_STEP
LATE_RANDOM = '--late-random' in sys.argv or RANK_STEP
FINAL_MARGIN = '--final-margin' in sys.argv or LATE_RANDOM
DIRECTION_SCORE = '--direction-score' in sys.argv or FINAL_MARGIN
SCORE_FLAGS = '--score-flags' in sys.argv or DIRECTION_SCORE
SCORE_GATE = '--score-gate' in sys.argv or SCORE_FLAGS
RANDOM_SCORE = '--random-score' in sys.argv or SCORE_GATE
NEIGHBOR_RESOLVE = '--neighbor-resolve' in sys.argv or RANDOM_SCORE
NEIGHBOR_STEP = '--neighbor-step' in sys.argv or NEIGHBOR_RESOLVE
NEIGHBOR_ENTRY = '--neighbor-entry' in sys.argv or NEIGHBOR_STEP
LANE_STEP = '--lane-step' in sys.argv or NEIGHBOR_ENTRY
POST_KEEPER = '--post-keeper' in sys.argv or LANE_STEP
KEEPER_STEP = '--keeper-step' in sys.argv or POST_KEEPER
NORMAL_STEP = '--normal-step' in sys.argv or KEEPER_STEP
LATE_STEP = '--late-step' in sys.argv or NORMAL_STEP
DISTANCE_STEP = '--distance-step' in sys.argv or LATE_STEP
SCORE_MARGIN = '--score-margin' in sys.argv or DISTANCE_STEP
ACTION_SCORE = '--action-score' in sys.argv or SCORE_MARGIN
TACTIC_STEP = '--tactic-step' in sys.argv or ACTION_SCORE
CHOICE_STEP = '--choice-step' in sys.argv or TACTIC_STEP
PRESSURE_STEP = '--pressure-step' in sys.argv or CHOICE_STEP
DISPATCH_PREFIX = '--dispatch-prefix' in sys.argv or PRESSURE_STEP
SELECTED_COMPLETE = '--selected-complete' in sys.argv or DISPATCH_PREFIX
SELECTED_PREFIX = '--selected-prefix' in sys.argv or SELECTED_COMPLETE
MOVEMENT_COMPLETE = '--movement-complete' in sys.argv or SELECTED_PREFIX
MOVEMENT_PREFIX = '--movement-prefix' in sys.argv or MOVEMENT_COMPLETE
ACTION_SELECTION = '--action-selection' in sys.argv or MOVEMENT_PREFIX
FIRST_RISK = '--first-risk' in sys.argv or ACTION_SELECTION
QUEUE_RUN = '--queue-run' in sys.argv or FIRST_RISK
ACTION_SEVERITY = '--action-severity' in sys.argv or QUEUE_RUN
DIRECTION_ENTRY = '--direction-entry' in sys.argv or ACTION_SEVERITY
POSITION_NEIGHBOR = '--position-neighbor' in sys.argv or DIRECTION_ENTRY
POSITION_ENTRY = '--position-entry' in sys.argv or POSITION_NEIGHBOR
REACTION = '--reaction' in sys.argv or POSITION_ENTRY
CANDIDATE_FULL = '--candidate-full' in sys.argv or REACTION
CANDIDATE = '--candidate-entry' in sys.argv
LINKS = '--links' in sys.argv or CANDIDATE or CANDIDATE_FULL
NEAREST = '--nearest' in sys.argv or LINKS
QUEUE = '--queue' in sys.argv or NEAREST
FULL = '--condition' in sys.argv or QUEUE
STEM = 'loop-queue-run' if QUEUE_RUN else 'loop-action-severity' if ACTION_SEVERITY else 'loop-direction-entry' if DIRECTION_ENTRY else 'loop-position-neighbor' if POSITION_NEIGHBOR else 'loop-position-entry' if POSITION_ENTRY else 'loop-reaction' if REACTION else 'loop-link-candidate-full' if CANDIDATE_FULL else 'loop-link-candidate-entry' if CANDIDATE else 'loop-links' if LINKS else 'loop-nearest' if NEAREST else 'loop-queue' if QUEUE else 'loop-condition' if FULL else 'loop-prefix'


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def prepare():
    raw = (ROOT / "game/cm0102.exe").read_bytes()
    assert hashlib.sha256(raw).hexdigest() == TARGET
    nt = struct.unpack_from("<I", raw, 60)[0]
    count = struct.unpack_from("<H", raw, nt + 6)[0]
    optional = struct.unpack_from("<H", raw, nt + 20)[0]

    def read(address, size):
        for j in range(count):
            h = nt + 24 + optional + j * 40
            rva, n, off = struct.unpack_from("<III", raw, h + 12)
            if rva <= address - 0x400000 and address - 0x400000 + size <= rva + n:
                return raw[off + address - 0x400000 - rva:off + address - 0x400000 - rva + size]
        raise ValueError(hex(address))

    spans = [(0x6B98C0, 0x6BAB61), (0x6BD930, 0x6BE119),
             (0x6F55C0, 0x6F56BF), (0x6F44A0, 0x6F45F2),
             (0x90CFC0, 0x90D09D), (0x945640, 0x945667),
             (0x6BBE40, 0x6BBF5F), (0x6CF750, 0x6CFC59),
             (0x6F4AA0, 0x6F55B4 if FULL else 0x6F4C62)]
    if FULL:
        spans.append((0x6C38C0, 0x6C38EA))
    if QUEUE:
        spans.extend([(0x6C3AA0,0x6C4122),(0x6CD660,0x6CD76B),
                      (0x6BD760,0x6BD921),(0x945333,0x945501)])
    if NEAREST:
        spans.extend([(0x6C30E0,0x6C38BB),(0x6CE110,0x6CE304),
                      (0x6C3010,0x6C30DC),(0x6F09B0,0x6F09EE),
                      (0x717410,0x717431),(0x714D30,0x714D36),
                      (0x6CE460,0x6CEB90)])
    if LINKS:
        spans.extend([(0x5B57C0,0x5B57CF),(0x5B58E0,0x5B590A),
                      (0x7160F0,0x716265),(0x6C38F0,0x6C391A),
                      (0x714D00,0x714D30),(0x717440,0x717461)])
    if CANDIDATE_FULL:
        spans.extend([(0x6BC030,0x6BCBC6),(0x6C2BE0,0x6C2FD8),
                      (0x716270,0x716310),(0x716310,0x7163A0),
                      (0x715F30,0x715F50),(0x7163F0,0x716470),
                      (0x7103C0,0x7103D5),(0x70DFA0,0x70DFCA),
                      (0x6C4130,0x6C4191),(0x5B5270,0x5B5289),
                      (0x6CB780,0x6CB90B),(0x6FA1E0,0x6FA242),
                      (0x6F4650,0x6F46AF),(0x6F9F90,0x6FA137)])
    if REACTION:
        spans.extend([(0x7103E0,0x7109EB),(0x6BCE20,0x6BCE7F),
                      (0x6F4600,0x6F4650),(0x6CB960,0x6CB9B0)])
    if POSITION_ENTRY:
        spans.extend([(0x713FC0,0x714C5A),(0x6CFDA0,0x6CFE10),
                      (0x6C2A40,0x6C2BE0),(0x6F46B0,0x6F48C0),
                      (0x715F50,0x7160CB)])
    if POSITION_NEIGHBOR:
        spans.append((0x6BCE80,0x6BD5A4))
    if DIRECTION_ENTRY:
        spans.append((0x6F09F0,0x6F0B11))
    if ACTION_SEVERITY:
        spans.append((0x6CFE10,0x6D0850 if ACTION_SELECTION else 0x6CFFBE if FIRST_RISK else 0x6CFEC7))
    if FIRST_RISK:
        spans.extend([(0x62C680,0x62CDF5),(0x54CC30,0x54CD96),(0x417C10,0x417C43),
                      (0x62ED70,0x62EE2B),(0x62ECE0,0x62ED26),(0x62EC00,0x62EC1C)])
    if MOVEMENT_PREFIX:
        spans.extend([(0x6F0B11,0x6F0CCF),(0x6FA140,0x6FA1DB),(0x6F4920,0x6F4A28)])
    if MOVEMENT_COMPLETE:
        spans.extend([(0x6F3A67,0x6F42C3),(0x6F56C0,0x6F57DA)])
    if SELECTED_PREFIX:
        spans.append((0x714D40,0x7153CF))
    if SELECTED_COMPLETE:
        spans.extend([(0x7153CF,0x715F27),(0x6CB910,0x6CB960),(0x6CD5F0,0x6CD660),(0x6F5B80,0x6F5C2B),(0x6CC4E0,0x6CC554),(0x6C3950,0x6C3A00)])
    if DISPATCH_PREFIX:
        spans.extend([(0x7109F0,0x7110BB),(0x68D020,0x68D031),(0x6CB700,0x6CB77B),(0x6C3A00,0x6C3AA0)])
    if PRESSURE_STEP:
        spans.extend([(0x7110BB,0x7111F9),(0x6CE310,0x6CE460),(0x4B0850,0x4B0870)])
        for function in json.loads((ROOT/'research/functions/pressure-closure-static.json').read_text())['functions']:
            items=function['items'];spans.append((int(items[0]['address'],16),int(items[-1]['address'],16)+len(bytes.fromhex(items[-1]['bytes']))))

    if CHOICE_STEP:
        spans.append((0x7111F9,0x7137DF if ACTION_BUSY else 0x7137DF if ACTION_CALL else 0x7137B1 if ACTION_ROUTE else 0x71345C if PICK_STEP else 0x713333 if RANK_STEP else 0x7130A9 if LATE_RANDOM else 0x712DDA if FINAL_MARGIN else 0x712D28 if DIRECTION_SCORE else 0x712C91 if SCORE_FLAGS else 0x71294B if SCORE_GATE else 0x7126EE if RANDOM_SCORE else 0x712559 if NEIGHBOR_RESOLVE else 0x7122CB if NEIGHBOR_STEP else 0x712292 if NEIGHBOR_ENTRY else 0x71217D if LANE_STEP else 0x711F38 if POST_KEEPER else 0x711D32 if KEEPER_STEP else 0x711B1A if NORMAL_STEP else 0x711A87 if LATE_STEP else 0x7118EA if DISTANCE_STEP else 0x711761 if SCORE_MARGIN else 0x7116A7 if ACTION_SCORE else 0x711442 if TACTIC_STEP else 0x711370))
        helper=json.loads((ROOT/'research/functions/choice-caller-helper-static.json').read_text())['functions']
        helper['angle']=json.loads((ROOT/'research/functions/choice-angle-lookup-static.json').read_text())
        for function in helper.values():
            items=function['items'];spans.append((int(items[0]['address'],16),int(items[-1]['address'],16)+len(bytes.fromhex(items[-1]['bytes']))))
        for function in json.loads((ROOT/'research/functions/external-lookup-static.json').read_text())['functions'].values():
            items=function['assembly']['items'];spans.append((int(items[0]['address'],16),int(items[-1]['address'],16)+len(bytes.fromhex(items[-1]['bytes']))))
        spans.append((0x6C6A30,0x6C875C))
    if ACTION_BUSY:
        spans.append((0x6FA250,0x6FA28C))
    if INTERCEPT_COMPLETE:
        spans.append((0x6F979B,0x6F9DB7))
    if INTERCEPT_REJECT:
        spans.extend([(0x6F5E02,0x6F6040),(0x6F6BB6,0x6F6BC4)])
    if INTERCEPT_PREFIX:
        spans.extend([(0x6F5C4E,0x6F5E02)])
    if STRONG_COMPLETE:
        spans.extend([(0x6FCC2D,0x6FCDA1),(0x6FDDBC,0x6FDED8),(0x700350,0x70035D)])
    if RECEIVE_COMPLETE:
        spans.extend([(0x6CC070,0x6CC4DC),(0x6CD3D0,0x6CD48F)])
    if RECEIVE_RETURN:
        spans.extend([(0x6F9152,0x6F91D2),(0x6F9275,0x6F936B),(0x6F94B2,0x6F94E6),(0x6F962D,0x6F9753),(0x6F9753,0x6F975B),(0x6F9DAD,0x6F9DB7),(0x6F0630,0x6F0963),(0x7172D0,0x717310)])
    if RECEIVE_MESSAGE:
        spans.extend([(0x6F8DD1,0x6F8DEF),(0x6F90F7,0x6F9152)])
    if RECEIVE_OWNER:
        spans.extend([(0x6F7974,0x6F7AAD),(0x6F8411,0x6F8469),(0x6F8D1E,0x6F8DD1),(0x6CB650,0x6CB676)])
    if RECEIVE_DIRECTION:
        spans.extend([(0x6F7303,0x6F7353),(0x6F7951,0x6F7974),(0x6CFC60,0x6CFCA0),(0x6E9820,0x6E996E)])
    if RECEIVE_RISK:
        spans.extend([(0x6F72E6,0x6F7303)])
    if RECEIVE_SELECTED:
        spans.extend([(0x6F72E1,0x6F72E6),(0x7165B0,0x71662B),(0x70DF20,0x70DF40),(0x70DEF0,0x70DF20),(0x70DF40,0x70DF60),(0x70D690,0x70DE18)])
    if RECEIVE_ADMISSION:
        spans.extend([(0x6F724E,0x6F7256),(0x6F72AA,0x6F72E6)])
    if RECEIVE_EVENT:
        spans.extend([(0x6F7237,0x6F724E),(0x6CFCA0,0x6CFCC2),(0x6E9540,0x6E9630),(0x6BAB90,0x6BAC34)])
    if RECEIVE_SCORE:
        spans.extend([(0x6F71E8,0x6F7237),(0x6F56C0,0x6F57DA)])
    if RECEIVE_CHOICE:
        spans.extend([(0x6F6E96,0x6F71E8),(0x6C41B0,0x6C4281)])
    if RECEIVE_PREFIX:
        spans.extend([(0x6F6C00,0x6F6E96)])
    if ROOT_POST:
        spans.extend([(0x713BDE,0x713BF9)])
    if DISPATCH_RETURN:
        spans.extend([(0x7137DF,0x7137E4),(0x713CC5,0x713CE0),(0x68D010,0x68D01A),(0x68D040,0x68D073),(0x944C94,0x944C9F),(0x9452CA,0x945333)])
    if ACTION_PARENT:
        spans.extend([(0x6FA28C,0x6FA490),(0x6CFD70,0x6CFD92),(0x6EA760,0x6EAB59),(0x6BAB90,0x6BAC27)])
    if ACTION_RETURN:
        spans.extend([(0x6FFFD4,0x6FFFF1)])
    if ACTION_PENDING:
        spans.extend([(0x6FFDBD,0x6FFDD4),(0x6FFE37,0x6FFFD4),(0x700400,0x700407)])
    if ACTION_SCAN_RETURN:
        spans.extend([(0x6FFDB8,0x6FFDBD),(0x6F5C30,0x6F5C4D),(0x6F6BB6,0x6F6BC5)])
    if ACTION_SCAN:
        spans.extend([(0x6FFD85,0x6FFDBD),(0x6CCB60,0x6CD2B9),(0x6CD330,0x6CD3CF)])
    if ACTION_BALL:
        spans.extend([(0x6FFABC,0x6FFD85),(0x7002F0,0x700315),(0x700320,0x7003F1),(0x6CB6C0,0x6CB700)])
    if ACTION_QUEUE:
        spans.extend([(0x6FFAB7,0x6FFABC),(0x6D6F70,0x6D7865),(0x6D60B0,0x6D6F64),(0x6D58F0,0x6D5929),(0x6D5D00,0x6D5D7B),(0x6D5D80,0x6D60AC),(0x6D1770,0x6D1CB5),(0x6C2FE0,0x6C3008)])
    if ACTION_MESSAGE:
        spans.extend([(0x6FE05B,0x6FE5D2),(0x700340,0x700347)])
        spans.extend([(0x6FD647,0x6FD66E),(0x6FF5C6,0x6FFAB7),(0x700410,0x700417)])
    if ACTION_CLASSIFY:
        spans.extend([(0x6FD2A6,0x6FD647),(0x6CB910,0x6CB926)])
    if SPECIAL_GATE:
        spans.append((0x6FCE73,0x6FD2A6))
    if ACTION_COST:
        spans.extend([(0x6FCC27,0x6FCC2D),(0x6FCDA1,0x6FCE73)])
    if ACTION_EFFECTS:
        spans.extend([(0x6FB517,0x6FB51F),(0x6FC98B,0x6FCC27 if ACTION_CORRECTION else 0x6FCB11)])
    if SELECTOR_INIT:
        spans.extend([(0x6FB4D2,0x6FB517 if ACTION_RISK else 0x6FB4F9),(0x6C87E0,0x6C98BC if SELECTOR_RETURN else 0x6C913A if SELECTOR_GATE else 0x6C98BC if SELECTOR_RETURN else 0x6C913A if SELECTOR_GATE else 0x6C8B3C if SELECTOR_FACTOR else 0x6C8924),(0x714D30,0x714D40)])
    if ACCEPT_RANK:
        spans.extend([(0x6FAF21,0x6FAF3C),(0x6FB3B2,0x6FB4D2)])
    if ACCEPT_PREFIX:
        spans.extend([(0x6FAD40,0x6FB4D2 if ACCEPT_RANK else 0x6FAF21 if ACCEPT_SCORE else 0x6FADD2),(0x6CC4E0,0x6CC533)])
    if RANK_STEP:
        spans.append((0x945FF0,0x94620D))
    if DIRECTION_SCORE:
        spans.append((0x713E90,0x713FC0))
    if RANDOM_SCORE:
        spans.append((0x7127C3,0x712800))
    if LANE_STEP:
        spans.append((0x6BD5B0,0x6BD760))
    if POST_KEEPER:
        for function in json.loads((ROOT/'research/functions/decision-eligibility-static.json').read_text())['functions'].values():
            items=function['disassembly']['items'];spans.append((int(items[0]['address'],16),int(items[-1]['address'],16)+len(bytes.fromhex(items[-1]['bytes']))))
    if KEEPER_STEP:
        spans.extend([(0x713D90,0x713E8A),(0x6CB6C0,0x6CB700)])
    if ACTION_SCORE:
        spans.append((0x700BD0,0x701FDF))
    refs, instructions,protected = {}, [], {}
    for start, end in spans:
        listing = subprocess.check_output([
            "/opt/homebrew/bin/i686-w64-mingw32-objdump", "-d", "-w",
            f"--start-address={start}", f"--stop-address={end}", "game/cm0102.exe"
        ], cwd=ROOT, text=True)
        for line in listing.splitlines():
            fields = line.split("\t")
            if len(fields) < 3 or not re.fullmatch(r"\s*[0-9a-f]+:", fields[0]):
                continue
            address = int(fields[0].strip()[:-1], 16)
            code = bytes.fromhex(fields[1]); text = " ".join(fields[2:])
            assert read(address, len(code)) == code
            instructions.append(dict(address=address, bytes=code.hex(), instruction=text))
            if text.split()[0].startswith(("j", "call")) and "*" not in text:
                continue
            for token_match in re.finditer(r"0x[0-9a-f]+", text):
                token=token_match.group()
                # Logical immediates are bit masks, even when their numeric
                # value lies inside the PE address range (e.g. 0x800000).
                if token_match.start()>0 and text[token_match.start()-1]=='$' and text.split()[0] in ('and','andl','or','orl','xor','xorl','test','testl'):
                    value=int(token,16);encoded=struct.pack('<I',value)
                    if 0x400000<=value<0xDE7000 and encoded in code:
                        protected[address+code.index(encoded)]=value
                    continue
                old = int(token, 16)
                if not 0x400000 <= old < 0xDE7000:
                    continue
                encoded = struct.pack("<I", old)
                if encoded not in code:
                    continue
                assert code.count(encoded) == 1
                refs[address + code.index(encoded)] = old
                if text.startswith("jmp") and "*" in text:
                    for j in range(256):
                        value = struct.unpack("<I", read(old + j * 4, 4))[0]
                        if not 0x401000 <= value < 0x970000:
                            break
                        refs[old + j * 4] = value
    (ROOT / "build/loop_prefix_relocations.inc").write_text(
        "".join(f"{{0x{at:x},0x{old:x}}},\n" for at, old in sorted(refs.items())))
    rng_sites = sorted({i['address'] for i in instructions if re.fullmatch(r'call\s+0x90cfc0',i['instruction'])})
    (ROOT/'build/loop_rng_sites.inc').write_text(''.join(f'0x{at:x},\n' for at in rng_sites))
    (ROOT/'build/loop_protected_immediates.inc').write_text(''.join(f'{{0x{at:x},0x{value:x}}},\n' for at,value in sorted(protected.items())))
    (ROOT / "build/loop-prefix-instruction-proof.json").write_text(json.dumps(
        dict(target_sha256=TARGET, spans=spans, instructions=instructions,
             relocations=[dict(address=a, expected=v) for a, v in sorted(refs.items())],
             protected_immediates=[dict(address=a,expected=v) for a,v in sorted(protected.items())]), indent=2) + "\n")


def main():
    report_path = ROOT / f"research/experiments/{STEM}-2026-10-26.json"
    report = dict(target_sha256=TARGET, date=datetime.now(timezone.utc).isoformat(), steps=[],
                  limitations=["Synthetic normal-loop inputs; attribute byte +1=40; pow branch not reached.",
                               "Full 1 MiB arena and final PRNG checked; no ordered RNG-site trace yet.",
                               "Private original-code execution; not a live-match trace or G2 closure."])

    def save():
        report_path.write_text(json.dumps(report, indent=2) + "\n")

    def step(name, command):
        try:
            result = subprocess.run(command, cwd=ROOT, text=True, capture_output=True, timeout=60)
            row = dict(name=name, command=command, exit=result.returncode, stdout=result.stdout, stderr=result.stderr)
        except subprocess.TimeoutExpired:
            row = dict(name=name, command=command, exit=124, stdout="", stderr="timeout after 60s")
        report['steps'].append(row)
        report['exit'] = row['exit']
        save()
        if row['exit']:
            print(row['stdout'] + row['stderr'], flush=True)
            raise SystemExit(row['exit'])
        return row

    prepare()
    step('build_original', [CC, "-O0", "-Wall", "-Wextra", "-Werror", "-Wno-misleading-indentation",
                           *(['-DFULL_CONDITION'] if FULL else []), *(['-DQUEUE_PREP'] if QUEUE else []), *(['-DNEAREST_PREP'] if NEAREST else []), *(['-DLINKS_PREP'] if LINKS else []), *(['-DCANDIDATE_ENTRY'] if CANDIDATE else []), *(['-DCANDIDATE_FULL'] if CANDIDATE_FULL else []), *(['-DREACTION_PREFIX'] if REACTION else []), *(['-DPOSITION_ENTRY'] if POSITION_ENTRY else []), *(['-DPOSITION_NEIGHBOR'] if POSITION_NEIGHBOR else []), *(['-DQUEUE_RUN'] if QUEUE_RUN else []), *(['-DACTION_SEVERITY'] if ACTION_SEVERITY else []), *(['-DDIRECTION_ENTRY'] if DIRECTION_ENTRY else []), *(['-DREPLAY_GRAPH'] if TRACE_PROFILE else []), "-Ibuild", "-Wl,--image-base,0x10000000", "-Wl,--disable-dynamicbase",
                           "tools/penalty_oracle/loop_prefix.c", "-o", "build/loop-prefix-oracle.exe"])
    def win(p):
        return "Z:" + str(ROOT / p).replace("/", "\\")
    command = [WINE, "--bottle", "cm-analysis", "--no-update", "--no-gui",
               str(ROOT / "build/loop-prefix-oracle.exe"), win("game/cm0102.exe"), win("build/random-table.bin")]
    step('original', command + [win(f"build/{STEM}-original.bin")])
    step('repeat_original', command + [win(f"build/{STEM}-repeat.bin")])
    corpus = ROOT / f"build/{STEM}-original.bin"
    repeat = ROOT / f"build/{STEM}-repeat.bin"
    report['corpus_sha256'] = digest(corpus)
    report['repeat_identical'] = digest(repeat) == report['corpus_sha256']
    save()
    assert report['repeat_identical']
    repeat.unlink()
    step('build_port', [ODIN, "build", "tools/check_loop_prefix", "-o:none", "-out:build/check-loop-prefix"])
    checker = [str(ROOT / "build/check-loop-prefix"), str(corpus), "build/random-table.bin"]
    row = step('compare', checker)
    mutant = ROOT / "build/loop-prefix-mutant.bin"
    shutil.copyfile(corpus, mutant)
    mutations = []
    try:
        for label, offset in [('clock', 12+36+1048576+0x8ed0), ('RNG', 12+20)]:
            with mutant.open('r+b') as f:
                f.seek(offset);old=f.read(1);f.seek(offset);f.write(bytes([old[0]^1]))
            result = subprocess.run([checker[0], str(mutant), checker[2]], cwd=ROOT, text=True, capture_output=True, timeout=60)
            with mutant.open('r+b') as f:
                f.seek(offset);f.write(old)
            mutations.append(dict(kind=label, exit=result.returncode, stderr=result.stderr))
            report['mutations_detected'] = mutations
            save()
            assert result.returncode == 3, label
    finally:
        mutant.unlink(missing_ok=True)
    report.update(stdout=row['stdout'], stderr=row['stderr'],
                  instruction_proof_sha256=digest(ROOT/'build/loop-prefix-instruction-proof.json'),
                  oracle_sha256=digest(ROOT/'build/loop-prefix-oracle.exe'),
                  sources_sha256={str(p.relative_to(ROOT)):digest(p) for folder in
                      ['src/sim/match','src/sim/geometry','src/sim/records','src/sim/random','src/sim/penalty','src/sim/numeric','tools/check_loop_prefix']
                      for p in sorted((ROOT/folder).glob('*.odin'))})
    for name in ['tools/penalty_oracle/loop_prefix.c','tools/penalty_oracle/run_loop_prefix.py']:
        report['sources_sha256'][name] = digest(ROOT/name)
    save()
    print(row['stdout'] + f"repeat_identical=true mutations={len(mutations)}/2", flush=True)


if __name__ == "__main__":
    main()
