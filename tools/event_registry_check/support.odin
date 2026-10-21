package event_registry_check
import "core:os"
import "core:fmt"
import "core:mem"
import "base:runtime"
import r "../../src/sim/records"
Entry :: struct {p:rawptr,token:u32,size:int,freed,is_new:bool}
Tracking :: struct {backing:mem.Allocator,entries:[32]Entry,n:int,phase:bool,frees:[19]u32,free_count:int}
track :: proc(data:rawptr,mode:mem.Allocator_Mode,size,alignment:int,old:rawptr,old_size:int,loc:runtime.Source_Code_Location)->([]byte,mem.Allocator_Error){
 t:=cast(^Tracking)data
 #partial switch mode {
 case .Alloc,.Alloc_Non_Zeroed:
  b,e:=t.backing.procedure(t.backing.data,mode,size,alignment,old,old_size,loc);if e!=nil {return b,e}
  if t.n>=32 {return nil,.Out_Of_Memory};t.entries[t.n]={p=raw_data(b),size=size,is_new=t.phase};t.n+=1;return b,e
 case .Free:
  for &e in t.entries[:t.n] {if e.p==old {
   if e.freed||t.free_count>=19 {return nil,.Invalid_Pointer}
   b,err:=t.backing.procedure(t.backing.data,mode,size,alignment,old,old_size,loc);if err!=nil {return b,err}
   e.freed=true;t.frees[t.free_count]=e.token;t.free_count+=1;return b,nil
  }}
  return nil,.Invalid_Pointer
 case:return nil,.Mode_Not_Implemented
 }
}
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
put32 :: proc(b:[]u8,v:u32){for j in 0..<4 {b[j]=u8(v>>uint(j*8))}}
fail :: proc(k:int,s:string){fmt.eprintf("event-registration mismatch case=%d %s\n",k,s);os.exit(3)}
tag :: proc(t:^Tracking,p:rawptr,token:u32){for &e in t.entries[:t.n] {if e.p==p {e.token=token;return}};os.exit(2)}
token :: proc(t:^Tracking,p:rawptr)->u32{if p==nil {return 0};for e in t.entries[:t.n] {if e.p==p {return e.token}};os.exit(2)}
alloc :: proc($T:typeid,a:mem.Allocator)->^T {p,e:=mem.alloc(size_of(T),align_of(T),a);if e!=nil {os.exit(2)};v:=cast(^T)p;v^={};return v}
seed :: proc(t:^Tracking,a:mem.Allocator,b:[]u8)->(owner:^r.Event_Registry,nodes:[9]^r.Owned_List_Node){
 n:=int(u32le(b[20:]));if u32le(b)==0 {return nil,nodes}
 owner=alloc(r.Event_Registry,a);tag(t,owner,1);owner.count=u16(u32le(b[4:]))
 for i in 0..<n {
  nodes[i]=alloc(r.Owned_List_Node,a);tag(t,nodes[i],100+u32(i));p,e:=mem.alloc(6,1,a);if e!=nil {os.exit(2)};nodes[i].payload=p;nodes[i].size=6;tag(t,p,200+u32(i));copy((cast(^[6]u8)p)[:],b[24+i*26+20:24+i*26+26])
 }
 for i in 0..<n {if i>0 {nodes[i].previous=nodes[i-1]};if i+1<n {nodes[i].next=nodes[i+1]}}
 if n>0 {owner.head=nodes[0];owner.tail=nodes[n-1]}
 c:=u32le(b[16:]);if c!=0 {owner.cursor=nodes[c-100]}
 return
}
snapshot :: proc(t:^Tracking,owner:^r.Event_Registry,nodes:^[9]^r.Owned_List_Node)->[258]u8 {
 out:[258]u8;if owner==nil {return out};tag(t,owner,1);out[0]=1
 n:=0;cursor:=owner.head
 for cursor!=nil {
  if n>=9 {os.exit(2)};if nodes[n]!=nil&&nodes[n]!=cursor {os.exit(3)}
  nodes[n]=cursor;tag(t,cursor,100+u32(n));tag(t,cursor.payload,200+u32(n));n+=1;cursor=cursor.next
 }
 put32(out[4:],u32(owner.count));put32(out[8:],token(t,owner.head));put32(out[12:],token(t,owner.tail));put32(out[16:],token(t,owner.cursor));put32(out[20:],u32(n))
 for i in 0..<n {
  node:=nodes[i];off:=24+i*26
  put32(out[off:],token(t,node));put32(out[off+4:],token(t,node.payload));put32(out[off+8:],u32(node.size));put32(out[off+12:],token(t,node.next));put32(out[off+16:],token(t,node.previous));copy(out[off+20:off+26],(cast(^[6]u8)node.payload)[:])
 }
 return out
}
