package records
import "core:fmt"
Diagnostic_Text :: struct {drive,dir,name,extension:[256]u8,text:[512]u8,length:u32}
// ASCII CRT944CFF splitpath and actual news diagnostic "v%s %s.%s %d".
// The original template adds a dot even when splitpath already returns one.
diagnostic_text :: proc(path:[]u8,line:u32)->(out:Diagnostic_Text,ok:bool){
 if len(path)>255 {return out,false};for byte in path {if byte==0||byte>=128 {return out,false}}
 for &b in out.drive {b=0xa5};for &b in out.dir {b=0xa5};for &b in out.name {b=0xa5};for &b in out.extension {b=0xa5};for &b in out.text {b=0xa5}
 start:=0;if len(path)>=2&&path[1]==':' {copy(out.drive[:2],path[:2]);out.drive[2]=0;start=2} else {out.drive[0]=0}
 slash:=-1;dot:=-1
 for i in start..<len(path) {if path[i]=='/'||path[i]=='\\' {slash=i;dot= -1} else if path[i]=='.' {dot=i}}
 name_start:=slash+1;if slash<start {name_start=start}
 dir_len:=name_start-start;copy(out.dir[:dir_len],path[start:name_start]);out.dir[dir_len]=0
 name_end:=len(path);if dot>=name_start {name_end=dot}
 name_len:=name_end-name_start;copy(out.name[:name_len],path[name_start:name_end]);out.name[name_len]=0
 ext_len:=len(path)-name_end;copy(out.extension[:ext_len],path[name_end:]);out.extension[ext_len]=0
 text:=fmt.bprintf(out.text[:],"v3.9.68 %s.%s %d",string(out.name[:name_len]),string(out.extension[:ext_len]),i32(line))
 out.length=u32(len(text));out.text[len(text)]=0
 return out,true
}
