extends Node3D
var hero: MeshInstance3D
var camera: Camera3D
var foes: Array[MeshInstance3D] = []
var health := {}
var asset_report := {}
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
var target_label: Label
var target_bar: ProgressBar
var dash_cd := 0.0
var heal_cd := 0.0
var dash_button: Button
var heal_button: Button
var inventory: Array = []
var equipped := {}
var bag: PanelContainer
var bag_list: VBoxContainer
var bag_grid: GridContainer
var gear_list: VBoxContainer
var detail: Label
var selected := -1
var bag_layer: CanvasLayer
var hp_bar: ProgressBar
var xp_bar: ProgressBar
var map_panel: Control
var skill_button: Button
var swing := 0.0
var windups := {}
var hurt_cd := 0.0
var weapon_mode := 0
var weapon_button: Button
var town := true
var town_root: Node3D
var interact_button: Button
var quest_label: Label
var town_npcs := {}
var town_blocks: Array[Rect2] = []
func _ready():
 var d = read_save_data("user://save.json")
 if not d is Dictionary:
  d = read_save_data("user://save.backup.json")
 if d is Dictionary:
  if not d.is_empty():
   gold = int(d.get("gold",0))
   ore = int(d.get("ore",0))
   xp = int(d.get("xp",0))
   level = clampi(int(d.get("level",1)),1,99)
   upgrade = clampi(int(d.get("upgrade",0)),0,20)
   weapon_mode = clampi(int(d.get("weapon_mode",0)),0,1)
   if d.get("inventory",[]) is Array: inventory = d.get("inventory",[])
   if d.get("equipped",{}) is Dictionary: equipped = d.get("equipped",{})
 var ground = BoxMesh.new()
 ground.size = Vector3(100,0.2,100)
 var floor_mesh = shape(ground,Vector3(0,-0.1,0),Color("#394b32"))
 var shader = Shader.new()
 shader.code = "shader_type spatial; varying vec3 world_pos; void vertex(){world_pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;} void fragment(){vec2 p=world_pos.xz; float n=fract(sin(dot(floor(p*18.0),vec2(12.9898,78.233)))*43758.5453); float moss=smoothstep(0.0,0.8,sin(p.x*0.8)*cos(p.y*0.65)); float path=1.0-smoothstep(1.2,2.8,abs(p.x+sin(p.y*0.18)*2.0)); ALBEDO=mix(mix(vec3(0.16,0.20,0.11),vec3(0.27,0.32,0.15),moss),vec3(0.32,0.24,0.16),path)*(0.75+n*0.45); ROUGHNESS=0.95;}"
 var ground_mat = ShaderMaterial.new()
 ground_mat.shader = shader
 floor_mesh.material_override = ground_mat
 if ResourceLoader.exists("res://assets/forest_diff.jpg"):
  var textured = StandardMaterial3D.new()
  textured.albedo_texture = load("res://assets/forest_diff.jpg")
  textured.uv1_triplanar = true
  textured.uv1_world_triplanar = true
  textured.uv1_scale = Vector3(0.45,0.45,0.45)
  textured.roughness = 0.95
  if ResourceLoader.exists("res://assets/forest_normal.jpg"):
   textured.normal_enabled = true
   textured.normal_texture = load("res://assets/forest_normal.jpg")
  floor_mesh.material_override = textured
 hero = shape(CapsuleMesh.new(),Vector3(0,1,0),Color("#c3a675"))
 hero.material_override = invisible_material()
 if not attach_asset(hero,"res://assets/alp.glb"):
  report_asset("res://assets/alp.glb", "FALLBACK_GEOMETRY")
  build_alp(hero)
 build_weapon_visuals()
 camera = Camera3D.new()
 add_child(camera)
 camera.projection = Camera3D.PROJECTION_ORTHOGONAL
 camera.size = 12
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
 env.environment.ambient_light_energy = 0.62
 sun.light_color = Color("#f4dfbc")
 sun.light_energy = 1.05
 env.environment.fog_enabled = true
 env.environment.fog_light_color = Color("#62766d")
 env.environment.fog_density = 0.012
 add_child(env)
 build_forest_detail()
 build_town()
 hero.position = Vector3(0,1,39)
 var ui = CanvasLayer.new()
 add_child(ui)
 status = Label.new()
 ui.add_child(status)
 status.position = Vector2(18,12)
 status.add_theme_font_size_override("font_size",14)
 skill_button = round_skill(ui,"GÖK",Vector2(765,245),func():
  if skill_cd <= 0:
   if town: return
   skill_cd = 8
   strike(6,35+upgrade*5+attack_bonus(),null,0.0,true))
 button(ui,"Çanta",Vector2(810,12),toggle_bag)
 weapon_button = button(ui,"HANÇER",Vector2(610,12),switch_weapon)
 weapon_button.size = Vector2(110,42)
 refresh_weapon_visuals()
 build_bag(ui)
 dash_button = round_skill(ui,"ATIL",Vector2(840,205),func():
  if dash_cd <= 0:
   dash_cd = 5
   if not town:
    hero.position += Vector3(sin(hero.rotation.y),0,cos(hero.rotation.y))*4
    hero.position.x = clampf(hero.position.x,-48,48)
    hero.position.z = clampf(hero.position.z,-48,48))
 heal_button = round_skill(ui,"ŞİFA",Vector2(765,345),func():
  if heal_cd <= 0:
   heal_cd = 20
   hp = minf(100,hp+30))
 target_label = Label.new()
 ui.add_child(target_label)
 target_label.position = Vector2(365,8)
 target_label.size = Vector2(230,24)
 target_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 target_bar = make_bar(ui,Vector2(370,32),Color("#a83c36"))
 var quest = Label.new()
 ui.add_child(quest)
 quest.position = Vector2(18,100)
 quest_label = quest
 quest.text = "ÖTÜKEN\nDemirciye veya şehir kapısına git"
 interact_button = button(ui,"Etkileşim",Vector2(610,345),town_interact)
 interact_button.hide()
 hp_bar = make_bar(ui,Vector2(18,58),Color("#a83c36"))
 xp_bar = make_bar(ui,Vector2(0,426),Color("#c6a05b"))
 map_panel = Control.new()
 ui.add_child(map_panel)
 map_panel.position = Vector2(846,65)
 map_panel.scale = Vector2(0.65,0.65)
 map_panel.size = Vector2(140,140)
 map_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
 map_panel.draw.connect(draw_map)
 var hint = Label.new()
 ui.add_child(hint)
 hint.position = Vector2(18,390)
 hint.text = "ASHKARA V1.6a | Gök Alp"
 hint.position = Vector2(350,402)
 xp_bar.size = Vector2(960,10)
 stick = pad(ui,"",Vector2(30,245),110)
 knob = pad(ui,"",Vector2(65,280),40)
 attack_pad = pad(ui,"VUR",Vector2(850,300),90)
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
func button(ui: CanvasLayer, title: String, pos: Vector2, action: Callable) -> Button:
 var b = Button.new()
 ui.add_child(b)
 b.text = title
 b.position = pos
 b.size = Vector2(130,50)
 b.pressed.connect(action)
 return b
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
 var zone := 0
 var counts: Array[int] = [0,0,0,0,0,0,0,0,0,0]
 for existing in foes:
  counts[int(existing.get_meta("zone_index",0))] += 1
 for i in range(1,10):
  if i == 9 and counts[i] >= 1: continue
  if counts[i] < counts[zone]: zone = i
 var center := zone_center(zone)
 var e = shape(CapsuleMesh.new(),center+Vector3(randf_range(-3,3),0,randf_range(-2,2)),Color("#873e32"))
 e.set_meta("zone_index",zone)
 e.set_meta("home_position",e.position)
 e.material_override = invisible_material()
 var species: String = ["wolf","boar","wolf","goblin","spider","bear","orc","wolf","goblin","wolf"][zone]
 e.set_meta("zone_name", zone_name(zone))
 if not attach_asset(e,"res://assets/"+species+".glb"):
  report_asset("res://assets/"+species+".glb", "FALLBACK_WOLF")
  if not attach_asset(e,"res://assets/wolf.glb"):
   report_asset("res://assets/"+species+".glb", "FALLBACK_GEOMETRY")
   build_wolf(e)
 e.set_meta("species",{"wolf":"Kurt","bear":"Ayı","boar":"Yaban Domuzu","deer":"Geyik","goblin":"Orman İyesi","orc":"Kara Muhafız","spider":"Dev Örümcek"}[species])
 var tag = Label3D.new()
 tag.name = "EnemyTag"
 tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
 tag.position = Vector3(0,1.05,0)
 tag.font_size = 36
 tag.pixel_size = 0.012
 tag.no_depth_test = true
 tag.modulate = Color("#f3c6a0")
 e.add_child(tag)
 foes.append(e)
 var enemy_level := zone+1
 if zone == 9:
  e.set_meta("species","Ulu Kurt")
  e.scale *= 1.8
 e.set_meta("enemy_level", enemy_level)
 e.set_meta("max_hp", (35 + enemy_level * 8) * (4 if zone == 9 else 1))
 health[e] = int(e.get_meta("max_hp"))
 hit_time[e] = 0.0
 windups[e] = 0.0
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
 if transitioning: return
 if is_instance_valid(bag) and bag.visible: return
 if event is InputEventScreenTouch:
  if event.pressed:
   if event.position.x < 440 and event.position.y > 100 and finger == -1:
    finger = event.index
    origin = event.position
   elif event.position.distance_to(Vector2(895,345)) < 60: attack_finger = event.index
  else:
   if event.index == finger:
    finger = -1
    movement = Vector2.ZERO
   if event.index == attack_finger: attack_finger = -1

