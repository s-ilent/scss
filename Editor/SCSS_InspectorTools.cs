using UnityEditor;
using UnityEngine;
using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine.Rendering;
using Object = UnityEngine.Object;
using System.Linq;

// Parts of this file are based on https://github.com/Microsoft/MixedRealityToolkit-Unity/
// licensed under the MIT license.

namespace SilentCelShading.Unity
{
	public class SCSSBoot : AssetPostprocessor
	{
		private static void OnPostprocessAllAssets(string[] importedAssets, string[] deletedAssets, string[] movedAssets,
			string[] movedFromAssetPaths)
		{
			// Check if any inspector data files were added, modified, removed, or moved
			bool IsInspectorData(string path) => path.Contains("SCSS_InspectorData");

			bool isUpdated = importedAssets.Any(IsInspectorData) ||
			                deletedAssets.Any(IsInspectorData) ||
			                movedAssets.Any(IsInspectorData);

			if (isUpdated)
			{
				InspectorCommon.LoadInspectorData();
			}
		}

		[InitializeOnLoadMethod]
		private static void InitializeOnLoad()
		{
			InspectorCommon.LoadInspectorData();
		}
	}

	public partial class InspectorCommon
	{
		public static class CommonStyles
		{
			public static string albedoMapAlphaSmoothnessName = "_SMOOTHNESS_TEXTURE_ALBEDO_CHANNEL_A";
			public static readonly string[] albedoAlphaModeNames = Enum.GetNames(typeof(AlbedoAlphaMode));
		}

		static public SystemLanguage inspectorLanguage;
		static private TextAsset inspectorData;
		public static Dictionary<string, GUIContent> styles = new Dictionary<string, GUIContent>();

		private static void UpdateInspectorLanguageSetting()
		{
			string inspectorLanguageSetting = EditorUserSettings.GetConfigValue("scss_editor_language");
			if (string.IsNullOrEmpty(inspectorLanguageSetting))
			{
				inspectorLanguage = Application.systemLanguage;
			}
			// Load editor language
			else
			{
				inspectorLanguage = (SystemLanguage)Enum.Parse(typeof(SystemLanguage), inspectorLanguageSetting);
			}
		}

		public static void LoadInspectorData()
		{
			UpdateInspectorLanguageSetting();

			string[] guids = AssetDatabase.FindAssets("t:TextAsset SCSS_InspectorData." + inspectorLanguage);
			if (guids.Length == 0)
			{
				guids = AssetDatabase.FindAssets("t:TextAsset SCSS_InspectorData.English");
				if (guids.Length == 0) return;
			}

			string assetPath = AssetDatabase.GUIDToAssetPath(guids[0]);
			inspectorData = !string.IsNullOrEmpty(assetPath) ? AssetDatabase.LoadAssetAtPath<TextAsset>(assetPath) : null;
			if (inspectorData == null) return;

			styles.Clear(); // Clean state before reloading

			// Split on CRLF, CR, and LF line endings
			string[] lines = inspectorData.text.Split(new[] { "\r\n", "\r", "\n" }, StringSplitOptions.RemoveEmptyEntries);
			foreach (string line in lines)
			{
				string trimmedLine = line.Trim();

				// Skip empty lines and comment lines
				if (string.IsNullOrEmpty(trimmedLine) || trimmedLine.StartsWith("#") || trimmedLine.StartsWith(";"))
				{
					continue;
				}

				int eqIndex = trimmedLine.IndexOf('=');
				if (eqIndex == -1)
				{
					continue;
				}

				string rawKey = trimmedLine.Substring(0, eqIndex).Trim();
				string value = trimmedLine.Substring(eqIndex + 1).Trim();

				if (rawKey.EndsWith(".tooltip", StringComparison.OrdinalIgnoreCase))
				{
					string baseKey = rawKey.Substring(0, rawKey.Length - 8).Trim();
					if (styles.TryGetValue(baseKey, out GUIContent content))
					{
						content.tooltip = value;
					}
					else
					{
						styles[baseKey] = new GUIContent(string.Empty, value);
					}
				}
				else
				{
					if (styles.TryGetValue(rawKey, out GUIContent content))
					{
						content.text = value;
					}
					else
					{
						styles[rawKey] = new GUIContent(value);
					}
				}
			}
		}

		public static SystemLanguage GetInspectorLanguage()
		{
			return inspectorLanguage;
		}

