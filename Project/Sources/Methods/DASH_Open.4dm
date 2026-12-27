//%attributes = {"invisible":true}
// Opens the dashboard in its own window. The window is non-blocking, so the workspace stays usable.
var $window : Integer
$window:=Open form window("Dashboard"; Plain form window)
DIALOG("Dashboard"; New object(); *)
