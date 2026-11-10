package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintf("direction-complete case=%d %s\n",k,s);os.exit(3)}
main :: proc(){
 if len(os.args)!=3{os.exit(1)}
 b,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(b)!=12+98304*2560||u32le(b)!=0x31434441||u32le(b[4:])!=98304||u32le(b[8:])!=2560{fmt.eprintln("bad corpus",len(b));os.exit(2)};defer delete(b)
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=204000{os.exit(2)};defer delete(tb);table:[51000]i32;for &x,j in table{x=i32(u32le(tb[j*4:]))}
 draws,suffix,energy,context_free,context_required,deferred_scores:=0,0,0,0,0,0
 for k in 0..<98304{
  row:=b[12+k*2560:];v:[34]u32;for &x,j in v{x=u32le(row[j*4:])};if v[0]!=u32(k){fail(k,"ID")};profile:=k/3
  i:=g.Action_Direction_Complete_Input{tokens={0x20004796,v[16]!=0?0x20004796:0x20006a6e},outputs={0xdd,0x44,0x88},argument4=i8(v[30]),staff5c=i8(v[6]),staff5d=i8(v[7]),referee25=i8(v[10]),referee27=i8(v[9]),match_penalty={i8(v[12]),i8(~v[12])},team_counter={u8(v[13]),u8(v[14])},human_context=v[15]!=0,fixture_club=true,club_token=0x2000f300,context_club=profile/73%2!=0?0x2000f300:0,club_id=i32(profile%300),club_count=200}
  copy(i.players[0][:],row[136:582]);copy(i.players[1][:],row[582:1028])
  for side in 0..<2{for &x in i.tactics[side]{x=profile/71%3==0?1:u16(profile*7919)}}
  i.prefix={match_present=v[2]!=0,referee_present=v[3]!=0,command=i8(v[4]),clock=i16(v[5]),referee24=i8(v[8]),referee28=i8(v[11]),balance=i16(profile*131),random=state(row[72:]),precision=r.Precision(v[1])}
  o,ok:=g.action_direction_complete(i,table[:]);if !ok{fmt.eprintln(k,i.staff5c,i.referee27);fail(k,"domain")}
  if o.value!=u8(v[24])||o.outputs[0]!=u8(v[25])||o.outputs[1]!=u8(v[26])||o.outputs[2]!=u8(v[27])||i32(o.prefix.balance)!=i32(v[28])||o.random!=state(row[84:])||o.draws.count!=v[29]{fmt.eprintln("case",k,"command",i.prefix.command,"port",o.value,o.outputs,o.prefix.balance,o.draws.count,"native",v[24:30],"factor",o.factor_bits,"adj",o.adjustment);for d in o.draws.records[:o.draws.count]{fmt.eprintln("trace",d.site,d.bound,d.result)};fail(k,"return/output/state")}
  if o.factor_bits!=u64(v[32])|u64(v[33])<<32||i32(o.adjustment)!=i32(v[31]){fmt.eprintln("factor",k,o.factor_bits,u64(v[32])|u64(v[33])<<32,o.adjustment,i32(v[31]));fail(k,"factor/adjustment")}
  if v[25]&0xffffff00!=0xaabbcc00||v[26]&0xffffff00!=0x11223300||v[27]&0xffffff00!=0x55667700{fail(k,"output high bytes")}
  for side in 0..<2{for x,j in o.players[side]{if x!=row[1028+side*446+j]{fmt.eprintln("player",side,j,x,row[1028+side*446+j]);fail(k,"player bytes")}}}
  for j in 0..<int(o.draws.count){d:=o.draws.records[j];a:=row[1920+j*40:];if d.site!=u32le(a)||d.bound!=i32(u32le(a[4:]))||d.result!=i32(u32le(a[8:]))||d.before!=state(a[12:])||d.after!=state(a[24:])||d.depth!=u32le(a[36:]){fmt.eprintln("draw",k,j,d.site,d.bound,d.result,"native",u32le(a),i32(u32le(a[4:])),i32(u32le(a[8:])));fail(k,"ordered RNG")}}
  // A missing graph may only complete if both possible predicate results
  // produce the same externally visible return, writes and ordered RNG.
  unknown,unknown_ok:=g.action_direction_complete(i,table[:],context_unknown=true)
  absent:=i;absent.human_context=false
  present:=i;present.human_context=true;present.fixture_club=true;present.context_club=present.club_token
  left,left_ok:=g.action_direction_complete(absent,table[:]);right,right_ok:=g.action_direction_complete(present,table[:])
  deferred,deferred_ok:=g.action_direction_complete(i,table[:],context_unknown=true,defer_context_score=true)
  if !deferred_ok{fail(k,"deferred domain")}
  if deferred.score_unknown {
   deferred_scores+=1
   if i.prefix.command!=19&&i.prefix.command!=33&&i.prefix.command!=34{fail(k,"deferred command domain")}
   if deferred.prefix.boundary!=0||deferred.energy_called||deferred.outputs[1]!=left.outputs[1]||deferred.alternative_score!=right.outputs[1]{fail(k,"deferred score alternatives")}
   actual:=i.human_context&&i.fixture_club&&(i.club_token==i.context_club||i.club_id>=i.club_count-127)
   expected:=actual?deferred.alternative_score:deferred.outputs[1]
   if expected!=o.outputs[1]||deferred.outputs[0]!=o.outputs[0]||deferred.outputs[2]!=o.outputs[2]||deferred.value!=o.value||deferred.players!=o.players||deferred.prefix!=o.prefix||deferred.random!=o.random||deferred.draws!=o.draws||deferred.factor_bits!=o.factor_bits{fail(k,"deferred native result")}
  }else if deferred.prefix.boundary!=unknown.prefix.boundary{fail(k,"deferred changed non-score boundary")}
  if !unknown_ok||!left_ok||!right_ok{fail(k,"context alternatives domain")}
  for j in 0..<int(unknown.draws.count){
   if j>=int(left.draws.count)||j>=int(right.draws.count)||unknown.draws.records[j]!=left.draws.records[j]||unknown.draws.records[j]!=right.draws.records[j]{fail(k,"unknown context RNG prefix")}
  }
  if unknown.prefix.boundary==0 {
   context_free+=1
   alternatives:=[2]g.Action_Direction_Complete_Result{left,right}
   for known in alternatives {
    if unknown.value!=known.value||unknown.outputs!=known.outputs||unknown.players!=known.players||unknown.prefix!=known.prefix||unknown.random!=known.random||unknown.draws.count!=known.draws.count||unknown.factor_bits!=known.factor_bits||unknown.energy_called!=known.energy_called||unknown.discipline_calls!=known.discipline_calls{fail(k,"unknown context changed observable result")}
   }
  }else{context_required+=1;if unknown.prefix.boundary!=0x006E9B8A{fail(k,"unknown context boundary")}}
  draws+=int(o.draws.count);suffix+=int(o.suffix_called);energy+=int(o.energy_called)
 }
 fmt.printf("cases=98304 suffix=%d energy=%d RNG=%d mismatches=0\n",suffix,energy,draws)
 if context_free==0||context_required==0{fail(0,"context branch coverage")}
 fmt.printf("context_free=%d context_required=%d alternatives=2 mismatches=0\n",context_free,context_required)
 if deferred_scores==0{fail(0,"deferred coverage")}
 fmt.printf("deferred_scores=%d native_alternative_checked=true mismatches=0\n",deferred_scores)
}
