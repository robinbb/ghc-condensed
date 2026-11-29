module C where

import Prelude  -- prelude-imports: no dump; list the names by hand

import B

data C = C Int

b :: B
b = B (C 2024)