var transitioning := false

func _process(delta):
 if transitioning: return
 if is_instance_valid(bag) and bag.visible: return
 knob.position = Vector2(65,280)+movement*35
 attack_pad.modulate = Color(1,0.7,0.4) if attack_finger != -1 else Color.WHITE
 swing = maxf(0,swing-delta*4)
 hero.rotation_degrees.z = 0
 for side in [-1,1]:
  var dagger = hero.get_node_or_null("Dagger%d" % side) as Node3D
  if dagger: dagger.rotation.y = side*(-0.5 + sin(swing*PI)*2.2)
 for tree in trees:
  var offset = tree.position-hero.position
  tree.visible = not (offset.x > -0.5 and offset.z > -0.5 and Vector2(offset.x,offset.z).length() < 5)
 hurt_cd = maxf(0,hurt_cd-delta)
 cooldown -= delta
 skill_cd -= delta
 dash_cd = maxf(0,dash_cd-delta)
 heal_cd = maxf(0,heal_cd-delta)
 var m = movement + Input.get_vector("ui_left","ui_right","ui_up","ui_down")
 m = m.limit_length()
 var right = Vector3(1,0,-1).normalized()
 var down = Vector3(1,0,1).normalized()
 var direction = right*m.x + down*m.y
 if direction.length() > 0.05:
  hero.rotation.y = atan2(direction.x,direction.z)
  animate_legs(hero,Time.get_ticks_msec()*0.012,0.55)
 else:
  animate_legs(hero,0,0)
 var next_pos = hero.position + direction*5*delta
 if not town or not town_blocked(next_pos): hero.position = next_pos
 if town: hero.position.z = clampf(hero.position.z,28,48)
 update_town_interaction()
 if not town:
  quest_label.text = "ALTAY ORMANLARI | " + zone_name(nearest_zone(hero.position))
 hero.position.x = clampf(hero.position.x,-48,48)
 hero.position.z = clampf(hero.position.z,-48,48)
 if (attack_finger != -1 or Input.is_key_pressed(KEY_SPACE)) and cooldown <= 0:
  cooldown = 0.42 if weapon_mode == 0 else 0.9
  if weapon_mode == 0:
   strike(2.4,10+upgrade*3+gear_bonus("Silah"))
  else:
   shoot_arrow()
 for e in foes:
  var d = e.position.distance_to(hero.position)
  if float(windups[e]) > 0:
   windups[e] = maxf(0,float(windups[e])-delta)
   if float(windups[e]) == 0:
    if not town and d <= 2.2 and hurt_cd <= 0:
     hp -= maxf(1,5+int(e.get_meta("enemy_level",1))*2-defense_bonus()*0.3)
     hurt_cd = 0.25
     floating_text(hero.position,str(-int(maxf(1,5+int(e.get_meta("enemy_level",1))*2-defense_bonus()*0.3))),Color("#ff7777"))
    hit_time[e] = 1.4
  elif bool(e.get_meta("returning_home",false)) or e.position.distance_to(e.get_meta("home_position",e.position)) >= 9.95 or town or d >= 12.0:
   windups[e] = 0.0
   var home_pos: Vector3 = e.get_meta("home_position",e.position)
   e.position = e.position.move_toward(home_pos,3.0*delta)
   var returning := e.position.distance_to(home_pos) > 0.1
   e.set_meta("returning_home",returning)
   animate_legs(e,Time.get_ticks_msec()*0.014,0.45 if returning else 0.0)
  elif d < 12 and d > 1.5:
   var toward = hero.position-e.position
   e.rotation.y = atan2(toward.x,toward.z)
   var home: Vector3 = e.get_meta("home_position",e.position)
   var pursuit := e.position.move_toward(hero.position,2.1*delta)
   var offset_from_home := pursuit-home
   e.position = home+offset_from_home.limit_length(10.0)
   animate_legs(e,Time.get_ticks_msec()*0.014,0.45)
  else:
   animate_legs(e,0,0)
  var tag = e.get_node_or_null("EnemyTag") as Label3D
  if tag:
   tag.text = "%s | Lv %d\n%d/%d" % [e.get_meta("species","Kurt"),int(e.get_meta("enemy_level",1)),int(health[e]),int(e.get_meta("max_hp",43))]
  hit_time[e] -= delta
  if not town and not bool(e.get_meta("returning_home",false)) and d <= 1.6 and hit_time[e] <= 0 and float(windups[e]) == 0:
   var toward = hero.position-e.position
   e.rotation.y = atan2(toward.x,toward.z)
   windups[e] = 0.45
   hit_time[e] = 1.8
   play_model(e,["attack","bite"])
   floating_text(e.position,"!",Color("#ff9b50"))
 if hp <= 0:
  hp = 100
  hero.position = Vector3(0,1,39) if town else Vector3(0,1,26)
  gold = maxi(0,gold-10)
  save_game()
 camera.position = hero.position+Vector3(10,15,10)
 camera.look_at(hero.position)
 hp_bar.value = hp
 xp_bar.max_value = level*100
 xp_bar.value = xp
 skill_button.disabled = skill_cd > 0
 skill_button.text = "%.0f" % ceil(skill_cd) if skill_cd > 0 else "GÖK"
 dash_button.disabled = dash_cd > 0
 dash_button.text = "%.0f" % ceil(dash_cd) if dash_cd > 0 else "ATIL"
 heal_button.disabled = heal_cd > 0
 heal_button.text = "%.0f" % ceil(heal_cd) if heal_cd > 0 else "ŞİFA"
 var nearest: MeshInstance3D = null
 var best := 8.0
 for e in foes:
  var dist = e.position.distance_to(hero.position)
  if dist < best:
   best = dist
   nearest = e
 target_label.visible = nearest != null
 target_bar.visible = nearest != null
 if nearest != null:
  target_label.text = "%s | Lv %d" % [nearest.get_meta("species","Kurt"),int(nearest.get_meta("enemy_level",1))]
  target_bar.max_value = int(nearest.get_meta("max_hp",43))
  target_bar.value = health[nearest]
 map_panel.queue_redraw()
 status.text = "GÖK ALP | Lv %d | HP %d | XP %d/%d\nAltın %d | Cevher %d | Silah +%d" % [level,int(hp),xp,level*100,gold,ore,upgrade]
