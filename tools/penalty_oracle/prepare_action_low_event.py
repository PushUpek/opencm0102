"""Reuse the exact pair fixture and extend its stopped boundary to the low event."""
import re
from run import ROOT
def once(s,a,b):
 assert s.count(a)==1,a
 return s.replace(a,b,1)
def prepare():
 source=(ROOT/'tools/penalty_oracle/action_pair_risk.c').read_text();shared,main=source.split('int main(int argc,char **argv){',1);main='int main(int argc,char **argv){'+main
 # Keep all reached event inputs on the previously verified exact dyadic grid;
 # replace three otherwise redundant risk patterns with the 4000 boundary.
 for a,b in [('0x2f800000','0x37800000'),('0xaf800000','0xb7800000'),('0x45dddfff','0x4579ffff'),('0x45dde000','0x457a0000'),('0x45dde001','0x457a0001')]:shared=once(shared,a,b)
 main=once(main,'sizeof(PairRow)!=896','sizeof(PairRow)!=896||sizeof(LowExtra)!=2016')
 main=once(main,'"action_pair_risk_relocations.inc"','"action_low_event_relocations.inc"')
 main=once(main,'risk_jump(0x6d00db,risk_boundary);','risk_jump(0x6d00db,low_pair_boundary);low_pair_back=va(0x6d00e2);low_admit_back=va(0x6d09f8);low_event_entry=va(0x6d0980);if(memcmp(va(0x6d0107),"\\x8a\\x44\\x24\\x3c\\x84\\xc0",6))die("normal stop");risk_jump(0x6d0107,low_normal_stop);')
 main=once(main,'FILE *out=fopen','unsigned char admit_bytes[6];memcpy(admit_bytes,va(0x6d09f2),6);if(memcmp(admit_bytes,"\\x8b\\x44\\x24\\x1c\\x85\\xc0",6))die("admit bytes");\n FILE *out=fopen')
 main=once(main,'0x31524b50,24576,896,3328','0x3157454c,24576,2912,3328')
 main=once(main,'PairRow row;memset(&row,0,sizeof(row));','PairRow row;LowExtra extra;memset(&row,0,sizeof(row));memset(&extra,0,sizeof(extra));')
 main=once(main,'memcpy(snapshot,arena,65536);','''low_match=arena;int counter=(int16_t[]){-32768,0,3,4,5,6,7,32767}[v/32%8];put16(arena+0xf639,(uint16_t)counter);arena[0x8eb5]=(unsigned char)(v%3==0?0:v%3==1?1:255);
  put32(p0+0xd5,counter>6?0x7fc12345:(uint32_t[]){0,0x80000000,0x37800000,0xb7800000,0x47000000,0xc7000000}[v%6]);
  memcpy(snapshot,arena,65536);extra.counter_before=(uint32_t)(int32_t)(int16_t)get32(arena+0xf639);extra.flag_before=arena[0x8eb5];memcpy(extra.before[0],p0,446);if(row.link)memcpy(extra.before[1],row.link==2?p0:p1,446);''')
 main=once(main,'uint32_t baseline_rng[3],baseline_locals[6];','uint32_t baseline_rng[3],baseline_locals[6],baseline_pair_rng[3];')
 main=once(main,'memcpy(arena,snapshot,65536);reset_rng(row.before);','memcpy(arena,snapshot,65536);reset_rng(row.before);low_exit=1;low_entered=low_calls=low_count=0;memset(low_args,0,sizeof(low_args));memset(low_draws,0,sizeof(low_draws));')
 main=once(main,'patch_rng(0x62cddb,','''const uint32_t event_sites[]={0x6d099d,0x6d09ae,0x6d0a41,0x6d0a6c};for(unsigned j=0;j<4;j++)patch_rng(event_sites[j],pass?(void*)low_observe:va(0x90cfc0));patch_rng(0x6d00f8,pass?(void*)low_event_observer:low_event_entry);memcpy(va(0x6d09f2),admit_bytes,6);if(pass)risk_jump(0x6d09f2,low_admit);
   patch_rng(0x62cddb,''')
 main=once(main,'execute();','low_execute();')
 main=once(main,'memcpy(baseline,arena,65536);','memcpy(baseline_pair_rng,low_pair_rng,12);memcpy(baseline,arena,65536);')
 main=once(main,'else if(memcmp(baseline,arena,65536)','else if(memcmp(baseline_pair_rng,low_pair_rng,12)||memcmp(baseline,arena,65536)')
 main=once(main,'if(memcmp(check,snapshot,65536))die("pair write footprint");','''const unsigned fields[][2]={{0x1c,2},{0x4d,4},{0x55,8},{0xd5,4}};for(unsigned j=0;j<4;j++)memcpy(check+0x1000+fields[j][0],snapshot+0x1000+fields[j][0],fields[j][1]);memcpy(check+0xf639,snapshot+0xf639,2);check[0x8eb5]=snapshot[0x8eb5];if(memcmp(check,snapshot,65536))die("low write footprint");''')
 main=once(main,'if(fwrite(&row,sizeof(row),1,out)!=1)','''state(extra.final_rng);memcpy(extra.pair_rng,low_pair_rng,12);memcpy(row.after,low_pair_rng,12);extra.exit=low_exit;extra.event_calls=low_calls;extra.entered=low_entered;memcpy(extra.args,low_args,16);extra.counter_after=(uint32_t)(int32_t)(int16_t)get32(arena+0xf639);extra.flag_after=arena[0x8eb5];extra.count=low_count;memcpy(extra.draws,low_draws,sizeof(low_draws));memcpy(extra.after[0],p0,446);if(row.link)memcpy(extra.after[1],row.link==2?p0:p1,446);
  if(fwrite(&row,sizeof(row),1,out)!=1||fwrite(&extra,sizeof(extra),1,out)!=1)''')
 (ROOT/'build/action_low_event_shared.inc').write_text(shared)
 (ROOT/'build/action_low_event_main.inc').write_text(main)
 # New operand sites plus the already checked dependency relocation sets.
 pairs=set()
 for name in ['action_pair_risk_relocations.inc','action_event_relocations.inc']:
  pairs.update(tuple(int(x,16) for x in m) for m in re.findall(r'\{0x([0-9a-f]+),0x([0-9a-f]+)\}',(ROOT/'tools/penalty_oracle'/name).read_text()))
 pairs.add((0x6d00e4,0x96d40c))
 expected=''.join('{0x%08x,0x%08x},\n'%x for x in sorted(pairs))
 assert expected==(ROOT/'tools/penalty_oracle/action_low_event_relocations.inc').read_text()
if __name__=='__main__':prepare()
