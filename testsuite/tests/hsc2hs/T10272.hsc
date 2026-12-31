module Main where

import Prelude

#include "T10272.h"

main :: IO ()
main = print #{alignment eight}
