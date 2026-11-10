package main

import "core:mem"
import rec "../../src/sim/records"

registry_shape :: proc(data:[]u8)->bool {
 if len(data)<12{return false}
 present,cursor,count:=u32le(data),u32le(data[4:]),u32le(data[8:])
 return present<=1 && count<=4096 && len(data)==12+6*int(count) &&
        (present!=0||count==0) && (cursor==0xffffffff||cursor<count)
}

restore_registry :: proc(data:[]u8,owner:^^rec.Event_Registry)->bool {
 if !registry_shape(data){return false}
 if u32le(data)==0{return true}
 registry,error:=rec.event_registry_alloc(rec.Event_Registry,context.allocator)
 if error!=nil{return false}
 owner^=registry
 cursor,count:=u32le(data[4:]),u32le(data[8:])
 for index in 0..<int(count){
  node,node_error:=rec.event_registry_alloc(rec.Owned_List_Node,context.allocator)
  if node_error!=nil{return false}
  payload,payload_error:=mem.alloc(6,1,context.allocator)
  if payload_error!=nil{free(node);return false}
  bytes:=cast(^[6]u8)payload
  copy(bytes[:],data[12+index*6:18+index*6])
  node.payload=payload;node.size=6;node.previous=registry.tail
  if registry.tail!=nil{registry.tail.next=node}else{registry.head=node}
  registry.tail=node;registry.count+=1
  if u32(index)==cursor{registry.cursor=node}
 }
 return true
}

registry_matches :: proc(data:[]u8,registry:^rec.Event_Registry)->bool {
 if !registry_shape(data)||u32(registry!=nil)!=u32le(data){return false}
 if registry==nil{return true}
 cursor,count:=u32le(data[4:]),u32le(data[8:])
 if u32(registry.count)!=count{return false}
 node:=registry.head
 previous:^rec.Owned_List_Node
 for index in 0..<int(count){
  if node==nil||node.size!=6||node.previous!=previous||node.payload==nil{return false}
  if (node==registry.cursor)!=(u32(index)==cursor){return false}
  bytes:=cast(^[6]u8)node.payload
  for value,j in bytes^ {if value!=data[12+index*6+j]{return false}}
  previous,node=node,node.next
 }
 return node==nil && registry.tail==previous && (cursor!=0xffffffff||registry.cursor==nil)
}
