package geometry
import rec "../records"
import "core:mem"
Decision_Execution_Cleanup_Result :: struct {called:bool,cleanup:Decision_Dispatcher_Cleanup_Result}
// Continue only paths where the action caller really returned and stored 0x1000.
// The input list owns the payloads produced by the preceding pressure stage.
decision_execution_cleanup_owned :: proc(previous:^Decision_Execution_Commentary_Result,list:^rec.Owned_List,allocator:=context.allocator)->(o:Decision_Execution_Cleanup_Result,err:mem.Allocator_Error){
 if previous==nil||previous.previous==nil||!previous.previous.source198_stored{return o,nil}
 o.called=true;o.cleanup,err=decision_dispatcher_cleanup(list,allocator);return
}
