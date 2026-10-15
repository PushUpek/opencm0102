package tactics

// 0x00899EA0 selects these labels; 0x008A9E90 maps With Ball to grid state 1.
Editor_Mode :: enum u8 { Overview=1, With_Ball=2, Without_Ball=3 }
Partial_Editor :: struct {
	tactic,backup: Partial_Tactic,
	mode: Editor_Mode,
	clipboard_kind: u8,
	clipboard_cell: Cell_Buffer,
	clipboard_grid: Grid_Buffer,
	locked,changed,has_undo,backup_changed: bool,
}

// Valid points/indices only, as in the isolated original-wrapper comparisons.
// The original backs up 0x3C1F UI bytes; this model retains only Partial_Tactic.
set_editor_point :: proc(editor: ^Partial_Editor,slot,cell_x,cell_y: int,point: Point) -> (trace: Classification_Trace,ok: bool) {
	if editor.locked || editor.mode==.Overview {return {},false}
	if editor.mode!=.With_Ball && editor.mode!=.Without_Ball {return {},false}
	editor.backup=editor.tactic
	editor.backup_changed=editor.changed
	editor.has_undo=true
	state:=0
	if editor.mode==.With_Ball {state=1}
	trace,ok=set_grid_point(&editor.tactic,slot,state,cell_x,cell_y,point)
	editor.changed=true
	return
}
