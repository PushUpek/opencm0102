package main
import "core:fmt"
import "core:os"
import m "../../src/sim/match"
import r "../../src/sim/random"

u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}

PLAYERS :: 40
STRIDE :: 0x1be
BASE :: 0x4796
WORDS :: 205
NONE :: 0xffffffff

main :: proc(){
	if len(os.args)!=2{os.exit(2)}
	raw,err:=os.read_entire_file(os.args[1],context.allocator);if err!=nil{os.exit(2)};defer delete(raw)
	if len(raw)<12||u32le(raw)!=0x51534c50||u32le(raw[8:])!=WORDS{os.exit(2)}
	count:=int(u32le(raw[4:]));if count<1||len(raw)!=12+count*WORDS*4{os.exit(2)}
	modes:=[3]r.Precision{.Bits_24,.Bits_53,.Bits_64}
	arena:=make([]u8,0x10000);defer delete(arena)
	for j in 0..<count{
		row:=raw[12+j*WORDS*4:]
		pc:=u32le(row);if pc>2{os.exit(2)}
		n:=int(u32le(row[4:]));if n<2||n>PLAYERS{os.exit(2)}
		carrier_index,priority_index:=u32le(row[12:]),u32le(row[16:])
		has_carrier,has_priority:=carrier_index!=NONE,priority_index!=NONE
		for i in 0..<len(arena){arena[i]=0}
		// The original harness sets 0x8EB2 whenever either special pointer is set.
		arena[0x8eb2]=u8(has_carrier||has_priority?1:0)
		list:m.Player_List
		list.ok=true;list.count=n
		for i in 0..<n{
			off:=BASE+i*STRIDE
			w:=row[20+i*16:]
			put16(arena,off+0x3b,u16(u32le(w)))
			arena[off+0x104]=u8(u32le(w[4:]))
			arena[off+0x105]=u8(u32le(w[8:]))
			put32(arena,off+0x4d,u32le(w[12:]))
			list.list[i]=off
		}
		if has_carrier{put32(arena,0xf582,m.FIXTURE_BASE+u32(BASE+int(carrier_index)*STRIDE))}
		if has_priority{put32(arena,0x91de,m.FIXTURE_BASE+u32(BASE+int(priority_index)*STRIDE))}
		if !m.sort_player_list(arena,&list,modes[pc]){fmt.eprintf("player-list sort rejected case=%d\n",j);os.exit(3)}
		for i in 0..<n{
			wanted:=int(u32le(row[660+i*4:]))
			if wanted<0||wanted>=PLAYERS||list.list[i]!=BASE+wanted*STRIDE{
				fmt.eprintf("player-list sort mismatch case=%d at=%d got=%d expected=%d\n",j,i,list.list[i],BASE+wanted*STRIDE);os.exit(3)
			}
		}
	}
	fmt.printf("cases=%d player_list_sort=true mismatches=0\n",count)
}

put16 :: proc(a:[]u8,at:int,v:u16){a[at]=u8(v);a[at+1]=u8(v>>8)}

put32 :: proc(a:[]u8,at:int,v:u32){a[at]=u8(v);a[at+1]=u8(v>>8);a[at+2]=u8(v>>16);a[at+3]=u8(v>>24)}
