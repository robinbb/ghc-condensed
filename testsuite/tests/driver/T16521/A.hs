{-# LANGUAGE CPP #-}

module A where

import Prelude  -- prelude-imports: no dump; list the names by hand
-- process is a dependency for its header, processFlags.h
import System.Process ()

#include "a.h"
#include "b.h"

-- Test including a header from an external package.
#include "processFlags.h"

main :: IO ()
main = do
    putStrLn a
    putStrLn b