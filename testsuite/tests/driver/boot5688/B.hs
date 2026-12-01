module B where

import Text.Show (Show(show))

import D ()
data B = B

instance Show B where
  show B = "B"
