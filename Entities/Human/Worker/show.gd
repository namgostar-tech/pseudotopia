extends ActionLeaf

func tick(actor: Node, blackboard: Blackboard) -> int:
	actor.show()
	actor.COLLISION_SHAPE_3D.disabled = false
	return SUCCESS
