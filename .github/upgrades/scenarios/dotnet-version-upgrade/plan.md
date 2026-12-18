# Upgrade Plan

## Upgrade Options

| Option | Selected | Why |
|--------|----------|-----|
| Upgrade Strategy | All-at-Once | The solution contains one project with no project dependencies, so tier sequencing provides no benefit. |
| Project Approach | In-place | The assessed class-library project has no dependents that require the .NET Framework target. |
| Unsupported Packages | Resolve Inline | The assessment flags one incompatible reference-assemblies package, a small enough count to resolve in the main task. |
| Nullable Reference Types | Leave Disabled | The assessment reports a small codebase, but nullable annotations were not requested and are outside the required framework migration. |

### Selected Strategy
**All-at-Once** — All projects upgraded simultaneously in a single operation.
**Rationale**: The solution has one .NET Framework project and no project dependencies, so no dependency-tier sequencing is needed.

## Project

| Project | Current | Target | Approach |
|---------|---------|--------|----------|
| `EarthWallpaper.csproj` | Godot 3.5.3 Mono / `net472` | Godot 4.8 .NET / `net10.0` | In-place |

## Tasks

### 01-godot4-dotnet: Upgrade EarthWallpaper to Godot 4.8 .NET and .NET 10

Migrate the sole `EarthWallpaper.csproj` project from Godot 3.5.3 Mono and `net472` to Godot 4.8 .NET and `net10.0`, in place. The scope includes the C# controller, Godot project and solution metadata, scenes/resources, shaders, Android export configuration, the native Android plugin, and directly related setup documentation. The official Godot 4.8 C# prerequisites specify .NET 10 or later; verify the installed SDK and matching .NET-enabled Godot toolchain before changing the project.

The assessment found one incompatible `Microsoft.NETFramework.ReferenceAssemblies` package and no detected API migration incidents, but it misclassified the Godot project as a class library and did not analyze Godot-specific APIs, scenes, shaders, or plugin compatibility. Confirm whether the flagged reference-assemblies dependency is explicit or supplied by the old SDK before resolving it. Research the Godot 3-to-4 conversion requirements, C# API changes, renderer compatibility (the project currently specifies GLES2), and Godot 4 Android plugin/export requirements before adapting affected files. Keep nullable reference types disabled.

**Done when**: The project targets `net10.0` with the Godot 4.8 .NET SDK and the solution builds with zero errors; Godot imports and opens the project without migration errors; the scene retains the documented interaction, animation, lighting, and eclipse behavior; all applicable existing validation scripts pass or are migrated and pass; Android export/plugin integration is tested, or any unavailable required toolchain is reported as an explicit blocker rather than treated as validated; directly related setup documentation reflects the new requirements; and no incompatible package or dependency conflict remains.
