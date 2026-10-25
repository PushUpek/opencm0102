package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
word :: proc(b:[]u8)->i16{return i16(u16(b[0])|u16(b[1])<<8)}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintf("commentary-run case=%d %s\n",k,s);os.exit(3)}
main :: proc(){
 if len(os.args)!=3{os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)<16||u32le(raw)!=0x33464d52||u32le(raw[4:])!=1536||u32le(raw[8:])!=0x2d6c||u32le(raw[12:])!=40{os.exit(2)};defer delete(raw)
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=204000{os.exit(2)};defer delete(tb);table:[51000]i32;for &x,j in table{x=i32(u32le(tb[j*4:]))}
 pos,total,calls,replays,rollbacks,bounded:=16,0,0,0,0,0
 previous_queue:[11628]u8;previous_match:[65536]u8;previous_random:r.State
 for k in 0..<1536 {
  start:=pos;if pos+96+65536+23256+5420>len(raw){os.exit(2)};v:[24]u32;for &x,j in v{x=u32le(raw[pos+j*4:])};if v[0]!=u32(k){fail(k,"ID")};pos+=96
  match:=raw[pos:pos+65536];pos+=65536
  dictionary:=new(g.Commentary_Dictionary);weights:[3]i16={1,2,3};for &d,j in dictionary.definitions{d={kind=u8((j+k/3)%3),urgent=(j+k/3)%7==0,history=i8((j+k/3)%4),clear=(j+k/3)%11==0,count=3,bound=6};dictionary.weights[j]=weights[:]}
  i:=g.Commentary_Run_Input{message={code=i16(v[2]),player=u8(v[3]),side=u8(v[4]),other=u8(v[5]),other_side=u8(v[6]),extra=v[7]},dictionary=dictionary,x=4,y=i8(match[0x8ea8]),match_side=match[0x8eab],weather=v[15],pitch=u8(v[14]),timed_minute=word(match[0x8d4c:]),timed_side=match[0x8d4e],queue={match_mode=u8(v[8]),minute_clock=v[9]!=0,fixture_filter=v[13]!=0,clock=i16(v[11]),period=i16(v[12]),random={crt=v[16],index=int(v[17]),bias=v[18]},precision=r.Precision(v[1])}}
  copy(i.queue.queue[:],raw[pos:pos+11628]);pos+=11628;expected:=raw[pos:pos+11628];pos+=11628
  replay:=new(g.Commentary_Replay_Input);replay.ball={match[0x8ea7],match[0x8ea8]};replay.carrier= -1
  for j in 0..<40{copy(replay.players[j][:],match[0x4796+j*446:0x4796+(j+1)*446])}
  for side in 0..<2{for j in 0..<11{at:=0xe000+side*32+j*2;replay.tactics[side][j]=u16(match[at])|u16(match[at+1])<<8}}
  for side in 0..<2{replay.counts[0][side]=i8(match[0x215e+88+side]);for j in 0..<int(replay.counts[0][side]){replay.cells[0][side][j]=u8((u32le(match[0x215e+(side*11+j)*4:])-0x20004796)/446)}};i.replay=replay
  
  nc:=int(u32le(raw[start+96+65536+23256+5416:]));env_at:=start+94308+nc*24+int(v[22])*40;env:=raw[env_at:env_at+1484]
  actor_context:=new(g.Commentary_Actor_Context);registry:[64][23]u8;for &row,j in registry{copy(row[:],env[12+j*23:12+(j+1)*23])}
  for &a,j in actor_context.actors{a.player=replay.players[j];staff_offset:=0xb000+j*110;a.staff_present=true;a.staff_id=i32(u32le(match[staff_offset:]));a.staff_count=i32(u32le(env[8:]));a.parent_id=i32(u32le(match[0xe200+j*4:]));a.staff_date={day=word(match[staff_offset+0x3e:]),year=u16(word(match[staff_offset+0x40:]))};copy(a.current[:],env[:8]);a.registry=registry[:]}
  for side in 0..<2{for &mark,j in actor_context.marks[side]{mark=u32le(match[4*(0x1f40+j+side*1000)-0x7ae2:])}};i.actor_context=actor_context
  tags:=raw[env_at+1484:env_at+1492];if u32le(tags)!=u32(k/32)||u32le(tags[4:])!=u32(k%32){fail(k,"sequence order")}
  if k%32!=0{if i.queue.queue!=previous_queue||i.queue.random!=previous_random{fail(k,"persistent queue/PRNG")};for b,j in previous_match{if b!=match[j]{fmt.eprintln(k,j,b,match[j]);fail(k,"persistent match")}}}
  o,ok:=g.commentary_run(i,table[:]);if !ok{fail(k,"domain")}
  if o.random!=(r.State{crt=v[19],index=int(v[20]),bias=v[21]})||len(o.draws)!=int(v[22])||o.boundary!=v[23]{fmt.eprintln("state",k,o.random,v[19:24],len(o.draws),"calls",o.calls,"codes",o.codes);fail(k,"PRNG/count/boundary")}
  for x,j in o.queue{if x!=expected[j]{fmt.eprintln("queue byte",k,j,x,expected[j],"codes",o.codes,"entries",o.entries,"rollbacks",o.rollbacks);fail(k,"queue")}}
  marks:[1354]u32;for side in 0..<2{for j in 0..<677{marks[side*677+j]=u32le(match[4*(0x1f40+j+1000*side)-0x7ae2:])}};for off in o.marks{code:=(int(off)+0x7ae2)/4-0x1f40;side:=0;if code>=1000{side=1;code-=1000};if code<0||code>=677{fail(k,"mark domain")};marks[side*677+code]=1}
  for m,j in marks{if m!=u32le(raw[pos+j*4:]){fail(k,"marks")}};pos+=5416
  actual_calls:=int(u32le(raw[pos:]));pos+=4;if int(o.calls)!=actual_calls{fmt.eprintln("calls",k,o.calls,actual_calls);fail(k,"call count")}
  for m,j in o.entries{a:=raw[pos+j*24:];if i32(m.code)!=i32(u32le(a))||u32(m.player)!=u32le(a[4:])||u32(m.side)!=u32le(a[8:])||u32(m.other)!=u32le(a[12:])||u32(m.other_side)!=u32le(a[16:])||m.extra!=u32le(a[20:]){fmt.eprintln("entry",k,j,m);fail(k,"recursive arguments")}};pos+=actual_calls*24
  for d,j in o.draws{a:=raw[pos+j*40:];if d.site!=u32le(a)||d.bound!=i32(u32le(a[4:]))||d.result!=i32(u32le(a[8:]))||d.before!=state(a[12:])||d.after!=state(a[24:])||d.depth!=u32le(a[36:]){fmt.eprintln("RNG",k,j,d.site,u32le(a));fail(k,"ordered RNG")}}
  previous_queue=o.queue;previous_random=o.random;copy(previous_match[:],match);for off in o.marks{for j in 0..<4{previous_match[int(off)+j]=u8(u32(1)>>uint(j*8))}}
  pos+=len(o.draws)*40+1492;total+=len(o.draws);calls+=int(o.calls);rollbacks+=int(o.rollbacks);replays+=int(o.replays);bounded+=int(o.boundary!=0)
  delete(o.draws);delete(o.marks);delete(o.codes);delete(o.entries);free(dictionary);free(replay);free(actor_context)
 }
 if pos!=len(raw){os.exit(2)};fmt.printf("cases=1536 calls=%d rollbacks=%d replays=%d actor_boundaries=%d RNG=%d mismatches=0\n",calls,rollbacks,replays,bounded,total)
}
