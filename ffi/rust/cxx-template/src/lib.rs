//! Safe ownership and iteration over the native prime sieve.
use cxx_template_sys as sys;
use std::{error::Error, ffi::CStr, fmt, ptr::NonNull};

/// Status returned by the native library.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct NativeError(pub i32);

impl fmt::Display for NativeError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "native prime generator returned status {}", self.0)
    }
}
impl Error for NativeError {}

/// An independently owned native iterator.
pub struct Primes(NonNull<sys::IteratorHandle>);

impl Primes {
    /// Allocate a new native iterator.
    pub fn new() -> Result<Self, NativeError> {
        let mut raw = std::ptr::null_mut();
        let status = unsafe { sys::cxx_template_iterator_create(&mut raw) };
        if status != sys::OK {
            return Err(NativeError(status));
        }
        NonNull::new(raw).map(Self).ok_or(NativeError(1))
    }
}

impl Iterator for Primes {
    type Item = Result<u64, NativeError>;
    fn next(&mut self) -> Option<Self::Item> {
        let mut value = 0;
        let status = unsafe { sys::cxx_template_iterator_next(self.0.as_ptr(), &mut value) };
        if status == 3 {
            None
        } else if status == sys::OK {
            Some(Ok(value))
        } else {
            Some(Err(NativeError(status)))
        }
    }
}

impl Drop for Primes {
    fn drop(&mut self) {
        unsafe { sys::cxx_template_iterator_destroy(self.0.as_ptr()) }
    }
}

/// Return the one-based nth prime.
pub fn nth(n: u64) -> Result<u64, NativeError> {
    let mut value = 0;
    let status = unsafe { sys::cxx_template_nth(n, &mut value) };
    if status == sys::OK {
        Ok(value)
    } else {
        Err(NativeError(status))
    }
}

/// Return the native library version.
pub fn version() -> &'static CStr {
    unsafe { CStr::from_ptr(sys::cxx_template_version()) }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn prime_values() {
        assert_eq!(nth(10).unwrap(), 29);
        assert!(nth(0).is_err());
        assert_eq!(
            Primes::new()
                .unwrap()
                .take(5)
                .collect::<Result<Vec<_>, _>>()
                .unwrap(),
            [2, 3, 5, 7, 11]
        );
        assert!(!version().to_bytes().is_empty());
    }
}
