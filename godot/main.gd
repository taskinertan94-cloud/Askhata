extends Node3D
var hero: MeshInstance3D
var camera: Camera3D
var foes: Array[MeshInstance3D] = []
var health := {}
var hit_time := {}
var hp := 100.0
var gold := 0
var ore := 0
var xp := 0
var level := 1
var upgrade := 0
var movement := Vector2.ZERO
var finger := -1
var attack_finger := -1
var origin := Vector2.ZERO
var cooldown := 0.0
var skill_cd := 0.0
var status: Label
var stick: Label
var knob: Label
var attack_pad: Label
var trees: Array[MeshInstance3D] = []
var swing := 0.0
func _ready():
 var file = FileAccess.open("user://save.json", FileAccess.READ)
 if file:
  var d = JSON.parse_string(file.get_as_text())
  if d is Dictionary:
   gold = int(d.get("gold",0))
   ore = int(d.get("ore",0))
   xp = int(d.get("xp",0))
   level = maxi(1,int(d.get("level",1)))
   upgrade = int(d.get("upgrade",0))
 var ground = BoxMesh.new()
 ground.size = Vector3(100,0.2,100)
 var floor_mesh = shape(ground,Vector3(0,-0.1,0),Color("#394b32"))
 var shader = Shader.new()
 shader.code = "shader_type spatial; varying vec3 world_pos; void vertex(){world_pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;} void fragment(){vec2 p=world_pos.xz; float n=fract(sin(dot(floor(p*18.0),vec2(12.9898,78.233)))*43758.5453); float moss=smoothstep(0.0,0.8,sin(p.x*0.8)*cos(p.y*0.65)); float path=1.0-smoothstep(1.2,2.8,abs(p.x+sin(p.y*0.18)*2.0)); ALBEDO=mix(mix(vec3(0.16,0.20,0.11),vec3(0.27,0.32,0.15),moss),vec3(0.32,0.24,0.16),path)*(0.75+n*0.45); ROUGHNESS=0.95;}"
 var ground_mat = ShaderMaterial.new()
 ground_mat.shader = shader
 floor_mesh.material_override = ground_mat
 hero = shape(CapsuleMesh.new(),Vector3(0,1,0),Color("#c3a675"))
 camera = Camera3D.new()
 add_child(camera)
 camera.projection = Camera3D.PROJECTION_ORTHOGONAL
 camera.size = 16
 camera.current = true
 var sun = DirectionalLight3D.new()
 add_child(sun)
 sun.rotation_degrees = Vector3(-55,-35,0)
 sun.shadow_enabled = true
 var env = WorldEnvironment.new()
 env.environment = Environment.new()
 env.environment.background_mode = Environment.BG_COLOR
 env.environment.background_color = Color("#536476")
 env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 env.environment.ambient_light_color = Color("#aab9c8")
 env.environment.ambient_light_energy = 0.7
 add_child(env)
 for i in range(80):
  var p = Vector3(randf_range(-45,45),0,randf_range(-45,45))
  if p.length() < 5: continue
  var trunk = CylinderMesh.new()
  trunk.height = 3
  trunk.top_radius = 0.18
  trunk.bottom_radius = 0.35
  shape(trunk,p+Vector3.UP*1.5,Color("#59422f"))
  for layer in range(3):
   var crown = CylinderMesh.new()
   crown.top_radius = 0.05
   crown.bottom_radius = 1.65-float(layer)*0.35
   crown.height = 2.2
   crown.radial_segments = 10
   trees.append(shape(crown,p+Vector3.UP*(2.6+layer*1.0),Color("#294832").lightened(layer*0.035)))
 for i in range(45):
  var rock = SphereMesh.new()
  rock.radial_segments = 7
  rock.rings = 4
  var p = Vector3(randf_range(-45,45),0.18,randf_range(-45,45))
  var obj = shape(rock,p,Color("#62645a"))
  obj.scale = Vector3(randf_range(0.4,1.2),randf_range(0.3,0.7),randf_range(0.5,1.3))
 for i in range(12): spawn()
 var ui = CanvasLayer.new()
 add_child(ui)
 status = Label.new()
 ui.add_child(status)
 status.position = Vector2(18,12)
 button(ui,"Gök Darbesi",Vector2(790,20),func():
  if skill_cd <= 0:
   skill_cd = 8
   strike(6,35+upgrade*5))
 button(ui,"Demirci",Vector2(650,20),forge)
 var hint = Label.new()
 ui.add_child(hint)
 hint.position = Vector2(18,390)
 hint.text = "ASHKARA V0.4b | Altay"
 hint.position = Vector2(350,400)
 stick = pad(ui,"",Vector2(30,245),110)
 knob = pad(ui,"",Vector2(65,280),40)
 attack_pad = pad(ui,"VUR",Vector2(790,260),110)
