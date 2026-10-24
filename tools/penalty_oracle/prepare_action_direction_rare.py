"""Independent raw input fixture for the9-argument0070EF39 branch."""
from run import ROOT
from prepare_action_post_direction import prepare as previous
from run_decision_late_step import replace_once as once


def prepare():
    source=previous().read_text()
    source=once(source,'row.v[9]=v/7%2;','row.v[9]=0;')
    source=once(source,'row.v[14]=v/19%2;','row.v[14]=0;')
    source=once(source,'row.v[6]=(uint32_t)(int32_t)(int8_t)v;','row.v[6]=42;')
    source=once(source,'arena[0xe05c]=arena[0xe15c]=v%128;','arena[0xe05c]=arena[0xe15c]=0;')
    source=once(source,'0x31445041,24576,2624','0x31525041,24576,2624')
    path=ROOT/'build/action_direction_rare.c';path.write_text(source);return path

if __name__=='__main__':print(prepare())
