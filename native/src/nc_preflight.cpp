#include "dartai_core.h"
#include <algorithm>
#include <cctype>
#include <cstring>
#include <sstream>
#include <regex>
#include <string>
#include <vector>

namespace {
std::string upper(std::string s) {
  std::transform(s.begin(), s.end(), s.begin(), [](unsigned char c) { return static_cast<char>(std::toupper(c)); });
  return s;
}
void issue(std::ostringstream& out, int& count, int line, const char* message) {
  ++count; out << "line " << line << ": " << message << "\n";
}
}

extern "C" int dartai_nc_preflight(const char* source, char* output, int cap) {
  if (!source || !output || cap <= 0) return -1;
  int count = 0, line_no = 0, comment_depth = 0;
  bool saw_program = false, saw_end = false;
  std::ostringstream report;
  std::istringstream input(source);
  std::string line;
  while (std::getline(input, line)) {
    ++line_no;
    const std::string raw = line;
    std::string code;
    bool semicolon = false;
    for (char c : raw) {
      if (semicolon) break;
      if (c == ';' && comment_depth == 0) { semicolon = true; break; }
      if (c == '(') { ++comment_depth; continue; }
      if (c == ')') {
        if (comment_depth == 0) issue(report, count, line_no, "unmatched ')' comment delimiter");
        else --comment_depth;
        continue;
      }
      if (comment_depth == 0) code.push_back(c);
    }
    if (comment_depth > 0) {
      // A comment may span lines in some dialects; report only at EOF.
    }
    const std::string u = upper(code);
    const auto first = u.find_first_not_of(" \t\r");
    if (first == std::string::npos) continue;
    const std::string trimmed = u.substr(first);
    if (trimmed.rfind("O", 0) == 0 && trimmed.size() > 1 && std::isdigit(static_cast<unsigned char>(trimmed[1]))) saw_program = true;
    if (std::regex_search(trimmed, std::regex(R"((^|\s)M0?2(\s|$)|(^|\s)M30(\s|$))"))) saw_end = true;
    if (trimmed.find("TODO") != std::string::npos || trimmed.find("TBD") != std::string::npos || trimmed.find("PLACEHOLDER") != std::string::npos)
      issue(report, count, line_no, "unresolved placeholder text in executable block");
  }
  if (comment_depth != 0) issue(report, count, line_no ? line_no : 1, "unclosed '(' comment delimiter");
  if (!saw_program) issue(report, count, 1, "program number O#### not found");
  if (!saw_end) issue(report, count, line_no ? line_no : 1, "program end M30/M02 not found");
  const std::string result = report.str();
  std::strncpy(output, result.c_str(), static_cast<size_t>(cap - 1));
  output[cap - 1] = '\0';
  return count;
}
