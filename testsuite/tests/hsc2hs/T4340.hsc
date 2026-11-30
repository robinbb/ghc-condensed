module Main where

import Prelude (fromInteger)

import System.IO (IO, print)

#include <stdint.h>

#def typedef struct { uint8_t a; uint64_t b; uint16_t c; } eight;

main :: IO ()
main = print #{alignment eight}
