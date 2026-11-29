module A where

import Prelude  -- prelude-imports: no dump; list the names by hand

import B

baz = foo + foobar

foobar = 18

data A = A deriving (Show)

instance Test A where
  test = show