func build_weapon_visuals():
 for side in [-1,1]:
  var pivot = Node3D.new()
  pivot.name = "Dagger%d" % side
  hero.add_child(pivot)
  pivot.position = Vector3(side*0.36,-0.12,0.12)
  part(pivot,Vector3(0,0,0.23),Vector3(0.085,0.045,0.42),Color("#c1d0d8"))
  part(pivot,Vector3(0,0,0.02),Vector3(0.16,0.07,0.06),Color("#b18a43"))
  part(pivot,Vector3(0,0,-0.08),Vector3(0.065,0.065,0.16),Color("#443027"))
 var bow = Node3D.new()
 bow.name = "BowVisual"
 hero.add_child(bow)
 bow.position = Vector3(-0.36,0,0.25)
 for i in range(9):
  var t = float(i)/8.0
  var angle = lerpf(-1.1,1.1,t)
  var limb = part(bow,Vector3(0,sin(angle)*0.45,cos(angle)*0.25),Vector3(0.055,0.14,0.065),Color("#815735"))
  limb.rotation.x = angle*0.5
 part(bow,Vector3(0,0,0.113),Vector3(0.012,0.8,0.012),Color("#e4d8b8"))
 bow.hide()

func switch_weapon():
 weapon_mode = 1-weapon_mode
 refresh_weapon_visuals()
 save_game()

func refresh_weapon_visuals():
 weapon_button.text = "HANÇER" if weapon_mode == 0 else "YAY"
 for side in [-1,1]:
  var dagger = hero.get_node_or_null("Dagger%d" % side) as Node3D
  if dagger: dagger.visible = weapon_mode == 0
 var bow = hero.get_node_or_null("BowVisual") as Node3D
 if bow: bow.visible = weapon_mode == 1

func shoot_arrow():
 if town: return
 var target: MeshInstance3D = null
 var distance := 9.0
 for e in foes:
  var d = e.position.distance_to(hero.position)
  if d < distance:
   target = e
   distance = d
 if target == null: return
 var direction = target.position-hero.position
 hero.rotation.y = atan2(direction.x,direction.z)
 var arrow_mesh = BoxMesh.new()
 arrow_mesh.size = Vector3(0.045,0.045,0.65)
 var arrow = shape(arrow_mesh,hero.position+Vector3.UP*0.15,Color("#e6c68b"))
 arrow.look_at(target.position+Vector3.UP*0.15)
 var tween = create_tween()
 tween.tween_property(arrow,"position",target.position+Vector3.UP*0.15,0.18)
 tween.tween_callback(arrow.queue_free)
 strike(distance+0.1,0.0, target, 18+upgrade*4+gear_bonus("Silah"))

func strike(radius: float, damage: float, single_target: MeshInstance3D = null, arrow_damage: float = 0.0, magic: bool = false):
 if town: return
 if single_target != null:
  damage = arrow_damage
 swing = 1.0
 play_model(hero,["spell","cast","magic"] if magic else (["attack","slash","sword"] if single_target == null else ["shoot","bow","attack"]))
 var ring = TorusMesh.new()
 ring.inner_radius = radius*0.85
 ring.outer_radius = radius
 var effect = shape(ring,hero.position-Vector3.UP*0.85,Color("#f3bd62"))
 effect.visible = single_target == null
 var mat = effect.material_override as StandardMaterial3D
 mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
 var tween = create_tween()
 tween.tween_property(mat,"albedo_color",Color(1,0.7,0.2,0),0.25)
 tween.tween_callback(effect.queue_free)
 for i in range(foes.size()-1,-1,-1):
  var e = foes[i]
  if single_target != null and e != single_target: continue
  if e.position.distance_to(hero.position)>radius: continue
  health[e] -= damage
  floating_text(e.position,str(int(damage)),Color("#ffd27a"))
  var away = (e.position-hero.position).normalized()
  var home: Vector3 = e.get_meta("home_position",e.position)
  e.position = home + (e.position + away*0.35 - home).limit_length(10.0)
  if health[e]<=0:
   foes.remove_at(i)
   health.erase(e)
   hit_time.erase(e)
   windups.erase(e)
   play_model(e,["death","die"])
   var death = create_tween()
   death.tween_property(e,"scale",Vector3.ZERO,0.4)
   death.tween_callback(e.queue_free)
   var defeated_level := int(e.get_meta("enemy_level",1))
   gold += 4 + defeated_level
   ore += 2 if defeated_level == 10 else 1
   xp += maxi(1, 8 + int(e.get_meta("enemy_level",1))*4 - maxi(0,level-int(e.get_meta("enemy_level",1)))*3)
   if randf() < 0.35 and inventory.size() < 40:
    drop_item(e.position)
   while level < 99 and xp >= level*100:
    xp -= level*100
    level += 1
   if level == 99: xp = mini(xp,level*100)
   save_game()
 while foes.size()<12: spawn()
