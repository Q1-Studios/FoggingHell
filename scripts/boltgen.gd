extends Path3D


var points: Array[Vector3] = []

@export var strikeTarget: Node3D
@export var originMarker: Node3D
@export var lightningSegments: int = 5
@export var rate: float = 2

@export var subLightningProbability: float = 0.3
@export var subLightning: PackedScene

@export var testlocationroot: PackedScene
@export var testlocationthing: PackedScene

@export var kys: bool

var strikeTargetPos: Vector3
var originPoss: Vector3

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	curve = curve.duplicate() if curve else Curve3D.new() # HATE HATE HATE HATE HATE HATE HATE HATE
	initpoints()

func initpoints() -> void:
	#print("MARKER:")
	#print(strikeTarget)
	#print(originMarker)
	strikeTargetPos = strikeTarget.position
	originPoss = originMarker.position
	points.append(originPoss)
	var randomLightningSegments = genSegments(lightningSegments)
	for segment_i in range(randomLightningSegments.size()):
		var targetVec: Vector3 = (strikeTargetPos-points[-1]) * randomLightningSegments[segment_i] / (cumSumOfRemainingSegments(segment_i, randomLightningSegments)) 
		var rdmVec: Vector3 = Vector3(randfn(0, 1), randfn(0, 1), randfn(0, 1)).normalized() * targetVec.length()
		var newPoint: Vector3 = points[-1] + rdmVec.slerp(targetVec, clamp(cumSum(segment_i, randomLightningSegments), 0.5, 1.0))
		points.append(newPoint)

func cumSum(i, segmentArray):
	var sum: float = 0.0
	for j in range(i+1):
		sum += segmentArray[j]
	return sum

func cumSumOfRemainingSegments(i, segmentArray):
	var sum: float = 0.0
	for j in range(i,segmentArray.size()):
		sum += segmentArray[j]
	return sum


	
func genSegments(n) -> Array[float]:
	var segments: Array[float] = []
	var sum: float = 0.0
	for i in range(n):
		var rdm: float = clamp(randfn(1.0, 0.2), 0.5, 1.5) # segment variation
		sum += rdm
		segments.append(rdm)
	for i in range(segments.size()):
		segments[i] = segments[i]/sum
	return segments
	
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
var t: float = 0.0
@export var active:bool = false
func _process(delta: float) -> void:
	#if not active:
	#	return
	t += delta * rate
	while curve.point_count < int(t):
		if points.size() == 0:
			if kys:
				queue_free()
			curve.clear_points()
			initpoints()
			t = 0.0
			#queue_free()
			#return
		var currentPoint = 	points.pop_front()

		#if kys:
			#print("---")
			#print("i am sub")
			#print(currentPoint)
			#print(points)
			#print("---")	
		#print(subLightningProbability * pow((points.size()/float(lightningSegments)),3))
		if(curve.point_count > 1 and points.size() > 2 and randf()<subLightningProbability * pow((points.size()/float(lightningSegments)),3)):
			spawnSubLightning(currentPoint,points.size())
		
		
		curve.add_point(currentPoint)
		
func spawnSubLightning(location: Vector3, segments: int) -> void:
	
	

	var v = strikeTargetPos-location
	var newv = v.slerp(Vector3(randfn(0, 1), randfn(0, 1), randfn(0, 1)).normalized() * v.length(), 0.3)*randf_range(0.35,0.85)
	var targetstrikelocation = location+newv
	
	var sl = subLightning.instantiate()
	#marker
	var subStrikeLocation := Node3D.new()
	subStrikeLocation.position = targetstrikelocation
	sl.add_child(subStrikeLocation)
	sl.strikeTarget = subStrikeLocation
	
	var originsubStrikeLocation := Node3D.new()
	originsubStrikeLocation.position = location
	sl.originMarker = originsubStrikeLocation
	
	sl.lightningSegments = segments
	sl.rate = rate
	sl.subLightningProbability = subLightningProbability * 0.5
	sl.subLightning = subLightning
	add_child(sl)
	
	#debug scheiß
	if false:
		var oasch0 = testlocationroot.instantiate()
		oasch0.position = location
		add_child(oasch0)
		var oasch1 = testlocationthing.instantiate()
		oasch1.position = targetstrikelocation
		add_child(oasch1)

	
	
	return
	#sl = subLightning.instantiate()
	#var subStrikeLocation := Node3D.new()
	#subStrikeLocation.position = getSubLightningRelativeStrikeTarget()
	#sl.add_child(subStrikeLocation)
	#sl.strikeTarget = subStrikeLocation
	#sl.position = location
	#sl.lightningSegments = 2
	#sl.rate = rate
	#sl.subLightningProbability = subLightningProbability * 0.8
	#sl.subLightning = subLightning
	#add_child(sl)
	
