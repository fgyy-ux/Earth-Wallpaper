# Upgrade Parameters

- **Target framework:** `net10.0`
- **Assessment input mode:** `solution`
- **Assessment paths:** `C:\Projects\Earth Wallpaper\Earth-Wallpaper\EarthWallpaper.sln`
- **Engine scope:** Migrate from Godot 3.5.3 Mono to Godot 4.8 .NET.
- **Flow mode:** Guided

## Source Control

- **Source branch:** `main`
- **Working branch:** `upgrade-net10`
- **Commit strategy:** Single commit at end (confirmed by the user after plan review).

## Upgrade Options

### Strategy
- Upgrade Strategy: All-at-Once

### Project Structure
- Project Approach: In-place

### Compatibility
- Unsupported Packages: Resolve Inline (1 incompatible package)

### Modernization
- Nullable Reference Types: Leave Disabled

## Strategy
**Selected**: All-at-Once
**Rationale**: The solution contains one project with no project dependencies, so tier sequencing provides no benefit.

### Execution Constraints
- Upgrade the Godot engine integration and `net10.0` target together as one atomic project migration.
- Use an in-place project approach; do not multi-target the old .NET Framework target.
- Resolve the incompatible reference-assemblies dependency inline; verify whether it is explicit or SDK-provided before removing it.
- Validate the Godot 4.8 .NET build, project import, runtime behavior, applicable Godot test scripts, and Android integration.
- Keep nullable reference types disabled during this migration.

## User Preferences

- Include the Godot 4 .NET migration in the upgrade.
