#include "dartai_core.h"
#include "dartai_voxel_sim.h"
#include <cassert>
#include <cstring>
int main() {
  char out[256] = {};
  assert(std::strcmp(dartai_core_version(), "2.6.0") == 0);
  assert(dartai_gcode_sanity_check("O1000\nG00 X10 Z2\nM30", out, sizeof(out)) == 0);
  assert(dartai_gcode_sanity_check("O1000\n(comment\nM30", out, sizeof(out)) == 1);
  assert(dartai_nc_preflight("O1000\nG00 X10 Z2\nM30\n", out, sizeof(out)) == 0);
  assert(dartai_nc_preflight("G00 X10\n", out, sizeof(out)) == 2);
  assert(std::strstr(out, "program number") != nullptr);
  assert(dartai_nc_preflight("O1001\n(unfinished\nM30\n", out, sizeof(out)) == 1);
  assert(dartai_nc_preflight("O1002\nTODO verify\nM30\n", out, sizeof(out)) == 1);
  DartAiVec3 path[]={{5,5,8},{15,5,8}}; DartAiVoxelResult vr{};
  assert(dartai_voxel_simulate(path,2,20,10,10,1.0,2.0,&vr)==0);
  assert(vr.initial_voxels==2000 && vr.removed_voxels>0 && vr.remaining_voxels<vr.initial_voxels);
  DartAiAabb fixture{9,3,0,11,7,9}; unsigned long long hits=0;
  assert(dartai_toolpath_aabb_collision(path,2,2,5,&fixture,0.5,&hits)==0);
  assert(hits>0);
  assert(dartai_voxel_simulate(path,2,200,200,200,0.1,2.0,&vr)==-2);
  return 0;
}
