using System;
using System.Collections.Generic;
using System.IO;
using UnityEditor;
using UnityEngine;

namespace SilentCelShading.Unity.BulkEditor
{
    public enum ApplyOperationType { DirectApply, DuplicateApply }

    public class SCSSBulkOperationHistory
    {
        public ApplyOperationType Type { get; }
        public List<MaterialBackup> Backups { get; } = new List<MaterialBackup>();
        public List<RendererSlotRestore> Restores { get; } = new List<RendererSlotRestore>();
        public List<string> CreatedAssetPaths { get; } = new List<string>();

        public SCSSBulkOperationHistory(ApplyOperationType type) { Type = type; }
    }

    public class MaterialBackup
    {
        public Material TargetMaterial { get; }
        public Material BackupMaterial { get; }

        public MaterialBackup(Material targetMaterial)
        {
            TargetMaterial = targetMaterial;
            BackupMaterial = new Material(targetMaterial);
            EditorUtility.CopySerialized(targetMaterial, BackupMaterial);
            BackupMaterial.hideFlags = HideFlags.HideAndDontSave;
        }

        public void Restore()
        {
            if (TargetMaterial != null && BackupMaterial != null)
            {
                // Restore serialized material state, including shader, tags and saved properties.
                var name = TargetMaterial.name;
                var flags = TargetMaterial.hideFlags;
                EditorUtility.CopySerialized(BackupMaterial, TargetMaterial);
                TargetMaterial.name = name;
                TargetMaterial.hideFlags = flags;
                EditorUtility.SetDirty(TargetMaterial);
            }
        }
        public void Dispose()
        {
            if (BackupMaterial != null) UnityEngine.Object.DestroyImmediate(BackupMaterial);
        }
    }

    public class RendererSlotRestore
    {
        public Renderer Renderer { get; }
        public int SlotIndex { get; }
        public Material OriginalMaterial { get; }
        public Material AppliedMaterial { get; }

        public RendererSlotRestore(Renderer renderer, int slotIndex, Material originalMaterial, Material appliedMaterial)
        {
            Renderer = renderer;
            SlotIndex = slotIndex;
            OriginalMaterial = originalMaterial;
            AppliedMaterial = appliedMaterial;
        }

        public void Restore()
        {
            if (Renderer == null) return;
            var mats = Renderer.sharedMaterials;
            if (SlotIndex >= 0 && SlotIndex < mats.Length && mats[SlotIndex] == AppliedMaterial)
            {
                mats[SlotIndex] = OriginalMaterial;
                Renderer.sharedMaterials = mats;
                EditorUtility.SetDirty(Renderer);
            }
        }
    }

    public static class SCSS_BulkEditorOperations
    {
        private static Stack<SCSSBulkOperationHistory> historyStack = new Stack<SCSSBulkOperationHistory>();

        static SCSS_BulkEditorOperations()
        {
            AssemblyReloadEvents.beforeAssemblyReload += ClearHistory;
            EditorApplication.quitting += ClearHistory;
        }

        public static void ClearHistory()
        {
            while (historyStack.Count > 0)
                foreach (var backup in historyStack.Pop().Backups) backup.Dispose();
        }

        private static void ApplySnapshots(Material material, List<SCSSPropertySnapshot> snapshots)
        {
            var mode = snapshots.Find(x => x.Name == "_Mode");
            var custom = snapshots.Find(x => x.Name == "_CustomMode");
            var outline = snapshots.Find(x => x.Name == "_OutlineMode");
            var fur = snapshots.Find(x => x.Name == "_FurMode");

            // Geometry selection is explicit, never a side effect of validation.
            if (outline != null && fur != null && outline.FloatValue != 0 && fur.FloatValue != 0)
            {
                if (material.shader.name.EndsWith(" (Outline)")) fur = null;
                else outline = null;
            }
            if (outline != null && outline.FloatValue == 0)
                Inspector.SetupMaterialWithOutlineMode(material, InspectorCommon.OutlineMode.None);
            if (fur != null && fur.FloatValue == 0)
                Inspector.SetupMaterialWithFurMode(material, Inspector.FurMode.None);
            if (outline != null && outline.FloatValue != 0)
                Inspector.SetupMaterialWithOutlineMode(material, (InspectorCommon.OutlineMode)outline.FloatValue);
            if (fur != null && fur.FloatValue != 0)
                Inspector.SetupMaterialWithFurMode(material, (Inspector.FurMode)fur.FloatValue);

            if (mode != null || custom != null)
            {
                mode?.ApplyTo(material);
                custom?.ApplyTo(material);
                SCSSShaderGUI.ApplyRenderingPreset(material);
            }
            foreach (var snapshot in snapshots)
            {
                if (snapshot.Name == "_OutlineMode" || snapshot.Name == "_FurMode" || snapshot.Name == "__Baked") continue;
                snapshot.ApplyTo(material);
            }

            bool stencilChanged = snapshots.Exists(x => x.Name == "_Stencil" || x.Name == "_StencilComp" ||
                x.Name == "_StencilOp" || x.Name == "_StencilFail" || x.Name == "_StencilZFail");
            if (stencilChanged) SCSSShaderGUI.ValidateStencil(material);
            if (mode != null || custom != null || stencilChanged || snapshots.Exists(x => x.Name == "_RenderQueueOverride"))
                SCSSShaderGUI.UpdateRenderQueue(material);
            Inspector.SynchronizeMaterial(material);
            EditorUtility.SetDirty(material);
        }

