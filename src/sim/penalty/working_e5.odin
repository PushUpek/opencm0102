package penalty
working_e5_attribute :: proc(skill,mode:i8)->f32 {
 value:=int(skill)
 if mode==32 {value=min(value,15)} else if mode==8 {value=min(value,17)}
 else if mode==1 {if value==20 {value=19} else {value=min(value,18)}}
 return f32(value)
}
