class_name GroundDetectorComponent extends Component

signal floor_type_changed(profile: SurfaceProfile)

@export var raycast: RayCast3D

var current_profile: SurfaceProfile

func _ready() -> void:
	assert(raycast != null, "Missing raycast")

func _physics_process(_delta: float) -> void:
	var previous_profile: SurfaceProfile = current_profile
	current_profile = detect_surface()
	if previous_profile != current_profile:
		floor_type_changed.emit(current_profile)

func detect_surface() -> SurfaceProfile:
	if not raycast.is_colliding():
		return null

	var collider: Object = raycast.get_collider()
	var profile: SurfaceProfile = _handle_grid_map(collider)
	if profile == null:
		profile = _handle_static_collider(collider)
	
	
	return profile

func _handle_grid_map(ground: Object) -> SurfaceProfile:
	if ground is not GridMap:
		return null
	var grid: GridMap = ground as GridMap
	var collision_point: Vector3 = raycast.get_collision_point()

	var local_grid_position: Vector3 = grid.to_local(collision_point)
	var cell_position: Vector3i = grid.local_to_map(local_grid_position)

	var item_id: int = grid.get_cell_item(cell_position)
	if item_id == grid.INVALID_CELL_ITEM:
		return null
	
	var mesh_name: String = grid.mesh_library.get_item_name(item_id)
	var profile: SurfaceProfile = SurfaceRegistry.grid_map_resources.get(mesh_name)
	if profile == null:
		return null

	return profile

func _handle_static_collider(ground: Object) -> SurfaceProfile:
	if ground is not StaticBody3D:
		return null
	var body: StaticBody3D = ground as StaticBody3D
	if body == null:
		return null
	
	var surface_component: SurfaceComponent = body.get_node_or_null("SurfaceComponent")
	if surface_component == null:
		return null
	return surface_component.profile