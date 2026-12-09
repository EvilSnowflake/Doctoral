extends Line2D

#This script is attached to 2D Lines which connect keywords to their options from one line to the
# next. Those lines begin from the end of the parent keyword to the beginning of each child and is
# given a specific color that matches the child keyword. These lines are not connected physically
# to the keywords and so need to be fixed every time any keyword has changed. When created it is
# given the parent and child keyword, and with the fix_both_points function it checks the position
# of those keywords whenever another script tells it to do so.

## This variable should contain the parent node from which the line is going to start from
var start_point_node: Node
## This variable should contain the child node into which the line will end
var end_point_node: Node

## This variable will contain the Vector2 locations that the line will start from and end to. The
## points need to be contained on a packedvector2array because it is the only type that the line2d
## accepts.
var _pnts: PackedVector2Array = []

## This function is used by an external script when creating the line2d in order to inform it about
## the start and end nodes it will need to monitor. It adds the nodes given as input to the
## appropriate variables, appends the beginning of the scene environment to the points array and
## changes its color to the child keyword color. Additionally it connects the instance of any
## of the 2 nodes deletion to the deletion of this line2d and also it connects the act of modifying
## the color of the child node into the changing of this line's color.
func set_point_node(_start: Node, _end: Node) -> void:
	start_point_node = _start
	end_point_node = _end
	_pnts.append(Vector2.ZERO)
	_pnts.append(Vector2.ZERO)
	_start.tree_exited.connect(queue_free)
	_end.tree_exited.connect(queue_free)
	_end.opt_num_modified.connect(change_color)
	change_color(_end.col_number)

## This function is used to adjust the starting and ending position of the line 2D in order to match
## the positions of the parent and child nodes. It awaits for a frame to start the process because
## I want both nodes to first change their positions and then inform this line that it needs to
## change the start and end points. It takes the position of both nodes and then based on them
## it creates the start and end position then adds the points to the packed Vector2 array, or if the
## array already contains 2 vector2's it changes the first and second item to the positions. For the
## start position it calculates it based on the node position + it's height and half its width. For
## the end position it only takes it's position plus half it's width.
func fix_both_points() -> void:
	await get_tree().process_frame
	var start_pos: Vector2 = start_point_node.global_position
	start_pos.y = start_pos.y + start_point_node.size.y
	start_pos.x = start_pos.x + (start_point_node.size.x/2)
	if get_point_count() >= 1: set_point_position(0, start_pos)
	else: add_point(start_pos, 0)
	var end_pos: Vector2 = end_point_node.global_position
	end_pos.x = end_pos.x + (end_point_node.size.x / 2)
	if get_point_count() >= 2: set_point_position(1, end_pos)
	else: add_point(end_pos, 1)

## This function is used to change the color of the line2D. It requires an input of a 3 element
## array which converts into a color value and chages the default color of the line using it. The
## elements need to be between 0 and 255 which are then divided by 255 in order to get a value from
## 0 to 1 and that number influences the Red, Green or Blue part of the color depending on its
## position on the array.
func change_color(_col: Array) -> void:
	default_color = Color(_col[0]/255.0,_col[1]/255.0,_col[2]/255.0)
