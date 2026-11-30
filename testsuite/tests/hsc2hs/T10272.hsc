module Main where

import Prelude (fromInteger)

import System.IO (IO, print)

#include "T10272.h"

main :: IO ()
main = print #{alignment eight}
