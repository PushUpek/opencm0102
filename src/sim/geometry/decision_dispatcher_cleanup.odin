package geometry
import rec "../records"
import "core:mem"

Decision_Dispatcher_Cleanup_Result :: struct {state:i32,value:u8}
// 00713CC5 -> actual list destruction -> 00713BDE RET4.
// SEH/register restoration belongs to the native ABI, not the portable model.
decision_dispatcher_cleanup :: proc(list:^rec.Owned_List,allocator:=context.allocator)->(out:Decision_Dispatcher_Cleanup_Result,err:mem.Allocator_Error){
 out.state= -1
 err=rec.destroy_owned_list(list,allocator)
 return out,err
}
