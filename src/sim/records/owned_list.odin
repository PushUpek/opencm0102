package records

import "core:mem"

// Logical, pointer-width-independent form of the packed 14-byte list/node.
// A valid list owns distinct allocations, has no cycle, and uses one allocator.
Owned_List_Node :: struct {
 payload: rawptr,
 size: u16,
 next, previous: ^Owned_List_Node,
}
Owned_List :: struct {
 count: u16,
 head, tail: ^Owned_List_Node,
 extra: u32,
}

// 0068D040 -> 0068D010 -> 00944C94. Save next before either allocation is
// released. The original leaves count, tail and extra unchanged (tail dangles).
// Allocator failures are returned; equivalence requires successful releases.
destroy_owned_list :: proc(list:^Owned_List, allocator:=context.allocator)->mem.Allocator_Error {
 for list.head!=nil {
  node:=list.head
  next:=node.next
  if err:=free(node.payload,allocator);err!=nil {return err}
  if err:=free(node,allocator);err!=nil {return err}
  list.head=next
 }
 return nil
}
