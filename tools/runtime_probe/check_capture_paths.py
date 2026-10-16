#!/usr/bin/env python3
"""Check isolation path aliases without accessing a real bottle or process."""
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch
from capture_match import ROOT,isolated_paths

def main():
    checks=0
    cwd='Z:'+str(ROOT/'build/runtime-game').replace('/','\\')+'\\'
    module='Z:'+str(ROOT/'build/runtime-game/cm0102.exe').replace('/','\\')
    with TemporaryDirectory() as temporary:
        home=Path(temporary)
        devices=home/'Library/Application Support/CrossOver/Bottles/test/dosdevices'
        devices.mkdir(parents=True)
        (devices/'z:').symlink_to('/')
        (devices/'y:').symlink_to(ROOT.parent)
        (devices/'x:').symlink_to(home)
        cases=[
            ({'module':module,'cwd':cwd},True),
            ({'module':module.replace('Z:','z:'),'cwd':cwd},True),
            ({'module':'Y:\\'+ROOT.name+'\\build\\runtime-game\\cm0102.exe','cwd':cwd},True),
            ({'module':module,'cwd':cwd+'wrong'},False),
            ({'module':'X:\\'+ROOT.name+'\\build\\runtime-game\\cm0102.exe','cwd':cwd},False),
            ({'module':'Q:\\cm0102.exe','cwd':cwd},False),
            ({'module':'\\\\server\\share\\cm0102.exe','cwd':cwd},False),
            ({'module':'cm0102.exe','cwd':cwd},False),
        ]
        with patch('pathlib.Path.home',return_value=home):
            for snapshot,expected in cases:
                assert isolated_paths(snapshot,'test')==expected,snapshot
                checks+=1
    print(f'path isolation checks={checks} mismatches=0')
if __name__=='__main__':main()