func floating_text(pos: Vector3, value: String, tint: Color):
 var label = Label3D.new()
 label.text = value
 label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
 label.font_size = 48
 label.pixel_size = 0.012
 label.modulate = tint
 label.no_depth_test = true
 add_child(label)
 label.position = pos+Vector3.UP*1.3
 var tween = create_tween().set_parallel(true)
 tween.tween_property(label,"position",label.position+Vector3.UP*0.8,0.55)
 tween.tween_property(label,"modulate",Color(tint.r,tint.g,tint.b,0),0.55)
 tween.chain().tween_callback(label.queue_free)
func forge():
 if not town or hero.position.distance_to(Vector3(-5,1,39)) > 3: return
 var cost = 10+upgrade*5
 if upgrade<20 and gold>=cost and ore>=int(cost/2.0):
  gold -= cost
  ore -= int(cost/2.0)
  upgrade += 1
  save_game()
func read_save_data(path: String) -> Variant:
 var f = FileAccess.open(path, FileAccess.READ)
 if f == null: return null
 return JSON.parse_string(f.get_as_text())

func save_game():
 var payload = JSON.stringify({"gold":gold,"ore":ore,"xp":xp,"level":level,"upgrade":upgrade,"inventory":inventory,"equipped":equipped,"weapon_mode":weapon_mode})
 var f = FileAccess.open("user://save.tmp.json", FileAccess.WRITE)
 if f == null:
  push_warning("ASHKARA_SAVE: temporary file open failed")
  return
 f.store_string(payload)
 f.flush()
 var write_error = f.get_error()
 f.close()
 if write_error != OK or not read_save_data("user://save.tmp.json") is Dictionary:
  push_warning("ASHKARA_SAVE: temporary file validation failed")
  return
 if read_save_data("user://save.json") is Dictionary:
  var backup_error = DirAccess.copy_absolute("user://save.json", "user://save.backup.json")
  if backup_error != OK:
   push_warning("ASHKARA_SAVE: backup failed")
   return
 var rename_error = DirAccess.rename_absolute("user://save.tmp.json", "user://save.json")
 if rename_error != OK:
  push_warning("ASHKARA_SAVE: replacement failed")

func invisible_material() -> StandardMaterial3D:
 var mat = StandardMaterial3D.new()
 mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
 mat.albedo_color = Color(0,0,0,0)
 return mat
func part(parent: Node3D, pos: Vector3, size: Vector3, color: Color, rounded: bool = false) -> MeshInstance3D:
 var obj = MeshInstance3D.new()
 if rounded:
  obj.mesh = SphereMesh.new()
 else:
  obj.mesh = BoxMesh.new()
 var mat = StandardMaterial3D.new()
 mat.albedo_color = color
 mat.roughness = 0.65
 obj.material_override = mat
 parent.add_child(obj)
 obj.position = pos
 obj.scale = size
 return obj
func build_alp(p: Node3D):
 var steel = Color("#8c9699")
 var leather = Color("#493329")
 part(p,Vector3(0,0.05,0),Vector3(0.55,0.68,0.34),steel)
 part(p,Vector3(0,0.57,0),Vector3(0.31,0.34,0.31),Color("#c99c78"),true)
 part(p,Vector3(0,0.72,-0.02),Vector3(0.37,0.23,0.37),steel,true)
 part(p,Vector3(0,-0.29,0),Vector3(0.57,0.13,0.38),leather)
 for side in [-1,1]:
  part(p,Vector3(side*0.36,0.25,0),Vector3(0.28,0.27,0.34),steel,true)
  part(p,Vector3(side*0.39,-0.03,0),Vector3(0.17,0.42,0.19),leather)
  var leg = Node3D.new()
  p.add_child(leg)
  leg.position = Vector3(side*0.15,-0.35,0)
  leg.add_to_group("animated_legs")
  leg.set_meta("phase",side)
  part(leg,Vector3(0,-0.25,0),Vector3(0.22,0.50,0.23),leather)
  part(leg,Vector3(0,-0.51,0.07),Vector3(0.24,0.19,0.36),steel)

func build_wolf(p: Node3D):
 var fur = Color("#55504b")
 part(p,Vector3(0,-0.43,0),Vector3(0.56,0.58,1.28),fur,true)
 part(p,Vector3(0,-0.26,0.57),Vector3(0.46,0.48,0.52),fur,true)
 part(p,Vector3(0,-0.32,0.84),Vector3(0.29,0.23,0.42),Color("#393635"),true)
 for side in [-1,1]:
  part(p,Vector3(side*0.15,0.02,0.53),Vector3(0.13,0.28,0.13),fur)
  part(p,Vector3(side*0.17,-0.21,0.72),Vector3(0.07,0.07,0.07),Color("#d9a044"),true)
  for front in [-1,1]:
   var leg = Node3D.new()
   p.add_child(leg)
   leg.position = Vector3(side*0.20,-0.52,front*0.38)
   leg.add_to_group("animated_legs")
   leg.set_meta("phase",side*front)
   part(leg,Vector3(0,-0.23,0),Vector3(0.14,0.46,0.15),fur)
 var tail = part(p,Vector3(0,-0.38,-0.83),Vector3(0.19,0.20,0.65),fur,true)
 tail.rotation.x = -0.45
func animate_legs(p: Node3D, phase: float, amplitude: float):
 if p != hero or swing <= 0:
  if p == hero or float(hit_time.get(p,0)) < 1.0:
   play_model(p,["run","walk","trot"] if amplitude > 0 else ["idle"])
 for child in p.get_children():
  if child.is_in_group("animated_legs"):
   child.rotation.x = sin(phase)*amplitude*float(child.get_meta("phase"))

