using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEditor.Build.Reporting;
using UnityEngine;
using System.IO;
public static class AshkaraBuild {
 public static void ExportIOS(){
 Directory.CreateDirectory("Assets/Scenes");
 var scene=EditorSceneManager.NewScene(NewSceneSetup.EmptyScene,NewSceneMode.Single);
 EditorSceneManager.SaveScene(scene,"Assets/Scenes/Altay.unity");
 PlayerSettings.companyName="Ashkara";
 PlayerSettings.productName="ASHKARA";
 PlayerSettings.SetApplicationIdentifier(UnityEditor.Build.NamedBuildTarget.iOS,"com.ashkara.altay");
 PlayerSettings.defaultInterfaceOrientation=UIOrientation.LandscapeLeft;
 var report=BuildPipeline.BuildPlayer(new BuildPlayerOptions{scenes=new[]{"Assets/Scenes/Altay.unity"},locationPath="Build/iOS",target=BuildTarget.iOS,options=BuildOptions.None});
 if(report.summary.result!=BuildResult.Succeeded) throw new System.Exception("iOS export failed: "+report.summary.result);
 }
}
