package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,reason:string){fmt.eprintln("goal-team-story",k,reason);os.exit(3)}
main :: proc(){
 if len(os.args)!=3{os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)!=12+19968*523||u32le(raw)!=0x33544547||u32le(raw[4:])!=19968||u32le(raw[8:])!=523{os.exit(2)};defer delete(raw)
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=204000{os.exit(2)};defer delete(tb)
 table:[51000]i32;for &x,j in table{x=i32(u32le(tb[j*4:]))}
 draws,queries:=0,0
 for k in 0..<19968 {
  b:=raw[12+k*523:];v:[32]u32;for &x,j in v{x=u32le(b[j*4:])}
  // The real native qualification call is excluded by these raw root/header
  // inputs. Its observer still checks exactly when the own prefix requests it.
  if v[7]!=1||v[8]!=1||v[9]!=0{fail(k,"qualification fixture domain")}
  input:=g.Goal_Team_Early_Input{code=v[1],marked=v[3],competition_present=v[4]!=0,club_competition_matches=v[5]!=0,club_league_matches=v[6]!=0,
   scores={side=u8(v[2]),mode=0,home=u8(v[10]),away=u8(v[11]),previous_home=u8(v[12]),previous_away=u8(v[13]),fixture_type=i16(v[14]),flags=u16(v[15]),period=i16(v[16])},
   clock=i16(v[17]),random=state(b[72:]),precision=r.Precision(v[0])}
  standing:[0x76]u8;fields:=[4]int{0x19,0x41,0x2D,0x55};for field,j in fields{value:=v[28+j];for n in 0..<4{standing[field+n]=u8(value>>u32(n*8))}}
  o,ok:=g.goal_team_late({early=input,standing_present=v[27]!=0,standing=standing},table[:]);if !ok{fail(k,"domain")}
  wanted:=o.value
  if o.qualification{
   story:=g.Goal_Team_Story_Input{code=v[1],club_id=537};copy(story.current[:],b[308:][:8]);registry:[9][23]u8
   for j in 0..<9{copy(registry[j][:],b[316+j*23:][:23])};story.registry=registry[:]
   for j in 0..<20{story.players[j][0x19]=b[248+j];story.players[j][0x35]=b[268+j*2];story.players[j][0x36]=b[269+j*2]}
   wanted,_=g.goal_team_story(story)
  }
  if v[24]!=u32(wanted)||o.random!=state(b[84:])||o.draws.count!=v[25]||u32(o.qualification)!=v[26]||o.boundary!=(o.qualification?u32(0x0048F150):u32(0)) {
   fmt.eprintln(v[1],input.scores,o.random,state(b[84:]),o.draws.count,v[25],o.qualification,v[26]);fail(k,"result/state/qualification")
  }
  for j in 0..<int(o.draws.count) {
   d:=o.draws.records[j];a:=b[128+j*40:]
   if d.site!=u32le(a)||d.bound!=i32(u32le(a[4:]))||d.result!=i32(u32le(a[8:]))||d.before!=state(a[12:])||d.after!=state(a[24:])||d.depth!=u32le(a[36:]){fail(k,"ordered RNG")}
  }
  draws+=int(o.draws.count);queries+=int(o.qualification)
 }
 fmt.printf("cases=19968 goal_team_story=true RNG=%d qualification_calls=%d mismatches=0\n",draws,queries)
}