func attach_asset(parent: Node3D, path: String) -> bool:
 if not ResourceLoader.exists(path):
  report_asset(path, "MISSING")
  return false
 var scene = load(path) as PackedScene
 if scene == null:
  report_asset(path, "INVALID_SCENE")
  return false
 var model = scene.instantiate() as Node3D
 if model == null:
  report_asset(path, "INVALID_ROOT")
  return false
 if model.find_children("*","MeshInstance3D",true,false).is_empty() and not model is MeshInstance3D:
  model.free()
  report_asset(path, "NO_MESH")
  return false
 parent.add_child(model)
 model.position.y = -1.0
 model.scale = Vector3.ONE * (0.58 if parent == hero else 0.48)
 var players = model.find_children("*","AnimationPlayer",true,false)
 if not players.is_empty():
  parent.set_meta("animator",players[0])
  play_model(parent,["idle"])
 report_asset(path, "LOADED clips=%d" % (players[0].get_animation_list().size() if not players.is_empty() else 0))
 return true

func report_asset(path: String, result: String):
 var key = path + " " + result
 if asset_report.has(key): return
 asset_report[key] = true
 print("ASHKARA_ASSET ", key)
func play_model(p: Node3D, choices: Array):
 if not p.has_meta("animator"): return
 var a = p.get_meta("animator") as AnimationPlayer
 if not is_instance_valid(a): return
 for choice in choices:
  for clip in a.get_animation_list():
   if String(clip).to_lower().contains(choice):
    if a.current_animation != clip or not a.is_playing():
     a.play(clip,0.12)
    return

func make_bar(ui: CanvasLayer, pos: Vector2, tint: Color) -> ProgressBar:
 var bar = ProgressBar.new()
 ui.add_child(bar)
 bar.position = pos
 bar.size = Vector2(220,14)
 bar.show_percentage = false
 bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
 var bg = StyleBoxFlat.new()
 bg.bg_color = Color("#20241f")
 bg.set_corner_radius_all(4)
 var fill = StyleBoxFlat.new()
 fill.bg_color = tint
 fill.set_corner_radius_all(4)
 bar.add_theme_stylebox_override("background",bg)
 bar.add_theme_stylebox_override("fill",fill)
 return bar

func draw_map():
 var center = Vector2(70,70)
 map_panel.draw_circle(center,68,Color(0.06,0.10,0.08,0.88))
 map_panel.draw_arc(center,68,0,TAU,64,Color("#c9a66b"),2,true)
 map_panel.draw_line(Vector2(70,8),Vector2(70,132),Color(1,1,1,0.12))
 map_panel.draw_line(Vector2(8,70),Vector2(132,70),Color(1,1,1,0.12))
 for e in foes:
  var offset = e.position-hero.position
  var point = Vector2(offset.x-offset.z,offset.x+offset.z)*2.1
  if point.length() < 62:
   map_panel.draw_circle(center+point,3,Color("#e56c54"))
 map_panel.draw_circle(center,4,Color("#f5d58b"))

func round_skill(ui: CanvasLayer, title: String, pos: Vector2, action: Callable) -> Button:
 var b = Button.new()
 ui.add_child(b)
 b.position = pos
 b.size = Vector2(66,66)
 b.text = title
 b.add_theme_font_size_override("font_size",14)
 for state in ["normal","hover","pressed","disabled","focus"]:
  var panel = StyleBoxFlat.new()
  panel.bg_color = Color(0.12,0.18,0.15,0.85) if state != "disabled" else Color(0.08,0.08,0.08,0.8)
  panel.border_color = Color("#c9a66b")
  panel.set_border_width_all(2)
  panel.set_corner_radius_all(33)
  b.add_theme_stylebox_override(state,panel)
 b.pressed.connect(action)
 return b

func gear_bonus(slot: String) -> int:
 var item = equipped.get(slot,{})
 return int(item.get("power",0))

func drop_item(pos: Vector3):
 var slots = gear_slots()
 var slot: String = slots.pick_random()
 var roll = randf()
 var tiers = ["Sıradan","Nadir","Destansı","Efsanevi","Mitik","Kadim","İlahi"]
 var mult = 1 if roll < 0.60 else (2 if roll < 0.85 else (3 if roll < 0.95 else (4 if roll < 0.985 else (5 if roll < 0.997 else (6 if roll < 0.9995 else 7)))))
 var tier = tiers[mult-1]
 var item = {"slot":slot,"tier":tier,"power":level*mult+randi_range(1,3)}
 inventory.append(item)
 floating_text(pos,tier+" "+slot,Color("#a5d9ff") if mult > 1 else Color.WHITE)


func build_bag(_ui: CanvasLayer):
 bag_layer = CanvasLayer.new()
 bag_layer.layer = 20
 add_child(bag_layer)
 bag = PanelContainer.new()
 bag_layer.add_child(bag)
 bag.position = Vector2.ZERO
 bag.size = Vector2(960,440)
 var skin = StyleBoxFlat.new()
 skin.bg_color = Color("#171915")
 skin.border_color = Color("#9c8050")
 skin.set_border_width_all(2)
 skin.content_margin_left = 16
 skin.content_margin_right = 16
 skin.content_margin_top = 8
 skin.content_margin_bottom = 8
 bag.add_theme_stylebox_override("panel",skin)
 var root = VBoxContainer.new()
 bag.add_child(root)
 var header = HBoxContainer.new()
 root.add_child(header)
 var title = Label.new()
 title.text = "ALP  |  EKİPMAN VE ÇANTA"
 title.modulate = Color("#e6c58d")
 title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 header.add_child(title)
 var close = Button.new()
 close.text = "KAPAT"
 header.add_child(close)
 close.pressed.connect(toggle_bag)
 var columns = HBoxContainer.new()
 root.add_child(columns)
 columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
 gear_list = VBoxContainer.new()
 gear_list.custom_minimum_size = Vector2(280,0)
 columns.add_child(gear_list)
 var scroll = ScrollContainer.new()
 scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 scroll.custom_minimum_size = Vector2(590,0)
 columns.add_child(scroll)
 bag_grid = GridContainer.new()
 bag_grid.columns = 8
 scroll.add_child(bag_grid)
 detail = Label.new()
 detail.text = "Bir eşya seç"
 root.add_child(detail)
 var actions = HBoxContainer.new()
 root.add_child(actions)
 for action in ["Kuşan","Çıkar","Sat","Parçala"]:
  var btn = Button.new()
  btn.text = action
  btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
  actions.add_child(btn)
  btn.pressed.connect(bag_action.bind(action))
 bag.hide()

func toggle_bag():
 bag.visible = not bag.visible
 movement = Vector2.ZERO
 finger = -1
 attack_finger = -1
 selected = -1
 if bag.visible: refresh_bag()

