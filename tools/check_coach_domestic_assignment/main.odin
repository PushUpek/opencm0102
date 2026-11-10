package main
import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
Trace :: struct {args,scores,effects:[]u8,positions:int,rows:[dynamic][6]u32,scratch:[8]u8,cache:u32,cache_known:bool}
observe :: proc(ctx:rawptr,candidate,column:int)->bool{
 t:=cast(^Trace)ctx;a:=t.args
 append(&t.rows,[6]u32{u32(candidate),u32le(a[(25+column)*4:])&65535,u32le(a[(45+column)*4:])&65535,u32le(a[(105+column)*4:]),u32le(a[(125+column)*4:]),u32le(a[(85+column)*4:])&255})
 at:=(candidate*t.positions+column)*8;flags:=u32le(t.effects[at:])
 if flags&1!=0{copy(t.scratch[:],t.scores[12+(candidate*t.positions+column)*43+35:][:8])}
 if flags&2!=0{t.cache=u32le(t.effects[at+4:]);t.cache_known=true}
 return true
}
load :: proc(path:string)->[]u8{b,e:=os.read_entire_file(path,context.allocator);if e!=nil{os.exit(2)};return b}
main :: proc(){
 if len(os.args)!=6{os.exit(2)}
 a:=load(os.args[1]);scores:=load(os.args[2]);effects:=load(os.args[3]);native:=load(os.args[4]);arena:=load(os.args[5])
 defer{delete(a);delete(scores);delete(effects);delete(native);delete(arena)}
 if len(a)!=580||len(arena)!=1048576||len(native)<20||u32le(native)!=0x31544343{os.exit(2)}
 count,positions:=int(u32le(a[4:])),int(u32le(a[8:]));if count>20||positions>20||len(scores)!=12+count*positions*43||len(effects)!=count*positions*8||int(u32le(native[4:]))!=count||int(u32le(native[8:]))!=positions{os.exit(2)}
 trace:=Trace{args=a,scores=scores,effects=effects,positions=positions,cache=0xffffffff};defer delete(trace.rows)
 ptr:=u32le(arena[0xFF020:]);if ptr<0x20000000||ptr>0x200FFFF8{os.exit(2)};copy(trace.scratch[:],arena[int(ptr-0x20000000):][:8])
 input:=g.Coach_Assignment_Input{count=count,positions=positions,rating_context=&trace,rating_observer=observe}
 for j in 0..<count{input.valid[j]=true;for col in 0..<positions{input.ratings[j][col]=transmute(i32)u32le(scores[12+(j*positions+col)*43:])}}
 got,ok:=g.coach_assignment(input);if !ok||got.returned!=u32le(native[16:]){fmt.eprintln("assignment return mismatch",ok,got.returned);os.exit(3)}
 for col in 0..<positions{if u32(got.selected[col]+1)!=u32le(native[20+col*4:]){fmt.eprintln("assignment selected mismatch",col,got.selected[col]+1,u32le(native[20+col*4:]));os.exit(3)}}
 at:=20+positions*4;expected_scratch:[8]u8;copy(expected_scratch[:],native[at:at+8]);expected_cache:=u32le(native[at+8:]);at+=12
 native_count:=int(u32le(native[12:]));if len(native)!=at+native_count*24{os.exit(2)}
 for j in 0..<min(len(trace.rows),native_count){for word in 0..<6{expected:=u32le(native[at+j*24+word*4:]);if trace.rows[j][word]!=expected{fmt.eprintf("assignment call order mismatch call=%d word=%d port=%v native_candidate=%d native_role=%d expected_word=%d port_count=%d native_count=%d\n",j,word,trace.rows[j],u32le(native[at+j*24:]),u32le(native[at+j*24+4:]),expected,len(trace.rows),native_count);os.exit(3)}}}
 if len(trace.rows)!=native_count||trace.scratch!=expected_scratch||!trace.cache_known||trace.cache!=expected_cache{fmt.eprintf("assignment effects mismatch calls=%d/%d scratch=%v expected_scratch=%v cache=%d/%d known=%v\n",len(trace.rows),native_count,trace.scratch,expected_scratch,trace.cache,expected_cache,trace.cache_known);os.exit(3)}
 fmt.printf("candidates=%d positions=%d original_rating_calls=%d selected=true order=true recovery_date=true link_cache=true mismatches=0\n",count,positions,native_count)
}
