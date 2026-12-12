// Mozc is built with -funsigned-char.  On illumos and Solaris,
// <sys/isa_defs.h> defines _CHAR_IS_SIGNED from the ISA alone, and
// <sys/int_types.h> then makes int8_t a plain char, which -funsigned-char
// turns unsigned.  Abseil needs int8_t to hold -128 and to compare below
// zero.  Read <sys/isa_defs.h> first and say what the compiler was told, so
// that int8_t is signed char and the char limits are those of an unsigned
// char.  This header is included before every source file (common.gypi).

#ifndef MOZC_GYP_SUNOS_UNSIGNED_CHAR_H_
#define MOZC_GYP_SUNOS_UNSIGNED_CHAR_H_

#if defined(__sun) && defined(__CHAR_UNSIGNED__)
#include <sys/isa_defs.h>
#undef _CHAR_IS_SIGNED
#ifndef _CHAR_IS_UNSIGNED
#define _CHAR_IS_UNSIGNED
#endif
#endif

#endif  // MOZC_GYP_SUNOS_UNSIGNED_CHAR_H_
