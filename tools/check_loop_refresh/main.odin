package main

import "core:os"
import "core:fmt"
import "core:encoding/json"
import m "../../src/sim/match"

main :: proc() {
 advanced:=len(os.args)==6&&os.args[4]=="--advanced-rng"
 if len(os.args)!=4&&!advanced{os.exit(1)}
 raw,error:=os.read_entire_file(os.args[1],context.allocator);if error!=nil{os.exit(2)};defer delete(raw)
 c:m.Loop_Refresh_Context
 if json.unmarshal(raw,&c)!=nil{os.exit(2)};defer m.loop_refresh_context_close(&c)
 corpus,e:=os.read_entire_file(os.args[2],context.allocator);if e!=nil||len(corpus)<48+m.ARENA_LEN{os.exit(2)};defer delete(corpus)
 s:=new(m.Match_State);defer free(s)
 baseline:=corpus[48:48+m.ARENA_LEN]
 initial:=baseline
 original:[]u8;defer delete(original)
 if advanced {
  original,error=os.read_entire_file(os.args[5],context.allocator);if error!=nil||len(original)<48+m.ARENA_LEN{os.exit(2)}
  initial=original[48:48+m.ARENA_LEN]
 }
 copy(s.fixture.arena[:],initial)
 s.fixture.arena[0]=s.fixture.arena[0]~1
 if m.loop_refresh_context_init(s,&c){fmt.eprintln("wrong entry arena accepted");os.exit(3)}
 copy(s.fixture.arena[:],initial)
 if !m.loop_refresh_context_init(s,&c){fmt.eprintln("refresh binding rejected");os.exit(3)}
 s.loop_refresh_context=&c
 output:=[dynamic]u8{};defer delete(output)
 calls:=0
 for v in c.bundle.cases {for precision in ([3]u32{0,2,3}) {for update in ([2]bool{false,true}) {
  copy(s.fixture.arena[:],baseline)
  s.model.random=c.bundle.random
  if advanced{s.model.random.crt=s.model.random.crt~0x12345678;s.model.random.index=(s.model.random.index+13)%51000;s.model.random.bias=(s.model.random.bias+37)%32768}
  switch precision{case 0:s.model.precision=.Bits_24;case 2:s.model.precision=.Bits_53;case 3:s.model.precision=.Bits_64}
  p:=m.PLAYERS+v.index*m.STRIDE
  if !m.loop_refresh_player(s,c.bundle.table,p,update){fmt.eprintf("refresh rejected player=%d precision=%d update=%v\n",v.index,precision,update);os.exit(3)}
  a:=s.fixture.arena[:]
  for value,j in a {
   q:=j-p
   allowed:=j>=0xAF&&j<0xB1||q>=0x37&&q<0x39||q>=0x3B&&q<0x3D||q>=0x71&&q<0xF9||q>=0x104&&q<0x118||q>=0x11A&&q<0x198
   if !allowed&&value!=baseline[j]{fmt.eprintf("unexpected arena write %X\n",j);os.exit(3)}
  }
  append(&output,..a[p:p+m.STRIDE]);append(&output,a[0xAF],a[0xB0])
  state:[12]u8;m.put_u32(state[:],0,s.model.random.crt);m.put_u32(state[:],4,u32(s.model.random.index));m.put_u32(state[:],8,s.model.random.bias)
  append(&output,..state[:]);calls+=1
 }}}
 // Reject a stale identity before touching RNG or the arena.
 copy(s.fixture.arena[:],baseline);s.model.random=c.bundle.random
 index:=c.bundle.cases[0].index;p:=m.PLAYERS+index*m.STRIDE
 staff:=int(m.read_u32(s.fixture.arena[:],p+0x69)-m.FIXTURE_BASE)
 s.fixture.arena[staff]=s.fixture.arena[staff]~1
 saved:=new(m.Fixture);saved^=s.fixture;defer free(saved)
 initial_random:=s.model.random
 if m.loop_refresh_player(s,c.bundle.table,p,false)||s.fixture!=saved^||s.model.random!=initial_random{fmt.eprintln("identity rejection was not atomic");os.exit(3)}
 if os.write_entire_file(os.args[3],output[:])!=nil{os.exit(4)}
 fmt.printf("runtime refresh calls=%d outside_writes=0 stale_identity_rejected=true wrong_entry_rejected=true\n",calls)
}