        public static bool CanRevert => historyStack.Count > 0;

        public static void ApplyDirect(List<SCSSMaterialEntry> selectedEntries, List<SCSSPropertySnapshot> snapshots)
        {
            if (selectedEntries.Count == 0 || snapshots.Count == 0) return;

            var history = new SCSSBulkOperationHistory(ApplyOperationType.DirectApply);

            // Gather unique materials
            var targetMaterials = new HashSet<Material>();
            foreach (var entry in selectedEntries)
                if (entry.IsSelected && entry.Material != null && !Inspector.IsBaked(entry.Material))
                    targetMaterials.Add(entry.Material);

            if (targetMaterials.Count == 0) return;

            // Record Undo and Backup
            Undo.RecordObjects(new List<Material>(targetMaterials).ToArray(), "SCSS Bulk Apply");
            foreach (var mat in targetMaterials)
            {
                history.Backups.Add(new MaterialBackup(mat));

                // Apply Snapshots
                ApplySnapshots(mat, snapshots);
            }

            historyStack.Push(history);
            AssetDatabase.SaveAssets();
        }

        public static void DuplicateAndApply(List<SCSSMaterialEntry> selectedEntries, List<SCSSPropertySnapshot> snapshots)
        {
            if (selectedEntries.Count == 0 || snapshots.Count == 0) return;

            EnsureOutputFolder("Assets/SCSS Edited Materials");
            var history = new SCSSBulkOperationHistory(ApplyOperationType.DuplicateApply);

            foreach (var entry in selectedEntries)
            {
                if (!entry.IsSelected || entry.Material == null || Inspector.IsBaked(entry.Material)) continue;

                // Create duplicated material
                string uniquePath = AssetDatabase.GenerateUniqueAssetPath($"Assets/SCSS Edited Materials/{entry.Material.name}_Edited.mat");
                Material duplicatedMat = new Material(entry.Material) { name = Path.GetFileNameWithoutExtension(uniquePath) };

                // Apply properties to the clone
                ApplySnapshots(duplicatedMat, snapshots);

                AssetDatabase.CreateAsset(duplicatedMat, uniquePath);
                history.CreatedAssetPaths.Add(uniquePath);

                // Reassign on renderers
                foreach (var usage in entry.Usages)
                {
                    if (usage.Renderer == null) continue;

                    var mats = usage.Renderer.sharedMaterials;
                    if (usage.SlotIndex < 0 || usage.SlotIndex >= mats.Length || mats[usage.SlotIndex] != entry.Material) continue;

                    history.Restores.Add(new RendererSlotRestore(usage.Renderer, usage.SlotIndex, entry.Material, duplicatedMat));
                    Undo.RecordObject(usage.Renderer, "SCSS Duplicate & Apply");

                    mats[usage.SlotIndex] = duplicatedMat;
                    usage.Renderer.sharedMaterials = mats;

                    EditorUtility.SetDirty(usage.Renderer);
                }
            }

            if (history.CreatedAssetPaths.Count == 0) return;
            historyStack.Push(history);
            AssetDatabase.SaveAssets();
        }

        public static void RevertLast()
        {
            if (historyStack.Count == 0) return;

            var history = historyStack.Pop();

            if (history.Type == ApplyOperationType.DirectApply)
            {
                var mats = new List<Material>();
                foreach (var backup in history.Backups) mats.Add(backup.TargetMaterial);

                Undo.RecordObjects(mats.ToArray(), "SCSS Revert Bulk Apply");
                foreach (var backup in history.Backups)
                {
                    backup.Restore();
                    backup.Dispose();
                }
            }
            else if (history.Type == ApplyOperationType.DuplicateApply)
            {
                var renderers = new HashSet<Renderer>();
                foreach (var restore in history.Restores) renderers.Add(restore.Renderer);

                Undo.RecordObjects(new List<Renderer>(renderers).ToArray(), "SCSS Revert Duplicate");
                foreach (var restore in history.Restores) restore.Restore();

                // Keep generated materials: they may have been assigned elsewhere.
            }

            AssetDatabase.SaveAssets();
        }

        private static void EnsureOutputFolder(string path)
        {
            if (!AssetDatabase.IsValidFolder(path))
            {
                string parent = Path.GetDirectoryName(path).Replace("\\", "/");
                string folder = Path.GetFileName(path);
                if (!AssetDatabase.IsValidFolder(parent)) EnsureOutputFolder(parent);
                AssetDatabase.CreateFolder(parent, folder);
            }
        }
    }
}