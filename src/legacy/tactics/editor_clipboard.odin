package tactics

// 0x008A9CB0. Valid cell indices and clipboard points are required.
// Only kind 2 selects the whole grid; other nonzero bytes select a cell.
paste_editor :: proc(editor: ^Partial_Editor,x,y:int)->bool {
 if editor.locked || editor.mode==.Overview || editor.clipboard_kind==0 {return false}
 editor.backup=editor.tactic
 editor.backup_changed=editor.changed
 editor.has_undo=true
 state:=0
 if editor.mode==.With_Ball {state=1}
 if editor.clipboard_kind==2 {paste_grid_state(&editor.tactic,state,editor.clipboard_grid)}
 else {paste_grid_cell(&editor.tactic,state,x,y,editor.clipboard_cell)}
 editor.changed=true
 return true
}

// Action bodies 16/17 in 0x0089F710, after action resolution.
// Copy is allowed while locked; Overview leaves the previous clipboard intact.
copy_editor :: proc(editor: ^Partial_Editor,whole_state:bool,x,y:int)->bool {
 if editor.mode==.Overview {return false}
 state:=0
 if editor.mode==.With_Ball {state=1}
 if whole_state {
  editor.clipboard_grid,_=copy_grid_state(&editor.tactic,state)
  editor.clipboard_kind=2
 } else {
  editor.clipboard_cell,_=copy_grid_cell(&editor.tactic,state,x,y)
  editor.clipboard_kind=1
 }
 return true
}
