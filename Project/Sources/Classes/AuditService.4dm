// Writes one row to the AuditEvent table. Called inside the caller's transaction, so an audit
// row is never kept for an operation that was rolled back.
Class constructor()

// Returns a status object. A failed save is reported to the caller, which then rolls back.
Function record($entityType : Text; $entityRef : Text; $action : Text; $detail : Text) : Object
	var $event : 4D.Entity
	$event:=ds.AuditEvent.new()
	$event.occurredAt:=App_Stamp
	$event.actor:="operator"
	$event.entityType:=$entityType
	$event.entityRef:=$entityRef
	$event.action:=$action
	$event.detail:=$detail
	return $event.save()
