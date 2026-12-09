#include <catch2/catch_test_macros.hpp>
#include <cxx-template/lib.h>

#include <array>
#include <cstdint>
#include <memory>

TEST_CASE("known one-based prime values", "[unit]") {
  for (const auto [index, expected] :
       std::array<std::array<uint64_t, 2>, 7>{{{1, 2},
                                               {2, 3},
                                               {3, 5},
                                               {10, 29},
                                               {100, 541},
                                               {1000, 7919},
                                               {10000, 104729}}}) {
    uint64_t value = 0;
    REQUIRE(cxx_template_nth(index, &value) == CXX_TEMPLATE_OK);
    CHECK(value == expected);
  }
}

TEST_CASE("independent iterators and invalid inputs", "[unit]") {
  cxx_template_iterator *first = nullptr, *second = nullptr;
  REQUIRE(cxx_template_iterator_create(&first) == CXX_TEMPLATE_OK);
  const std::unique_ptr<cxx_template_iterator,
                        decltype(&cxx_template_iterator_destroy)>
      a(first, cxx_template_iterator_destroy);
  REQUIRE(cxx_template_iterator_create(&second) == CXX_TEMPLATE_OK);
  const std::unique_ptr<cxx_template_iterator,
                        decltype(&cxx_template_iterator_destroy)>
      b(second, cxx_template_iterator_destroy);
  uint64_t value = 0;
  REQUIRE(cxx_template_iterator_next(a.get(), &value) == CXX_TEMPLATE_OK);
  CHECK(value == 2);
  REQUIRE(cxx_template_iterator_next(a.get(), &value) == CXX_TEMPLATE_OK);
  CHECK(value == 3);
  REQUIRE(cxx_template_iterator_next(b.get(), &value) == CXX_TEMPLATE_OK);
  CHECK(value == 2);
  CHECK(cxx_template_iterator_create(nullptr) == CXX_TEMPLATE_INVALID_ARGUMENT);
  CHECK(cxx_template_iterator_next(nullptr, &value) ==
        CXX_TEMPLATE_INVALID_ARGUMENT);
  CHECK(cxx_template_iterator_next(a.get(), nullptr) ==
        CXX_TEMPLATE_INVALID_ARGUMENT);
  CHECK(cxx_template_nth(0, &value) == CXX_TEMPLATE_INVALID_ARGUMENT);
  CHECK(cxx_template_first(1, nullptr) == CXX_TEMPLATE_INVALID_ARGUMENT);
}
