#define DARTAI_CORE_EXPORTS
#include "dartai_core.h"
#include <cctype>
#include <cstring>
#include <sstream>
#include <string>

extern "C" const char* dartai_core_version(void) { return "2.6.0"; }

extern "C" int dartai_gcode_sanity_check(const char* source, char* output, int cap) {
  if (!source || !output || cap <= 0) return -1;
  int issues = 0, depth = 0, line_no = 1;
  bool unbalanced = false;
  std::ostringstream report;
  for (const char* p = source; *p; ++p) {
    if (*p == '(') ++depth;
    else if (*p == ')') { if (depth == 0) unbalanced = true; else --depth; }
    else if (*p == '\n') {
      if (depth != 0 || unbalanced) { ++issues; report << "line " << line_no << ": unbalanced comment\n"; }
      depth = 0; unbalanced = false; ++line_no;
    }
  }
  if (depth != 0 || unbalanced) { ++issues; report << "line " << line_no << ": unbalanced comment\n"; }
  const std::string result = report.str();
  std::strncpy(output, result.c_str(), static_cast<size_t>(cap - 1));
  output[cap - 1] = '\0';
  return issues;
}
