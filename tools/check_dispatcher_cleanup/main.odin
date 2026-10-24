package main
import "core:os"
import "core:fmt"
import "core:mem"
import "base:runtime"
import r "../../src/sim/records"
import g "../../src/sim/geometry"

Tracking :: struct {
 backing:mem.Allocator,
 pointers:[64]rawptr,
 tokens:[64]u32,
 released:[64]bool,
 journal:[64]u32,
 count,events:int,
}
release :: proc(data:rawptr,mode:mem.Allocator_Mode,size,alignment:int,old:rawptr,old_size:int,loc:runtime.Source_Code_Location)->([]byte,mem.Allocator_Error){
 t:=cast(^Tracking)data
 if mode!=.Free {return nil,.Mode_Not_Implemented}
 for p,i in t.pointers[:t.count] {if p==old {
  if t.released[i] || t.events>=64 {return nil,.Invalid_Pointer}
  t.released[i]=true;t.journal[t.events]=t.tokens[i];t.events+=1
  return t.backing.procedure(t.backing.data,mode,size,alignment,old,old_size,loc)
 }}
 return nil,.Invalid_Pointer
}
register :: proc(t:^Tracking,p:rawptr,token:u32){if p==nil {os.exit(2)};t.pointers[t.count]=p;t.tokens[t.count]=token;t.count+=1}
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
fail :: proc(k:int,s:string){fmt.eprintf("owned-list mismatch case=%d %s\n",k,s);os.exit(3)}
main :: proc(){
 if len(os.args)!=2{os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)!=12+1536*128||u32le(raw)!=0x31434453||u32le(raw[4:])!=1536||u32le(raw[8:])!=128{os.exit(2)};defer delete(raw)
 total:=0
 for k in 0..<1536 {
  b:=raw[12+k*128:];v:[32]u32;for &x,j in v{x=u32le(b[j*4:])};if v[0]!=u32(k)||v[2]>8{fail(k,"input")};n:=int(v[2])
  t:=Tracking{backing=context.allocator};nodes:[8]^r.Owned_List_Node
  for j in 0..<n{nodes[j]=new(r.Owned_List_Node);register(&t,nodes[j],100+u32(j));nodes[j].size=6;payload,err:=mem.alloc(6);if err!=nil{os.exit(2)};nodes[j].payload=payload;register(&t,payload,200+u32(j))}
  for j in 0..<n{if j+1<n{nodes[j].next=nodes[j+1]};if j>0{nodes[j].previous=nodes[j-1]}}
  list:=r.Owned_List{count=u16(v[3]),extra=v[4]};if n>0{list.head=nodes[0];list.tail=nodes[n-1]};before:=list
  out,err:=g.decision_dispatcher_cleanup(&list,{procedure=release,data=&t});if err!=nil||out.state!= -1||out.value!=0{fail(k,"cleanup result")}
  if list.head!=nil||list.count!=before.count||list.tail!=before.tail||list.extra!=before.extra{fail(k,"header unchanged fields")}
  if v[5]!=u32(t.events)||t.events!=n*2{fail(k,"free count")};for j in 0..<t.events{if t.journal[j]!=v[6+j]{fail(k,"free order")}}
  tail:=n>0?100+u32(n-1):0
  if v[24]!=u32(list.count)||v[25]!=0||v[26]!=tail||v[27]!=list.extra||v[28]!=1||v[29]!=1||v[30]!=1||v[31]!=u32(out.state){fail(k,"epilogue/header/SEH")}
  total+=t.events
 }
 fmt.printf("cases=1536 actual_releases=%d original_RET4_SEH=1536 mismatches=0\n",total)
}
