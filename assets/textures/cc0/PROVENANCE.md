# CC0 texture provenance

All textures in this folder are from ambientCG and are released under CC0 1.0 Universal
(public-domain dedication). They are safe to use in the free itch.io release of Titan Protocol.
Source: <https://ambientcg.com/>. License: <https://ambientcg.com/license>.

Retrieved 2026-12-16 from the official `ambientcg.com/get` endpoints. Only the selected
1K JPG PBR maps were kept from each archive to limit repository size.

| Asset | Source page | Downloaded archive | Maps kept |
| --- | --- | --- | --- |
| Concrete049 | <https://ambientcg.com/a/Concrete049> | `Concrete049_1K-JPG.zip` | Color, NormalGL, Roughness, AmbientOcclusion |
| Metal064 | <https://ambientcg.com/a/Metal064> | `Metal064_1K-JPG.zip` | Color, NormalGL, Roughness, Metalness |
| Facade021A | <https://ambientcg.com/a/Facade021A> | `Facade021A_1K-JPG.zip` | Color, NormalGL, Roughness, Metalness, Emission, AmbientOcclusion |

Normal maps use the OpenGL (+Y / green-up) convention and are named `NormalGL` accordingly.
Material resources will reference the Color map as albedo, `NormalGL` as normal, Roughness as
roughness, and Metalness/AmbientOcclusion where applicable. The Facade021A Emission map is
near-black in the source archive; neon in the city kit is primarily authored as emissive
material colors in Sculta and Godot.
