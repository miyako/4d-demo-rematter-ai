//%attributes = {"invisible":true}
#DECLARE() : Text
// Returns the current local date and time as YYYY-MM-DDTHH:MM:SS. Used for audit rows and retrieval times.
// String(date; ISO date) is not used here because it also writes a time part in 4D 21.
var $date : Text
$date:=String(Year of(Current date); "0000")+"-"+String(Month of(Current date); "00")+"-"+String(Day of(Current date); "00")
return $date+"T"+Time string(Current time)
