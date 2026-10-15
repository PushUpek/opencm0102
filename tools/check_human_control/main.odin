package main
import "core:os"
import "core:fmt"
import m "../../src/legacy/match"
State :: struct {data:[]u8,index:int,states:[32]m.Human_Control_State}
one :: proc(s:^State,club_id:i32,present:bool,id,ex,bl:i32) {
 if id>=16 && id<48 {s.states[int(id)-16]={ex,bl}}
 value,ok:=m.refresh_human_control({id=club_id,has_human=present,human_staff_id=id},{32,100,5},s.states[:])
 i:=s.index;expected:=u32(s.data[i])|u32(s.data[i+1])<<8|u32(s.data[i+2])<<16|u32(s.data[i+3])<<24;s.index+=4
 if !ok || u32(value)!=expected {fmt.eprintf("Resolver mismatch club=%d present=%v id=%d ex=%d bl=%d actual=%v expected=%d\n",club_id,present,id,ex,bl,value,expected);os.exit(3)}
}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=(4*2*8*4*4+5*32)*4 {os.exit(2)}
 s:=State{data=data}
 for club in ([4]i32{0,89,90,94}) {for present in 0..<2 {for id in ([8]i32{-1,0,15,16,17,31,32,47}) {for ex in ([4]i32{0,1,-1,-2147483648}) {for bl in ([4]i32{0,1,-1,-2147483648}) {one(&s,club,present!=0,id,ex,bl)}}}}}
 for club in 95..<100 {for id in 16..<48 {one(&s,i32(club),true,i32(id),0,0)}}
 // Unsupported parent and invalid session indices must not silently become AI clubs.
 _,ok:=m.refresh_human_control({id=95},{32,100,5},s.states[:]);if ok {os.exit(4)}
 _,ok=m.refresh_human_control({id=3,has_human=true,human_staff_id=48},{32,100,5},s.states[:]);if ok {os.exit(4)}
 fmt.println(s.index/4)
}
