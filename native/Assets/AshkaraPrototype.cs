using UnityEngine;
using System.Collections.Generic;
public class AshkaraPrototype : MonoBehaviour {
 [System.Serializable] public class Save { public int level=1,xp=0,gold=0,ore=0,upgrade=0; }
 Save data; Transform hero; Camera cam; float hp=100, attackAt, skillAt; Vector2 move; int moveFinger=-1,attackFinger=-1; Vector2 origin; List<Transform> enemies=new List<Transform>(); Dictionary<Transform,float> health=new Dictionary<Transform,float>(); Dictionary<Transform,float> nextHit=new Dictionary<Transform,float>();
 [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)] static void Boot(){ if(FindAnyObjectByType<AshkaraPrototype>()==null) new GameObject("ASHKARA").AddComponent<AshkaraPrototype>(); }
 void Start(){ Application.targetFrameRate=60; Screen.orientation=ScreenOrientation.LandscapeLeft; data=JsonUtility.FromJson<Save>(PlayerPrefs.GetString("ashkara.native","{}")) ?? new Save(); if(data.level<1)data.level=1;
 var floor=GameObject.CreatePrimitive(PrimitiveType.Plane); floor.transform.localScale=new Vector3(12,1,12); floor.GetComponent<Renderer>().material.color=new Color(.19f,.28f,.16f);
 hero=Shape(PrimitiveType.Capsule,new Vector3(0,1,0),new Color(.65f,.58f,.4f)); cam=Camera.main; if(!cam){cam=new GameObject("Camera").AddComponent<Camera>();cam.tag="MainCamera";} cam.orthographic=true;cam.orthographicSize=9;
 var light=new GameObject("Sun").AddComponent<Light>();light.type=LightType.Directional;light.intensity=1.2f;light.transform.rotation=Quaternion.Euler(45,-30,0);
 for(int i=0;i<90;i++){Vector2 p=Random.insideUnitCircle*52;if(p.magnitude<5)continue;var trunk=Shape(PrimitiveType.Cylinder,new Vector3(p.x,1.5f,p.y),new Color(.25f,.15f,.08f));trunk.localScale=new Vector3(.4f,1.5f,.4f);var crown=Shape(PrimitiveType.Sphere,new Vector3(p.x,4,p.y),new Color(.12f,.25f,.13f));crown.localScale=new Vector3(2,3,2);}
 for(int i=0;i<12;i++) Spawn(); }
 Transform Shape(PrimitiveType type,Vector3 pos,Color color){var g=GameObject.CreatePrimitive(type);g.transform.position=pos;g.GetComponent<Renderer>().material.color=color;return g.transform;}
 void Spawn(){Vector2 p=Random.insideUnitCircle.normalized*Random.Range(8,24);var e=Shape(PrimitiveType.Capsule,new Vector3(p.x,1,p.y),new Color(.45f,.18f,.13f));enemies.Add(e);health[e]=35+data.level*8;nextHit[e]=0;}
 void Update(){move=Vector2.zero;bool attack=false;foreach(Touch t in Input.touches){if(t.phase==TouchPhase.Began){if(t.position.x<Screen.width*.45f){moveFinger=t.fingerId;origin=t.position;}else if(t.position.y<Screen.height*.55f)attackFinger=t.fingerId;} if(t.phase==TouchPhase.Ended||t.phase==TouchPhase.Canceled){if(t.fingerId==moveFinger)moveFinger=-1;if(t.fingerId==attackFinger)attackFinger=-1;continue;}if(t.fingerId==moveFinger)move=Vector2.ClampMagnitude((t.position-origin)/75,1);if(t.fingerId==attackFinger)attack=true;}
 #if UNITY_EDITOR
 move+=new Vector2(Input.GetAxisRaw("Horizontal"),Input.GetAxisRaw("Vertical"));attack|=Input.GetKey(KeyCode.Space);
 #endif
 Vector3 dir=new Vector3(move.x+move.y,0,move.y-move.x).normalized*Mathf.Min(1,move.magnitude);hero.position+=dir*5*Time.deltaTime;hero.position=new Vector3(Mathf.Clamp(hero.position.x,-55,55),1,Mathf.Clamp(hero.position.z,-55,55));if(dir.sqrMagnitude>.01f)hero.forward=dir;
 if(attack&&Time.time>=attackAt){attackAt=Time.time+.65f;Strike(3,14+data.upgrade*4);}
 foreach(var e in enemies){float d=Vector3.Distance(e.position,hero.position);if(d<12&&d>1.5f)e.position=Vector3.MoveTowards(e.position,hero.position,2.1f*Time.deltaTime);if(d<=1.6f&&Time.time>=nextHit[e]){nextHit[e]=Time.time+1.4f;hp-=7;}}
 if(hp<=0){hp=100;hero.position=new Vector3(0,1,0);data.gold=Mathf.Max(0,data.gold-10);Persist();}
 cam.transform.position=hero.position+new Vector3(10,15,-10);cam.transform.LookAt(hero.position);}
 void Strike(float range,float damage){for(int i=enemies.Count-1;i>=0;i--){var e=enemies[i];if(Vector3.Distance(e.position,hero.position)>range)continue;health[e]-=damage;if(health[e]<=0){enemies.RemoveAt(i);health.Remove(e);nextHit.Remove(e);Destroy(e.gameObject);data.xp+=12;data.gold+=5;data.ore++;if(data.xp>=data.level*100){data.xp-=data.level*100;data.level++;}Persist();}}while(enemies.Count<12)Spawn();}
 void Persist(){PlayerPrefs.SetString("ashkara.native",JsonUtility.ToJson(data));PlayerPrefs.Save();}
 void OnApplicationPause(bool paused){if(paused)Persist();}
 void OnGUI(){float s=Mathf.Min(Screen.width/900f,Screen.height/420f);GUI.matrix=Matrix4x4.Scale(new Vector3(s,s,1));float w=Screen.width/s,h=Screen.height/s;GUI.Box(new Rect(12,12,310,75),$"ALP | Lv {data.level} | HP {Mathf.CeilToInt(hp)} / 100\nXP {data.xp}/{data.level*100} | Altin {data.gold} | Cevher {data.ore}\nSilah +{data.upgrade}");GUI.Box(new Rect(20,h-125,110,105),"HAREKET");GUI.Box(new Rect(w-125,h-100,110,80),"SALDIRI");if(GUI.Button(new Rect(w-125,20,110,55),"Gok Darbesi")&&Time.time>=skillAt){skillAt=Time.time+8;Strike(6,35+data.upgrade*5);}int cost=10+data.upgrade*5;if(GUI.Button(new Rect(w-265,20,130,55),$"Demirci +{data.upgrade+1}\n{cost} altin / {cost/2} cevher")&&data.gold>=cost&&data.ore>=cost/2&&data.upgrade<20){data.gold-=cost;data.ore-=cost/2;data.upgrade++;Persist();}}
}
