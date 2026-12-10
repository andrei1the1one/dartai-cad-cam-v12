# Primary-source research references — 1.4.0

Checked 2026-12-01. These references inform the data model and integration boundaries; they are not permission to copy or redistribute manufacturer databases or posts.

## CAM and postprocessors
- Autodesk Fusion Post Library: https://cam.autodesk.com/hsmposts
- Autodesk Post Library documentation: https://help.autodesk.com/view/fusion360/ENU/?contextId=MFG-REF-POST-PROCESS
- Autodesk postprocessing overview: https://help.autodesk.com/cloudhelp/ENU/Fusion-CAM/files/MFG-POST-PROCESSING-OVERVIEW.htm
- FreeCAD CAM post documentation: https://github.com/FreeCAD/FreeCAD-documentation/blob/main/wiki/CAM_Post.md
- FreeCAD CAM Workbench documentation: https://github.com/FreeCAD/FreeCAD-documentation/blob/main/wiki/CAM_Workbench.md

Autodesk describes posts as machine/controller-specific translation from manufacturing operations to NC output and warns that a generic post may not match the physical configuration. FreeCAD documents separate controller dialects and postprocessors. DartAi therefore keeps exact machine profiles and a fail-closed post selection.

## Cutting tools and material data
- Sandvik Coromant product catalogue: https://www.sandvik.coromant.com/en-us/tools
- Sandvik CoroPlus Tool Guide: https://www.sandvik.coromant.com/en-us/tools/toolguide
- Sandvik CoroPlus Tool Library: https://www.sandvik.coromant.com/en-us/tools/digital-machining/coroplus-tool-library
- Kennametal: https://www.kennametal.com/
- Walter Tools: https://www.walter-tools.com/
- ISCAR: https://www.iscar.com/
- Seco Tools: https://www.secotools.com/
- Mitsubishi Materials: https://www.mmc-carbide.com/
- Gühring: https://www.guhring.com/
- Hoffmann Group: https://www.hoffmann-group.com/

Sandvik's Tool Guide supports selecting tools and cutting-data recommendations by workpiece material, machining process and tool. Sandvik describes CoroPlus Tool Library as a cloud tool library with 60,000+ cutting tools and ISO 13399, GTC and STEP export; access requires a valid subscription. The current DartAi seed catalog does not copy those records or cutting parameters; it stores starter identifiers and provides a place to integrate licensed exports or APIs after terms review.

## Additive manufacturing profiles
- PrusaSlicer: https://www.prusa3d.com/page/prusaslicer_424/
- PrusaSlicer profile import/export documentation: https://help.prusa3d.com/article/how-to-import-and-export-custom-profiles-in-prusaslicer_382766

Prusa documentation describes print, filament and printer settings as separate profiles. DartAi treats additive manufacturing as a distinct process profile, not as ordinary subtractive G-code with different labels.

## Licensing and data governance
A public product page is not a license to scrape, mirror, embed or redistribute its database. Each imported postprocessor, machine definition, tool record, material record and external engine must carry provenance and an independently reviewed license/terms record.
