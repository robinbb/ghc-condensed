module B where

import Prelude  -- prelude-imports: no dump; list the names by hand

import {-# source #-} C (C)

data B = B C
