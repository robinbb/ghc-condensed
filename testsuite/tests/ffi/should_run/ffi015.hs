{-# LANGUAGE ForeignFunctionInterface #-}

import System.IO (print)
import Foreign
import Foreign.C

foreign import ccall "&var" var :: Ptr CInt

main = do
  x <- peek var
  print x