func tier_color(tier: String) -> Color:
 match tier:
  "Nadir": return Color("#78b9ff")
  "Destansı": return Color("#c38aff")
  "Efsanevi": return Color("#ffb04a")
  "Mitik": return Color("#ff6262")
  "Kadim": return Color("#5ce3c8")
  "İlahi": return Color("#fff1a0")
  _: return Color("#c7c7bd")

func refresh_bag():
 for parent in [gear_list,bag_grid]:
  for child in parent.get_children():
   parent.remove_child(child)
   child.queue_free()
 var info = Label.new()
 info.text = "ALP Lv %d | Altın %d\nCevher %d | Çanta %d/40" % [level,gold,ore,inventory.size()]
 gear_list.add_child(info)
 var slots_grid = GridContainer.new()
 slots_grid.columns = 3
 gear_list.add_child(slots_grid)
 for slot in gear_slots():
  var item = equipped.get(slot,{})
  var btn = Button.new()
  btn.text = slot+"\n"+("%s +%d" % [item["tier"],item["power"]] if not item.is_empty() else "Boş")
  btn.custom_minimum_size = Vector2(88,58)
  btn.icon = gear_icon(slot,tier_color(item.get("tier","Sıradan")))
  btn.expand_icon = true
  btn.add_theme_constant_override("icon_max_width",24)
  btn.add_theme_font_size_override("font_size",11)
  slots_grid.add_child(btn)
  btn.pressed.connect(select_gear.bind(slot))
 for i in range(40):
  var btn = Button.new()
  btn.custom_minimum_size = Vector2(68,58)
  bag_grid.add_child(btn)
  var frame = StyleBoxFlat.new()
  frame.bg_color = Color("#252822")
  frame.set_border_width_all(1)
  frame.border_color = Color("#65573d")
  if i < inventory.size():
   var item = inventory[i]
   btn.text = "+%d" % item["power"]
   btn.icon = gear_icon(item["slot"],tier_color(item["tier"]))
   btn.expand_icon = true
   btn.add_theme_constant_override("icon_max_width",34)
   frame.border_color = tier_color(item["tier"])
   btn.add_theme_color_override("font_color",frame.border_color)
   btn.pressed.connect(select_item.bind(i))
  else:
   btn.disabled = true
  btn.add_theme_stylebox_override("normal",frame)
  btn.add_theme_stylebox_override("disabled",frame)
 detail.text = "Bir eşya seç"

var selected_slot := ""
func select_gear(slot: String):
 selected = -1
 selected_slot = slot
 detail.text = slot+" | Çıkarmak için Çıkar tuşuna bas"

func select_item(index: int):
 selected = index
 selected_slot = ""
 var item = inventory[index]
 var diff = int(item["power"])-gear_bonus(item["slot"])
 detail.text = "%s %s +%d | Mevcut eşyaya göre %+d güç" % [item["tier"],item["slot"],item["power"],diff]

func bag_action(action: String):
 if action == "Demirci":
  forge()
 elif action == "Çıkar" and equipped.has(selected_slot) and inventory.size() < 40:
  inventory.append(equipped[selected_slot])
  equipped.erase(selected_slot)
 elif selected >= 0 and selected < inventory.size():
  if action == "Kuşan":
   var item = inventory.pop_at(selected)
   var slot = item["slot"]
   if equipped.has(slot): inventory.append(equipped[slot])
   equipped[slot] = item
  elif action == "Sat":
   var item = inventory.pop_at(selected)
   gold += int(item["power"])*2
  elif action == "Parçala":
   var item = inventory.pop_at(selected)
   ore += maxi(1,int(item["power"]/3.0))
 selected = -1
 selected_slot = ""
 save_game()
 refresh_bag()

func gear_slots() -> Array:
 return ["Silah","Zırh","Miğfer","Eldiven","Çizme","Kemer","Yüzük","Kolye","Küpe","Bileklik","Kalkan","Tılsım"]

func attack_bonus() -> int:
 return gear_bonus("Silah")+gear_bonus("Yüzük")+gear_bonus("Kolye")+gear_bonus("Küpe")+gear_bonus("Tılsım")

func defense_bonus() -> int:
 var total := 0
 for slot in ["Zırh","Miğfer","Eldiven","Çizme","Kemer","Bileklik","Kalkan"]:
  total += gear_bonus(slot)
 return total

func gear_icon(slot: String, tint: Color) -> Texture2D:
 var paths = {
 "Silah":"<path d='M9 49 L45 8 L55 5 L52 17 L17 53 Z' fill='#c5d0d4'/><path d='M8 38 L26 56 M8 56 L18 46' stroke='#bd9454' stroke-width='5'/>",
 "Zırh":"<path d='M19 8 L27 15 H37 L45 8 L58 19 L48 34 L43 29 V56 H21 V29 L16 34 L6 19 Z' fill='#929da5' stroke='#d4c7a6' stroke-width='2'/>",
 "Miğfer":"<path d='M10 31 Q10 5 32 5 Q54 5 54 31 L48 53 H37 V34 H27 V53 H16 Z' fill='#a1aab0' stroke='#d4c7a6' stroke-width='2'/>",
 "Kalkan":"<path d='M9 8 L32 3 L55 8 V33 Q50 48 32 60 Q14 48 9 33 Z' fill='#7b6851' stroke='#d0b478' stroke-width='4'/>",
 "Yüzük":"<circle cx='32' cy='37' r='19' fill='none' stroke='#c8a55d' stroke-width='7'/><path d='M21 12 L32 3 L43 12 L32 24 Z' fill='#9dd8ed'/>",
 "Kolye":"<path d='M10 5 Q3 35 32 45 Q61 35 54 5' fill='none' stroke='#c8a55d' stroke-width='4'/><path d='M32 36 L44 49 L32 61 L20 49 Z' fill='#83b8d5'/>",
 "Çizme":"<path d='M18 5 H43 V36 L57 45 V57 H10 V46 L18 35 Z' fill='#79634b' stroke='#bfa77a' stroke-width='2'/>",
 "Eldiven":"<path d='M15 54 L10 27 L16 23 L23 34 V9 H29 V28 H34 V6 H40 V28 H45 V12 H51 V40 L44 54 Z' fill='#929da5'/>",
 "Kemer":"<rect x='4' y='23' width='56' height='18' rx='5' fill='#806244'/><rect x='23' y='18' width='18' height='28' rx='3' fill='none' stroke='#d3b46b' stroke-width='5'/>",
 "Bileklik":"<rect x='12' y='12' width='40' height='40' rx='9' fill='#929da5' stroke='#c8a55d' stroke-width='4'/>",
 "Küpe":"<circle cx='32' cy='23' r='16' fill='none' stroke='#c8a55d' stroke-width='5'/><path d='M32 34 L43 48 L32 60 L21 48 Z' fill='#9dd8ed'/>",
 "Tılsım":"<path d='M32 3 L57 20 L48 52 L16 52 L7 20 Z' fill='#536f72' stroke='#c8a55d' stroke-width='3'/><path d='M32 12 L39 30 L32 48 L25 30 Z' fill='#a9e3da'/>"}
 var svg = "<svg xmlns='http://www.w3.org/2000/svg' width='64' height='64' viewBox='0 0 64 64'>"+str(paths.get(slot,""))+"</svg>"
 var img = Image.new()
 if img.load_svg_from_string(svg) != OK: return null
 return ImageTexture.create_from_image(img)

