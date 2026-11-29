{-# LANGUAGE ForeignFunctionInterface #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
foreign import ccall unsafe "test" test :: IO ()

main :: IO ()
main = test
