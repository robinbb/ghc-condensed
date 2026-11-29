{-# LANGUAGE BangPatterns #-}

import System.IO (print)
import Prelude (undefined)
h :: ()
h | !_ <- undefined = ()
{-# NOINLINE h #-}

-- main is expected to crash
main = print h
