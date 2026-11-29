module TestLink where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Foreign.C

foreign import ccall "f" f :: CInt -> IO CInt

test :: IO ()
test = f 42 >>= print
