package main
import "core:os"
import "core:fmt"
import "core:mem"
import "base:runtime"
import r "../../src/sim/records"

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
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+4096*280 || u32le(raw)!=0x314c574f || u32le(raw[4:])!=4096 || u32le(raw[8:])!=280 {os.exit(2)}
 total:=0
 for k in 0..<4096 {
  b:=raw[12+k*280:];n:=k%33
  if u32le(b)!=u32(k)||u32le(b[4:])!=u32(n)||u32le(b[8:])!=u32(k*7919&65535)||u32le(b[12:])!=(0x81230000~u32(k)) {fail(k,"input")}
  t:=Tracking{backing=context.allocator};nodes:[32]^r.Owned_List_Node
  for i in 0..<n {
   nodes[i]=new(r.Owned_List_Node);register(&t,nodes[i],1001+u32(i))
   nodes[i].size=u16((k+i*999)&65535)
   if (k+i)%5!=0 {
    payload,err:=mem.alloc(1+(k*17+i*31)%446);if err!=nil {os.exit(2)}
    nodes[i].payload=payload;register(&t,nodes[i].payload,2001+u32(i))
   }
  }
  for i in 0..<n {if i+1<n {nodes[i].next=nodes[i+1]};if i>0 {nodes[i].previous=nodes[i-1]}}
  list:=r.Owned_List{count=u16(u32le(b[8:])),extra=u32le(b[12:]),tail=cast(^r.Owned_List_Node)uintptr(0x76543210)}
  if n>0 {list.head=nodes[0];list.tail=nodes[n-1]};before:=list
  allocator:=mem.Allocator{procedure=release,data=&t}
  if err:=r.destroy_owned_list(&list,allocator);err!=nil {fail(k,"release")}
  if list.head!=nil||list.count!=before.count||list.tail!=before.tail||list.extra!=before.extra {fail(k,"header")}
  if u32le(b[16:])!=u32(2*n)||u32le(b[20:])!=u32(t.events)||t.events!=t.count {fail(k,"release count")}
  for freed in t.released[:t.count] {if !freed {fail(k,"leak")}}
  for token,i in t.journal {if token!=u32le(b[24+i*4:]) {fail(k,"release order")}}
  // Repeated destruction sees head=nil and performs no additional release.
  if err:=r.destroy_owned_list(&list,allocator);err!=nil||t.events!=t.count {fail(k,"second destruction")}
  total+=t.events
 }
 fmt.printf("cases=4096 actual_releases=%d mismatches=0\n",total)
}
