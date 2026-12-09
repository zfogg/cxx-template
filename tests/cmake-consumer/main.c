#include <cxx-template/lib.h>
#include <stdint.h>

int main(void) {
  uint64_t value = 0;
  return cxx_template_nth(10, &value) != CXX_TEMPLATE_OK || value != 29;
}
