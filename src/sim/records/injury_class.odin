package records

// 0062EC00: low signed argument byte selects one byte in a stride-13 table.
// raw_table starts at original VA 009E7AD9 - 128*13 and contains 256 rows.
// Negative values deliberately address the bytes before the nominal table.
injury_class :: proc(argument:u32,raw_table:[]u8)->(i8,bool){
 if len(raw_table)!=256*13 {return 0,false}
 index:=int(i8(u8(argument)))+128
 return i8(raw_table[index*13]),true
}
