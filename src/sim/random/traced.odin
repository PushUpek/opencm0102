package random

Draw_Record :: struct {site,depth:u32,bound,result:i32,before,after:State}
Draw_Trace :: struct {count:u32,records:[8]Draw_Record}

// Keep the existing verified bounded implementation as the numeric authority.
// Nested calls are replayed on local copied states to expose their entry-order
// records without consuming the caller's stream twice. Check the reconstructed
// child state against the state produced by bounded's actual recursion.
bounded_traced :: proc(state:^State,table:[]i32,bound:i32,precision:Precision,
 trace:^Draw_Trace,site:u32,depth:u32=0)->(result:i32,ok:bool) {
 if !valid(state^,table,precision) || trace.count>=8 {return 0,false}
 before:=state^;index:=trace.count;trace.count+=1
 result,ok=bounded(state,table,bound,precision);if !ok {return 0,false}
 trace.records[index]=Draw_Record{site,depth,bound,result,before,state^}
 if bound< -65535 || bound>65535 {
  // bounded already notified the observer for its real recursive calls.
  // The copied-state reconstruction below only fills Draw_Trace records.
  observer:=bounded_entry_observer;bounded_entry_observer=nil
  defer {bounded_entry_observer=observer}
  child:=before;child.index+=1
  if child.index==TABLE_COUNT {child.index=0;child.bias=crt_next(&child.crt)&65535}
  recursive_bound:=i32(u32(bound)*10)/65535
  _,child_ok:=bounded_traced(&child,table,recursive_bound,precision,trace,0x90d06e,depth+1)
  if !child_ok || child!=state^ {return 0,false}
 }
 return result,true
}
