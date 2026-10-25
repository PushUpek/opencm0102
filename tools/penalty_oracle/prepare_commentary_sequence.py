"""Forty-eight sequences of32 real commentary decisions sharing world/queue/RNG."""
from run import ROOT
from prepare_commentary_actor_run import prepare as previous
from run_decision_late_step import replace_once as once

def prepare():
 s=previous().read_text();s=once(s,'0x32464d52,1536','0x33464d52,1536')
 s=once(s,'static unsigned char actor_registry[64][23],actor_date[8],actor_manager[12];','static unsigned char actor_registry[64][23],actor_date[8],actor_manager[12];\nstatic unsigned char seq_match[65536],seq_queue[11628],seq_registry[64][23],seq_date[8];static uint32_t seq_random[3];')
 marker='uint32_t baseline_rng[3],marks[1354]={0},baseline_marks[1354];'
 s=once(s,marker,'''if(k%32){memcpy(match,seq_match,65536);memcpy(input,match,65536);memcpy(before,seq_queue,11628);memcpy(actor_registry,seq_registry,sizeof(actor_registry));memcpy(actor_date,seq_date,8);memcpy(m+16,seq_random,12);m[8]=match[0x8eb3];m[9]=match[0];m[11]=(uint32_t)(int32_t)*(int16_t*)(match+0x8ed0);m[12]=(uint32_t)(int32_t)*(int16_t*)(match+0x8ed4);m[13]=get32(match+0x4792)!=0;m[14]=match[1];m[15]=get32(match+0x4756);}
 '''+marker)
 # The old footprint assertion restores marks before comparing match. Reapply
 # precisely the computed original marks before persisting the next world.
 marker='fwrite(actor_registry,23,64,f);'
 s=once(s,marker,marker+'''uint32_t sequence[]={k/32,k%32};fwrite(sequence,4,2,f);memcpy(seq_match,input,65536);for(unsigned side=0;side<2;side++)for(unsigned j=0;j<677;j++){unsigned at=4*(0x1f40+j+1000*side)-0x7ae2;put32(seq_match+at,marks[side*677+j]);}memcpy(seq_queue,queue,11628);memcpy(seq_random,m+19,12);memcpy(seq_registry,actor_registry,sizeof(actor_registry));memcpy(seq_date,actor_date,8);''')
 path=ROOT/'build/commentary_sequence.c';path.write_text(s);return path
if __name__=='__main__':print(prepare())
