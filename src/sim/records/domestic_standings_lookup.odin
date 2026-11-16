package records

// 004A4850 with cache=NULL, existing table ordered by signed club ID (+18=FF).
// Constructors initialize caller-local objects; the reached result is bsearch.
domestic_standings_lookup :: proc(ids:[]i32,club:i32)->(index:int,ok:bool) {
 if len(ids)>128{return -1,false}
 for id,i in ids{if i>0&&ids[i-1]>=id{return -1,false}}
 low,high:=0,len(ids)
 for low<high{
  middle:=low+(high-low)/2
  if club==ids[middle]{return middle,true}
  if club<ids[middle]{high=middle}else{low=middle+1}
 }
 return -1,true
}
