extends Node

const GRID_SOURCE_PATH: String = "res://assets/mesh_libraries/templates/"

var grid_map_resources: Dictionary[String, SurfaceProfile]

func _ready() -> void:
	for scene: String in ResourceLoader.list_directory(GRID_SOURCE_PATH):
		var full_path: String = "%s%s" % [GRID_SOURCE_PATH, scene]
		var resource: PackedScene = load(full_path)
		if resource == null:
			push_warning("Resource %s is not a valid packed scene!" % resource.resource_path)
			continue
		var template: Node = resource.instantiate()
		var database: Dictionary[String, SurfaceProfile]
		for child: Node3D in template.get_children():
			if child == null:
				continue
			var surface_component: SurfaceComponent = child.get_node_or_null("SurfaceComponent")
			if surface_component == null:
				push_warning("Resource %s has tile %s, but is missing a surface component" % [resource.resource_path, child.name])
				continue
			if surface_component.profile == null:
				push_warning("Resource %s with tile %s is missing a profile on the surface component!" % [resource.resource_path, child.name])
				continue
			database.set(child.name, surface_component.profile)
		if database.keys().is_empty():
			continue
		grid_map_resources.merge(database)

func get_profiles() -> Array[SurfaceProfile]:
	return grid_map_resources.values()