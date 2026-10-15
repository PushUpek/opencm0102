package tactics

// Original action 15, 0x008A1312..0x008A133B. UI dispatch is outside this model.
// Undo consumes availability, retains the backup and restores the saved changed flag within the copied byte range.
undo_editor :: proc(editor: ^Partial_Editor) -> bool {
	if !editor.has_undo {return false}
	editor.tactic=editor.backup
	editor.changed=editor.backup_changed
	editor.has_undo=false
	return true
}
