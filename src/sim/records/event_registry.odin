package records
import "core:mem"

// Pointer-width-independent form of the original packed 14-byte header.
// Each owned node carries exactly six raw bytes: i32 id, i8 code, i8 severity.
Event_Registry :: struct {count:u16,head,tail,cursor:^Owned_List_Node}
Event_Registration :: struct {iterator_calls:u32,appended:bool}
event_registry_alloc :: proc($T:typeid,allocator:mem.Allocator)->(^T,mem.Allocator_Error){
 p,err:=mem.alloc(size_of(T),align_of(T),allocator);if err!=nil {return nil,err}
 value:=cast(^T)p;value^={};return value,nil
}

// 0062BE00 -> 0068D020/0068D1B0/0068D0D0/0068CFC0. Valid acyclic owned
// graph; count is zero iff head is nil at entry; tail/links/payloads agree.
// code/severity are separate external bytes, not aliases of owned storage.
// All allocations must succeed for equivalence; errors are not transactional.
register_event :: proc(owner:^^Event_Registry,id:i32,code,severity:^i8,allocator:=context.allocator)->(out:Event_Registration,err:mem.Allocator_Error){
 if owner^==nil {
  owner^,err=event_registry_alloc(Event_Registry,allocator);if err!=nil {return out,err}
 }
 list:=owner^;list.cursor=list.head
 for {
  node:=list.cursor;out.iterator_calls+=1
  if node==nil {break}
  list.cursor=node.next
  data:=cast(^[6]u8)node.payload
  if i32(recovery_u32(data[:]))!=id {continue}
  old_code,old_severity:=i8(data[4]),i8(data[5])
  if old_code==code^ {
   sum:=i32(old_severity)+i32(severity^)
   data[5]=u8(i8(min(100,sum)))
  }else if severity^>old_severity {
   data[4]=u8(code^);data[5]=u8(severity^)
  }
  code^=i8(data[4]);severity^=i8(data[5]);return out,nil
 }
 node: ^Owned_List_Node
 node,err=event_registry_alloc(Owned_List_Node,allocator);if err!=nil {return out,err}
 payload,alloc_err:=mem.alloc(6,1,allocator)
 if alloc_err!=nil {free(node,allocator);return out,alloc_err}
 node.payload=payload;node.size=6
 data:=cast(^[6]u8)payload;recovery_put32(data[:],u32(id));data[4]=u8(code^);data[5]=u8(severity^)
 if list.count==0 {list.head=node}else{list.tail.next=node;node.previous=list.tail}
 list.tail=node;list.count+=1;out.appended=true
 return out,nil
}

// Ownership cleanup using the separately verified real-release list port.
// This convenience API also releases the header and clears its owner's pointer.
delete_event_registry :: proc(owner:^^Event_Registry,allocator:=context.allocator)->mem.Allocator_Error {
 if owner^==nil {return nil}
 list:=owner^
 temp:=Owned_List{count=list.count,head=list.head,tail=list.tail}
 err:=destroy_owned_list(&temp,allocator);list.head=temp.head
 if err!=nil {return err}
 err=free(list,allocator);if err==nil {owner^=nil};return err
}
