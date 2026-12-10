#pragma once
#ifdef _WIN32
  #ifdef DARTAI_CORE_EXPORTS
    #define DARTAI_API __declspec(dllexport)
  #else
    #define DARTAI_API __declspec(dllimport)
  #endif
#else
  #define DARTAI_API __attribute__((visibility("default")))
#endif
#ifdef __cplusplus
extern "C" {
#endif
// Returns number of detected structural issues. This is NOT machine safety validation.
DARTAI_API int dartai_gcode_sanity_check(const char* source, char* output, int output_capacity);
DARTAI_API const char* dartai_core_version(void);
// Industrial NC preflight: structural checks only; never certifies machine safety.
// Returns issue count, -1 for invalid arguments. Output is newline-delimited.
DARTAI_API int dartai_nc_preflight(const char* source, char* output, int output_capacity);
#ifdef __cplusplus
}
#endif
