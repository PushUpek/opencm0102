package records
// Original English keys used by3013; names and grammatical markers remain explicit.
localization_3013_template :: proc(key:u32)->(string,bool){
 switch key {
 case 0x98811c:return "<%s - Player Name (eg. Collymore)> returns to {}<%s - club name eg Aston Villa>{}",true
 case 0x988170:return "<%s - Player Name (eg. Collymore)> goes AWOL",true
 case 0x9881a0:return "<%s - Player Name (eg. Collymore)> in transfer row",true
 case 0x9881d4:return "<%s - Player Name (eg. Collymore)> misses training",true
 case 0x988208:return "<%s - Player Name (eg. Collymore)> fails to return from leave",true
 case 0x988248:return "<%s - Player Name (eg. Collymore)> decided to report for training today and indicated a willingness to play for the club again.\n\nUnfortunately his return has caused some unrest among his team-mates.",true
 case 0x988310:return "<%s - Player Name (eg. Collymore)> failed to report for training today.\n\nHis agent stated that he will no longer be available to play for {}<%s - Club Name (eg. Liverpoo)>{} and desires a move immediately.",true
 case 0x9883e0:return "<%s - Player Name (eg. Collymore)> missed training today after being denied a move to {}<%s - Club Name (eg. Juventus)>{}.\n\nHis agent made it clear he has no intention of returning to {}<%s - Club Name (eg. Liverpoo)>{} as a result.",true
 case 0x9884cc:return "<%s - Player Name (eg. Collymore)> has failed to return for training after his leave of absence.\n\nHis agent has contacted the club and indicated that the player has no intention of returning in the immediate future.",true
 case 0x9885a4:return " <%s - Player Name (eg. Collymore)> has failed to return to {}<%s - Nation Name (eg. England)>{} after his leave of absence.\n\nHis agent has contacted the club and indicated that the player has no intention of returning in the immediate future.",true
 case 0x988698:return "<%s - Player Name (eg. Collymore)> has failed to return to {}<%s - Nation Name (eg. England)>{} after his leave of absence.\n\nHis agent sent a fax indicating that the player has simply missed his flight and will be returning to {}<%s - Club Name (eg. Liverpool)>{} in the next couple of days.",true
 case 0x9887bc:return "{}<%s - Club Name (eg. Liverpool)>{s} <%s - Player Name (eg. Collymore)> decided to report for training today and indicated a willingness to play for the club again.\n\nIt is rumoured that his return has caused some unrest amongst his team-mates.",true
 case 0x9888b4:return "{}<%s - Club Name (eg. Liverpool)>{s} <%s - Player Name (eg. Collymore)> failed to report for training today.\n\nHis agent stated that he will no longer be available to play for the club and desires a move immediately.",true
 case 0x988990:return "{}<%s - Club Name (eg. Liverpool)>{s} <%s - Player Name (eg. Collymore)> missed training today after being denied a move to {}<%s - Club Name (eg. Juventus)>{}.\n\nHis agent made it clear that the player has no intention of returning to the club.",true
 case 0x988a88:return "{}<%s - Club Name (eg. Liverpool)>{s} <%s - Player Name (eg. Collymore)> has failed to return for training after his leave of absence.\n\nIt is rumoured that his agent has contacted the club and indicated that the player has no intention of returning in the immediate future.",true
 case 0x988b9c:return "{}<%s - Club Name (eg. Liverpool)>{s} <%s - Player Name (eg. Collymore)> has failed to return to {}<%s - Nation Name (eg. England)>{} after his leave of absence.\n\nIt is rumoured that his agent has contacted the club and indicated that the player has no intention of returning in the immediate future.",true
 case 0x988ccc:return "{}<%s - Club Name (eg. Liverpool)>{s} <%s - Player Name (eg. Collymore)> has failed to return to {}<%s - Nation Name (eg. England)>{} after his leave of absence.\n\nIt is rumoured that his agent has contacted the club and indicated that the player has simply missed his flight and will be returning to the club in the next couple of days.",true
 }
 return "",false
}
