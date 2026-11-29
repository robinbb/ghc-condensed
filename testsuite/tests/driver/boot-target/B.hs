module B where

import Prelude  -- prelude-imports: no dump; list the names by hand

import {-# source #-} A

data B = B A
