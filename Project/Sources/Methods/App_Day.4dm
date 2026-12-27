//%attributes = {"invisible":true}
#DECLARE() : Text
// Returns today's local date as YYYY-MM-DD (for file names and labels).
return String(Year of(Current date); "0000")+"-"+String(Month of(Current date); "00")+"-"+String(Day of(Current date); "00")
