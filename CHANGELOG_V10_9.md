# DartAi CAD/CAM v10.9.0

## CAM preview engine
- Added rectangular 2.5D pocket raster strategy with tool-radius boundary inset, configurable stepover and layered stepdown.
- Added paired XY/UV wire-EDM contour preview for top and bottom guide profiles, including vertex-count and geometry validation.
- Added CAM workspace strategy selector for rectangular pocket and face-raster preview.
- Added regression tests for pocket layers, stock boundary checks, paired XYUV EDM contour closure and invalid guide pairing.

## Safety and scope
- All new paths are preview geometry only; no executable NC is emitted.
- Pocketing is limited to rectangular boundaries. Arbitrary polygon offsets, corner-radius compensation, helix entry and rest machining are not implemented.
- Wire EDM does not calculate kerf/spark gap, wire lag, taper technology tables, flushing or machine kinematics.
- The existing height-field simulation remains a simplified 2.5D screening model, not solid simulation or collision certification.
