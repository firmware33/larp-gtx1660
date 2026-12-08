# LarpCity for the GTX 1660 SUPER

An unofficial Windows source fork of [LarpCity v1.2.6-rc.1](https://github.com/larpcity/larp/tree/6e1c82a249eb1ccbfc7827e426aa54cdb86d12d6) for testing indirect lighting and reflections on the GTX 1660 SUPER 6 GB.

The included launcher targets Series S at 1280x720 with FSR Quality upscaling, a 30 FPS cap and frame generation off. It uses a 2,550 MB streaming budget. The cap is a target. Busy scenes on the development PC ran at roughly 9–11 real FPS.

**Source only.** Supply your own legally obtained game files and the runtime dependencies below. No game assets, saves, compiled shaders, drivers or vendor DLLs are included.

## What changed

- On DXR 1.0, the renderer avoids incompatible inline ray queries. Five shadow programs have alternate shaders. The other affected programs use the translator.
- The lighting pass estimates indirect light from visible surfaces. Interior reflections use the same estimate when a screen-space reflection misses.
- The rendering changes reuse temporary buffers, avoid repeated descriptor work and split some large submissions so the GPU can start earlier. Performance gains vary by scene.
- The launcher keeps the game path, saves, cache and logs in a local runtime folder. It does not install drivers or change system settings.

These are approximations. Off-screen lighting can lag and glossy floors can look too bright. These changes do not add hardware ray tracing. Other GPUs, Linux and Proton have not been validated for this fork.

## Build and play on Windows

1. Install 64-bit Rust with rustup, Visual Studio 2022 C++ Build Tools and a Windows SDK that includes the x64 DirectX Shader Compiler (dxc.exe). The repository pins the Rust toolchain.
2. Extract the [upstream v1.2.4 Windows FULL package](https://github.com/larpcity/larp/releases/tag/v1.2.4). The script reads only the required Microsoft runtime, D3D12 and FSR DLLs from its Larp folder. An UPDATE archive alone is insufficient.
3. From the repository root, open PowerShell and run the following command. Replace the example source path with the extracted Larp folder. Choose a destination that does not yet exist.

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\windows\build.ps1 -RuntimeRoot "C:\Packages\Larp" -Destination ".\runtime"
~~~

4. Open **runtime\Play.cmd** and enter the folder containing your own game executable. To change it later, run the following from the repository root.

~~~powershell
.\runtime\Play.cmd -Configure
~~~

The first start can take several minutes to compile pipelines. Keep the cache between launches. Press F9 for the performance panel and F10 for in-game settings. The launcher's environment variables take precedence over those menu options.

## Troubleshooting and testing

- If the compiler cannot find dxc.exe, set the DXC environment variable to its full path before running the build.
- If interiors are dark, check the newest runtime\logs files for the indirect-light pass once a 3D scene loads. Check that runtime\bin\shader-replace\no-ray-queries contains the alternate shadow shaders.
- To compare lighting, edit LARP_AMBIENT in runtime\bin\play.ps1. The preset is 1.8. Set it to 0 to disable the estimate, then restart.
- Keep official update archives in a separate directory. Replacing this executable or its shader folder with a stock update can remove the fixes.
- Run the GPU tests with the command below. The [upstream documentation](UPSTREAM.md) describes the original releases. This page covers the fork-specific launcher and GPU behavior.

~~~powershell
cargo test --locked --release -p larp-gpu --lib
~~~

## Credits and license

Modified December 9, 2026. Based on LarpCity, VIctory and the contributors credited in [the upstream README](UPSTREAM.md). This fork adapts the GTX lighting work from [#3082](https://github.com/larpcity/larp/pull/3082), [#3083](https://github.com/larpcity/larp/pull/3083) and [#3084](https://github.com/larpcity/larp/pull/3084), plus rendering changes from [#2606](https://github.com/larpcity/larp/pull/2606), [#3072](https://github.com/larpcity/larp/pull/3072), [#3042](https://github.com/larpcity/larp/pull/3042) and [#3326](https://github.com/larpcity/larp/pull/3326). These are experimental contributions and this fork is independent of upstream releases.

[GPL-3.0-or-later](LICENSE). Third-party code retains its original notices and terms. Share the source repository or its Git archive. Keep personal runtime directories private.
