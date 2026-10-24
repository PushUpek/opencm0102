"""Generate scoped full-direction tracer from the tested debugger event loop."""
import struct,re,sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'penalty_oracle'))
from run import ROOT,TARGET,digest
from run_decision_late_step import replace_once as once


def original_bytes(address,size=1):
    raw=(ROOT/'game/cm0102.exe').read_bytes();pe=struct.unpack_from('<I',raw,60)[0];start=pe+24+struct.unpack_from('<H',raw,pe+20)[0]
    for j in range(struct.unpack_from('<H',raw,pe+6)[0]):
        _,rva,count,offset=struct.unpack_from('<4I',raw,start+j*40+8)
        if rva<=address-0x400000 and address-0x400000+size<=rva+count:return raw[offset+address-0x400000-rva:offset+address-0x400000-rva+size]
    raise AssertionError(hex(address))


def prepare():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    source=(ROOT/'tools/runtime_probe/trace_first_risk.c').read_text();full=(ROOT/'tools/penalty_oracle/action_direction_complete.c').read_text()
    calls=[int(x,16)for x in re.search(r'const uint32_t sites\[\]=\{([^}]+)\}',full)[1].split(',')];sites=[0x6cfc60,0x6cfc8e,0x90cfc0]+[x+5 for x in calls]
    old=re.search(r'static uint32_t sites\[17\]=\{[^}]+\};static unsigned char originals\[17\];static unsigned site_count=17;',source)[0]
    source=once(source,old,f'static uint32_t sites[{len(sites)}]={{'+','.join(hex(s)for s in sites)+f'}};static unsigned char originals[{len(sites)}];static unsigned site_count={len(sites)};')
    source=once(source,'"first_risk_live_capture.inc"','"direction_complete_live_capture.inc"')
    source=source.replace('first_risk_fixture.exe','direction_complete_fixture.exe').replace('expected[1]=0xe9;','').replace('sizeof(ActionRow)!=1322','sizeof(ActionRow)!=133874').replace('0x314c5246,0,1322','0x314c4446,0,133874')
    pattern=r'unsigned char expected\[\]=\{[^}]+\};';old=re.search(pattern,source)[0];source=once(source,old,'unsigned char expected[]={'+','.join(hex(original_bytes(s)[0])for s in sites)+'};')
    source=once(source,'snprintf(action_inputs_path,sizeof(action_inputs_path),"%s.inputs.bin",argv[3]);action_inputs=fopen(action_inputs_path,"wb");if(!action_inputs)return 31;','')
    source=once(source,'||fclose(action_inputs)','')
    path=ROOT/'build/trace_direction_complete.c';path.write_text(source);return path,sites

if __name__=='__main__':print(prepare()[0])
