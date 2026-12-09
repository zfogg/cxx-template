# C API

Include `<cxx-template/lib.h>` and link to `cxx-template::static` or
`cxx-template::shared`. Create an iterator with `cxx_template_iterator_create`,
read values with `cxx_template_iterator_next`, and release it with
`cxx_template_iterator_destroy`. Outputs are owned by the caller. Independent
iterators can be used from different threads; callers must synchronize access
to a shared iterator.

The example uses a segmented Sieve of Eratosthenes. Each segment covers 32,768
integers; a temporary base sieve covers values through the square root of the
segment's upper bound. Memory is O(segment size + sqrt(upper bound)), and the
base sieve is recomputed per segment for simplicity. Very large inputs can
exhaust memory before reaching the `uint64_t` limit; the API reports errors.

See the [repository README](https://github.com/zfogg/cxx-template#readme) for
setup, installation, examples and command-line usage.
