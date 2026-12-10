# Materials, tooling and machine database

## Data model

### Material
`id`, `name`, `group`, `standards`, `forms`, `notes`, `source_url`, `source_type`, `source_status`, `cutting_data_status`, `requires_grade_confirmation`.

A material name alone is not enough for machining. The job must identify exact standard/grade, heat-treatment or temper condition, hardness where relevant, stock form and supplier datasheet. Cutting data must be keyed by material grade/condition + operation + exact tool grade/geometry + machine limits + coolant/rigidity context.

### Tool and tool assembly
The starter catalog records generic tool families only. A production tool record must add manufacturer SKU, tool family, substrate, coating, chipbreaker/geometry, insert shape/clearance/radius, cutting-edge dimensions, holder standard, gauge length, stickout, max RPM, coolant capability, approved workpiece material groups, source URL, datasheet revision and license/terms metadata.

The magazine inventory records a physical location/station, tool number, holder reference, quantity, gauge length and stickout. A future assembly model must link holder + body + insert + adapter + machine interface and preserve each component's identity. ISO 13399 should be the preferred normalized tooling-data target where supplier exports support it; GTC/STEP can preserve richer assembly geometry when licensed and available.

### Machine
A discovery profile is not an executable machine definition. Exact configuration requires manufacturer/model/year/serial range, controller and firmware, options, axis directions/limits, kinematics, spindle and turret/tool changer data, offsets, M-codes, macro/cycle support, safety interlocks and a matching postprocessor revision.

## Starter coverage
- 62 materials across steels, stainless steels, aluminium, copper alloys, titanium, nickel superalloys, engineering plastics, additive materials, ceramics, composites and wood.
- 34 generic tooling families for turning, milling, drilling, threading, laser, plasma, waterjet, EDM, FDM, resin and metal additive processes.
- 25 machine/controller discovery profiles, including Haas ST-20Y, Haas DS-30Y, Victor Vturn A26Y, Fanuc, Siemens, Heidenhain, Mazak, Okuma, Mitsubishi, LinuxCNC, GRBL, grblHAL, Marlin, Klipper, Ruida, Sodick, AgieCharmilles, ABB, KUKA, FANUC robotics and Yaskawa.

These counts describe starter catalog rows, not exhaustive coverage of every alloy, tool SKU or machine ever manufactured.

## Data sourcing
Official manufacturer catalogues and application guides are listed in `assets/catalogs/catalog_sources.json`. Detailed catalog mirroring, scraping or redistribution is disabled by default. Before importing manufacturer data, review the provider's API, license, terms, export permissions and update cadence. Every imported record should retain source URL, retrieval date, source revision, region and license.

## Cutting data policy
No cutting speeds, feeds, depths of cut, laser power, wire tension, exposure time or additive temperatures are invented. The current starter catalog deliberately marks cutting data as `not_provided`. A later parameter engine must use manufacturer recommendations and machine constraints, then show source and confidence for each recommendation.