func build_forest_detail():
 var rng = RandomNumberGenerator.new()
 rng.seed = 4127
 var bark = CylinderMesh.new()
 bark.height = 4.5
 bark.top_radius = 0.10
 bark.bottom_radius = 0.24
 bark.radial_segments = 8
 var needles = SphereMesh.new()
 needles.radial_segments = 8
 needles.rings = 4
 var trunks: Array[Transform3D] = []
 var foliage: Array[Transform3D] = []
 var stones: Array[Transform3D] = []
 var grasses: Array[Transform3D] = []
 for i in range(160):
  var p = Vector3(rng.randf_range(-46,46),0,rng.randf_range(-46,46))
  if p.z > 27 and absf(p.x) < 14: continue
  if p.length() < 5 or absf(p.x+sin(p.z*0.18)*2) < 3: continue
  var h = rng.randf_range(0.75,1.35)
  if place_scenery("tree",p,4.8*h,rng.randf()*TAU): continue
  trunks.append(Transform3D(Basis.IDENTITY.scaled(Vector3(h,h,h)),p+Vector3.UP*2.25*h))
  for layer in range(6):
   var radius = (1.55-layer*0.20)*h
   for branch in range(5):
    var angle = branch*TAU/5+layer*0.9
    var offset = Vector3(cos(angle)*radius*0.48,(2.0+layer*0.55)*h,sin(angle)*radius*0.48)
    var basis = Basis(Vector3.UP,angle).scaled(Vector3(radius*0.7,0.42*h,radius*1.25))
    foliage.append(Transform3D(basis,p+offset))
 for i in range(180):
  var p = Vector3(rng.randf_range(-47,47),0.18,rng.randf_range(-47,47))
  if p.z > 27 and absf(p.x) < 14: continue
  if absf(p.x+sin(p.z*0.18)*2)<2.5: continue
  if i%3 == 0 and place_scenery("rock",p,0.8,rng.randf()*TAU): continue
  stones.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3(rng.randf_range(0.25,1.3),rng.randf_range(0.2,0.65),rng.randf_range(0.3,1.1))),p))
 for i in range(3200):
  var p = Vector3(rng.randf_range(-48,48),0.16,rng.randf_range(-48,48))
  if p.z > 27 and absf(p.x) < 14: continue
  if absf(p.x+sin(p.z*0.18)*2)<2.2: continue
  grasses.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3(0.08,rng.randf_range(0.15,0.38),0.08)),p))
 forest_batch(bark,trunks,Color("#ffffff"),"bark")
 forest_batch(needles,foliage,Color("#36583d"))
 forest_batch(needles,stones,Color("#ffffff"),"rock")
 var blade = CylinderMesh.new()
 blade.top_radius = 0
 blade.bottom_radius = 0.5
 blade.height = 1
 blade.radial_segments = 3
 forest_batch(blade,grasses,Color("#758d4d"))

func forest_batch(mesh: Mesh, transforms: Array[Transform3D], tint: Color, texture_key: String = ""):
 var mm = MultiMesh.new()
 mm.transform_format = MultiMesh.TRANSFORM_3D
 mm.use_colors = true
 mm.mesh = mesh
 mm.instance_count = transforms.size()
 for i in range(transforms.size()):
  mm.set_instance_transform(i,transforms[i])
  mm.set_instance_color(i,Color.WHITE.darkened(float(i%7)*0.035))
 var obj = MultiMeshInstance3D.new()
 obj.multimesh = mm
 var mat = StandardMaterial3D.new()
 mat.albedo_color = tint
 mat.vertex_color_use_as_albedo = true
 mat.roughness = 0.95
 if texture_key != "" and ResourceLoader.exists("res://assets/"+texture_key+"_diff.jpg"):
  mat.albedo_texture = load("res://assets/"+texture_key+"_diff.jpg")
  mat.uv1_triplanar = true
  mat.uv1_scale = Vector3(1.2,1.2,1.2)
  if ResourceLoader.exists("res://assets/"+texture_key+"_normal.jpg"):
   mat.normal_enabled = true
   mat.normal_texture = load("res://assets/"+texture_key+"_normal.jpg")
 obj.material_override = mat
 add_child(obj)

func place_scenery(key: String, pos: Vector3, height: float, yaw: float = 0.0) -> bool:
 var path = "res://assets/"+key+".glb"
 if not ResourceLoader.exists(path):
  report_asset(path, "MISSING")
  return false
 var scene = load(path) as PackedScene
 if scene == null:
  report_asset(path, "INVALID_SCENE")
  return false
 var model = scene.instantiate() as Node3D
 if model == null:
  report_asset(path, "INVALID_ROOT")
  return false
 var bounds = AABB()
 var first = true
 var meshes = model.find_children("*","MeshInstance3D",true,false)
 if model is MeshInstance3D:
  meshes.push_front(model)
 for mesh in meshes:
  if mesh.mesh == null:
   continue
  var relative := Transform3D.IDENTITY
  var node: Node = mesh
  while node != model and node != null:
   if node is Node3D:
    relative = node.transform * relative
   node = node.get_parent()
  if node != model:
   continue
  var box: AABB = relative * mesh.get_aabb()
  bounds = box if first else bounds.merge(box)
  first = false
 if first or bounds.size.y < 0.01:
  model.free()
  report_asset(path, "INVALID_BOUNDS")
  return false
 var pivot = Node3D.new()
 add_child(pivot)
 pivot.position = pos
 pivot.rotation.y = yaw
 pivot.add_child(model)
 var factor = height/bounds.size.y
 model.scale = Vector3.ONE*factor
 model.position = -Vector3(bounds.get_center().x,bounds.position.y,bounds.get_center().z)*factor
 report_asset(path, "LOADED scenery")
 return true

func town_piece(pos: Vector3, size: Vector3, tint: Color) -> MeshInstance3D:
 return part(town_root,pos,size,tint)

