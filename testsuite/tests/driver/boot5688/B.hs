module B where

import Prelude

import D ()
data B = B

instance Show B where
  show B = "B"
