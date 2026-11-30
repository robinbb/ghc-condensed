module M where

import Control.Monad ((>>))

import Control.Monad (Monad(return))
import System.IO (print)

-- There should be a cost center in core prep output but not in
-- -ddump-simpl output with -fprof-late
{-# INLINE doStuff #-}
doStuff x = do
    print x
    return x
