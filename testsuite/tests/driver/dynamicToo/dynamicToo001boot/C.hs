
module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import A
import {-# SOURCE #-} B

main = do print a
          print b