func build_town():
 town_root = Node3D.new()
 add_child(town_root)
 town_piece(Vector3(0,0.16,39),Vector3(26,0.32,20),Color("#62594c"))
 for x in range(-12,13):
  for z in range(30,49):
   if (x+z)%2 == 0:
    town_piece(Vector3(x,0.35,z),Vector3(0.96,0.08,0.96),Color("#777064"))
 for x in [-12,12]:
  town_piece(Vector3(x,1.5,39),Vector3(0.8,3,20),Color("#494a45"))
 for x in [-8,8]:
  town_piece(Vector3(x,1.5,29),Vector3(8,3,0.8),Color("#494a45"))
 for x in [-3,3]:
  town_piece(Vector3(x,2,29),Vector3(1.5,4,1.5),Color("#77736a"))
 town_piece(Vector3(0,3.8,29),Vector3(6,0.8,1.2),Color("#77736a"))
 for x in [-8,8]:
  for z in [34,44]:
   town_blocks.append(Rect2(Vector2(x-2.6,z-2.6),Vector2(5.2,5.2)))
   if place_scenery("house",Vector3(x,0.35,z),4.5): continue
   town_piece(Vector3(x,1.6,z),Vector3(5,3.2,5),Color("#8c7960"))
   for side in [-1,1]:
    var roof = town_piece(Vector3(x+side*1.25,3.7,z),Vector3(3.1,0.35,5.8),Color("#53392d"))
    roof.rotation.z = -side*0.48
   town_piece(Vector3(x,1,z+2.52),Vector3(1,2,0.1),Color("#392b20"))
   for dx in [-1.5,1.5]:
    town_piece(Vector3(x+dx,1.9,z+2.54),Vector3(0.65,0.8,0.12),Color("#c28a43"))
 for entry in [["Demirci",Vector3(-5,1,39)],["Tüccar",Vector3(5,1,39)],["Şifacı",Vector3(0,1,45)],["Altay Ormanları",Vector3(0,1,30)]]:
  var label = Label3D.new()
  label.text = entry[0]
  label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
  label.font_size = 42
  label.pixel_size = 0.012
  town_root.add_child(label)
  label.position = entry[1]+Vector3.UP*1.4
  town_npcs[entry[0]] = entry[1]
  if entry[0] != "Altay Ormanları":
   var npc = Node3D.new()
   town_root.add_child(npc)
   npc.position = entry[1]
   build_alp(npc)
 for x in [-4,4]:
  var torch = town_piece(Vector3(x,1.2,31),Vector3(0.16,2.4,0.16),Color("#3d2c20"))
  var light = OmniLight3D.new()
  torch.add_child(light)
  light.position = Vector3(0,0.6,0)
  light.light_color = Color("#ffab50")
  light.light_energy = 1.5
  light.omni_range = 5

func town_blocked(pos: Vector3) -> bool:
 if absf(pos.x)>11.5: return true
 for rect in town_blocks:
  if rect.has_point(Vector2(pos.x,pos.z)): return true
 return false

func fade_region(to_town: bool):
 if transitioning or town == to_town: return
 transitioning = true
 movement = Vector2.ZERO
 finger = -1
 attack_finger = -1
 var layer = CanvasLayer.new()
 layer.layer = 100
 add_child(layer)
 var shade = ColorRect.new()
 layer.add_child(shade)
 shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 shade.color = Color(0,0,0,0)
 var fade = create_tween()
 fade.tween_property(shade,"color:a",1.0,0.3)
 await fade.finished
 for e in foes: e.queue_free()
 foes.clear()
 health.clear()
 hit_time.clear()
 windups.clear()
 town = to_town
 hero.position = Vector3(0,1,32) if town else Vector3(0,1,23)
 quest_label.text = "ÖTÜKEN | Güvenli bölge" if town else "ALTAY ORMANLARI | Kurt İnleri"
 if not town:
  for i in range(12): spawn()
 camera.position = hero.position+Vector3(10,15,10)
 camera.look_at(hero.position)
 var reveal = create_tween()
 reveal.tween_property(shade,"color:a",0.0,0.45)
 await reveal.finished
 layer.queue_free()
 movement = Vector2.ZERO
 finger = -1
 attack_finger = -1
 transitioning = false
 print("ASHKARA_REGION ", "OTUKEN" if town else "ALTAY", " foes=", foes.size())

func update_town_interaction():
 if not is_instance_valid(interact_button): return
 interact_button.hide()
 if town:
  if hero.position.z < 34 and absf(hero.position.x) < 5:
   interact_button.text = "Altay Ormanları"
   interact_button.show()
   return
  for key in town_npcs:
   if hero.position.distance_to(town_npcs[key]) < 2.8:
    interact_button.text = key
    interact_button.show()
    return
 elif hero.position.distance_to(Vector3(0,1,26)) < 5:
  interact_button.text = "Ötüken"
  interact_button.show()

func town_interact():
 if transitioning: return
 if not town:
  await fade_region(true)
  return
 if interact_button.text == "Altay Ormanları":
  await fade_region(false)
  return
 if not town:
  town = true
  for e in foes: e.queue_free()
  foes.clear()
  health.clear()
  hit_time.clear()
  windups.clear()
  hero.position = Vector3(0,1,32)
  quest_label.text = "ÖTÜKEN\nGüvenli bölge"
  return
 match interact_button.text:
  "Demirci":
   var before = upgrade
   forge()
   floating_text(hero.position,"Silah +%d" % upgrade if upgrade > before else "Altın veya cevher yetersiz",Color("#ffd27a"))
  "Şifacı":
   hp = 100
   floating_text(hero.position,"Can yenilendi",Color("#88ee99"))
  "Tüccar":
   toggle_bag()
  "Altay Ormanları":
   town = false
   hero.position = Vector3(0,1,25)
   quest_label.text = "ALTAY ORMANI\nKurtları avla | Ötüken kapısı: güney"
   for i in range(12): spawn()


func zone_center(index: int) -> Vector3:
 return Vector3(sin(float(index)*1.8)*12.0,1,24.0-float(index)*7.0)

func zone_name(index: int) -> String:
 return ["Kurt İnleri","Yaban Domuzu Bölgesi","Kurt Sürüsü","Orman Eşkıyaları","Bataklık Kenarı","Ayı Mağarası","Karanlık Koruluk","Etçiller Vadisi","Eski Tapınak","Ulu Kurt\u0027un İni"][clampi(index,0,9)]

func nearest_zone(pos: Vector3) -> int:
 var best := INF
 var index := 0
 for i in range(10):
  var distance := pos.distance_squared_to(zone_center(i))
  if distance < best:
   best = distance
   index = i
 return index