func pad(ui: CanvasLayer, title: String, pos: Vector2, extent: int) -> Label:
 var l = Label.new()
 ui.add_child(l)
 l.position = pos
 l.size = Vector2(extent,extent)
 l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 l.add_theme_font_size_override("font_size",20)
 var panel = StyleBoxFlat.new()
 panel.bg_color = Color(0.10,0.13,0.12,0.65)
 panel.border_color = Color("#c9a66b")
 panel.set_border_width_all(2)
 panel.set_corner_radius_all(extent/2)
 l.add_theme_stylebox_override("normal",panel)
 l.add_theme_color_override("font_color",Color("#e7c58c"))
 l.text = title
 l.mouse_filter = Control.MOUSE_FILTER_IGNORE
 return l
func button(ui: CanvasLayer, title: String, pos: Vector2, action: Callable):
 var b = Button.new()
 ui.add_child(b)
 b.text = title
 b.position = pos
 b.size = Vector2(130,50)
 b.pressed.connect(action)
func shape(mesh: Mesh, pos: Vector3, color: Color) -> MeshInstance3D:
 var obj = MeshInstance3D.new()
 obj.mesh = mesh
 var mat = StandardMaterial3D.new()
 mat.albedo_color = color
 obj.material_override = mat
 add_child(obj)
 obj.position = pos
 return obj
func spawn():
 var angle = randf()*TAU
 var distance = randf_range(9,24)
 var e = shape(CapsuleMesh.new(),Vector3(cos(angle)*distance,1,sin(angle)*distance),Color("#873e32"))
 foes.append(e)
 health[e] = 35+level*8
 hit_time[e] = 0.0
func _input(event):
 if event is InputEventScreenDrag and event.index == finger:
  movement = ((event.position-origin)/45.0).limit_length()
  if movement.length() < 0.08: movement = Vector2.ZERO
 if event is InputEventScreenTouch and not event.pressed:
  if event.index == finger:
   finger = -1
   movement = Vector2.ZERO
  if event.index == attack_finger: attack_finger = -1
func _unhandled_input(event):
 if event is InputEventScreenTouch:
  if event.pressed:
   if event.position.x < 440 and event.position.y > 100 and finger == -1:
    finger = event.index
    origin = event.position
   elif event.position.x > 650 and event.position.y > 100: attack_finger = event.index
  else:
   if event.index == finger:
    finger = -1
    movement = Vector2.ZERO
   if event.index == attack_finger: attack_finger = -1

func _process(delta):
 knob.position = Vector2(65,280)+movement*35
 attack_pad.modulate = Color(1,0.7,0.4) if attack_finger != -1 else Color.WHITE
 swing = maxf(0,swing-delta*4)
 hero.rotation_degrees.z = sin(swing*PI)*20
 for tree in trees:
  var offset = tree.position-hero.position
  tree.visible = not (offset.x > -0.5 and offset.z > -0.5 and Vector2(offset.x,offset.z).length() < 5)
 cooldown -= delta
 skill_cd -= delta
 var m = movement + Input.get_vector("ui_left","ui_right","ui_up","ui_down")
 m = m.limit_length()
 var right = Vector3(1,0,-1).normalized()
 var down = Vector3(1,0,1).normalized()
 var direction = right*m.x + down*m.y
 hero.position += direction*5*delta
 hero.position.x = clampf(hero.position.x,-48,48)
 hero.position.z = clampf(hero.position.z,-48,48)
 if (attack_finger != -1 or Input.is_key_pressed(KEY_SPACE)) and cooldown <= 0:
  cooldown = 0.65
  strike(3,14+upgrade*4)
 for e in foes:
  var d = e.position.distance_to(hero.position)
  if d < 12 and d > 1.5: e.position = e.position.move_toward(hero.position,2.1*delta)
  hit_time[e] -= delta
  if d <= 1.6 and hit_time[e] <= 0:
   hp -= 7
   hit_time[e] = 1.4
 if hp <= 0:
  hp = 100
  hero.position = Vector3(0,1,0)
  gold = maxi(0,gold-10)
  save_game()
 camera.position = hero.position+Vector3(10,15,10)
 camera.look_at(hero.position)
 status.text = "ALP | Lv %d | HP %d | XP %d/%d\nAltın %d | Cevher %d | Silah +%d" % [level,int(hp),xp,level*100,gold,ore,upgrade]
func strike(radius: float, damage: float):
 swing = 1.0
 for i in range(foes.size()-1,-1,-1):
  var e = foes[i]
  if e.position.distance_to(hero.position)>radius: continue
  health[e] -= damage
  if health[e]<=0:
   foes.remove_at(i)
   health.erase(e)
   hit_time.erase(e)
   e.queue_free()
   gold += 5
   ore += 1
   xp += 12
   if xp >= level*100:
    xp -= level*100
    level += 1
   save_game()
 while foes.size()<12: spawn()
func forge():
 var cost = 10+upgrade*5
 if upgrade<20 and gold>=cost and ore>=int(cost/2.0):
  gold -= cost
  ore -= int(cost/2.0)
  upgrade += 1
  save_game()
func save_game():
 var f = FileAccess.open("user://save.json",FileAccess.WRITE)
 if f: f.store_string(JSON.stringify({"gold":gold,"ore":ore,"xp":xp,"level":level,"upgrade":upgrade}))
