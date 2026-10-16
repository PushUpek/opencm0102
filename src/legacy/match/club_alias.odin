package legacy_match
Club_Alias_Pair :: struct {source,target:u32}
Club_Alias_Record :: struct {id:u32,has_country:bool,country:i32,flag244:u8}
Club_Alias_Result :: struct {present:bool,index:u32}
// 00540A50. Ordered runtime ID pairs, not hardcoded club names.
// A returned index is pointer arithmetic only; it is not bounds-checked here.
club_alias :: proc(club:^Club_Alias_Record,countries:[3]i32,pairs:[]Club_Alias_Pair,direction:^i32,require_enabled:bool)->(r:Club_Alias_Result,ok:bool) {
 if club==nil {return {},false} // Original diagnostics are outside this API.
 if !club.has_country || (require_enabled && club.flag244==0) {return r,true}
 allowed:=false;for country in countries {if club.country==country {allowed=true;break}}
 if !allowed {return r,true}
 for pair in pairs {
  if club.id!=pair.source {continue}
  if direction!=nil {direction^=1}
  if pair.target==0xffffffff {club.flag244=0;return r,true}
  return {true,pair.target},true
 }
 for pair in pairs {
  if club.id!=pair.target {continue}
  if direction!=nil {direction^=0}
  if pair.source>0x7fffffff {club.flag244=0;return r,true}
  return {true,pair.source},true
 }
 return r,true
}
