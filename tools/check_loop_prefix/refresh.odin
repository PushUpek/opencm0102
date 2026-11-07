package main

import "core:os"
import "core:encoding/json"
import m "../../src/sim/match"

load_refresh :: proc(path:string,c:^m.Loop_Refresh_Context)->bool {
 data,error:=os.read_entire_file(path,context.allocator);if error!=nil{return false};defer delete(data)
 return json.unmarshal(data,c)==nil
}