		public static void UpdateInspectorLanguage(InspectorLanguageSelection selectedLanguage)
		{
			switch(selectedLanguage)
			{
				case InspectorLanguageSelection.English:
					inspectorLanguage = SystemLanguage.English;
					break;
				case InspectorLanguageSelection.日本語:
					inspectorLanguage = SystemLanguage.Japanese;
					break;
			}
			// Update configuration
			EditorUserSettings.SetConfigValue("scss_editor_language", inspectorLanguage.ToString());
			// Reload localisation file
			LoadInspectorData();

		}


        internal static bool ButtonWithDropdownList(GUIContent content, string[] buttonNames, GenericMenu.MenuFunction2 callback) {
            var style = new GUIStyle("DropDownButton");
            var rect = GUILayoutUtility.GetRect(content, style);

            var dropDownRect = rect;
            const float kDropDownButtonWidth = 20f;
            dropDownRect.xMin = dropDownRect.xMax - kDropDownButtonWidth;

            if (Event.current.type == EventType.MouseDown && dropDownRect.Contains(Event.current.mousePosition)) {
                var menu = new GenericMenu();
                for (int i = 0; i != buttonNames.Length; i++)
                    menu.AddItem(new GUIContent(buttonNames[i]), false, callback, i);

                menu.DropDown(rect);
                Event.current.Use();

                return false;
            }

            return GUI.Button(rect, content, style);
        }

        public static void WithGroupVertical(Action action)
        {
            EditorGUILayout.BeginVertical();
            action();
            EditorGUILayout.EndVertical();
        }

		// Warning: Do not use BeginHorizontal with ShaderProperty because it causes issues with the layout.
        public static void WithGroupHorizontal(Action action)
        {
            EditorGUILayout.BeginHorizontal();
            action();
            EditorGUILayout.EndHorizontal();
        }

		public static bool WithChangeCheck(Action action)
		{
			EditorGUI.BeginChangeCheck();
			action();
			return EditorGUI.EndChangeCheck();
		}

		public static void WithGUIDisable(bool disable, Action action)
		{
			bool prevState = GUI.enabled;
			GUI.enabled = disable;
			action();
			GUI.enabled = prevState;
		}

		public static Material[] WithMaterialPropertyDropdown(MaterialProperty prop, string[] options, MaterialEditor editor)
		{
			int selection = (int)prop.floatValue;
			bool previousMixedValue = EditorGUI.showMixedValue;
			EditorGUI.showMixedValue = prop.hasMixedValue;
			EditorGUI.BeginChangeCheck();
			selection = EditorGUILayout.Popup(prop.displayName, (int)selection, options);
			EditorGUI.showMixedValue = previousMixedValue;

			if (EditorGUI.EndChangeCheck())
			{
				editor.RegisterPropertyChangeUndo(prop.displayName);
				prop.floatValue = (float)selection;
				return Array.ConvertAll(prop.targets, target => (Material)target);
			}

			return new Material[0];

		}
		public static Material[] WithMaterialPropertyDropdown(MaterialProperty prop, GUIContent label, string[] options, MaterialEditor editor)
		{
			int selection = (int)prop.floatValue;
			bool previousMixedValue = EditorGUI.showMixedValue;
			EditorGUI.showMixedValue = prop.hasMixedValue;
			EditorGUI.BeginChangeCheck();
			selection = EditorGUILayout.Popup(label, (int)selection, options);
			EditorGUI.showMixedValue = previousMixedValue;

			if (EditorGUI.EndChangeCheck())
			{
				editor.RegisterPropertyChangeUndo(prop.displayName);
				prop.floatValue = (float)selection;
				return Array.ConvertAll(prop.targets, target => (Material)target);
			}

			return new Material[0];

		}

		public static Material[] WithMaterialPropertyDropdownNoLabel(MaterialProperty prop, string[] options, MaterialEditor editor)
		{
			int selection = (int)prop.floatValue;
			bool previousMixedValue = EditorGUI.showMixedValue;
			EditorGUI.showMixedValue = prop.hasMixedValue;
			EditorGUI.BeginChangeCheck();
			selection = EditorGUILayout.Popup((int)selection, options);
			EditorGUI.showMixedValue = previousMixedValue;

			if (EditorGUI.EndChangeCheck())
			{
				editor.RegisterPropertyChangeUndo(prop.displayName);
				prop.floatValue = (float)selection;
				return Array.ConvertAll(prop.targets, target => (Material)target);
			}

			return new Material[0];

		}


    }
}
