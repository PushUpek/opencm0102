package tactics

// Partial PCT decoder for the two versions present in this installation.
// File loader 0x005B5D10 and original setter 0x005B3560 establish this layout.
Point :: struct { x,y: i16 }
Partial_Tactic :: struct {
	version: u32,
	first,second: [11]u16,
	markers: [11]u8,
	grid: [11][2][12]Point,
}

le16 :: proc(b: []u8) -> u16 { return u16(b[0])|u16(b[1])<<8 }
le32 :: proc(b: []u8) -> u32 { return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24 }

decode_pct :: proc(data: []u8) -> (tactic: Partial_Tactic,ok: bool) {
	if len(data)!=1428 && len(data)!=1432 && len(data)!=1476 {return {},false}
	marker:=le32(data[:4])
	if marker!=0x07f4b971 && marker!=0x07f4b973 {return {},false}
	tactic.version=marker-0x075bcd15
	for slot in 0..<11 {
		tactic.first[slot]=le16(data[258+slot*2:])
		tactic.second[slot]=le16(data[291+slot*2:])
		tactic.markers[slot]=data[280+slot]
		for state in 0..<2 {
			for cell in 0..<12 {
				offset:=313+slot*96+state*48+cell*4
				x:=transmute(i16)le16(data[offset:])
				y:=transmute(i16)le16(data[offset+2:])
				if x<0 || x>26 || y<0 || y>35 {return {},false}
				tactic.grid[slot][state][cell]={x,y}
			}
		}
	}
	return tactic,true
}
