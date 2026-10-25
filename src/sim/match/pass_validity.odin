package match

// Validity gate of 00713D90 (called by 00700420):
//   same cell -> valid
//   if abs(choice_distance - player_distance) < field_10C + 10
//      and path_distance >= table_distance -> valid
//   else invalid
// The two distances, the table lookup and 006CC4E0 are caller inputs here.

Pass_Validity_Input :: struct {
	same_cell: bool,
	choice_distance: i32, // cm_choice_caller_006cb6c0(target, '4', lane)
	player_distance: i32, // cm_choice_caller_006cb6c0(player cell)
	field_10c: i8,
	path_distance: f32, // 006CC4E0(target, '4', lane)
	table_distance: f32, // DAT_00A15E44[(dy+dx*9)*4]
}

pass_validity :: proc(input: Pass_Validity_Input) -> bool {
	if input.same_cell {return true}
	delta := input.choice_distance - input.player_distance
	if delta < 0 {delta = -delta}
	if delta >= i32(input.field_10c) + 10 {return false}
	return input.path_distance >= input.table_distance
}
