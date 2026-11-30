
-- Test that hsc2hs actually gives the right answer in "cross-compile" mode

#include <stdint.h>

module Main (main) where

import Prelude (fromInteger)

import System.IO (IO, print)

main :: IO ()
main = print #size uint16_t

