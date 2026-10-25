"""Keep baseline and interesting phase/discipline cases without changing the game."""
from prepare_direction_collector import prepare as base
from run_decision_late_step import replace_once as once
from run import ROOT

def prepare():
 path,sites=base();source=path.read_text();capture=(ROOT/'tools/runtime_probe/direction_complete_live_capture.inc').read_text()
 capture='static unsigned direction_seen,direction_phase,direction_discipline,direction_filtered;\n'+capture
 marker='if(fwrite(r,sizeof(*r),1,action_binary)!=1||fflush(action_binary))return 0;'
 capture=once(capture,marker,'''direction_seen++;int phase=memcmp(r->match[0]+0x475a,r->match[1]+0x475a,16)!=0;int discipline=0;for(unsigned s=0;s<2;s++)for(unsigned j=0x24;j<=0x26;j++)discipline|=r->players[s][j]!=r->players[s+2][j];for(unsigned s=0;s<2;s++){discipline|=r->players[s][0xff]!=r->players[s+2][0xff];discipline|=memcmp(r->players[s]+0x1a6,r->players[s+2]+0x1a6,4)!=0;}direction_phase+=phase;direction_discipline+=discipline;
 if(action_completed>=8&&!(phase&&direction_phase<=8)&&!discipline){direction_filtered++;action_active=0;return write_byte(sites[2],originals[2]);}
 '''+marker)
 (ROOT/'build/direction_coverage_capture.inc').write_text(capture)
 source=source.replace('"direction_complete_live_capture.inc"','"direction_coverage_capture.inc"')
 source=source.replace('action_completed>=32','(action_completed>=32||(action_completed>=14&&direction_phase>=3&&direction_discipline>=3))')
 source=source.replace('direction_complete_fixture.exe','direction_coverage_fixture.exe')
 source=once(source,'fclose(f);if(!self){','fprintf(f,"{\\"event\\":\\"coverage\\",\\"seen\\":%u,\\"phase_resets\\":%u,\\"discipline_changes\\":%u,\\"filtered\\":%u}\\n",direction_seen,direction_phase,direction_discipline,direction_filtered);fclose(f);if(!self){')
 path=ROOT/'build/trace_direction_coverage.c';path.write_text(source);return path,sites
if __name__=='__main__':print(prepare()[0])
