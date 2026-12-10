#pragma once
#include <stddef.h>
#ifdef _WIN32
 #ifdef DARTAI_CORE_EXPORTS
  #define DARTAI_SIM_API __declspec(dllexport)
 #else
  #define DARTAI_SIM_API __declspec(dllimport)
 #endif
#else
 #define DARTAI_SIM_API __attribute__((visibility("default")))
#endif
#ifdef __cplusplus
extern "C" {
#endif
typedef struct { double x, y, z; } DartAiVec3;
typedef struct { double min_x, min_y, min_z, max_x, max_y, max_z; } DartAiAabb;
typedef struct {
  unsigned int nx, ny, nz;
  unsigned long long initial_voxels, removed_voxels, remaining_voxels;
  unsigned long long sampled_positions;
  double voxel_size_mm;
  int status; /* 0 ok, negative invalid input/limit */
} DartAiVoxelResult;
/* Bounded discrete 3D stock-removal estimate for a flat-end cutter. Not a machine-safety certification. */
DARTAI_SIM_API int dartai_voxel_simulate(const DartAiVec3* path, size_t path_count,
  double stock_x_mm, double stock_y_mm, double stock_z_mm, double voxel_size_mm,
  double tool_radius_mm, DartAiVoxelResult* result);
/* Sampled cutter-envelope intersection against an axis-aligned fixture/holder box. */
DARTAI_SIM_API int dartai_toolpath_aabb_collision(const DartAiVec3* path, size_t path_count,
  double tool_radius_mm, double tool_length_mm, const DartAiAabb* obstacle,
  double sample_step_mm, unsigned long long* collision_samples);
#ifdef __cplusplus
}
#endif
