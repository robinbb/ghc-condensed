#if !defined(_WIN32)

#include <errno.h>
#include <stdint.h>
#include <stdlib.h>
#include <iconv.h>

iconv_t hs_iconv_open(const char* tocode,
          const char* fromcode)
{
    return iconv_open(tocode, fromcode);
}

size_t hs_iconv(iconv_t cd,
    const char* * inbuf, size_t * inbytesleft,
    char* * outbuf, size_t * outbytesleft)
{
    // (void*) cast avoids a warning.  Some iconvs use (const
    // char**inbuf), other use (char **inbuf).
    return iconv(cd, (void*)inbuf, inbytesleft, outbuf, outbytesleft);
}

// iconv from UTF-32 in the machine's byte order, except that a character the
// target encoding lacks is always EILSEQ and never replaced by another. See
// Note [Substituting iconvs] in GHC.Internal.IO.Encoding.Iconv.
size_t hs_iconv_encode(iconv_t cd,
    const char* * inbuf, size_t * inbytesleft,
    char* * outbuf, size_t * outbytesleft)
{
#if defined(__GLIBC__)
    return hs_iconv(cd, inbuf, inbytesleft, outbuf, outbytesleft);
#else
    while (*inbytesleft >= sizeof(uint32_t)) {
        const char *in = *inbuf;
        char *out = *outbuf;
        size_t inleft = sizeof(uint32_t), outleft = *outbytesleft;

        size_t res = hs_iconv(cd, &in, &inleft, &out, &outleft);
        if (res == (size_t)-1) {
            return res;
        }
        if (res != 0) {
            errno = EILSEQ;
            return (size_t)-1;
        }

        *inbuf = in;
        *inbytesleft -= sizeof(uint32_t);
        *outbuf = out;
        *outbytesleft = outleft;
    }
    return 0;
#endif
}

int hs_iconv_close(iconv_t cd) {
    return iconv_close(cd);
}

#endif
